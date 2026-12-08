<?php
$url_compras = 'panel_admin.php?tab=compras';
$es_post_compras = $_SERVER['REQUEST_METHOD'] === 'POST';
$accion_compras = $es_post_compras ? ($_POST['accion'] ?? '') : '';
$captura_partidas = $accion_compras === 'emitir_orden' && is_array($_POST['partidas'] ?? null)
    ? array_slice(array_values($_POST['partidas']), 0, 100) : [];
$captura_partidas = $captura_partidas ?: [[]];
$formato_importe = static fn($importe): ?string => $importe === null ? null : number_format((float) $importe, 2);
$cuentas_abiertas = array_filter($compras['cuentas'], static fn($cuenta) =>
    in_array((int) $cuenta['ID_EstatusFinanciero'], [ADMIN_COMPRAS_PENDIENTE, ADMIN_COMPRAS_VENCIDA], true)
    && (float) $cuenta['Saldo_Pendiente'] > 0);
?>

<section class="tarjeta-formulario admin-seccion" id="emitir-orden">
    <h2 class="titulo-formulario">Emitir orden de compra</h2>
    <?php if ($compras['proveedores'] === [] || $compras['productos'] === [] || $compras['monedas'] === []): ?>
        <p>Se necesita un proveedor activo con condición de pago, una moneda y al menos una refacción.</p>
    <?php else: ?>
        <form method="post" action="<?= admin_h($url_compras) ?>#emitir-orden" class="admin-formulario">
            <input type="hidden" name="csrf" value="<?= admin_h($csrf) ?>">
            <input type="hidden" name="accion" value="emitir_orden">
            <input type="hidden" name="folio_captura" value="<?= admin_h($folio_compra) ?>">
            <div class="grupo-input">
                <label for="compra-proveedor">Proveedor y condición de pago</label>
                <select id="compra-proveedor" name="proveedor" required>
                    <option value="">Selecciona un proveedor</option>
                    <?php foreach ($compras['proveedores'] as $proveedor): ?>
                        <option value="<?= (int) $proveedor['ID_Proveedor'] ?>"
                            <?= $accion_compras === 'emitir_orden' && compra_entero($_POST['proveedor'] ?? null) === (int) $proveedor['ID_Proveedor'] ? 'selected' : '' ?>>
                            <?= admin_h($proveedor['Razon_Social']) ?> · <?= admin_h($proveedor['Descripcion']) ?>
                            (<?= (int) $proveedor['Dias_Credito'] ?> días)
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="grupo-input">
                <label for="compra-moneda">Moneda y tipo de cambio vigente</label>
                <select id="compra-moneda" name="moneda" required>
                    <?php foreach ($compras['monedas'] as $moneda): ?>
                        <?php
                        $ID_Moneda = (int) $moneda['ID_Moneda'];
                        $tasa = $moneda['Valor_Cambio'] ?? ($ID_Moneda === 1 ? '1.0000' : null);
                        ?>
                        <option value="<?= $ID_Moneda ?>" <?= $tasa === null ? 'disabled' : '' ?>
                            <?= $accion_compras === 'emitir_orden' && compra_entero($_POST['moneda'] ?? null) === $ID_Moneda ? 'selected' : '' ?>>
                            <?= ADMIN_COMPRAS_MONEDAS[$ID_Moneda] ?> · <?= $tasa === null ? 'Sin cotización' : admin_h($tasa) . ' MXN' ?>
                            <?= $moneda['Fecha_Cambio'] === null ? '' : ' · ' . admin_h($moneda['Fecha_Cambio']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="admin-ancho">
                <div class="checkout-tabla-scroll">
                    <table class="checkout-tabla admin-tabla">
                        <thead><tr><th>Refacción</th><th>Cantidad solicitada</th><th>Precio unitario</th><th>Acción</th></tr></thead>
                        <tbody id="compra-partidas">
                        <?php foreach ($captura_partidas as $indice => $partida): ?>
                            <tr>
                                <td>
                                    <select name="partidas[<?= $indice ?>][pieza]" aria-label="Refacción" required>
                                        <option value="">Selecciona una refacción</option>
                                        <?php foreach ($compras['productos'] as $pieza): ?>
                                            <option value="<?= (int) $pieza['ID_Producto'] ?>"
                                                <?= compra_entero($partida['pieza'] ?? null) === (int) $pieza['ID_Producto'] ? 'selected' : '' ?>>
                                                <?= admin_h(trim(($pieza['sku'] ?? '') . ' ' . producto_ficha($pieza)['nombre_limpio'])) ?>
                                            </option>
                                        <?php endforeach; ?>
                                    </select>
                                </td>
                                <td><input name="partidas[<?= $indice ?>][cantidad]" type="number" min="1" step="1" aria-label="Cantidad solicitada"
                                    value="<?= admin_h(admin_texto($partida['cantidad'] ?? null)) ?>" required></td>
                                <td><input name="partidas[<?= $indice ?>][precio]" type="number" min="0.01" max="99999999.99" step="0.01" aria-label="Precio unitario"
                                    value="<?= admin_h(admin_texto($partida['precio'] ?? null)) ?>" required></td>
                                <td><button type="button" class="btn-regresar" data-quitar-partida>Quitar</button></td>
                            </tr>
                        <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
                <button type="button" id="compra-agregar-partida" class="btn-regresar">Agregar refacción</button>
            </div>
            <button type="submit" class="btn-formulario admin-ancho">Emitir orden</button>
        </form>
    <?php endif; ?>
</section>

<section class="tarjeta-formulario admin-seccion" id="ordenes-compra">
    <h2 class="titulo-formulario">Órdenes de compra</h2>
    <?php admin_tabla(['Folio', 'Fecha', 'Proveedor', 'Total', 'Estatus', 'Recepciones'], array_map(
        static fn($orden) => [
            '#' . $orden['ID_Orden'], $orden['Fecha_Emision'], $orden['Razon_Social'],
            $orden['Total_Orden'] === null ? null : $formato_importe($orden['Total_Orden']) . ' ' . (ADMIN_COMPRAS_MONEDAS[$orden['ID_Moneda']] ?? ''),
            $orden['estatus'], $orden['recepciones'],
        ], $compras['ordenes']
    )); ?>
</section>

<section class="tarjeta-formulario admin-seccion" id="recepcion-compra">
    <h2 class="titulo-formulario">Recepción de mercancía</h2>
    <?php if ($compras['pendientes'] === []): ?>
        <p>No hay órdenes pendientes de recibir.</p>
    <?php else: ?>
        <form method="get" action="panel_admin.php#recepcion-compra" class="admin-formulario">
            <input type="hidden" name="tab" value="compras">
            <div class="grupo-input">
                <label for="orden-recibir">Orden pendiente</label>
                <select id="orden-recibir" name="orden" required>
                    <option value="">Selecciona una orden</option>
                    <?php foreach ($compras['pendientes'] as $pendiente): ?>
                        <option value="<?= (int) $pendiente['ID_Orden'] ?>" <?= $orden_compra === (int) $pendiente['ID_Orden'] ? 'selected' : '' ?>>
                            #<?= (int) $pendiente['ID_Orden'] ?> · <?= admin_h($pendiente['Razon_Social']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <button type="submit" class="btn-formulario">Cargar partidas</button>
        </form>
        <?php if ($compras['recepcion'] !== []): ?>
            <form method="post" action="<?= admin_h($url_compras . '&orden=' . $orden_compra) ?>#recepcion-compra" class="admin-formulario">
                <input type="hidden" name="csrf" value="<?= admin_h($csrf) ?>">
                <input type="hidden" name="accion" value="recibir_orden">
                <input type="hidden" name="orden" value="<?= $orden_compra ?>">
                <div class="grupo-input">
                    <label for="compra-almacen">Almacén destino</label>
                    <select id="compra-almacen" name="almacen" required>
                        <option value="">Selecciona un almacén</option>
                        <?php foreach ($compras['almacenes'] as $almacen): ?>
                            <option value="<?= (int) $almacen['ID_Almacen'] ?>"
                                <?= $accion_compras === 'recibir_orden' && compra_entero($_POST['almacen'] ?? null) === (int) $almacen['ID_Almacen'] ? 'selected' : '' ?>>
                                <?= admin_h($almacen['Nombre_Almacen']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="grupo-input">
                    <label for="compra-remision">Número de remisión del proveedor</label>
                    <input id="compra-remision" name="remision" maxlength="50"
                        value="<?= $accion_compras === 'recibir_orden' ? admin_h(admin_texto($_POST['remision'] ?? null)) : '' ?>" required>
                </div>
                <div class="admin-ancho">
                    <p>La suma de piezas aceptadas y rechazadas debe coincidir con lo solicitado. Solo las aceptadas ingresan al inventario.</p>
                    <div class="checkout-tabla-scroll">
                        <table class="checkout-tabla admin-tabla" id="compra-recepcion-partidas">
                            <thead><tr><th>Refacción</th><th>Solicitada</th><th>Recibida y aceptada</th><th>Rechazada</th><th>Motivo del rechazo</th></tr></thead>
                            <tbody>
                            <?php foreach ($compras['recepcion'] as $partida): ?>
                                <?php
                                $ID_Pieza = (int) $partida['ID_Pieza'];
                                $cantidad = (int) $partida['Cantidad_Solicitada'];
                                $enviada = $accion_compras === 'recibir_orden' ? ($_POST['recepcion'][$ID_Pieza] ?? []) : [];
                                ?>
                                <tr>
                                    <td><?= admin_h(trim(($partida['sku'] ?? '') . ' ' . producto_ficha($partida)['nombre_limpio'])) ?></td>
                                    <td><?= $cantidad ?></td>
                                    <td><input name="recepcion[<?= $ID_Pieza ?>][recibida]" type="number" min="0" max="<?= $cantidad ?>"
                                        aria-label="Recibida y aceptada"
                                        value="<?= admin_h(admin_texto($enviada['recibida'] ?? (string) $cantidad)) ?>" required></td>
                                    <td><input name="recepcion[<?= $ID_Pieza ?>][rechazada]" type="number" min="0" max="<?= $cantidad ?>"
                                        aria-label="Rechazada" data-cantidad-rechazada
                                        value="<?= admin_h(admin_texto($enviada['rechazada'] ?? '0')) ?>" required></td>
                                    <td>
                                        <select name="recepcion[<?= $ID_Pieza ?>][motivo]" aria-label="Motivo del rechazo" data-motivo>
                                            <option value="">Selecciona un motivo</option>
                                            <?php foreach ($compras['motivos'] as $motivo): ?>
                                                <option value="<?= (int) $motivo['ID_MotivoRechazo'] ?>"
                                                    <?= compra_entero($enviada['motivo'] ?? null) === (int) $motivo['ID_MotivoRechazo'] ? 'selected' : '' ?>>
                                                    <?= admin_h($motivo['Descripcion']) ?>
                                                </option>
                                            <?php endforeach; ?>
                                        </select>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                </div>
                <button type="submit" class="btn-formulario admin-ancho">Registrar recepción y cerrar orden</button>
            </form>
        <?php elseif ($orden_compra !== 0): ?>
            <p>La orden seleccionada no tiene partidas disponibles para recibir.</p>
        <?php endif; ?>
    <?php endif; ?>
</section>

<section class="tarjeta-formulario admin-seccion" id="tipos-cambio">
    <h2 class="titulo-formulario">Tipos de cambio</h2>
    <?php admin_tabla(['Moneda', 'MXN por unidad', 'Última cotización'], array_map(
        static fn($m) => [ADMIN_COMPRAS_MONEDAS[$m['ID_Moneda']], $m['Valor_Cambio'], $m['Fecha_Cambio']], $compras['monedas']
    )); ?>
    <form method="post" action="<?= admin_h($url_compras) ?>#tipos-cambio" class="admin-formulario">
        <input type="hidden" name="csrf" value="<?= admin_h($csrf) ?>">
        <input type="hidden" name="accion" value="guardar_tipo_cambio">
        <div class="grupo-input">
            <label for="cambio-moneda">Moneda</label>
            <select id="cambio-moneda" name="moneda" required>
                <?php foreach ($compras['monedas'] as $moneda): ?>
                    <option value="<?= (int) $moneda['ID_Moneda'] ?>"><?= ADMIN_COMPRAS_MONEDAS[$moneda['ID_Moneda']] ?></option>
                <?php endforeach; ?>
            </select>
        </div>
        <div class="grupo-input">
            <label for="compra-valor-cambio">Valor del <?= admin_h($compras['hoy']) ?> (MXN por unidad)</label>
            <input id="compra-valor-cambio" name="valor_cambio" type="number" min="0.0001" max="999999.9999" step="0.0001" required>
        </div>
        <button type="submit" class="btn-formulario admin-ancho">Guardar tipo de cambio del día</button>
    </form>
</section>

<section class="tarjeta-formulario admin-seccion" id="pagos-proveedor">
    <h2 class="titulo-formulario">Cuentas y pagos a proveedores</h2>
    <p>Las cuentas nuevas se registran en MXN. Para saldos históricos, captura el pago en la unidad de la cuenta registrada.</p>
    <?php if ($compras['cuentas'] !== []): ?>
        <div class="checkout-tabla-scroll">
            <table class="checkout-tabla admin-tabla">
                <thead><tr><th>Cuenta</th><th>Proveedor</th><th>Orden</th><th>Moneda de la orden</th><th>Vencimiento</th>
                    <th>Total registrado</th><th>Saldo pendiente</th><th>Estatus</th><th>Acción</th></tr></thead>
                <tbody>
                <?php foreach ($compras['cuentas'] as $cuenta): ?>
                    <tr>
                        <td>#<?= (int) $cuenta['ID_CuentaPagar'] ?></td>
                        <td><?= admin_h($cuenta['Razon_Social'] ?? '—') ?></td>
                        <td><?= $cuenta['ID_Orden'] === null ? '—' : '#' . (int) $cuenta['ID_Orden'] ?></td>
                        <td><?= ADMIN_COMPRAS_MONEDAS[$cuenta['ID_Moneda']] ?? '—' ?></td>
                        <td><?= admin_h($cuenta['Fecha_Vencimiento'] ?? '—') ?></td>
                        <td><?= admin_h($formato_importe($cuenta['Monto_Total']) ?? '—') ?></td>
                        <td><?= admin_h($formato_importe($cuenta['Saldo_Pendiente']) ?? '—') ?></td>
                        <td><?= admin_h($cuenta['estatus'] ?? '—') ?></td>
                        <td><a class="btn-regresar" href="<?= admin_h($url_compras . '&cuenta=' . $cuenta['ID_CuentaPagar']) ?>#pagos-proveedor">Ver pagos</a></td>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    <?php endif; ?>
    <?php if ($cuentas_abiertas !== []): ?>
        <form method="post" action="<?= admin_h($url_compras) ?>#pagos-proveedor" class="admin-formulario">
            <input type="hidden" name="csrf" value="<?= admin_h($csrf) ?>">
            <input type="hidden" name="accion" value="pagar_proveedor">
            <div class="grupo-input">
                <label for="pago-cuenta">Cuenta por pagar</label>
                <select id="pago-cuenta" name="cuenta" required>
                    <option value="">Selecciona una cuenta</option>
                    <?php foreach ($cuentas_abiertas as $abierta): ?>
                        <?php $cuenta_seleccionada = $accion_compras === 'pagar_proveedor' ? compra_entero($_POST['cuenta'] ?? null) : $cuenta_compra; ?>
                        <option value="<?= (int) $abierta['ID_CuentaPagar'] ?>"
                            <?= $cuenta_seleccionada === (int) $abierta['ID_CuentaPagar'] ? 'selected' : '' ?>>
                            #<?= (int) $abierta['ID_CuentaPagar'] ?> · <?= admin_h($abierta['Razon_Social']) ?>
                            · Saldo <?= admin_h($formato_importe($abierta['Saldo_Pendiente'])) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="grupo-input">
                <label for="pago-monto">Monto pagado</label>
                <input id="pago-monto" name="monto" type="number" min="0.01" max="9999999999.99" step="0.01" required>
            </div>
            <div class="grupo-input">
                <label for="pago-metodo">Método de pago</label>
                <select id="pago-metodo" name="metodo" required>
                    <option value="">Selecciona un método</option>
                    <?php foreach ($compras['metodos'] as $metodo): ?>
                        <option value="<?= (int) $metodo['ID_MetodoPago'] ?>"><?= admin_h($metodo['Descripcion']) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="grupo-input">
                <label for="pago-referencia">Referencia de pago</label>
                <input id="pago-referencia" name="referencia" maxlength="100" required>
            </div>
            <button type="submit" class="btn-formulario admin-ancho">Registrar pago</button>
        </form>
    <?php else: ?>
        <p>No hay cuentas con saldo pendiente.</p>
    <?php endif; ?>
    <?php if ($cuenta_compra > 0): ?>
        <h3>Pagos de la cuenta #<?= $cuenta_compra ?></h3>
        <?php admin_tabla(['Folio', 'Fecha', 'Monto', 'Método', 'Referencia'], array_map(
            static fn($pago) => [
                '#' . $pago['ID_Pago'], $pago['Fecha_Pago'], $formato_importe($pago['Monto_Pagado']),
                $pago['Descripcion'], $pago['Referencia_Pago'],
            ], $compras['pagos']
        )); ?>
    <?php endif; ?>
</section>

<script>
    (() => {
        const partidas = document.getElementById('compra-partidas');
        const agregar = document.getElementById('compra-agregar-partida');
        if (partidas && agregar) {
            let indice = partidas.rows.length;
            const actualizar = () => {
                agregar.disabled = partidas.rows.length >= 100;
                for (const boton of partidas.querySelectorAll('[data-quitar-partida]')) {
                    boton.disabled = partidas.rows.length <= 1;
                }
            };
            agregar.addEventListener('click', () => {
                const nueva = partidas.rows[0].cloneNode(true);
                for (const campo of nueva.querySelectorAll('[name]')) {
                    campo.name = campo.name.replace(/\[\d+\]/, '[' + indice + ']');
                    campo.value = '';
                }
                indice++;
                partidas.appendChild(nueva);
                nueva.querySelector('select').focus();
                actualizar();
            });
            partidas.addEventListener('click', (evento) => {
                const boton = evento.target.closest('[data-quitar-partida]');
                if (boton && partidas.rows.length > 1) {
                    boton.closest('tr').remove();
                    actualizar();
                }
            });
            actualizar();
        }
        for (const cantidad of document.querySelectorAll('[data-cantidad-rechazada]')) {
            const motivo = cantidad.closest('tr').querySelector('[data-motivo]');
            const actualizar = () => { motivo.required = Number(cantidad.value) > 0; };
            cantidad.addEventListener('input', actualizar);
            actualizar();
        }
    })();
</script>
