<?php

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Las sesiones emitidas antes del cambio conservan el carrito y el usuario autenticado.
$claves_anteriores = [
    'ID_Usuario' => strtolower('ID_Usuario'),
    'ID_Rol' => strtolower('ID_Rol'),
    'ID_Cliente' => 'id' . 'Cliente',
];
foreach ($claves_anteriores as $clave => $anterior) {
    if (array_key_exists($anterior, $_SESSION ?? [])) {
        if (!array_key_exists($clave, $_SESSION)) {
            $_SESSION[$clave] = $_SESSION[$anterior];
        }
        unset($_SESSION[$anterior]);
    }
}
unset($claves_anteriores, $clave, $anterior);
