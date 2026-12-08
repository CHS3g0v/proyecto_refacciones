<?php

if (PHP_SAPI !== 'cli' && session_status() === PHP_SESSION_NONE) {
    session_start();
}

$servidor = "localhost";
$usuario = "root";
$password = "";
$base_datos = "refacciones_textilnet";
$motor_sesion = $_SESSION['motor_activo'] ?? null;
$motor_entorno = getenv('TEXTILNET_MOTOR');
$motores_validos = ['mysql', 'sqlsrv'];
$motor_activo = in_array($motor_sesion, $motores_validos, true)
    ? $motor_sesion
    : (in_array($motor_entorno, $motores_validos, true) ? $motor_entorno : 'mysql');
$base_sqlserver = getenv('TEXTILNET_SQL_DATABASE') ?: 'RefaccionesTextilNet';
/** @var mysqli $conexion_mysql */
$conexion_mysql = null;

if ($motor_activo !== 'sqlsrv' || empty($solo_consultas_portables)) {
    $conexion_mysql = new mysqli($servidor, $usuario, $password, $base_datos);
    $conexion_mysql->set_charset("utf8mb4");
}

// Se conservan estos alias porque otras páginas usan $conexion.
$conexion_mysqli = $conexion_mysql;
$conexion = $conexion_mysql;

function auditoria_primer_administrador(mysqli $conexion): int {
    $fila = $conexion->query(
        'SELECT id_usuario FROM usuarios WHERE id_rol = 1 ORDER BY id_usuario ASC LIMIT 1'
    )->fetch_row();
    if ($fila === null) {
        throw new RuntimeException('No hay una cuenta administrativa para registrar la autoría automática.');
    }
    return (int) $fila[0];
}

function sqlserver_conexion() {
    global $base_sqlserver;
    static $conexion_sqlsrv = null;
    if ($conexion_sqlsrv !== null) {
        return $conexion_sqlsrv;
    }
    if (!function_exists('sqlsrv_connect')) {
        throw new RuntimeException('La extensión sqlsrv no está habilitada en este PHP.');
    }
    $opciones = [
        'Database' => $base_sqlserver, 'CharacterSet' => 'UTF-8', 'ReturnDatesAsStrings' => true,
        'LoginTimeout' => 5, 'Encrypt' => true,
        'TrustServerCertificate' => true,
    ];
    $usuario_sql = getenv('TEXTILNET_SQL_USER');
    if ($usuario_sql !== false && $usuario_sql !== '') {
        $opciones['UID'] = $usuario_sql;
        $opciones['PWD'] = getenv('TEXTILNET_SQL_PASSWORD') ?: '';
    }
    $servidor_sql = getenv('TEXTILNET_SQL_SERVER') ?: 'localhost\\SQLEXPRESS';
    $conexion_sqlsrv = sqlsrv_connect($servidor_sql, $opciones) ?: null;
    if ($conexion_sqlsrv === null) {
        throw sqlserver_error('No se pudo conectar a SQL Server');
    }
    return $conexion_sqlsrv;
}

function sqlserver_error(string $contexto): RuntimeException {
    $error = sqlsrv_errors(SQLSRV_ERR_ERRORS)[0] ?? [];
    return new RuntimeException($contexto . ': ' . ($error['message'] ?? 'Error del controlador'));
}

// Consultas de lectura que comparten forma de resultado. Los flujos transaccionales conservan mysqli.
function consulta_portable(string $sql_mysql, array $parametros = [], ?string $sql_sqlsrv = null): array {
    global $motor_activo, $conexion_mysql;
    if ($motor_activo === 'mysql') {
        return $conexion_mysql->execute_query($sql_mysql, $parametros)->fetch_all(MYSQLI_ASSOC);
    }
    if ($motor_activo !== 'sqlsrv') {
        throw new RuntimeException('Configura el motor activo como mysql o sqlsrv.');
    }

    $stmt = sqlsrv_query(sqlserver_conexion(), $sql_sqlsrv ?? $sql_mysql, $parametros);
    if ($stmt === false) {
        throw sqlserver_error('No se pudo ejecutar la consulta en SQL Server');
    }
    try {
        $filas = [];
        while (($fila = sqlsrv_fetch_array($stmt, SQLSRV_FETCH_ASSOC)) !== null) {
            if ($fila === false) {
                throw sqlserver_error('No se pudo leer el resultado en SQL Server');
            }
            $filas[] = $fila;
        }
        return $filas;
    } finally {
        sqlsrv_free_stmt($stmt);
    }
}

function ejecutar_en_ambos($sql_mysql, $sql_sqlsrv = null) {
    global $conexion_mysql;

    $res_mysql = $conexion_mysql->query($sql_mysql);

    if (function_exists('sqlsrv_connect')) {
        try {
            $destino = sqlserver_conexion();
        } catch (RuntimeException $error) {
            error_log($error->getMessage());
            return $res_mysql;
        }
        sqlsrv_query($destino, $sql_sqlsrv ?? $sql_mysql);
    }

    return $res_mysql;
}
