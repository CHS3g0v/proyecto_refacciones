<?php
include 'config/conexion.php';
include 'includes/header.php';
?>

<div class="contenedor-busqueda" style="max-width: 1200px; margin: 40px auto; padding: 0 20px;">
    <h2 style="color: #0033a0; margin-bottom: 20px;">Buscar Repuesto por SKU/Referencia</h2>
    <form action="busqueda.php" method="GET" stlyle="display: flex; gap: 10px; margin-bottom: 40px;">
        <input type="text" name="sku" placeholder="Ej. AP30E" required>
        <button type="submit"
            style="padding: 10px 20px; background-color: #0033a0; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 16px;">
            Buscar
        </button>
    </form>

    <?php
    if (isset($_GET['sku'])) {
        $sku = $conexion_mysql->real_escape_string($_GET['sku']);
        $consulta = "SELECT * FROM productos WHERE sku LIKE '%$sku%' OR nombre LIKE '%$sku%'";
        $resultado = $conexion_mysql->query($consulta);

        if ($resultado->num_rows > 0) {
            echo '<div class="catalogo-grid">';

            while ($producto = $resultado->fetch_assoc()) {
                ?>

                <div class="producto-card">
                    <div class="producto-imagen">
                        <img src="assets/img/<?php echo $producto['imagen']; ?>" alt="<?php echo $producto['nombre']; ?>">
                    </div>
                    <div class="producto-info">
                        <h3 style="font-size: 1.1rem; margin-bottom: 10px;"><?php echo $producto['nombre']; ?></h3>
                        <p style="color: #888; font-size: 0.9rem; margin-bottom: 10px;">Ref: <?php echo $producto['sku']; ?></p>
                        <h4 class="precio" style="color: #d32f2f; font-size: 1.3rem; margin-bottom: 15px;">$<?php echo number_format($producto['precio'], 2); ?> MXN</h4>
                        <a href="detalle_producto.php?id=<?php echo $producto['id_producto']; ?>" class="btn-pagar" style="background-color: #0033a0; color: white; padding: 8px 15px; text-decoration: none; border-radius: 4px;">Ver Detalles</a>
                    </div>
                </div>
                <?php
            }
            echo '</div>';

        } else {
            echo "<p style='font-size: 1.2rem; color: #555; text-align: center; margin-top: 20px;'>No se encontró ningún repuesto con ese nombre o número.</p>";
        }
    }
    ?>