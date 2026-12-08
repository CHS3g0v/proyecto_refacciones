<?php

require_once __DIR__ . '/compra.php';
require_once __DIR__ . '/productos.php';

const SERVICIO_ALMACEN = 1;
const SERVICIO_ESTADOS_CERRADOS = [5, 6, 7];

function servicio_transaccion(mysqli $db, callable $operacion, bool $bloquear_folios = false): mixed {
    if ($bloquear_folios && !inventario_bloquear_folios($db)) {
        throw new CompraException('El inventario está ocupado. Intenta guardar de nuevo.');
    }
    try {
        $db->begin_transaction();
        try {
            $resultado = $operacion();
            $db->commit();
            return $resultado;
        } catch (Throwable $e) {
            $db->rollback();
            throw $e;
        }
    } finally {
        if ($bloquear_folios) {
            inventario_liberar_folios($db);
        }
    }
}

// Las funciones de escritura se ejecutan dentro de servicio_transaccion().
function servicio_registrar_equipo(mysqli $db, int $cliente, int $marca, int $modelo, string $serie, int $autor): int {
    if ($cliente <= 0 || $marca <= 0 || $modelo <= 0 || $serie === '' || mb_strlen($serie, 'UTF-8') > 100) {
        throw new CompraException('Elige una marca y un modelo y captura un número de serie de hasta 100 caracteres.');
    }
    $db->execute_query('SELECT idCliente FROM clientes WHERE idCliente = ? FOR UPDATE', [$cliente]);
    if (!compra_cliente_activo($db, $autor, $cliente, true)) {
        throw new CompraException('Tu cuenta necesita un perfil de cliente activo para registrar equipos.');
    }
    if ($db->execute_query(
        'SELECT m.Id_ModeloMaquina FROM modelos_maquina m JOIN marcas_maquinas b ON b.Id_MarcaMaquina = m.Id_MarcaMaquina
         WHERE m.Id_ModeloMaquina = ? AND b.Id_MarcaMaquina = ? LOCK IN SHARE MODE', [$modelo, $marca]
    )->num_rows !== 1) {
        throw new CompraException('El modelo elegido no pertenece a la marca seleccionada.');
    }
    if ($db->execute_query(
        'SELECT IdEquipo FROM equiposcliente WHERE IdCliente = ? AND IdMarcaMaquina = ? AND NumeroSerie = ? LIMIT 1 FOR UPDATE',
        [$cliente, $marca, $serie]
    )->num_rows > 0) {
        throw new CompraException('Ya registraste un equipo de esta marca con ese número de serie.');
    }
    $db->execute_query(
        'INSERT INTO equiposcliente (IdCliente, IdMarcaMaquina, IdModeloMaquina, NumeroSerie, creado_por)
         VALUES (?, ?, ?, ?, ?)', [$cliente, $marca, $modelo, $serie, $autor]
    );
    return (int) $db->insert_id;
}

function servicio_crear_orden(mysqli $db, int $equipo, int $tipo, string $entrega, string $falla, string $costo, int $autor): int {
    $fecha = DateTimeImmutable::createFromFormat('!Y-m-d', $entrega);
    $hoy = $db->query('SELECT CURRENT_DATE')->fetch_row()[0];
    if ($equipo <= 0 || $tipo <= 0 || $fecha === false || $fecha->format('Y-m-d') !== $entrega || $entrega < $hoy
        || $falla === '' || mb_strlen($falla, 'UTF-8') > 255 || !preg_match('/\A[0-9]{1,8}(?:\.[0-9]{1,2})?\z/', $costo)) {
        throw new CompraException('Revisa el equipo, el servicio, la fecha estimada, la falla y el costo de mano de obra.');
    }
    if ($db->execute_query(
        'SELECT e.IdEquipo FROM equiposcliente e JOIN clientes c ON c.idCliente = e.IdCliente
         WHERE e.IdEquipo = ? LOCK IN SHARE MODE', [$equipo]
    )->num_rows !== 1 || $db->execute_query(
        'SELECT IdTipoServicios FROM tiposservicio_tecnico WHERE IdTipoServicios = ? LOCK IN SHARE MODE', [$tipo]
    )->num_rows !== 1) {
        throw new CompraException('Selecciona un equipo de cliente y un tipo de servicio del catálogo.');
    }
    $db->execute_query(
        'INSERT INTO ordenesservicio (IdEquipo, IdTipoServicios, Fecha_Recepcion, FechaEntrega_Estimada,
            IdEstatusServicio, FallaReportada, Costo_Mano_Obra, creado_por)
         VALUES (?, ?, NOW(), ?, 1, ?, ?, ?)', [$equipo, $tipo, $entrega, $falla, $costo, $autor]
    );
    return (int) $db->insert_id;
}

