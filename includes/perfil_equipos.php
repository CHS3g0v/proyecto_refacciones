<?php
$marcas_equipo = [];
foreach ($modelos_equipo as $modelo) {
    $marcas_equipo[(int) $modelo['Id_MarcaMaquina']] = $modelo['Nombre_Marca'];
}
?>
<section class="tarjeta-formulario admin-seccion" id="mis-equipos">
    <h2 class="titulo-formulario">Mis Equipos y Servicios</h2>
    <h3>Registrar una máquina</h3>
    <?php if ($marcas_equipo === []): ?>
        <p>El catálogo de máquinas aún está vacío.</p>
    <?php else: ?>
        <form action="perfil.php#mis-equipos" method="post" class="admin-formulario" id="formulario-equipo">
            <input type="hidden" name="csrf" value="<?= perfil_h($csrf) ?>">
            <input type="hidden" name="accion" value="registrar_equipo">
            <div class="grupo-input">
                <label for="equipo-marca">Marca</label>
                <select name="marca_equipo" id="equipo-marca" required>
                    <option value="">Selecciona una marca</option>
                    <?php foreach ($marcas_equipo as $id_marca => $marca): ?>
                        <option value="<?= $id_marca ?>" <?= ($captura_equipo['marca'] ?? 0) === $id_marca ? 'selected' : '' ?>>
                            <?= perfil_h($marca ?? 'Marca #' . $id_marca) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="grupo-input">
                <label for="equipo-modelo">Modelo</label>
                <select name="modelo_equipo" id="equipo-modelo" required>
                    <option value="">Selecciona un modelo</option>
                    <?php foreach ($modelos_equipo as $modelo): ?>
                        <?php $id_modelo = (int) $modelo['Id_ModeloMaquina']; ?>
                        <option value="<?= $id_modelo ?>" data-marca="<?= (int) $modelo['Id_MarcaMaquina'] ?>"
                            <?= ($captura_equipo['modelo'] ?? 0) === $id_modelo ? 'selected' : '' ?>>
                            <?= perfil_h(producto_modelo_etiqueta($modelo) ?: 'Modelo #' . $id_modelo) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="grupo-input">
                <label for="equipo-serie">Número de serie</label>
                <input id="equipo-serie" name="numero_serie" maxlength="100" value="<?= perfil_h($captura_equipo['serie'] ?? '') ?>" required>
            </div>
            <button type="submit" class="btn-formulario">Registrar equipo</button>
        </form>
    <?php endif; ?>
    <h3>Equipos registrados</h3>
    <?php if ($equipos === []): ?>
        <p>Aún no tienes equipos registrados.</p>
    <?php else: ?>
        <ul class="perfil-lista">
            <?php foreach ($equipos as $equipo): ?>
                <li><?= perfil_h(servicio_equipo_etiqueta($equipo)) ?></li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
    <h3>Historial de servicio técnico</h3>
    <?php if ($servicios === []): ?>
        <p>Aún no tienes órdenes de servicio.</p>
    <?php else: ?>
        <div class="checkout-tabla-scroll">
            <table class="checkout-tabla">
                <thead><tr><th>Orden</th><th>Equipo</th><th>Servicio</th><th>Recepción</th><th>Entrega estimada</th><th>Estatus</th></tr></thead>
                <tbody>
                <?php foreach ($servicios as $orden): ?>
                    <tr>
                        <td>#<?= (int) $orden['IdOrdenServicio'] ?></td>
                        <td><?= perfil_h(servicio_equipo_etiqueta($orden)) ?></td>
                        <td><?= perfil_h($orden['servicio'] ?? '—') ?></td>
                        <td><?= perfil_h($orden['Fecha_Recepcion'] ?? '—') ?></td>
                        <td><?= perfil_h(substr($orden['FechaEntrega_Estimada'] ?? '—', 0, 10)) ?></td>
                        <td><?= perfil_h($orden['estatus'] ?? '—') ?></td>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    <?php endif; ?>
</section>
<script>
    (() => {
        const marca = document.getElementById('equipo-marca');
        const modelo = document.getElementById('equipo-modelo');
        if (!marca || !modelo) return;
        const opciones = [...modelo.querySelectorAll('[data-marca]')];
        const vacia = modelo.options[0];
        const actualizar = () => {
            const anterior = modelo.value;
            const disponibles = opciones.filter(opcion => opcion.dataset.marca === marca.value);
            modelo.replaceChildren(vacia, ...disponibles);
            modelo.value = disponibles.some(opcion => opcion.value === anterior) ? anterior : '';
            modelo.disabled = disponibles.length === 0;
        };
        marca.addEventListener('change', actualizar);
        actualizar();
    })();
</script>
