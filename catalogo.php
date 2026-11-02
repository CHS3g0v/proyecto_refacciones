<?php 
include 'includes/header.php'; 
include 'config/conexion.php'; 


$categoria_actual = isset($_GET['cat']) ? $_GET['cat'] : 'Todos los productos';

if (isset($_GET['cat'])) {
    $categoria_sql = $conexion->real_escape_string($_GET['cat']);
    $consulta = "SELECT * FROM productos WHERE categoria = '$categoria_sql'";
} else {
    $consulta = "SELECT * FROM productos";
}

$resultado = $conexion->query($consulta);
?>

<div class="contenedor-principal">
    
    <h2 style="color: #0033a0; margin-bottom: 20px; font-size: 2rem;">
        Categoría: <?php echo htmlspecialchars($categoria_actual); ?>
    </h2>

    <div class="catalogo-grid">
        <?php 
        
        if($resultado->num_rows > 0) {
            while($producto = $resultado->fetch_assoc()) { 
        ?>
            <div class="producto-card">
                <div class="producto-imagen">
                    <img src="assets/img/<?php echo $producto['imagen']; ?>" alt="<?php echo $producto['nombre']; ?>" style="width: 100%; height: 220px; object-fit: contain; padding: 15px;">
                </div>
                <div class="producto-info">
                    <h3 style="font-size: 1.1rem; margin-bottom: 10px;"><?php echo $producto['nombre']; ?></h3>
                    <p style="color: #888; font-size: 0.9rem; margin-bottom: 10px;">Ref: <?php echo $producto['sku']; ?></p>
                    <h4 class="precio" style="color: #d32f2f; font-size: 1.3rem; margin-bottom: 15px;">$<?php echo number_format($producto['precio'], 2); ?> MXN</h4>
                    <a href="detalle_producto.php?id=<?php echo $producto['id_producto']; ?>" class="btn-pagar" style="display: block; text-align: center;">Ver Detalles</a>
                </div>
            </div>
        <?php 
            } 
        } else {
            echo "<p>No hay productos disponibles en esta categoría por el momento.</p>";
        }
        ?>
    </div>
</div>

</body>
</html>