function servicio_bloquear_orden(mysqli $db, int $orden): array {
    $fila = $db->execute_query('SELECT IdEstatusServicio FROM ordenesservicio WHERE IdOrdenServicio = ? FOR UPDATE',
        [$orden])->fetch_assoc();
    if ($fila === null) {
        throw new CompraException('Esa orden de servicio no existe.');
    }
    return $fila;
}

function servicio_exigir_orden_abierta(mysqli $db, int $orden): void {
    $fila = servicio_bloquear_orden($db, $orden);
    if (in_array((int) $fila['IdEstatusServicio'], SERVICIO_ESTADOS_CERRADOS, true)) {
        throw new CompraException('La orden debe estar abierta para registrar técnicos o refacciones.');
    }
}

// Las asignaciones y los consumos usan folios manuales protegidos por el bloqueo de inventario.
function servicio_asignar_tecnico(mysqli $db, int $orden, int $empleado, string $horas, int $autor): int {
    if ($empleado <= 0 || !preg_match('/\A[0-9]{1,3}(?:\.[0-9]{1,2})?\z/', $horas)) {
        throw new CompraException('Selecciona un técnico y captura entre 0 y 999.99 horas.');
    }
    servicio_exigir_orden_abierta($db, $orden);
    if ($db->execute_query(
        "SELECT e.IdEmpleado FROM empleados e JOIN puestos p ON p.IdPuesto = e.IdPuesto
         WHERE e.IdEmpleado = ? AND e.IdEstatus = 1 AND p.NombrePuesto LIKE 'Técnico %' LOCK IN SHARE MODE",
        [$empleado]
    )->num_rows !== 1) {
        throw new CompraException('Selecciona un empleado activo con puesto de técnico.');
    }
    $asignacion = $db->execute_query(
        'SELECT IdAsignacion FROM tecnicosasignados WHERE IdOrdenServicio = ? AND IdEmpleado = ?
         ORDER BY IdAsignacion LIMIT 1 FOR UPDATE', [$orden, $empleado]
    )->fetch_assoc();
    if ($asignacion !== null) {
        $db->execute_query(
            'UPDATE tecnicosasignados SET HorasTrabajadas = ?, modificado_por = ? WHERE IdAsignacion = ?
             AND NOT (HorasTrabajadas <=> CAST(? AS DECIMAL(5,2)))',
            [$horas, $autor, $asignacion['IdAsignacion'], $horas]
        );
        return (int) $asignacion['IdAsignacion'];
    }
    $ultimo = $db->query('SELECT IdAsignacion FROM tecnicosasignados ORDER BY IdAsignacion DESC LIMIT 1 FOR UPDATE')->fetch_row();
    $folio = (int) ($ultimo[0] ?? 0) + 1;
    if ($folio > COMPRA_CANTIDAD_MAXIMA) {
        throw new CompraException('Las asignaciones llegaron a su límite de folios.');
    }
    $db->execute_query(
        'INSERT INTO tecnicosasignados (IdAsignacion, IdOrdenServicio, IdEmpleado, FechaAsignacion, HorasTrabajadas, creado_por)
         VALUES (?, ?, ?, NOW(), ?, ?)', [$folio, $orden, $empleado, $horas, $autor]
    );
    return $folio;
}

