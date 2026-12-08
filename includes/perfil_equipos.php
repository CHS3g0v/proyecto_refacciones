<section class="tarjeta-formulario admin-seccion" id="mis-equipos">
    <h2 class="titulo-formulario">Mis Equipos y Servicios</h2>
    <?php if (!$compra_elegible): ?>
        <p>El registro de equipos y el servicio técnico aplican únicamente para lámparas LED y punteros láser adquiridos en la tienda.</p>
    <?php else: ?>
        <h3>Equipos adquiridos</h3>
        <?php if ($equipos === []): ?>
            <p>Los equipos se registran automáticamente al confirmar la compra.</p>
        <?php else: ?>
            <ul class="perfil-lista">
                <?php foreach ($equipos as $equipo): ?>
                    <li>
                        <?= perfil_h(servicio_equipo_etiqueta($equipo)) ?>
                        <span>Pedido #<?= (int) $equipo['ID_Pedido'] ?> ·
                            <?= perfil_h(producto_ficha(['nombre' => $equipo['ProductoAdquirido']])['nombre_limpio']) ?></span>
                    </li>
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
                            <td>#<?= (int) $orden['ID_OrdenServicio'] ?></td>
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
    <?php endif; ?>
</section>
