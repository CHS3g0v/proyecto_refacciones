<?php
$mysql = new mysqli("localhost", "root", "", "refacciones_textilnet");
$mysql->set_charset("utf8");

if ($mysql->connect_error) {
    die("Fallo la conexión a MySQL: " . $mysql->connect_error);
}

$serverName = "localhost\\SQLEXPRESS";
$connectionOptions = array(
    "Database" => "RefaccionesTextilNet",
    "Uid" => "",
    "PWD" => "",
    "CharacterSet" => "UTF-8"
);

$sqlserver = sqlsrv_connect($serverName, $connectionOptions);

if ($sqlserver === false) {
    echo "Fallo la conexión a SQL Server:<br>";
    die(print_r(sqlsrv_errors(), true)); // Esto mostrará el error exacto si falla
}

// 3. EXTRACCIÓN Y MIGRACIÓN
// Le decimos a SQL Server que nos deje insertar los IDs originales manualmente
sqlsrv_query($sqlserver, "SET IDENTITY_INSERT productos ON");

// Extraemos todo de MySQL
$consulta = "SELECT * FROM productos";
$resultado = $mysql->query($consulta);

$contador = 0;

while ($producto = $resultado->fetch_assoc()) {
    // Preparamos el INSERT para SQL Server
    $sql_insert = "INSERT INTO productos (ID_Producto, sku, nombre, precio, categoria, descripcion, imagen,
                       creado_por, fecha_creacion, modificado_por, fecha_modificacion)
                   VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

    $parametros = array(
        $producto['ID_Producto'],
        $producto['sku'],
        $producto['nombre'],
        $producto['precio'],
        $producto['categoria'],
        $producto['descripcion'],
        $producto['imagen'],
        $producto['creado_por'],
        $producto['fecha_creacion'],
        $producto['modificado_por'],
        $producto['fecha_modificacion']
    );

    $stmt = sqlsrv_query($sqlserver, $sql_insert, $parametros);

    if ($stmt) {
        $contador++;
    } else {
        echo "Error al migrar el producto ID " . $producto['ID_Producto'] . "<br>";
        print_r(sqlsrv_errors(), true);
    }
}

// Apagamos la inserción manual de IDs
sqlsrv_query($sqlserver, "SET IDENTITY_INSERT productos OFF");

echo "<div style='font-family: Arial; padding: 20px;'>";
echo "<h2 style='color: #0033a0;'>¡Migración Exitosa!</h2>";
echo "<p style='font-size: 1.2rem;'>Se copiaron <strong>$contador</strong> productos de MySQL a SQL Server correctamente.</p>";
echo "</div>";

// Cerramos las conexiones
$mysql->close();
sqlsrv_close($sqlserver);
?>
