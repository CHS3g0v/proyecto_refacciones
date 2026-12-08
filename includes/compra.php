<?php

require_once __DIR__ . '/inventario.php';

const COMPRA_IVA = 16;
const COMPRA_ID_IMPUESTO = 1;
const COMPRA_ENVIO = 15000;
const COMPRA_UMBRAL_ENVIO_GRATIS = 50000;
const COMPRA_IMPORTE_MAXIMO = 9999999999;
const COMPRA_CANTIDAD_MAXIMA = 2147483647;

class CompraException extends RuntimeException {}

function compra_entero($valor): int {
    return filter_var($valor, FILTER_VALIDATE_INT, [
        'options' => ['min_range' => 1, 'max_range' => COMPRA_CANTIDAD_MAXIMA],
    ]) ?: 0;
}

function compra_centavos(string $decimal): int {
    if (!preg_match('/^\d{1,8}(?:\.\d{1,2})?$/D', $decimal)) {
        throw new CompraException('Un producto tiene un precio inválido. Vuelve a revisar tu carrito.');
    }
    [$pesos, $centavos] = array_pad(explode('.', $decimal, 2), 2, '');
    return (int) $pesos * 100 + (int) str_pad($centavos, 2, '0');
}

function compra_decimal(int $centavos): string {
    return intdiv($centavos, 100) . '.' . str_pad((string) ($centavos % 100), 2, '0', STR_PAD_LEFT);
}

function compra_resumen(mysqli $conexion, array $carrito, bool $bloquear = false): array {
    ksort($carrito, SORT_NUMERIC);
    $articulos = [];
    $subtotal = 0;
    $cantidad_total = 0;
    $sql = 'SELECT nombre, precio FROM productos WHERE id_producto = ?';
    if ($bloquear) {
        $sql .= ' LOCK IN SHARE MODE';
    }
    foreach ($carrito as $id => $item) {
        $id = compra_entero($id);
        $cantidad = compra_entero($item['cantidad'] ?? null);
        if ($id === 0 || $cantidad === 0) {
            throw new CompraException('Hay una cantidad inválida. Corrige tu carrito antes de continuar.');
        }
        $producto = $conexion->execute_query($sql, [$id])->fetch_assoc();
        if ($producto === null) {
            throw new CompraException('Un producto ya no está disponible. Retíralo del carrito para continuar.');
        }
        $precio = compra_centavos($producto['precio']);
        if ($precio > 0 && $cantidad > intdiv(COMPRA_IMPORTE_MAXIMO - $subtotal, $precio)) {
            throw new CompraException('El importe del carrito supera el límite por pedido.');
        }
        $importe = $precio * $cantidad;
        $subtotal += $importe;
        $cantidad_total += $cantidad;
        $articulos[$id] = ['nombre' => $producto['nombre'], 'cantidad' => $cantidad, 'precio' => $precio, 'subtotal' => $importe];
    }

    $iva = intdiv($subtotal * COMPRA_IVA + 50, 100);
    $envio = $subtotal > COMPRA_UMBRAL_ENVIO_GRATIS ? 0 : COMPRA_ENVIO;
    $total = $subtotal + $iva + $envio;
    if ($total > COMPRA_IMPORTE_MAXIMO || $cantidad_total > COMPRA_CANTIDAD_MAXIMA) {
        throw new CompraException('El carrito supera el importe o la cantidad permitida por pedido.');
    }

    return [
        'articulos' => $articulos, 'cantidad' => $cantidad_total, 'subtotal' => $subtotal,
        'iva' => $iva, 'envio' => $envio, 'total' => $total,
        'huella' => hash('sha256', serialize([$articulos, $iva, $envio])),
    ];
}

function compra_cliente_activo(mysqli $conexion, int $usuario, int $cliente, bool $bloquear = false): bool {
    $sql = 'SELECT u.id_usuario FROM usuarios u JOIN clientes c ON c.idCliente = u.idCliente
            WHERE u.id_usuario = ? AND u.idCliente = ? AND u.id_rol = 2 AND c.IdEstatus = 1';
    if ($bloquear) {
        $sql .= ' LOCK IN SHARE MODE';
    }
    return $conexion->execute_query($sql, [$usuario, $cliente])->num_rows === 1;
}

