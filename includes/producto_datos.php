<dl class="producto-datos">
    <div><dt>Ref / Modelo:</dt><dd><?= producto_h(($producto['sku'] ?? '') !== '' ? $producto['sku'] : 'Sin referencia registrada') ?></dd></div>
    <div><dt>Marca:</dt><dd><?= producto_h($ficha['marca'] !== '' ? $ficha['marca'] : 'Sin marca registrada') ?></dd></div>
    <?php if ($ficha['modelos'] !== []): ?>
        <div><dt>Compatible con:</dt><dd><?= producto_h(implode(', ', $ficha['modelos'])) ?></dd></div>
    <?php endif; ?>
</dl>
