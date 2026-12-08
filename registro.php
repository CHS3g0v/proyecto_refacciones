<?php
session_start();
require_once 'config/conexion.php';

$mensaje = "";
$tipo_mensaje = "";
$nombres = '';
$apellidoPaterno = '';
$apellidoMaterno = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $nombres = is_string($_POST['nombres'] ?? null) ? preg_replace('/\s+/', ' ', trim($_POST['nombres'])) : '';
    $apellidoPaterno = is_string($_POST['apellido_paterno'] ?? null) ? preg_replace('/\s+/', ' ', trim($_POST['apellido_paterno'])) : '';
    $apellidoMaterno = is_string($_POST['apellido_materno'] ?? null) ? preg_replace('/\s+/', ' ', trim($_POST['apellido_materno'])) : '';
    $nombre = preg_replace('/\s+/', ' ', trim($nombres . ' ' . $apellidoPaterno . ' ' . $apellidoMaterno));
    $correo = is_string($_POST['correo'] ?? null) ? trim($_POST['correo']) : '';
    $rfc = is_string($_POST['rfc'] ?? null) ? strtoupper(trim($_POST['rfc'])) : '';
    $password = is_string($_POST['password'] ?? null) ? $_POST['password'] : '';
    $confirmar_password = is_string($_POST['confirmar_password'] ?? null) ? $_POST['confirmar_password'] : '';

    if ($nombres === '' || $apellidoPaterno === '' || !filter_var($correo, FILTER_VALIDATE_EMAIL) || strlen($password) < 4 || strlen($nombre) > 100 || strlen($correo) > 100 || strlen($rfc) > 20) {
        $mensaje = "Revisa los datos del formulario.";
        $tipo_mensaje = "error";
    } elseif ($password !== $confirmar_password) {
        $mensaje = "Las contraseñas no coinciden. Intenta de nuevo.";
        $tipo_mensaje = "error";
    } else {
        $transaccion_abierta = false;
        try {
            $check_correo = $conexion->prepare('SELECT id_usuario FROM usuarios WHERE correo = ? LIMIT 1');
            $check_correo->bind_param('s', $correo);
            $check_correo->execute();
            $correo_existe = $check_correo->get_result()->num_rows > 0;
            $check_correo->close();

            if ($correo_existe) {
                $mensaje = "Este correo ya está registrado. Por favor, inicia sesión.";
                $tipo_mensaje = "error";
            } else {
                $password_hash = password_hash($password, PASSWORD_BCRYPT);
                $conexion->begin_transaction();
                $transaccion_abierta = true;
                $sql_cliente = $conexion->prepare('INSERT INTO clientes (RazonSocial_o_Nombre, RFC, IdTipoCliente, IdEstatus, Limite_Credito, creado_por) VALUES (?, NULLIF(?, \'\'), 5, 1, 0.00, ?)');
                $autor = auditoria_primer_administrador($conexion);
                $sql_cliente->bind_param('ssi', $nombre, $rfc, $autor);
                $sql_cliente->execute();
                $sql_cliente->close();
                $id_cliente_nuevo = $conexion->insert_id;
                $sql_usuario = $conexion->prepare('INSERT INTO usuarios (nombre, correo, password, id_rol, idCliente, creado_por) VALUES (?, ?, ?, 2, ?, ?)');
                $sql_usuario->bind_param('sssii', $nombre, $correo, $password_hash, $id_cliente_nuevo, $autor);
                $sql_usuario->execute();
                $sql_usuario->close();
                $conexion->commit();
                $transaccion_abierta = false;
                $mensaje = "Tu cuenta y perfil de cliente han sido creados. Ya puedes iniciar sesión.";
                $tipo_mensaje = "exito";
                $nombres = $apellidoPaterno = $apellidoMaterno = '';
            }
        } catch (Throwable $e) {
            if ($transaccion_abierta) {
                $conexion->rollback();
            }
            error_log('Error de registro: ' . $e->getMessage());
            $mensaje = "Ocurrió un error durante el registro.";
            $tipo_mensaje = "error";
        }
    }
}

include 'includes/header.php';
?>

<div class="contenedor-principal fondo-blanco" style="display: flex; justify-content: center; align-items: center; min-height: 75vh; padding: 40px 20px;">

    <div class="tarjeta-formulario">
        <h2 class="titulo-formulario">Crear Cuenta</h2>
        <p class="subtitulo-formulario">Únete a Refacciones TextilNet</p>

        <?php if (isset($_SESSION['carrito_aviso_registro'])): ?>
            <p class="perfil-aviso" role="status">
                <?= htmlspecialchars($_SESSION['carrito_aviso_registro'], ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>
                <a href="login.php">Ir a inicio de sesión</a>
            </p>
            <?php unset($_SESSION['carrito_aviso_registro']); ?>
        <?php endif; ?>

        <?php if ($mensaje != ""): ?>
            <div style="background-color: <?php echo ($tipo_mensaje == 'error') ? '#f8d7da' : '#d4edda'; ?>;
                        color: <?php echo ($tipo_mensaje == 'error') ? '#721c24' : '#155724'; ?>;
                        padding: 10px; border-radius: 5px; margin-bottom: 15px; text-align: center; border: 1px solid <?php echo ($tipo_mensaje == 'error') ? '#f5c6cb' : '#c3e6cb'; ?>;">
                <?php echo $mensaje; ?>
            </div>
        <?php endif; ?>

        <form action="" method="POST">

            <div class="grupo-input">
                <label for="nombres">Nombre(s)</label>
                <div class="input-con-icono">
                    <i class="fa-solid fa-user"></i>
                    <input type="text" id="nombres" name="nombres" value="<?= htmlspecialchars($nombres, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>" required>
                </div>
            </div>

            <div class="grupo-input">
                <label for="apellido_paterno">Apellido paterno</label>
                <div class="input-con-icono">
                    <i class="fa-solid fa-user"></i>
                    <input type="text" id="apellido_paterno" name="apellido_paterno" value="<?= htmlspecialchars($apellidoPaterno, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>" required>
                </div>
            </div>

            <div class="grupo-input">
                <label for="apellido_materno">Apellido materno</label>
                <div class="input-con-icono">
                    <i class="fa-solid fa-user"></i>
                    <input type="text" id="apellido_materno" name="apellido_materno" value="<?= htmlspecialchars($apellidoMaterno, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8') ?>">
                </div>
            </div>

            <div class="grupo-input">
                <label for="correo">Correo Electrónico</label>
                <div class="input-con-icono">
                    <i class="fa-solid fa-envelope"></i>
                    <input type="email" id="correo" name="correo" required>
                </div>
            </div>

            <div class="grupo-input">
                <label for="password">Contraseña</label>
                <div class="input-con-icono">
                    <i class="fa-solid fa-lock"></i>
                    <input type="password" id="password" name="password" required minlength="4">
                </div>
            </div>

            <div class="grupo-input">
                <label for="confirmar_password">Confirmar Contraseña</label>
                <div class="input-con-icono">
                    <i class="fa-solid fa-lock"></i>
                    <input type="password" id="confirmar_password" name="confirmar_password" required minlength="4">
                </div>
            </div>

            <button type="submit" class="btn-formulario">Registrarme</button>
        </form>

        <div class="pie-formulario">
            ¿Ya tienes una cuenta? <a href="login.php">Inicia sesión aquí</a>
        </div>
    </div>
</div>
</body>
</html>