function servicio_consumir_refaccion(mysqli $db, int $orden, int $producto, int $cantidad, int $autor): int {
    if ($producto <= 0 || $cantidad <= 0) {
        throw new CompraException('Selecciona una refacción y captura una cantidad entera positiva.');
    }
    servicio_exigir_orden_abierta($db, $orden);
    $pieza = $db->execute_query('SELECT precio FROM productos WHERE id_producto = ? LOCK IN SHARE MODE',
        [$producto])->fetch_assoc();
    if ($pieza === null || $pieza['precio'] === null) {
        throw new CompraException('La refacción seleccionada debe tener un precio registrado.');
    }
    $precio = compra_centavos($pieza['precio']);
    if ($precio > 0 && $cantidad > intdiv(COMPRA_IMPORTE_MAXIMO, $precio)) {
        throw new CompraException('El subtotal supera el límite permitido.');
    }
    $inventario = $db->execute_query(
        'SELECT Id_Inventario, Cantidad_Actual FROM inventario_fisico WHERE Id_Pieza = ? AND Id_Almacen = ? FOR UPDATE',
        [$producto, SERVICIO_ALMACEN]
    )->fetch_assoc();
    $disponible = (int) ($inventario['Cantidad_Actual'] ?? 0);
    if ($disponible < $cantidad) {
        throw new CompraException("Existencias insuficientes en el almacén 1. Disponibles: $disponible.");
    }
    $ultimo_uso = $db->query('SELECT IdUsoRefaccion FROM refaccionesusadas_servicio ORDER BY IdUsoRefaccion DESC LIMIT 1 FOR UPDATE')->fetch_row();
    $folio = (int) ($ultimo_uso[0] ?? 0) + 1;
    $ultimo_movimiento = $db->query('SELECT Id_Movimiento FROM historial_movimientos_inventario ORDER BY Id_Movimiento DESC LIMIT 1 FOR UPDATE')->fetch_row();
    $movimiento = (int) ($ultimo_movimiento[0] ?? 0) + 1;
    if (max($folio, $movimiento) > COMPRA_CANTIDAD_MAXIMA) {
        throw new CompraException('Se alcanzó el límite de folios de refacciones o movimientos.');
    }
    $db->execute_query(
        'UPDATE inventario_fisico SET Cantidad_Actual = Cantidad_Actual - ?, modificado_por = ?
         WHERE Id_Inventario = ? AND Cantidad_Actual >= ?', [$cantidad, $autor, $inventario['Id_Inventario'], $cantidad]
    );
    if ($db->affected_rows !== 1) {
        throw new CompraException('Las existencias cambiaron. Vuelve a consultar el inventario.');
    }
    $db->execute_query(
        'INSERT INTO refaccionesusadas_servicio (IdUsoRefaccion, IdOrdenServicio, IdPieza, Cantidad, subtotal, creado_por)
         VALUES (?, ?, ?, ?, ?, ?)', [$folio, $orden, $producto, $cantidad, compra_decimal($precio * $cantidad), $autor]
    );
    $db->execute_query(
        'INSERT INTO historial_movimientos_inventario (Id_Movimiento, Id_Pieza, Id_TipoMovimiento, Cantidad, Fecha_Movimiento, Observaciones, creado_por)
         VALUES (?, ?, 3, ?, NOW(), ?, ?)',
        [$movimiento, $producto, $cantidad, "Servicio #$orden, consumo #$folio, almacén " . SERVICIO_ALMACEN, $autor]
    );
    return $folio;
}

function servicio_cambiar_estatus(mysqli $db, int $orden, int $estatus, int $autor): void {
    $fila = servicio_bloquear_orden($db, $orden);
    if ($db->execute_query('SELECT IdEstatusServicio FROM estatusservicio WHERE IdEstatusServicio = ? LOCK IN SHARE MODE',
        [$estatus])->num_rows !== 1) {
        throw new CompraException('Selecciona un estatus de servicio válido.');
    }
    if ((int) $fila['IdEstatusServicio'] !== $estatus) {
        $db->execute_query('UPDATE ordenesservicio SET IdEstatusServicio = ?, modificado_por = ? WHERE IdOrdenServicio = ?',
            [$estatus, $autor, $orden]);
    }
}

function servicio_equipos(mysqli $db, ?int $cliente = null): array {
    $sql = 'SELECT e.IdEquipo, e.IdCliente, e.NumeroSerie, b.Nombre_Marca, m.Nombre_Modelo, m.anio_Lanzamiento, c.RazonSocial_o_Nombre
            FROM equiposcliente e JOIN clientes c ON c.idCliente = e.IdCliente
            LEFT JOIN marcas_maquinas b ON b.Id_MarcaMaquina = e.IdMarcaMaquina
            LEFT JOIN modelos_maquina m ON m.Id_ModeloMaquina = e.IdModeloMaquina';
    $orden = ' ORDER BY c.RazonSocial_o_Nombre, e.IdEquipo DESC';
    return ($cliente === null ? $db->query($sql . $orden) : $db->execute_query($sql . ' WHERE e.IdCliente = ?' . $orden, [$cliente]))
        ->fetch_all(MYSQLI_ASSOC);
}

