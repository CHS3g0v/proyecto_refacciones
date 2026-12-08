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
                    <thead><tr><th>Orden</th><th>Equipo</th><th>Servicio</th><th>Recepción</th><th>Entrega estimada</th><th>Estatus</th><th>Técnicos asignados</th></tr></thead>
                    <tbody>
                    <?php foreach ($servicios as $orden): ?>
                        <tr>
                            <td>#<?= (int) $orden['ID_OrdenServicio'] ?></td>
                            <td><?= perfil_h(servicio_equipo_etiqueta($orden)) ?></td>
                            <td><?= perfil_h($orden['servicio'] ?? '—') ?></td>
                            <td><?= perfil_h($orden['Fecha_Recepcion'] ?? '—') ?></td>
                            <td><?= perfil_h(substr($orden['FechaEntrega_Estimada'] ?? '—', 0, 10)) ?></td>
                            <td><?= perfil_h($orden['estatus'] ?? '—') ?></td>
                            <td>
                                <?php $asignados = $tecnicos_servicio[(int) $orden['ID_OrdenServicio']] ?? []; ?>
                                <?php if ($asignados === []): ?>
                                    Pendiente de asignación
                                <?php else: ?>
                                    <ul>
                                        <?php foreach ($asignados as $asignado): ?>
                                            <li><?= perfil_h($asignado['tecnico'] . ' · ' . ($asignado['puesto'] ?? '—')) ?></li>
                                        <?php endforeach; ?>
                                    </ul>
                                <?php endif; ?>
                            </td>
                        </tr>
                    <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
            <?php foreach ($servicios as $orden): ?>
                <?php
                $folio = (int) $orden['ID_OrdenServicio'];
                $partidas = $refacciones_servicio[$folio] ?? [];
                $total_refacciones = 0;
                $mano_obra = compra_centavos((string) ($orden['Costo_Mano_Obra'] ?? '0'));
                ?>
                <details>
                    <summary>Refacciones y costos de la orden #<?= $folio ?></summary>
                    <?php if ($partidas === []): ?>
                        <p>Esta orden aún no tiene refacciones registradas.</p>
                    <?php else: ?>
                        <div class="checkout-tabla-scroll">
                            <table class="checkout-tabla">
                                <thead><tr><th>SKU</th><th>Refacción</th><th>Cantidad</th><th>Subtotal</th></tr></thead>
                                <tbody>
                                <?php foreach ($partidas as $pieza): ?>
                                    <?php
                                    $subtotal = compra_centavos((string) ($pieza['subtotal'] ?? '0'));
                                    $total_refacciones += $subtotal;
                                    ?>
                                    <tr>
                                        <td><?= perfil_h($pieza['sku'] ?? '—') ?></td>
                                        <td><?= perfil_h(producto_ficha($pieza)['nombre_limpio']) ?></td>
                                        <td><?= (int) $pieza['cantidad'] ?></td>
                                        <td>$<?= number_format($subtotal / 100, 2) ?> MXN</td>
                                    </tr>
                                <?php endforeach; ?>
                                </tbody>
                            </table>
                        </div>
                    <?php endif; ?>
                    <dl class="checkout-importes">
                        <div><dt>Total de refacciones</dt><dd>$<?= number_format($total_refacciones / 100, 2) ?> MXN</dd></div>
                        <div><dt>Mano de obra</dt><dd>$<?= number_format($mano_obra / 100, 2) ?> MXN</dd></div>
                        <div><dt>Total del servicio</dt><dd>$<?= number_format(($total_refacciones + $mano_obra) / 100, 2) ?> MXN</dd></div>
                    </dl>
                </details>
            <?php endforeach; ?>
        <?php endif; ?>
    <?php endif; ?>
</section>