function compra_perfil_listo(mysqli $conexion, int $cliente): bool {
    $datos = $conexion->execute_query(
        'SELECT c.RazonSocial_o_Nombre, c.IdTipoCliente,
                EXISTS (SELECT 1 FROM direcciones_envio d WHERE d.IdCliente = c.idCliente) AS tiene_envio
         FROM clientes c WHERE c.idCliente = ?',
        [$cliente]
    )->fetch_assoc();

    return $datos !== null
        && trim($datos['RazonSocial_o_Nombre'] ?? '') !== ''
        && $datos['IdTipoCliente'] !== null
        && (int) $datos['tiene_envio'] === 1;
}

function compra_insertar_factura(mysqli $conexion, int $pedido, int $cliente, ?int $direccion, string $subtotal, int $usuario): int {
    $conexion->execute_query(
        'INSERT INTO facturas (IdPedido, idCliente, idImpuesto, Fecha_Facturacion, IdDireccion_Facturacion, SubTotal, IdEstatus, creado_por)
         VALUES (?, ?, ?, NOW(), ?, ?, 5, ?)',
        [$pedido, $cliente, COMPRA_ID_IMPUESTO, $direccion, $subtotal, $usuario]
    );
    return (int) $conexion->insert_id;
}

function compra_registrar(mysqli $conexion, array $carrito, int $usuario, int $cliente,
    int $direccion_envio, ?int $direccion_factura, int $metodo, int $paqueteria, string $huella): array
{
    $direccion_factura = $direccion_factura ?: null;
    // Id_Movimiento es una PK manual. El bloqueo se mantiene hasta confirmar o revertir los folios usados.
    if (!inventario_bloquear_folios($conexion)) {
        throw new CompraException('El inventario está ocupado. Intenta confirmar la compra de nuevo.');
    }

    try {
        $conexion->begin_transaction();
        try {
            if (!compra_cliente_activo($conexion, $usuario, $cliente, true)) {
                throw new CompraException('Tu cuenta ya no está habilitada para comprar.');
            }
            if (!compra_perfil_listo($conexion, $cliente)) {
                throw new CompraException('Completa tus datos fiscales básicos y registra una dirección de envío en Mi perfil.');
            }
            if ($direccion_factura !== null) {
                $datos = $conexion->execute_query(
                    'SELECT RFC FROM clientes WHERE idCliente = ? LOCK IN SHARE MODE',
                    [$cliente]
                )->fetch_assoc();
                $rfc = mb_strtoupper(trim($datos['RFC'] ?? ''), 'UTF-8');
                if (preg_match('/\A[A-ZÑ&]{3,4}([0-9]{2})([0-9]{2})([0-9]{2})[A-Z0-9]{3}\z/u', $rfc, $fecha) !== 1
                    || !checkdate((int) $fecha[2], (int) $fecha[3], 2000 + (int) $fecha[1])) {
                    throw new CompraException('Registra un RFC válido en Mi perfil para usar una dirección de facturación.');
                }
            }
            $impuesto = $conexion->execute_query(
                'SELECT Porcentaje FROM impuestos WHERE IdImpuesto = ? LOCK IN SHARE MODE',
                [COMPRA_ID_IMPUESTO]
            )->fetch_assoc();
            if ($impuesto === null || (float) $impuesto['Porcentaje'] !== (float) COMPRA_IVA) {
                throw new CompraException('El IVA del catálogo no coincide con el del pedido.');
            }
            $resumen = compra_resumen($conexion, $carrito, true);
            if (!hash_equals($resumen['huella'], $huella)) {
                throw new CompraException('Cambió tu carrito o el precio de un producto. Revisa el resumen y confirma de nuevo.');
            }

            $salidas = [];
            foreach ($resumen['articulos'] as $id => $articulo) {
                $faltan = $articulo['cantidad'];
                $existencias = $conexion->execute_query(
                    'SELECT Id_Inventario, Id_Almacen, Cantidad_Actual FROM inventario_fisico
                     WHERE Id_Pieza = ? AND Id_Almacen IS NOT NULL AND Cantidad_Actual > 0
                     ORDER BY Id_Almacen, Id_Inventario FOR UPDATE',
                    [$id]
                );
                foreach ($existencias as $fila) {
                    $salida = min($faltan, (int) $fila['Cantidad_Actual']);
                    $salidas[] = [$id, (int) $fila['Id_Inventario'], (int) $fila['Id_Almacen'], $salida];
                    $faltan -= $salida;
                    if ($faltan === 0) {
                        break;
                    }
                }
                if ($faltan > 0) {
                    $disponible = $articulo['cantidad'] - $faltan;
                    throw new CompraException('Stock insuficiente para ' . $articulo['nombre'] . '. Disponibles: ' . $disponible . '.');
                }
            }

            $subtotal = compra_decimal($resumen['subtotal']);
            $total = compra_decimal($resumen['total']);
            // Estatus verificados: pedido 2 Pagado, factura 5 Pagada, guía 1 Preparando, impuesto 1 IVA 16%.
            $conexion->execute_query(
                'INSERT INTO pedidos (id_usuario, idCliente, subtotal, total, cantidad, id_estatus_pedido, creado_por)
                 VALUES (?, ?, ?, ?, ?, 2, ?)',
                [$usuario, $cliente, $subtotal, $total, $resumen['cantidad'], $usuario]
            );
            $pedido = (int) $conexion->insert_id;
            foreach ($resumen['articulos'] as $id => $articulo) {
                $conexion->execute_query(
                    'INSERT INTO detalle_pedidos (id_pedido, id_producto, cantidad, precio_unitario, subtotal, creado_por) VALUES (?, ?, ?, ?, ?, ?)',
                    [$pedido, $id, $articulo['cantidad'], compra_decimal($articulo['precio']), compra_decimal($articulo['subtotal']), $usuario]
                );
            }

            $factura = compra_insertar_factura($conexion, $pedido, $cliente, $direccion_factura, $subtotal, $usuario);
            $conexion->execute_query(
                'INSERT INTO guias_envio (IdPedido, idCliente, IdDirecciones_Envio, IdPaqueteria, Costo_Envio, IdEstatusEnvio, creado_por)
                 VALUES (?, ?, ?, ?, ?, 1, ?)',
                [$pedido, $cliente, $direccion_envio, $paqueteria, compra_decimal($resumen['envio']), $usuario]
            );
            $guia = (int) $conexion->insert_id;
            $conexion->execute_query(
                'INSERT INTO pagos_cliente (IdFactura, FechaPago, Monto_Pagado, Id_MetodoPago, Comprobante, creado_por)
                 VALUES (?, NOW(), ?, ?, ?, ?)',
                [$factura, $total, $metodo, 'SIM-PED-' . $pedido, $usuario]
            );

            // La salida automática pertenece a inventario; el comprador queda en el pedido.
            $autor_inventario = auditoria_primer_administrador($conexion);
            $ultimo = $conexion->query(
                'SELECT Id_Movimiento FROM historial_movimientos_inventario ORDER BY Id_Movimiento DESC LIMIT 1 FOR UPDATE'
            )->fetch_row();
            $movimiento = (int) ($ultimo[0] ?? 0);
            if ($movimiento > COMPRA_CANTIDAD_MAXIMA - count($salidas)) {
                throw new CompraException('El historial de inventario llegó a su límite de folios.');
            }
            foreach ($salidas as [$id, $inventario, $almacen, $salida]) {
                $conexion->execute_query(
                    'UPDATE inventario_fisico SET Cantidad_Actual = Cantidad_Actual - ?, modificado_por = ?
                     WHERE Id_Inventario = ? AND Cantidad_Actual >= ?',
                    [$salida, $autor_inventario, $inventario, $salida]
                );
                if ($conexion->affected_rows !== 1) {
                    throw new CompraException('El stock cambió durante la compra. Revisa tu carrito e inténtalo de nuevo.');
                }
                $conexion->execute_query(
                    'INSERT INTO historial_movimientos_inventario (Id_Movimiento, Id_Pieza, Id_TipoMovimiento, Cantidad, Fecha_Movimiento, Observaciones, creado_por)
                     VALUES (?, ?, 2, ?, NOW(), ?, ?)',
                    [++$movimiento, $id, $salida, 'Pedido ' . $pedido . ', almacén ' . $almacen, $autor_inventario]
                );
            }

            $conexion->commit();
            return ['pedido' => $pedido, 'factura' => $factura, 'guia' => $guia, 'total' => $resumen['total']];
        } catch (Throwable $error) {
            $conexion->rollback();
            throw $error;
        }
    } finally {
        inventario_liberar_folios($conexion);
    }
}