function servicio_ordenes(mysqli $db, ?int $cliente = null): array {
    $sql = 'SELECT o.IdOrdenServicio, o.IdEstatusServicio, o.Fecha_Recepcion, o.FechaEntrega_Estimada, o.FallaReportada,
                   o.Costo_Mano_Obra, e.IdEquipo, e.NumeroSerie, c.RazonSocial_o_Nombre,
                   b.Nombre_Marca, m.Nombre_Modelo, m.anio_Lanzamiento, t.Descripcion AS servicio, s.Descripcion AS estatus
            FROM ordenesservicio o JOIN equiposcliente e ON e.IdEquipo = o.IdEquipo JOIN clientes c ON c.idCliente = e.IdCliente
            LEFT JOIN marcas_maquinas b ON b.Id_MarcaMaquina = e.IdMarcaMaquina
            LEFT JOIN modelos_maquina m ON m.Id_ModeloMaquina = e.IdModeloMaquina
            LEFT JOIN tiposservicio_tecnico t ON t.IdTipoServicios = o.IdTipoServicios
            LEFT JOIN estatusservicio s ON s.IdEstatusServicio = o.IdEstatusServicio';
    $orden = ' ORDER BY o.IdOrdenServicio DESC';
    return ($cliente === null ? $db->query($sql . $orden) : $db->execute_query($sql . ' WHERE e.IdCliente = ?' . $orden, [$cliente]))
        ->fetch_all(MYSQLI_ASSOC);
}

function servicio_modelos(mysqli $db): array {
    return $db->query(
        'SELECT b.Id_MarcaMaquina,b.Nombre_Marca,m.Id_ModeloMaquina,m.Nombre_Modelo,m.anio_Lanzamiento
         FROM marcas_maquinas b JOIN modelos_maquina m ON m.Id_MarcaMaquina = b.Id_MarcaMaquina
         ORDER BY b.Nombre_Marca, m.Nombre_Modelo, m.Id_ModeloMaquina'
    )->fetch_all(MYSQLI_ASSOC);
}

function servicio_equipo_etiqueta(array $equipo): string {
    $maquina = trim(($equipo['Nombre_Marca'] ?? '') . ' ' . producto_modelo_etiqueta($equipo));
    return implode(' · ', array_filter(['Equipo #' . (int) $equipo['IdEquipo'], $maquina, $equipo['NumeroSerie'] ?? ''],
        static fn(string $parte): bool => $parte !== ''));
}

function servicio_admin_datos(mysqli $db, int $orden): array {
    return [
        'hoy' => $db->query('SELECT CURRENT_DATE')->fetch_row()[0],
        'equipos' => servicio_equipos($db),
        'ordenes' => servicio_ordenes($db),
        'tipos' => $db->query('SELECT IdTipoServicios,Descripcion FROM tiposservicio_tecnico ORDER BY Descripcion')->fetch_all(MYSQLI_ASSOC),
        'estados' => $db->query('SELECT IdEstatusServicio,Descripcion FROM estatusservicio ORDER BY IdEstatusServicio')->fetch_all(MYSQLI_ASSOC),
        'tecnicos' => $db->query(
            "SELECT e.IdEmpleado, CONCAT_WS(' ', e.Nombres, e.App, e.Apm) AS tecnico, p.NombrePuesto
             FROM empleados e JOIN puestos p ON p.IdPuesto = e.IdPuesto
             WHERE e.IdEstatus = 1 AND p.NombrePuesto LIKE 'Técnico %' ORDER BY tecnico,e.IdEmpleado"
        )->fetch_all(MYSQLI_ASSOC),
        'stock' => $db->execute_query(
            'SELECT p.id_producto,p.nombre,p.sku,p.precio,i.Cantidad_Actual FROM inventario_fisico i JOIN productos p ON p.id_producto=i.Id_Pieza
             WHERE i.Id_Almacen=? AND i.Cantidad_Actual>0 AND p.precio IS NOT NULL ORDER BY p.nombre,p.id_producto', [SERVICIO_ALMACEN]
        )->fetch_all(MYSQLI_ASSOC),
        'asignaciones' => $orden === 0 ? [] : $db->execute_query(
            "SELECT CONCAT_WS(' ', e.Nombres, e.App, e.Apm) AS tecnico, a.FechaAsignacion,a.HorasTrabajadas
             FROM tecnicosasignados a JOIN empleados e ON e.IdEmpleado=a.IdEmpleado WHERE a.IdOrdenServicio=? ORDER BY a.IdAsignacion", [$orden]
        )->fetch_all(MYSQLI_ASSOC),
        'usos' => $orden === 0 ? [] : $db->execute_query(
            'SELECT p.sku,p.nombre,r.Cantidad,r.subtotal FROM refaccionesusadas_servicio r JOIN productos p ON p.id_producto=r.IdPieza
             WHERE r.IdOrdenServicio=? ORDER BY r.IdUsoRefaccion', [$orden]
        )->fetch_all(MYSQLI_ASSOC),
    ];
}
