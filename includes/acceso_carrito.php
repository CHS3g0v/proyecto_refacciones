<?php

function carrito_cliente_autenticado(): bool {
    return isset($_SESSION['id_usuario']) && (int) ($_SESSION['id_rol'] ?? 0) === 2;
}

function carrito_exigir_cliente(): void {
    if (carrito_cliente_autenticado()) {
        return;
    }

    if (!isset($_SESSION['id_usuario'])) {
        $_SESSION['carrito_aviso_registro'] = 'Crea una cuenta o inicia sesión para usar el carrito de compras.';
        header('Location: registro.php', true, 303);
        exit;
    }

    $destino = (int) ($_SESSION['id_rol'] ?? 0) === 1 ? 'panel_admin.php' : 'login.php';
    header('Location: ' . $destino, true, 303);
    exit;
}
