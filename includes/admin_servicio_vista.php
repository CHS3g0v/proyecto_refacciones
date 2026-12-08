<?php
$url_servicio = 'panel_admin.php?tab=servicio';
$seleccionada = null;
foreach ($servicio_admin['ordenes'] as $orden) {
    if ((int) $orden['ID_OrdenServicio'] === $orden_servicio) {
        $seleccionada = $orden;
        break;
    }
}
$campos_servicio = static function (string $accion, int $orden = 0) use ($csrf, $folio_servicio): void {
    ?>
    <input type="hidden" name="csrf" value="<?= admin_h($csrf) ?>">
    <input type="hidden" name="folio_servicio" value="<?= admin_h($folio_servicio) ?>">
    <input type="hidden" name="accion" value="<?= admin_h($accion) ?>">
    <?php if ($orden > 0): ?><input type="hidden" name="orden" value="<?= $orden ?>"><?php endif; ?>
    <?php
};
$nueva_orden = ($_POST['accion'] ?? '') === 'crear_servicio' ? $_POST : [];
?>

<section class="tarjeta-formulario admin-seccion" id="nueva-orden-servicio">
    <h2 class="titulo-formulario">Crear orden de servicio</h2>
    <?php if ($servicio_admin['equipos'] === [] || $servicio_admin['tipos'] === []): ?>
        <p>Selecciona equipos vinculados a compras vigentes de lámparas LED y punteros láser.</p>
    <?php else: ?>
        <form method="post" action="<?= admin_h($url_servicio) ?>#nueva-orden-servicio" class="admin-formulario">
            <?php $campos_servicio('crear_servicio'); ?>
            <div class="grupo-input">
                <label for="servicio-equipo">Cliente y equipo</label>
                <select id="servicio-equipo" name="equipo" required>
                    <option value="">Selecciona un equipo</option>
                    <?php foreach ($servicio_admin['equipos'] as $equipo): ?>
                        <option value="<?= (int) $equipo['ID_Equipo'] ?>"
                            <?= compra_entero($nueva_orden['equipo'] ?? null) === (int) $equipo['ID_Equipo'] ? 'selected' : '' ?>>
                            <?= admin_h($equipo['RazonSocial_o_Nombre'] . ' · ' . servicio_equipo_etiqueta($equipo)
                                . ' · ' . producto_ficha(['nombre' => $equipo['ProductoAdquirido']])['nombre_limpio']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="grupo-input">
                <label for="servicio-tipo">Tipo de servicio</label>
                <select id="servicio-tipo" name="tipo_servicio" required>
                    <option value="">Selecciona un servicio</option>
                    <?php foreach ($servicio_admin['tipos'] as $tipo): ?>
                        <option value="<?= (int) $tipo['ID_TipoServicios'] ?>"
                            <?= compra_entero($nueva_orden['tipo_servicio'] ?? null) === (int) $tipo['ID_TipoServicios'] ? 'selected' : '' ?>>
                            <?= admin_h($tipo['Descripcion']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="grupo-input">
                <label for="servicio-entrega">Fecha estimada de entrega</label>
                <input id="servicio-entrega" name="entrega" type="date" min="<?= admin_h($servicio_admin['hoy']) ?>"
                    value="<?= admin_h(admin_texto($nueva_orden['entrega'] ?? null)) ?>" required>
            </div>
            <div class="grupo-input">
                <label for="servicio-mano-obra">Costo de mano de obra (MXN)</label>
                <input id="servicio-mano-obra" name="mano_obra" type="number" min="0" max="99999999.99" step="0.01"
                    value="<?= admin_h(admin_texto($nueva_orden['mano_obra'] ?? null)) ?>" required>
            </div>
            <div class="grupo-input admin-ancho">
                <label for="servicio-falla">Falla reportada</label>
                <textarea id="servicio-falla" name="falla" maxlength="255" rows="3" required><?= admin_h(admin_texto($nueva_orden['falla'] ?? null)) ?></textarea>
            </div>
            <button type="submit" class="btn-formulario admin-ancho">Crear orden</button>
        </form>
    <?php endif; ?>
</section>

<section class="tarjeta-formulario admin-seccion" id="ordenes-servicio">
    <h2 class="titulo-formulario">Órdenes de servicio</h2>
    <?php if ($servicio_admin['ordenes'] === []): ?>
        <p>No hay órdenes registradas.</p>
    <?php else: ?>
        <div class="checkout-tabla-scroll">
            <table class="checkout-tabla admin-tabla">
                <thead><tr><th>Folio</th><th>Cliente</th><th>Equipo</th><th>Servicio</th><th>Estatus</th><th>Entrega estimada</th><th>Acción</th></tr></thead>
                <tbody>
                <?php foreach ($servicio_admin['ordenes'] as $orden): ?>
                    <tr>
                        <td>#<?= (int) $orden['ID_OrdenServicio'] ?></td>
                        <td><?= admin_h($orden['RazonSocial_o_Nombre']) ?></td>
                        <td><?= admin_h(servicio_equipo_etiqueta($orden)) ?></td>
                        <td><?= admin_h($orden['servicio'] ?? '—') ?></td>
                        <td><?= admin_h($orden['estatus'] ?? '—') ?></td>
                        <td><?= admin_h(substr($orden['FechaEntrega_Estimada'] ?? '—', 0, 10)) ?></td>
                        <td><a class="btn-regresar" href="<?= admin_h($url_servicio . '&orden=' . $orden['ID_OrdenServicio']) ?>#orden-seleccionada">Gestionar</a></td>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    <?php endif; ?>
</section>

<?php if ($seleccionada !== null): ?>
    <?php
    $url_orden = $url_servicio . '&orden=' . $orden_servicio . '#orden-seleccionada';
    $abierta = !in_array((int) $seleccionada['ID_EstatusServicio'], SERVICIO_ESTADOS_CERRADOS, true);
    ?>
    <section class="tarjeta-formulario admin-seccion" id="orden-seleccionada">
        <h2 class="titulo-formulario">Orden de servicio #<?= $orden_servicio ?></h2>
        <dl class="checkout-importes">
            <div><dt>Cliente</dt><dd><?= admin_h($seleccionada['RazonSocial_o_Nombre']) ?></dd></div>
            <div><dt>Falla reportada</dt><dd><?= admin_h($seleccionada['FallaReportada'] ?? '—') ?></dd></div>
            <div><dt>Mano de obra</dt><dd><?= admin_h(admin_pedido_mxn($seleccionada['Costo_Mano_Obra']) ?? '—') ?></dd></div>
        </dl>
        <form method="post" action="<?= admin_h($url_orden) ?>" class="admin-formulario">
            <?php $campos_servicio('estatus_servicio', $orden_servicio); ?>
            <div class="grupo-input">
                <label for="servicio-estatus">Estatus de la orden</label>
                <select id="servicio-estatus" name="estatus_servicio" required>
                    <?php foreach ($servicio_admin['estados'] as $estado): ?>
                        <option value="<?= (int) $estado['ID_EstatusServicio'] ?>"
                            <?= (int) $seleccionada['ID_EstatusServicio'] === (int) $estado['ID_EstatusServicio'] ? 'selected' : '' ?>>
                            <?= admin_h($estado['Descripcion']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <button type="submit" class="btn-formulario">Guardar estatus</button>
        </form>
    </section>
    <section class="tarjeta-formulario admin-seccion">
        <h2 class="titulo-formulario">Técnicos asignados</h2>
        <?php admin_tabla(['Técnico', 'Fecha de asignación', 'Horas trabajadas'], array_map(
            static fn($a) => [$a['tecnico'], $a['FechaAsignacion'], $a['HorasTrabajadas']], $servicio_admin['asignaciones']
        )); ?>
        <?php if ($abierta && $servicio_admin['tecnicos'] !== []): ?>
            <form method="post" action="<?= admin_h($url_orden) ?>" class="admin-formulario">
                <?php $campos_servicio('asignar_tecnico', $orden_servicio); ?>
                <div class="grupo-input">
                    <label for="servicio-tecnico">Técnico activo</label>
                    <select id="servicio-tecnico" name="tecnico" required>
                        <option value="">Elige un técnico</option>
                        <?php foreach ($servicio_admin['tecnicos'] as $tecnico): ?>
                            <option value="<?= (int) $tecnico['ID_Empleado'] ?>"><?= admin_h($tecnico['tecnico'] . ' · ' . $tecnico['NombrePuesto']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="grupo-input">
                    <label for="servicio-horas">Horas trabajadas acumuladas</label>
                    <input id="servicio-horas" name="horas" type="number" min="0" max="999.99" step="0.01" value="0" required>
                </div>
                <button type="submit" class="btn-formulario admin-ancho">Guardar asignación</button>
            </form>
        <?php endif; ?>
    </section>
    <section class="tarjeta-formulario admin-seccion">
        <h2 class="titulo-formulario">Refacciones consumidas</h2>
        <?php admin_tabla(['SKU', 'Refacción', 'Cantidad', 'Subtotal'], array_map(
            static fn($p) => [$p['sku'], producto_ficha($p)['nombre_limpio'], $p['Cantidad'], admin_pedido_mxn($p['subtotal'])],
            $servicio_admin['usos']
        )); ?>
        <?php if ($abierta && $servicio_admin['stock'] !== []): ?>
            <form method="post" action="<?= admin_h($url_orden) ?>" class="admin-formulario">
                <?php $campos_servicio('consumir_refaccion', $orden_servicio); ?>
                <div class="grupo-input">
                    <label for="servicio-pieza">Refacción disponible (almacén 1)</label>
                    <select id="servicio-pieza" name="pieza" required>
                        <option value="">Elige una refacción</option>
                        <?php foreach ($servicio_admin['stock'] as $pieza): ?>
                            <option value="<?= (int) $pieza['ID_Producto'] ?>">
                                <?= admin_h(trim(($pieza['sku'] ?? '') . ' ' . producto_ficha($pieza)['nombre_limpio'])) ?>
                                · <?= admin_h(admin_pedido_mxn($pieza['precio'])) ?> · <?= (int) $pieza['Cantidad_Actual'] ?> disponibles
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="grupo-input">
                    <label for="servicio-cantidad">Cantidad consumida</label>
                    <input id="servicio-cantidad" name="cantidad" type="number" min="1" step="1" required>
                </div>
                <button type="submit" class="btn-formulario admin-ancho">Registrar consumo</button>
            </form>
        <?php endif; ?>
    </section>
<?php endif; ?>
