<?php

require_once __DIR__ . '/compra.php';
require_once __DIR__ . '/productos.php';
require_once __DIR__ . '/admin_compras.php';
require_once __DIR__ . '/servicio.php';

function admin_texto($valor): string {
    return is_string($valor) && mb_check_encoding($valor, 'UTF-8') ? trim($valor) : '';
}

function admin_archivos_imagen(): array {
    $imagenes = [];
    foreach (scandir(__DIR__ . '/../assets/img') ?: [] as $nombre) {
        if (preg_match('/\.(?:jpe?g|png|webp|gif)$/iD', $nombre) && is_file(__DIR__ . '/../assets/img/' . $nombre)) {
            $imagenes[$nombre] = $nombre;
        }
    }
    return $imagenes;
}

function admin_subir_imagen(array $archivo): ?string {
    if (($archivo['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
        return null;
    }
    if ($archivo['error'] !== UPLOAD_ERR_OK || $archivo['size'] > 2 * 1024 * 1024 || !is_uploaded_file($archivo['tmp_name'])) {
        throw new CompraException('Selecciona una imagen válida de hasta 2 MB.');
    }
    $medidas = @getimagesize($archivo['tmp_name']);
    $tipo = $medidas[2] ?? 0;
    $extension = [IMAGETYPE_JPEG => 'jpg', IMAGETYPE_PNG => 'png', IMAGETYPE_WEBP => 'webp', IMAGETYPE_GIF => 'gif'][$tipo] ?? null;
    if ($extension === null) {
        throw new CompraException('La imagen debe ser JPG, PNG, WebP o GIF.');
    }
    $nombre = 'producto-' . bin2hex(random_bytes(16)) . '.' . $extension;
    if (!move_uploaded_file($archivo['tmp_name'], __DIR__ . '/../assets/img/' . $nombre)) {
        throw new CompraException('No se pudo guardar la imagen en la carpeta de la tienda.');
    }
    return $nombre;
}

function admin_actualizar_anio_modelo(mysqli $db, int $modelo, int $anio, int $autor): void {
    $db->execute_query(
        'UPDATE modelos_maquina SET anio_Lanzamiento = ?, modificado_por = ?
         WHERE Id_ModeloMaquina = ? AND NOT (anio_Lanzamiento <=> ?)',
        [$anio, $autor, $modelo, $anio]
    );
}

// Se llama dentro de la transacción y con el bloqueo del catálogo adquirido.
function admin_modelo_por_nombre(mysqli $db, string $marca, string $modelo, ?int $anio, int $autor): int {
    $id_marca = $db->execute_query(
        'SELECT Id_MarcaMaquina FROM marcas_maquinas WHERE TRIM(Nombre_Marca) = ? ORDER BY Id_MarcaMaquina LIMIT 1 FOR UPDATE',
        [$marca]
    )->fetch_row();
    if ($id_marca !== null) {
        $marca_id = (int) $id_marca[0];
    } else {
        $ultima = $db->query('SELECT Id_MarcaMaquina FROM marcas_maquinas ORDER BY Id_MarcaMaquina DESC LIMIT 1 FOR UPDATE')->fetch_row();
        $marca_id = (int) ($ultima[0] ?? 0) + 1;
        if ($marca_id > COMPRA_CANTIDAD_MAXIMA) {
            throw new CompraException('El catálogo de marcas llegó a su límite de folios.');
        }
        $db->execute_query('INSERT INTO marcas_maquinas (Id_MarcaMaquina, Nombre_Marca, creado_por) VALUES (?, ?, ?)', [$marca_id, $marca, $autor]);
    }

    $id_modelo = $db->execute_query(
        'SELECT Id_ModeloMaquina FROM modelos_maquina WHERE Id_MarcaMaquina = ? AND TRIM(Nombre_Modelo) = ?
         ORDER BY Id_ModeloMaquina LIMIT 1 FOR UPDATE',
        [$marca_id, $modelo]
    )->fetch_row();
    if ($id_modelo !== null) {
        $modelo_id = (int) $id_modelo[0];
        if ($anio !== null) {
            admin_actualizar_anio_modelo($db, $modelo_id, $anio, $autor);
        }
        return $modelo_id;
    }

    $ultimo = $db->query('SELECT Id_ModeloMaquina FROM modelos_maquina ORDER BY Id_ModeloMaquina DESC LIMIT 1 FOR UPDATE')->fetch_row();
    $modelo_id = (int) ($ultimo[0] ?? 0) + 1;
    if ($modelo_id > COMPRA_CANTIDAD_MAXIMA) {
        throw new CompraException('El catálogo de modelos llegó a su límite de folios.');
    }
    $db->execute_query(
        'INSERT INTO modelos_maquina (Id_ModeloMaquina, Id_MarcaMaquina, Nombre_Modelo, anio_Lanzamiento, creado_por)
         VALUES (?, ?, ?, ?, ?)',
        [$modelo_id, $marca_id, $modelo, $anio, $autor]
    );
    return $modelo_id;
}

function admin_guardar_producto(mysqli $db, array $datos, array $archivo, int $autor): int {
    $id = compra_entero($datos['id'] ?? null);
    if ($id === 0 && ($datos['id'] ?? '') !== '') {
        throw new CompraException('El producto seleccionado no es válido.');
    }
    $ficha_nombre = producto_ficha(['nombre' => admin_texto($datos['nombre'] ?? null)]);
    $nombre = $ficha_nombre['nombre_limpio'];
    $sku = admin_texto($datos['sku'] ?? null);
    $precio = admin_texto($datos['precio'] ?? null);
    $descripcion = admin_texto($datos['descripcion'] ?? null);
    $categoria = admin_texto($datos['categoria'] ?? null);
    $modelo = compra_entero($datos['modelo'] ?? null);
    $marca_nueva = admin_texto($datos['marca_nueva'] ?? null);
    $modelo_nuevo = admin_texto($datos['modelo_nuevo'] ?? null);
    $modelo_por_nombre = $marca_nueva !== '' || $modelo_nuevo !== '';
    $anio_capturado = admin_texto($datos['anio_lanzamiento'] ?? null);
    $anio = $anio_capturado === '' ? null : compra_entero($anio_capturado);
    $imagen = admin_texto($datos['imagen_existente'] ?? null);
    if ($nombre === '' || mb_strlen($nombre) > 150 || mb_strlen($sku) > 50 || $descripcion === '' || strlen($descripcion) > 65535) {
        throw new CompraException('Revisa el nombre, el SKU y la descripción del producto.');
    }
    if (!preg_match('/^\d{1,8}(?:\.\d{1,2})?$/D', $precio)) {
        throw new CompraException('Ingresa un precio válido con hasta dos decimales.');
    }
    if ($categoria === '' || $db->execute_query(
        'SELECT 1 FROM productos WHERE BINARY categoria = ? LIMIT 1', [$categoria]
    )->num_rows === 0) {
        throw new CompraException('Elige una categoría del catálogo.');
    }
    if ($modelo_por_nombre && ($marca_nueva === '' || $modelo_nuevo === '' || mb_strlen($marca_nueva) > 100 || mb_strlen($modelo_nuevo) > 100)) {
        throw new CompraException('Completa la marca y el modelo con hasta 100 caracteres cada uno.');
    }
    if ($anio !== null && ($anio < 1900 || $anio > (int) date('Y') || (!$modelo_por_nombre && $modelo === 0))) {
        throw new CompraException('Elige o captura un modelo y registra un año entre 1900 y el año actual.');
    }
    if (!$modelo_por_nombre && $modelo === 0 && ($datos['modelo'] ?? '') !== '') {
        throw new CompraException('El modelo compatible seleccionado no es válido.');
    }
    if (!$modelo_por_nombre && $modelo > 0 && $db->execute_query(
        'SELECT 1 FROM modelos_maquina m JOIN marcas_maquinas b ON b.Id_MarcaMaquina = m.Id_MarcaMaquina
         WHERE m.Id_ModeloMaquina = ?', [$modelo]
    )->num_rows === 0) {
        throw new CompraException('Elige un modelo del catálogo de marcas.');
    }
    if ($imagen !== '' && !isset(admin_archivos_imagen()[$imagen])) {
        throw new CompraException('La imagen elegida ya no está disponible.');
    }

    $imagen_subida = null;
    $transaccion = false;
    $bloqueo = 'refacciones_textilnet.admin.catalogo_maquinas';
    if ($modelo_por_nombre) {
        // Los nombres no tienen índice UNIQUE y las claves de los catálogos son manuales.
        $adquirido = $db->execute_query('SELECT GET_LOCK(?, 5)', [$bloqueo])->fetch_row();
        if ((int) ($adquirido[0] ?? 0) !== 1) {
            throw new CompraException('El catálogo de marcas y modelos está ocupado. Intenta guardar de nuevo.');
        }
    }
    try {
        $db->begin_transaction();
        $transaccion = true;
        $anterior = null;
        if ($id > 0) {
            $anterior = $db->execute_query('SELECT nombre, imagen FROM productos WHERE id_producto = ? FOR UPDATE', [$id])->fetch_assoc();
            if ($anterior === null) {
                throw new CompraException('Ese producto ya no existe.');
            }
        }
        if ($modelo_por_nombre) {
            $modelo = admin_modelo_por_nombre($db, $marca_nueva, $modelo_nuevo, $anio, $autor);
        } elseif ($anio !== null) {
            admin_actualizar_anio_modelo($db, $modelo, $anio, $autor);
        }

        $ficha_anterior = $anterior === null ? null : producto_ficha($anterior);
        $marca_anterior = $ficha_anterior['marca'] ?? '';
        $marca_capturada = $ficha_nombre['marca'];
        $nombre_guardado = $nombre;
        if ($modelo <= 0 && ($marca_anterior !== '' || $marca_capturada !== '')) {
            $vinculos = producto_vinculos($db, $id > 0 ? [$id] : []);
            $marca_vinculada = producto_ficha(['nombre' => ''], $vinculos[$id] ?? [])['marca'];
            if ($marca_vinculada === '') {
                if ($marca_anterior === '' || $nombre !== $ficha_anterior['nombre_limpio']
                    || ($marca_capturada !== '' && $marca_capturada !== $marca_anterior)) {
                    throw new CompraException('Vincula una marca y un modelo en los campos de compatibilidad para conservar la marca.');
                }
                // Conserva el dato antiguo al editar otros campos, hasta que la marca tenga un vínculo.
                $nombre_guardado = $anterior['nombre'];
            }
        }

        $imagen_subida = admin_subir_imagen($archivo);
        $imagen_final = $imagen_subida ?? ($imagen !== '' ? $imagen : ($anterior['imagen'] ?? ''));
        if ($imagen_final === '') {
            throw new CompraException('Selecciona o sube una imagen para el producto.');
        }
        $sku = $sku === '' ? null : $sku;
        if ($id > 0) {
            $db->execute_query(
                'UPDATE productos SET nombre = ?, sku = ?, precio = ?, descripcion = ?, categoria = ?, imagen = ?, modificado_por = ?
                 WHERE id_producto = ?',
                [$nombre_guardado, $sku, $precio, $descripcion, $categoria, $imagen_final, $autor, $id]
            );
        } else {
            $db->execute_query(
                'INSERT INTO productos (nombre, sku, precio, descripcion, categoria, imagen, creado_por) VALUES (?, ?, ?, ?, ?, ?, ?)',
                [$nombre_guardado, $sku, $precio, $descripcion, $categoria, $imagen_final, $autor]
            );
            $id = (int) $db->insert_id;
        }
        if ($modelo > 0) {
            $db->execute_query(
                'INSERT INTO compatibilidad_pieza_modelo (Id_Pieza, Id_ModeloMaquina, creado_por) VALUES (?, ?, ?)
                 ON DUPLICATE KEY UPDATE modificado_por = VALUES(creado_por)',
                [$id, $modelo, $autor]
            );
        }
        $db->commit();
        return $id;
    } catch (Throwable $e) {
        if ($transaccion) {
            $db->rollback();
        }
        if ($imagen_subida !== null) {
            unlink(__DIR__ . '/../assets/img/' . $imagen_subida);
        }
        throw $e;
    } finally {
        if ($modelo_por_nombre) {
            try {
                $db->execute_query('SELECT RELEASE_LOCK(?)', [$bloqueo]);
            } catch (mysqli_sql_exception $e) {
                error_log('No se pudo liberar el bloqueo del catálogo de máquinas: MySQL ' . $e->getCode());
            }
        }
    }
}

function admin_eliminar_producto(mysqli $db, int $id_producto): void {
    if ($id_producto < 1) {
        throw new CompraException('Selecciona un producto válido para eliminar.');
    }
    $mensaje_historial = 'No se puede eliminar el producto porque tiene existencias, movimientos o pedidos históricos asociados.';
    $db->begin_transaction();
    $confirmada = false;
    try {
        // Las inserciones que referencian el producto deben esperar hasta el fin de la transacción.
        $producto = $db->prepare('SELECT id_producto FROM productos WHERE id_producto = ? FOR UPDATE');
        $producto->bind_param('i', $id_producto);
        $producto->execute();
        if ($producto->get_result()->fetch_row() === null) {
            throw new CompraException('El producto seleccionado no existe.');
        }

        $historial = $db->prepare(
            'SELECT EXISTS (SELECT 1 FROM detalle_pedidos WHERE id_producto = ?)
                 OR EXISTS (SELECT 1 FROM inventario_fisico WHERE Id_Pieza = ?)
                 OR EXISTS (SELECT 1 FROM historial_movimientos_inventario WHERE Id_Pieza = ?)
                 OR EXISTS (SELECT 1 FROM detalle_orden_compra WHERE ID_Pieza = ?)
                 OR EXISTS (SELECT 1 FROM detalle_recepcion WHERE ID_Pieza = ?)
                 OR EXISTS (SELECT 1 FROM refaccionesusadas_servicio WHERE IdPieza = ?)'
        );
        $historial->bind_param('iiiiii', $id_producto, $id_producto, $id_producto, $id_producto, $id_producto, $id_producto);
        $historial->execute();
        if ((int) $historial->get_result()->fetch_row()[0] === 1) {
            throw new CompraException($mensaje_historial);
        }

        $vinculos = $db->prepare('DELETE FROM compatibilidad_pieza_modelo WHERE Id_Pieza = ?');
        $vinculos->bind_param('i', $id_producto);
        $vinculos->execute();

        $borrar = $db->prepare('DELETE FROM productos WHERE id_producto = ?');
        $borrar->bind_param('i', $id_producto);
        $borrar->execute();
        $db->commit();
        $confirmada = true;
    } catch (mysqli_sql_exception $e) {
        if ($e->getCode() === 1451) {
            throw new CompraException($mensaje_historial, 0, $e);
        }
        throw $e;
    } finally {
        if (!$confirmada) {
            $db->rollback();
        }
    }
}

// Usar dentro de una transacción y con el bloqueo de folios de inventario adquirido.
function admin_sumar_entrada(mysqli $db, int $producto, int $almacen, int $cantidad, string $observaciones, int $autor): void {
    $fila = $db->execute_query(
        'SELECT Id_Inventario, Cantidad_Actual FROM inventario_fisico WHERE Id_Pieza = ? AND Id_Almacen = ? FOR UPDATE',
        [$producto, $almacen]
    )->fetch_assoc();
    $nuevo_total = (int) ($fila['Cantidad_Actual'] ?? 0) + $cantidad;
    if ($nuevo_total > COMPRA_CANTIDAD_MAXIMA) {
        throw new CompraException('La entrada supera el límite de existencias del almacén.');
    }

    if ($fila === null) {
        $ultimo = $db->query('SELECT Id_Inventario FROM inventario_fisico ORDER BY Id_Inventario DESC LIMIT 1 FOR UPDATE')->fetch_row();
        $id = (int) ($ultimo[0] ?? 0) + 1;
        if ($id > COMPRA_CANTIDAD_MAXIMA) {
            throw new CompraException('El inventario llegó a su límite de folios.');
        }
        $db->execute_query(
            'INSERT INTO inventario_fisico (Id_Inventario, Id_Pieza, Id_Almacen, Cantidad_Actual, creado_por)
             VALUES (?, ?, ?, ?, ?)', [$id, $producto, $almacen, $nuevo_total, $autor]
        );
    } else {
        $db->execute_query('UPDATE inventario_fisico SET Cantidad_Actual = ?, modificado_por = ? WHERE Id_Inventario = ?',
            [$nuevo_total, $autor, $fila['Id_Inventario']]);
    }
    $ultimo = $db->query(
        'SELECT Id_Movimiento FROM historial_movimientos_inventario ORDER BY Id_Movimiento DESC LIMIT 1 FOR UPDATE'
    )->fetch_row();
    $movimiento = (int) ($ultimo[0] ?? 0) + 1;
    if ($movimiento > COMPRA_CANTIDAD_MAXIMA) {
        throw new CompraException('El historial llegó a su límite de folios.');
    }
    $db->execute_query(
        'INSERT INTO historial_movimientos_inventario (Id_Movimiento, Id_Pieza, Id_TipoMovimiento, Cantidad, Fecha_Movimiento, Observaciones, creado_por)
         VALUES (?, ?, 1, ?, NOW(), ?, ?)', [$movimiento, $producto, $cantidad, $observaciones, $autor]
    );
}

function admin_entrada(mysqli $db, int $producto, int $almacen, int $cantidad, string $notas, int $autor): void {
    if ($producto === 0 || $almacen === 0 || $cantidad === 0) {
        throw new CompraException('Elige un producto y un almacén, e ingresa una cantidad entera positiva.');
    }
    $observaciones = 'Entrada en almacén ' . $almacen . ($notas === '' ? '' : '. ' . $notas);
    if (mb_strlen($observaciones) > 255) {
        throw new CompraException('Reduce la longitud de las observaciones.');
    }
    if (!inventario_bloquear_folios($db)) {
        throw new CompraException('El inventario está ocupado. Intenta registrar la entrada de nuevo.');
    }
    try {
        $db->begin_transaction();
        try {
            if ($db->execute_query('SELECT 1 FROM productos WHERE id_producto = ?', [$producto])->num_rows === 0
                || $db->execute_query('SELECT 1 FROM almacenes WHERE Id_Almacen = ?', [$almacen])->num_rows === 0) {
                throw new CompraException('El producto o el almacén ya no existe.');
            }
            admin_sumar_entrada($db, $producto, $almacen, $cantidad, $observaciones, $autor);
            $db->commit();
        } catch (Throwable $e) {
            $db->rollback();
            throw $e;
        }
    } finally {
        inventario_liberar_folios($db);
    }
}


function admin_empleado_id($valor): int {
    return filter_var($valor, FILTER_VALIDATE_INT, [
        'options' => ['min_range' => 1, 'max_range' => 2147483647],
    ]) ?: 0;
}

function admin_catalogos_empleados(mysqli $db): array {
    return [
        'IdPuesto' => $db->query(
            "SELECT p.IdPuesto AS id, CONCAT_WS(' — ', p.NombrePuesto, d.Nombre_Departamento) AS etiqueta
             FROM puestos p LEFT JOIN departamentos d ON d.IdDepartamento = p.IdDepartamento
             ORDER BY p.NombrePuesto, d.Nombre_Departamento, p.IdPuesto"
        )->fetch_all(MYSQLI_ASSOC),
        'IdTurno' => $db->query(
            "SELECT IdTurno AS id, CONCAT_WS(' · ', Descripcion,
                 NULLIF(CONCAT_WS(' - ', Hora_Entrada, Hora_Salida), '')) AS etiqueta
             FROM turnos ORDER BY Hora_Entrada, IdTurno"
        )->fetch_all(MYSQLI_ASSOC),
        'IdEstatus' => $db->query(
            'SELECT id_estatus_entidad AS id, descripcion AS etiqueta
             FROM estatus_entidad ORDER BY id_estatus_entidad'
        )->fetch_all(MYSQLI_ASSOC),
    ];
}

function admin_listar_empleados(mysqli $db): array {
    return $db->query(
        "SELECT e.IdEmpleado, e.Nombres, e.App, e.Apm, e.RFC, e.CURP, e.NSS, e.Fecha_Ingreso,
                e.IdPuesto, e.IdTurno, e.IdEstatus,
                CONCAT_WS(' ', e.Nombres, e.App, e.Apm) AS nombre_completo,
                CONCAT_WS(' — ', p.NombrePuesto, d.Nombre_Departamento) AS puesto,
                CONCAT_WS(' · ', t.Descripcion,
                    NULLIF(CONCAT_WS(' - ', t.Hora_Entrada, t.Hora_Salida), '')) AS turno,
                s.descripcion AS estatus
         FROM empleados e
         LEFT JOIN puestos p ON p.IdPuesto = e.IdPuesto
         LEFT JOIN departamentos d ON d.IdDepartamento = p.IdDepartamento
         LEFT JOIN turnos t ON t.IdTurno = e.IdTurno
         LEFT JOIN estatus_entidad s ON s.id_estatus_entidad = e.IdEstatus
         ORDER BY e.IdEmpleado ASC"
    )->fetch_all(MYSQLI_ASSOC);
}

function admin_guardar_empleado(mysqli $db, array $datos, ?int $id, int $autor): int {
    if ($id === 0) {
        throw new CompraException('Selecciona un empleado válido para editar.');
    }
    $nombres = admin_texto($datos['Nombres'] ?? null);
    $app = admin_texto($datos['App'] ?? null);
    $apm = admin_texto($datos['Apm'] ?? null);
    $rfc = admin_texto($datos['RFC'] ?? null);
    $curp = admin_texto($datos['CURP'] ?? null);
    $nss = admin_texto($datos['NSS'] ?? null);
    $fecha = admin_texto($datos['Fecha_Ingreso'] ?? null);

    if ($nombres === '' || $app === '') {
        throw new CompraException('Captura los nombres y el apellido paterno.');
    }
    if (max(mb_strlen($nombres), mb_strlen($app), mb_strlen($apm)) > 100 ||
        max(mb_strlen($rfc), mb_strlen($curp), mb_strlen($nss)) > 20) {
        throw new CompraException('Revisa la longitud de los nombres, apellidos y datos de identificación.');
    }
    if ($fecha !== '') {
        $fecha_valida = DateTimeImmutable::createFromFormat('!Y-m-d', $fecha);
        if (!$fecha_valida || $fecha_valida->format('Y-m-d') !== $fecha || $fecha < '1000-01-01' || strlen($fecha) !== 10) {
            throw new CompraException('Captura una fecha de ingreso válida.');
        }
    }

    $puesto = admin_empleado_id($datos['IdPuesto'] ?? null);
    $turno = admin_empleado_id($datos['IdTurno'] ?? null);
    $estatus = admin_empleado_id($datos['IdEstatus'] ?? null);
    if (!$puesto || !$turno || !$estatus || !$db->execute_query(
        'SELECT 1 FROM puestos p CROSS JOIN turnos t CROSS JOIN estatus_entidad e
         WHERE p.IdPuesto = ? AND t.IdTurno = ? AND e.id_estatus_entidad = ?',
        [$puesto, $turno, $estatus]
    )->fetch_row()) {
        throw new CompraException('Selecciona un puesto, turno y estatus válidos.');
    }

    $valores = [$nombres, $app, $apm === '' ? null : $apm, $rfc === '' ? null : $rfc,
        $curp === '' ? null : $curp, $nss === '' ? null : $nss, $puesto, $turno, $estatus,
        $fecha === '' ? null : $fecha, $autor];
    if ($id === null) {
        $insertar = $db->prepare(
            'INSERT INTO empleados (Nombres, App, Apm, RFC, CURP, NSS, IdPuesto, IdTurno, IdEstatus, Fecha_Ingreso, creado_por)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $insertar->bind_param('ssssssiiisi', ...$valores);
        $insertar->execute();
        return $db->insert_id;
    }

    $actualizar = $db->prepare(
        'UPDATE empleados SET Nombres = ?, App = ?, Apm = ?, RFC = ?, CURP = ?, NSS = ?,
         IdPuesto = ?, IdTurno = ?, IdEstatus = ?, Fecha_Ingreso = ?, modificado_por = ? WHERE IdEmpleado = ?'
    );
    $valores[] = $id;
    $actualizar->bind_param('ssssssiiisii', ...$valores);
    $actualizar->execute();
    if ($actualizar->affected_rows === 0 && !$db->execute_query(
        'SELECT 1 FROM empleados WHERE IdEmpleado = ?', [$id]
    )->fetch_row()) {
        throw new CompraException('El empleado seleccionado no existe.');
    }
    return $id;
}


function admin_estatus_pedidos(mysqli $db): array {
    return $db->execute_query(
        'SELECT id_estatus_pedido, descripcion FROM estatus_pedidos ORDER BY id_estatus_pedido'
    )->fetch_all(MYSQLI_ASSOC);
}

function admin_pedido_id($valor): int {
    return filter_var($valor, FILTER_VALIDATE_INT, [
        'options' => ['min_range' => 1, 'max_range' => 2147483647],
    ]) ?: 0;
}

function admin_listar_pedidos(mysqli $db, array $filtros, array $estatus): array {
    $condiciones = [];
    $parametros = [];
    foreach (['folio' => 'p.id_pedido', 'estatus' => 'p.id_estatus_pedido'] as $campo => $columna) {
        if ($filtros[$campo] === '') {
            continue;
        }
        $id = admin_pedido_id($filtros[$campo]);
        if ($id === 0 || ($campo === 'estatus' && !isset($estatus[$id]))) {
            throw new CompraException($campo === 'folio' ? 'Captura un folio válido.' : 'Selecciona un estatus válido.');
        }
        $condiciones[] = $columna . ' = ?';
        $parametros[] = $id;
    }

    foreach (['desde' => '00:00:00', 'hasta' => '23:59:59'] as $campo => $hora) {
        $fecha = $filtros[$campo];
        if ($fecha === '') {
            continue;
        }
        if (!preg_match('/^([0-9]{4})-([0-9]{2})-([0-9]{2})$/D', $fecha, $partes) ||
            (int) $partes[1] < 1000 || !checkdate((int) $partes[2], (int) $partes[3], (int) $partes[1])) {
            throw new CompraException('Captura fechas válidas para el filtro.');
        }
        $condiciones[] = $campo === 'desde' ? 'p.fecha >= ?' : 'p.fecha <= ?';
        $parametros[] = $fecha . ' ' . $hora;
    }
    if ($filtros['desde'] !== '' && $filtros['hasta'] !== '' && $filtros['desde'] > $filtros['hasta']) {
        throw new CompraException('La fecha inicial debe ser anterior o igual a la fecha final.');
    }

    $sql = 'SELECT p.id_pedido, p.fecha, c.RazonSocial_o_Nombre AS cliente, u.correo, p.cantidad, p.total,
                   ep.descripcion AS estatus, f.IdFactura, g.Id_Guia, g.total_guias
            FROM pedidos p
            INNER JOIN clientes c ON c.idCliente = p.idCliente
            INNER JOIN usuarios u ON u.id_usuario = p.id_usuario AND u.idCliente = p.idCliente
            INNER JOIN estatus_pedidos ep ON ep.id_estatus_pedido = p.id_estatus_pedido
            LEFT JOIN facturas f ON f.IdPedido = p.id_pedido AND f.idCliente = p.idCliente
            LEFT JOIN (
                SELECT IdPedido, idCliente, MIN(Id_Guia) AS Id_Guia, COUNT(*) AS total_guias
                FROM guias_envio WHERE IdPedido IS NOT NULL GROUP BY IdPedido, idCliente
            ) g ON g.IdPedido = p.id_pedido AND g.idCliente = p.idCliente';
    if ($condiciones !== []) {
        $sql .= ' WHERE ' . implode(' AND ', $condiciones);
    }
    return $db->execute_query($sql . ' ORDER BY p.id_pedido DESC', $parametros)->fetch_all(MYSQLI_ASSOC);
}

function admin_detalle_pedido(mysqli $db, int $id): ?array {
    $pedido = $db->execute_query(
        'SELECT p.id_pedido, p.fecha, c.RazonSocial_o_Nombre AS cliente, c.RFC,
                u.nombre AS comprador, u.correo, ep.descripcion AS estatus, p.subtotal, p.total,
                p.creado_por, p.fecha_creacion, p.modificado_por, p.fecha_modificacion,
                f.IdFactura, f.Fecha_Facturacion, f.SubTotal AS subtotal_factura, ef.descripcion AS estatus_factura,
                i.Nombre_Impuesto AS impuesto_factura
         FROM pedidos p
         INNER JOIN clientes c ON c.idCliente = p.idCliente
         INNER JOIN usuarios u ON u.id_usuario = p.id_usuario AND u.idCliente = p.idCliente
         INNER JOIN estatus_pedidos ep ON ep.id_estatus_pedido = p.id_estatus_pedido
         LEFT JOIN facturas f ON f.IdPedido = p.id_pedido AND f.idCliente = p.idCliente
         LEFT JOIN impuestos i ON i.IdImpuesto = f.idImpuesto
         LEFT JOIN estatus_financiero ef ON ef.id_estatus_financiero = f.IdEstatus
         WHERE p.id_pedido = ?',
        [$id]
    )->fetch_assoc();
    if ($pedido === null) {
        return null;
    }

    $pedido['partidas'] = $db->execute_query(
        'SELECT pr.sku, pr.nombre, d.cantidad, d.precio_unitario, d.subtotal
         FROM detalle_pedidos d INNER JOIN productos pr ON pr.id_producto = d.id_producto
         WHERE d.id_pedido = ? ORDER BY d.id_detalle',
        [$id]
    )->fetch_all(MYSQLI_ASSOC);
    $pedido['guias'] = $db->execute_query(
        "SELECT g.Id_Guia, pa.Nombre_Empresa AS paqueteria, g.Numero_Rastreo,
                ee.Descripcion AS estatus, g.Costo_Envio, g.Fecha_Envio, g.FechaEntrega_Estimada,
                NULLIF(CONCAT_WS(', ', NULLIF(d.CalleNumero, ''), NULLIF(cl.Nombre_Colonia, ''),
                    CONCAT('C.P. ', NULLIF(cl.Codigo_Postal, '')), m.Nombre_municipio,
                    es.Nombre_Estado, pais.Nombre_Pais), '') AS direccion,
                d.Referencias
         FROM pedidos p
         INNER JOIN guias_envio g ON g.IdPedido = p.id_pedido AND g.idCliente = p.idCliente
         LEFT JOIN paqueterias pa ON pa.IdPaqueteria = g.IdPaqueteria
         LEFT JOIN estatusenvio ee ON ee.IdEstatusEnvio = g.IdEstatusEnvio
         LEFT JOIN direcciones_envio d ON d.IdDirecciones_Envio = g.IdDirecciones_Envio AND d.IdCliente = g.idCliente
         LEFT JOIN colonias cl ON cl.Id_Colonia = d.IdColonia
         LEFT JOIN municipios m ON m.Id_municipio = cl.Id_Municipio
         LEFT JOIN estados es ON es.Id_estado = m.id_Estado
         LEFT JOIN paises pais ON pais.ID_Pais = es.id_pais
         WHERE p.id_pedido = ? ORDER BY g.Id_Guia",
        [$id]
    )->fetch_all(MYSQLI_ASSOC);
    if ($pedido['IdFactura'] !== null) {
        $pedido['pagos'] = $db->execute_query(
            'SELECT mp.Descripcion AS metodo, pg.Monto_Pagado, pg.FechaPago, pg.Comprobante
             FROM pagos_cliente pg LEFT JOIN metodos_pago mp ON mp.Id_MetodoPago = pg.Id_MetodoPago
             WHERE pg.IdFactura = ? ORDER BY pg.FechaPago, pg.IdPago',
            [$pedido['IdFactura']]
        )->fetch_all(MYSQLI_ASSOC);
    } else {
        $pedido['pagos'] = $db->execute_query(
            "SELECT mp.Descripcion AS metodo, pg.Monto_Pagado, pg.FechaPago, pg.Comprobante
             FROM pedidos p
             INNER JOIN pagos_cliente pg ON pg.Comprobante = CONCAT('SIM-PED-', p.id_pedido) AND pg.IdFactura IS NULL
             LEFT JOIN metodos_pago mp ON mp.Id_MetodoPago = pg.Id_MetodoPago
             WHERE p.id_pedido = ? ORDER BY pg.FechaPago, pg.IdPago",
            [$id]
        )->fetch_all(MYSQLI_ASSOC);
    }
    return $pedido;
}
