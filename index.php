<?php include 'includes/header.php'; 
      include 'config/conexion.php'; 
      
      $Consulta = "SELECT * FROM productos LIMIT 4";
      $resultado = $conexion->query($Consulta);
      ?>

<div class="contenedor-principal fondo-blanco">

<!-- Sección de Bienvenida Corporativa -->
    <div style="background-color: #fff; padding: 40px; border-bottom: 4px solid #fdd835; margin-bottom: 30px;">
        <h1 style="color: #000; font-size: 2.5rem; margin-bottom: 20px;">¡Bienvenidos a Refacciones TextilNet!</h1>
        <p style="color: #444; font-size: 1.1rem; margin-bottom: 15px; line-height: 1.6;">
            Somos los pioneros en brindar soluciones integrales para tus necesidades de costura, bordado, serigrafía, sublimación textil e impresión 3D.
        </p>
        <p style="color: #444; font-size: 1.1rem; margin-bottom: 15px; line-height: 1.6;">
            Nuestra pasión por la calidad y la innovación nos ha consolidado como líderes en la industria.
        </p>
        <p style="color: #444; font-size: 1.1rem; line-height: 1.6;">
            Te invitamos a visitar nuestra matriz o con nuestros Distribuidores Autorizados. Si prefieres la comodidad de las compras en línea, ¡nuestra tienda virtual está a tu disposición las 24/7 con envíos a todo México!
        </p>
    </div>

    <h2 class="titulo-catalogo">Productos Destacados</h2>

    <main class="grid-productos">
    <?php while($producto = $resultado->fetch_assoc()) { ?>
        <div class="producto-card">
            <div class="producto-imagen">
                <img src="assets/img/<?php echo $producto['imagen']; ?>" alt="<?php echo $producto['nombre']; ?>" style="max-width: 100%; height: auto;">
            </div>
            <div class="producto-info">
                <h3><?php echo $producto['nombre']; ?></h3>
                <p class="sku">Ref: <?php echo $producto['sku']; ?></p>
                <h4 class="precio">$<?php echo number_format($producto['precio'], 2); ?> MXN</h4>
                <a href="detalle_producto.php?id=<?php echo $producto['id_producto']; ?>" class="btn-pagar btn-block">Ver Detalles</a>
            </div>
        </div>
    <?php } ?>
</main>
        
        

</div>

</body>

</html>