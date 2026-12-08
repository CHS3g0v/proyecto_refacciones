<?php
if (session_status() === PHP_SESSION_NONE) {
    require_once __DIR__ . '/sesion.php';
}
require_once __DIR__ . '/acceso_carrito.php';
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SewingTech - Refacciones</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="assets/css/estilos.css?v=2">
</head>
<body>

<header class="cabecera-principal">

    <div class="cabecera-superior">
        <h1 class="logo">Refacciones TextilNet</h1>

        <div class="iconos-usuario">
            <?php if (carrito_cliente_autenticado()): ?>
                <a href="carrito.php" class="btn-icono">
                    <i class="fa-solid fa-cart-shopping"></i>
                    <span>Carrito</span>
                </a>
            <?php endif; ?>

            <?php if (isset($_SESSION['nombre'])): ?>

                <a href="<?= (int) ($_SESSION['ID_Rol'] ?? 0) === 2 ? 'perfil.php' : '#' ?>" class="btn-header" style="display: inline-flex; align-items: center; gap: 8px; padding: 8px 15px; border: 1px solid rgba(255,255,255,0.4); border-radius: 6px; color: white; text-decoration: none; font-weight: bold;">
                    <i class="fa-solid fa-user-check"></i>
                    <?php echo htmlspecialchars($_SESSION['nombre'], ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); ?>
                </a>

                <a href="logout.php" title="Cerrar Sesión" style="display: inline-flex; align-items: center; gap: 6px; padding: 8px 12px; background-color: #dc2626; border-radius: 6px; color: white; text-decoration: none; font-weight: bold;">
                    <i class="fa-solid fa-right-from-bracket"></i> Cerrar Sesion
                </a>

            <?php else: ?>

                <a href="login.php" class="btn-header" style="display: inline-flex; align-items: center; gap: 8px; padding: 8px 15px; border: 1px solid rgba(255,255,255,0.4); border-radius: 6px; color: white; text-decoration: none; font-weight: bold;">
                    <i class="fa-solid fa-user"></i> Iniciar Sesión
                </a>

            <?php endif; ?>
        </div>
    </div>

    <div class="nav-tabs-container">
        <div class="nav-tabs">
            <a href="index.php" class="tab">Inicio</a>

            <div class="dropdown-wrapper">
                <button class="tab btn-dropdown">
                    Categorías <i class="fa-solid fa-caret-down"></i>
                </button>
                <div class="dropdown-menu">
                    <a href="catalogo.php?cat=Refacciones máquinas de coser industriales">Refacciones máquinas de coser industriales</a>
                    <a href="catalogo.php?cat=Aceites y lubricantes">Aceites y lubricantes</a>
                    <a href="catalogo.php?cat=Cintas Adhesivas">Cintas Adhesivas</a>
                    <a href="catalogo.php?cat=Lámparas LED y punteros láser">Lámparas LED y punteros láser</a>
                </div>
            </div>

            <a href="busqueda.php" class="tab">Búsqueda de Número de Repuesto</a>

            <?php if (isset($_SESSION['ID_Rol']) && (int) $_SESSION['ID_Rol'] === 1): ?>
                <a href="panel_admin.php" class="tab">Administración</a>
            <?php endif; ?>
        </div>
    </div>
</header>
