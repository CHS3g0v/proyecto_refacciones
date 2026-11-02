<?php 
include 'includes/header.php';
include 'config/conexion.php';
$id_producto = $_GET['id'];

$consulta = "SELECT * FROM productos WHERE id_producto = $id_producto";
$resultado = $conexion->query($consulta);
$producto = $resultado->fetch_assoc();
?>

<div class="contenedor-principal fondo-blanco">
    

    <a href="index.php" class="btn-regresar">
        <i class="fa-solid fa-arrow-left"></i> Volver al Catálogo
    </a>


    <div class="detalle-producto-container">
        

        <div class="detalle-imagen-caja">
            <img src="assets/img/<?php echo $producto['imagen']; ?>" alt="<?php echo $producto['nombre']; ?>" style="width: 400px; height: auto; object-fit: contain;">
        </div>

        
        <div class="detalle-info-caja">
            <p class="categoria">Categoría: <?php echo $producto['categoria']; ?></p>
            <h2><?php echo $producto['nombre']; ?></h2>
            <p class="sku">Ref: <?php echo $producto['sku']; ?></p>
            
            <h3 class="precio">$<?php echo number_format($producto['precio'], 2); ?> MXN</h3>
            
            <div class="descripcion-producto">
                <p class="descripcion"><?php echo $producto['descripcion']; ?></p>
                
            </div>

            <form action="carrito.php" method="GET" class="caja-comprar">
                <div class="selector-cantidad">
                    <label for="cantidad">Cantidad:</label>
                    <input type="number" id="cantidad" name="cantidad" value="1" min="1" class="input-cantidad">
                </div>
                
                <button type="submit" class="btn-agregar-carrito">
                    <i class="fa-solid fa-cart-plus"></i> Agregar al Carrito
                </button>
            </form>
            
        </div>
    </div>

</div>

</body>
</html>