<?php
// Variables de conexión a XAMPP
$servidor = "localhost";
$usuario = "root";      
$password = "";          
$base_datos = "refacciones_textilnet";

// Crear la conexión
$conexion = new mysqli($servidor, $usuario, $password, $base_datos);

// Verificar la conexión y forzar el uso de caracteres en español (ñ, tildes)
if ($conexion->connect_error) {
    die("Error de conexión: " . $conexion->connect_error);
} else {
    $conexion->set_charset("utf8");
}
?>