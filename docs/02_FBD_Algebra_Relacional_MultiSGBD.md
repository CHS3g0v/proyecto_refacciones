# Capítulo V. Implementación en dos SGBD y anexos técnicos

## 5.1 Entornos y evidencia de implementación

La implementación usa MariaDB 10.4.32 de XAMPP como motor principal (`refacciones_textilnet`) y Microsoft SQL Server 17.0.1000.7 como motor secundario (`RefaccionesTextilNet`, esquema `dbo`). El proyecto denomina `mysql` al primer motor en el código PHP. Se verificaron 54 tablas, 259 columnas, 54 PK, 68 FK y seis triggers de auditoría por motor. Las 68 FK de SQL Server estaban habilitadas y comprobadas. El cambio de motor se probó invocando `consulta_portable()` desde el PHP de XAMPP, con `mysqli` para MariaDB y `sqlsrv` para SQL Server.

El origen del T-SQL es la base principal activa. `sincronizar_sqlserver.php` obtiene un corte de lectura consistente de las tablas InnoDB. `includes/exportar_tsql.php` genera DDL, índices, inserciones, claves foráneas y triggers. El destino debe existir y estar vacío. El importador adquiere un bloqueo para serializar importaciones al mismo destino y ejecuta la carga en una transacción. El T-SQL comprueba la base seleccionada antes de crear objetos. La carga agrega las FK con `WITH CHECK` después de insertar los datos, de modo que valida incluso los registros ya cargados.

El programa conserva los IDs mediante `SET IDENTITY_INSERT … ON` y desactiva esa opción antes de pasar a otra tabla. Cuando el contador de origen lo requiere, genera `DBCC CHECKIDENT`. Las claves que son manuales en MariaDB, como `inventario_fisico.Id_Inventario` y `historial_movimientos_inventario.Id_Movimiento`, permanecen manuales en SQL Server. La carga copia las credenciales ya hasheadas y rechaza la exportación si detecta una contraseña que PHP no reconoce como hash.

## 5.2 Comparativa técnica basada en el proyecto

| Aspecto | MariaDB / MySQL de XAMPP | SQL Server en la copia |
|---|---|---|
| Identidad generada | 23 columnas `INT(11) AUTO_INCREMENT`, entre ellas `productos.id_producto` y `pedidos.id_pedido`. La aplicación puede consultar el ID con `mysqli::$insert_id`. `(11)` es ancho de visualización de la definición de MariaDB, no precisión del entero. | Las 23 columnas se convierten en `INT IDENTITY(1,1)`. El exportador carga IDs explícitos con `IDENTITY_INSERT` y, en su caso, ajusta el contador con `DBCC CHECKIDENT`. |
| Identidad manual | `marcas_maquinas.Id_MarcaMaquina`, `modelos_maquina.Id_ModeloMaquina` y las claves primarias de inventario e historial son enteros sin autoincremento. | Se declaran `INT` sin `IDENTITY`. Una inserción nueva debe incluir el ID. |
| Fecha y hora | `DATETIME` en `pedidos.fecha`, pagos y columnas de auditoría, `DATE` en vencimientos y `TIME` en turnos. | `DATETIME2(0)`, `DATE` y `TIME(0)`, respectivamente. `SYSDATETIME()` traduce los valores predeterminados `CURRENT_TIMESTAMP`. Se mantienen los segundos, sin zona horaria en las columnas. |
| Indicador de acceso | `bitacora_acceso.exito` es `TINYINT(1) NOT NULL DEFAULT 0` con signo. `BOOLEAN` es un alias en MariaDB y `(1)` no restringe el valor a 0–1. El PHP usa 0 y 1. | La copia utiliza `SMALLINT NOT NULL DEFAULT 0` con un `CHECK` de −128 a 127, para conservar el dominio del `TINYINT` con signo. `BIT` sería la alternativa para un dominio estrictamente booleano, pero no es el tipo que genera el exportador del proyecto. |
| Textos e intercalación | `VARCHAR(n)` y `TEXT`, como `productos.descripcion`, sobre `utf8mb4`. | `NVARCHAR(n)` y `NVARCHAR(MAX)`, con `Latin1_General_100_CI_AI_SC`. El script emite literales Unicode y una representación binaria convertida para textos con caracteres de control. Las dos intercalaciones no garantizan el mismo orden para todos los caracteres. |
| Importes y tasas | Conserva `DECIMAL(10,2)` para precios y totales de pedido, `DECIMAL(12,2)` para saldos, `DECIMAL(5,2)` para tasas u horas y `DECIMAL(10,4)` para tipos de cambio. | Mismas precisión y escala; el exportador no convierte importes en punto flotante. |
| Unicidad y `NULL` | `UNIQUE` admite varias filas con valores nulos en la clave indexada. Ejemplos: SKU, RFC y asociación factura–pedido. | Un índice único filtrado reproduce esa regla cuando se necesita. Hay cinco: `uk_clientes_rfc`, `uk_factura_pedido`, `uk_pieza_almacen`, `sku` y `uk_moneda_fecha`. Los índices compuestos que ya contienen toda la PK se mantienen sin filtro para admitir las FK que los referencian. |
| Reglas referenciales | `RESTRICT` es la regla de las FK para el borrado y la actualización, salvo `fk_bitacora_usuario`, que usa `SET NULL` al borrar el usuario. | Se traduce `RESTRICT` a `NO ACTION` y se conserva `ON DELETE SET NULL`. El orden de las columnas de las FK compuestas se mantiene. |
| Restricciones `CHECK` | Tres CHECK declarados para cantidad y subtotal de partida y umbrales y cantidad de inventario. Una comparación con `NULL` es desconocida y por sí sola no rechaza una fila. | Se conservaron los tres CHECK de negocio. El cuarto CHECK acota `exito` al dominio con signo que tenía en MariaDB. |
| Paginación y Top N | `LIMIT 5` al final de la consulta ordenada. | `TOP (5)` tras `SELECT`. La consulta C04 ordena de manera determinista en ambos motores. |
| Reuniones | Existe `NATURAL JOIN`, pero usarlo sobre tablas completas podría incorporar campos compartidos que no son llaves de la relación. | T-SQL no ofrece `NATURAL JOIN`. El SQL de las consultas usa `JOIN … ON` con las llaves explícitas, incluso cuando el álgebra ilustra reuniones naturales de proyecciones. |
| Triggers DML | Admite `BEFORE` y `AFTER` por fila. Los seis triggers actuales son `BEFORE UPDATE` y usan `OLD` y `NEW`. | Admite `INSTEAD OF` y `AFTER`. El exportador eligió `AFTER UPDATE` para los seis objetos, con `inserted` y `deleted`, preservando `creado_por` y `fecha_creacion` y actualizando `fecha_modificacion`. La versión T-SQL opera sobre conjuntos de filas. |
| Automatización de la modificación | `fecha_modificacion` se declara con `ON UPDATE CURRENT_TIMESTAMP()` y también la fija el trigger de auditoría. | No se genera una cláusula de columna equivalente a `ON UPDATE`. La actualización de la fecha se implementa en el trigger `AFTER UPDATE`. |
| Conexión desde PHP | `mysqli` con `utf8mb4`; las compras y los demás flujos de escritura acceden a la base principal. | `sqlsrv` con `CharacterSet = UTF-8` y `ReturnDatesAsStrings = true`. Las consultas portables devuelven filas asociativas con ambos controladores. |

Fuentes de los dialectos y controladores: [AUTO_INCREMENT de MariaDB](https://mariadb.com/docs/server/reference/data-types/auto_increment), [TINYINT de MariaDB](https://mariadb.com/docs/server/reference/data-types/numeric-data-types/tinyint), [CREATE TRIGGER de MariaDB](https://mariadb.com/docs/server/server-usage/triggers-events/triggers/create-trigger), [IDENTITY_INSERT en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-identity-insert-transact-sql), [índices filtrados en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-index-transact-sql), [CREATE TRIGGER en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/statements/create-trigger-transact-sql) y [conexión de PHP a SQL Server](https://learn.microsoft.com/en-us/sql/connect/php/connecting-to-the-server).

## 5.3 Consultas de negocio en álgebra relacional y SQL

### Convenciones

`σ` selecciona filas, `π` proyecta atributos, `ρ` renombra atributos, `⋈` representa una reunión natural cuando no tiene subíndice y una reunión condicional cuando tiene predicado explícito. `⟕` denota reunión externa izquierda, `γ` agrupa y agrega, `∪` une conjuntos compatibles, `−` expresa diferencia o resta según el contexto, y `τ` ordena. `TOP₅` se usa como operador adicional de límite después del orden. En las proyecciones de la consulta C02, el renombrado deja como atributos comunes solo las claves de reunión. Los operadores de orden pertenecen al álgebra extendida y las pruebas de agregación reproducen el tratamiento SQL de `NULL`. Cuando se indica «SQL común», el mismo texto se ejecutó en ambos motores.

### C01 Catálogo de refacciones de costura industrial

**Enunciado de negocio.** Listar referencia, descripción comercial y precio de los productos de la categoría de refacciones para máquinas de coser industriales.

**Álgebra relacional.**

`π_{id_producto, sku, nombre, precio}(σ_{categoria = 'Refacciones máquinas de coser industriales'}(productos))`

**SQL común.**

```sql
SELECT id_producto, sku, nombre, precio
FROM productos
WHERE categoria = N'Refacciones máquinas de coser industriales'
ORDER BY nombre, id_producto;
```

### C02 Compatibilidad por marca y modelo

**Enunciado de negocio.** Identificar las piezas asociadas a un modelo que tiene marca vinculada. Cada fila corresponde a una pareja pieza–modelo.

**Álgebra relacional.**

`P = ρ_{Id_Pieza←id_producto}(π_{id_producto, sku, nombre}(productos)). C = π_{Id_Pieza, Id_ModeloMaquina}(compatibilidad_pieza_modelo). M = π_{Id_ModeloMaquina, Id_MarcaMaquina, Nombre_Modelo}(modelos_maquina). B = π_{Id_MarcaMaquina, Nombre_Marca}(marcas_maquinas).`

`π_{Id_Pieza, Id_ModeloMaquina, sku, nombre, Nombre_Marca, Nombre_Modelo}(P ⋈ C ⋈ M ⋈ B)`

**SQL común.**

```sql
SELECT p.id_producto, m.Id_ModeloMaquina, p.sku, p.nombre, b.Nombre_Marca, m.Nombre_Modelo
FROM productos p
INNER JOIN compatibilidad_pieza_modelo c ON c.Id_Pieza = p.id_producto
INNER JOIN modelos_maquina m ON m.Id_ModeloMaquina = c.Id_ModeloMaquina
INNER JOIN marcas_maquinas b ON b.Id_MarcaMaquina = m.Id_MarcaMaquina
ORDER BY p.id_producto, b.Nombre_Marca, m.Nombre_Modelo, m.Id_ModeloMaquina;
```

### C03 Reposición de existencias por almacén

**Enunciado de negocio.** Localizar existencias por debajo del mínimo configurado. Mostrar el faltante por registro de inventario; cuando la cantidad o el mínimo es nulo, no se puede evaluar la regla.

**Álgebra relacional.**

`I = σ_{Cantidad_Actual < Stock_Minimo}(inventario_fisico).`

`π_{Id_Inventario, Nombre_Almacen, sku, nombre, Cantidad_Actual, Stock_Minimo, (Stock_Minimo − Cantidad_Actual)→faltante}((I ⋈_{I.Id_Pieza = p.id_producto} productos p) ⋈_{I.Id_Almacen = a.Id_Almacen} almacenes a)`

**SQL común.**

```sql
SELECT i.Id_Inventario, a.Nombre_Almacen, p.sku, p.nombre, i.Cantidad_Actual, i.Stock_Minimo,
       i.Stock_Minimo - i.Cantidad_Actual AS faltante
FROM inventario_fisico i
INNER JOIN productos p ON p.id_producto = i.Id_Pieza
INNER JOIN almacenes a ON a.Id_Almacen = i.Id_Almacen
WHERE i.Cantidad_Actual < i.Stock_Minimo
ORDER BY faltante DESC, i.Id_Inventario;
```

### C04 Cinco productos con mayor volumen vendido

**Enunciado de negocio.** Sumar unidades por producto de pedidos pagados, enviados o entregados (estados 2, 3 y 4). Mostrar hasta cinco productos con al menos cinco unidades. Los empates se ordenan por ID.

**Álgebra relacional.**

`D = detalle_pedidos d ⋈_{d.id_pedido = o.id_pedido} σ_{id_estatus_pedido ∈ {2,3,4}}(pedidos o). V = γ_{id_producto; SUM(cantidad)→unidades}(D).`

`TOP₅(τ_{unidades DESC, id_producto ASC}(π_{id_producto, sku, nombre, unidades}(σ_{unidades ≥ 5}(V) ⋈ π_{id_producto, sku, nombre}(productos))))`

**SQL para MySQL / MariaDB.**

```sql
SELECT p.id_producto, p.sku, p.nombre, SUM(d.cantidad) AS unidades
FROM detalle_pedidos d
INNER JOIN pedidos o ON o.id_pedido = d.id_pedido
INNER JOIN productos p ON p.id_producto = d.id_producto
WHERE o.id_estatus_pedido IN (2, 3, 4)
GROUP BY p.id_producto, p.sku, p.nombre
HAVING SUM(d.cantidad) >= 5
ORDER BY unidades DESC, p.id_producto ASC
LIMIT 5;
```

**T-SQL para SQL Server.**

```sql
SELECT TOP (5) p.id_producto, p.sku, p.nombre, SUM(d.cantidad) AS unidades
FROM detalle_pedidos d
INNER JOIN pedidos o ON o.id_pedido = d.id_pedido
INNER JOIN productos p ON p.id_producto = d.id_producto
WHERE o.id_estatus_pedido IN (2, 3, 4)
GROUP BY p.id_producto, p.sku, p.nombre
HAVING SUM(d.cantidad) >= 5
ORDER BY unidades DESC, p.id_producto ASC;
```

### C05 Pedidos sin factura vinculada

**Enunciado de negocio.** Encontrar pedidos para los que no existe una factura del mismo cliente. La ausencia puede corresponder a una compra sin solicitud de factura.

**Álgebra relacional.**

`O = π_{id_pedido, idCliente}(pedidos). F = ρ_{id_pedido←IdPedido}(π_{IdPedido, idCliente}(σ_{IdPedido IS NOT NULL}(facturas))).`

`π_{id_pedido, idCliente, fecha, total}((O − F) ⋈ π_{id_pedido, idCliente, fecha, total}(pedidos))`

**SQL común.**

```sql
SELECT o.id_pedido, o.idCliente, o.fecha, o.total
FROM pedidos o
WHERE NOT EXISTS (
    SELECT 1
    FROM facturas f
    WHERE f.IdPedido = o.id_pedido AND f.idCliente = o.idCliente
)
ORDER BY o.id_pedido;
```

### C06 Clientes con alguna dirección registrada

**Enunciado de negocio.** Identificar clientes que tienen al menos una dirección registrada, de envío o de facturación. El resultado es un cliente por fila aunque tenga ambos tipos de dirección.

**Álgebra relacional.**

`E = ρ_{idCliente←IdCliente}(π_{IdCliente}(σ_{IdCliente IS NOT NULL}(direcciones_envio))). F = ρ_{idCliente←IdCliente}(π_{IdCliente}(σ_{IdCliente IS NOT NULL}(direcciones_facturacion))).`

`π_{idCliente, RazonSocial_o_Nombre}((E ∪ F) ⋈ π_{idCliente, RazonSocial_o_Nombre}(clientes))`

**SQL común.**

```sql
SELECT c.idCliente, c.RazonSocial_o_Nombre
FROM clientes c
INNER JOIN (
    SELECT IdCliente FROM direcciones_envio WHERE IdCliente IS NOT NULL
    UNION
    SELECT IdCliente FROM direcciones_facturacion WHERE IdCliente IS NOT NULL
) d ON d.IdCliente = c.idCliente
ORDER BY c.idCliente;
```

### C07 Cobros por método de pago

**Enunciado de negocio.** Resumir los registros de pago con método identificado. Distinguir los asociados a una factura y los que tienen IdFactura nulo. SUM omite importes nulos como corresponde a SQL.

**Álgebra relacional.**

`P = pagos_cliente p ⋈_{p.Id_MetodoPago = m.Id_MetodoPago} metodos_pago m.`

`γ_{m.Id_MetodoPago, m.Descripcion; COUNT(*)→pagos, SUM(p.Monto_Pagado)→importe, COUNT(p.IdFactura)→con_factura, (COUNT(*) − COUNT(p.IdFactura))→sin_factura}(P)`

**SQL común.**

```sql
SELECT m.Id_MetodoPago, m.Descripcion, COUNT(*) AS pagos, SUM(p.Monto_Pagado) AS importe,
       COUNT(p.IdFactura) AS con_factura, COUNT(*) - COUNT(p.IdFactura) AS sin_factura
FROM pagos_cliente p
INNER JOIN metodos_pago m ON m.Id_MetodoPago = p.Id_MetodoPago
GROUP BY m.Id_MetodoPago, m.Descripcion
ORDER BY m.Id_MetodoPago;
```

### C08 Guías pendientes de entrega por paquetería

**Enunciado de negocio.** Dar seguimiento a guías de pedidos en preparación, tránsito o reparto (IDs 1, 2 y 3). Conservar la guía en el resultado aunque le falte paquetería.

**Álgebra relacional.**

`G = σ_{IdEstatusEnvio ∈ {1,2,3}}(guias_envio). J = (G ⋈_{G.IdPedido = o.id_pedido ∧ G.idCliente = o.idCliente} pedidos o) ⋈_{G.IdEstatusEnvio = e.IdEstatusEnvio} estatusenvio e.`

`π_{G.Id_Guia, o.id_pedido, G.idCliente, p.Nombre_Empresa, e.Descripcion, G.FechaEntrega_Estimada}(J ⟕_{G.IdPaqueteria = p.IdPaqueteria} paqueterias p)`

**SQL común.**

```sql
SELECT g.Id_Guia, o.id_pedido, g.idCliente, p.Nombre_Empresa, e.Descripcion,
       g.FechaEntrega_Estimada
FROM guias_envio g
INNER JOIN pedidos o ON o.id_pedido = g.IdPedido AND o.idCliente = g.idCliente
INNER JOIN estatusenvio e ON e.IdEstatusEnvio = g.IdEstatusEnvio
LEFT JOIN paqueterias p ON p.IdPaqueteria = g.IdPaqueteria
WHERE g.IdEstatusEnvio IN (1, 2, 3)
ORDER BY g.Id_Guia;
```

### C09 Clientes con compras recurrentes

**Enunciado de negocio.** Contar pedidos pagados, enviados o entregados por cliente y sumar el total registrado de los clientes con al menos dos pedidos de esos estados.

**Álgebra relacional.**

`V = σ_{id_estatus_pedido ∈ {2,3,4}}(pedidos). R = γ_{idCliente; COUNT(*)→pedidos_validos, SUM(total)→importe_total}(V).`

`π_{idCliente, RazonSocial_o_Nombre, pedidos_validos, importe_total}(σ_{pedidos_validos ≥ 2}(R) ⋈ π_{idCliente, RazonSocial_o_Nombre}(clientes))`

**SQL común.**

```sql
SELECT c.idCliente, c.RazonSocial_o_Nombre, COUNT(*) AS pedidos_validos, SUM(o.total) AS importe_total
FROM clientes c
INNER JOIN pedidos o ON o.idCliente = c.idCliente
WHERE o.id_estatus_pedido IN (2, 3, 4)
GROUP BY c.idCliente, c.RazonSocial_o_Nombre
HAVING COUNT(*) >= 2
ORDER BY importe_total DESC, c.idCliente;
```

### C10 Cuentas por pagar vencidas a una fecha de corte

**Enunciado de negocio.** Listar las cuentas de proveedores con saldo positivo y vencimiento anterior al 26 de noviembre de 2026. Se muestra la moneda de la orden, cuando existe, para evitar interpretar saldos de diferentes monedas como equivalentes.

**Álgebra relacional.**

`C = σ_{Saldo_Pendiente > 0 ∧ Fecha_Vencimiento < DATE(2026-11-26)}(cuentas_por_pagar). J = (C ⋈_{C.ID_Proveedor = p.ID_Proveedor} proveedores p) ⟕_{C.ID_Orden = o.ID_Orden} ordenes_compra o.`

`π_{C.ID_CuentaPagar, p.Razon_Social, C.Fecha_Vencimiento, C.Saldo_Pendiente, m.Nombre_Moneda}(J ⟕_{o.ID_Moneda = m.Id_Moneda} monedas m)`

**SQL común.**

```sql
SELECT c.ID_CuentaPagar, p.Razon_Social, c.Fecha_Vencimiento, c.Saldo_Pendiente, m.Nombre_Moneda
FROM cuentas_por_pagar c
INNER JOIN proveedores p ON p.ID_Proveedor = c.ID_Proveedor
LEFT JOIN ordenes_compra o ON o.ID_Orden = c.ID_Orden
LEFT JOIN monedas m ON m.Id_Moneda = o.ID_Moneda
WHERE c.Saldo_Pendiente > 0 AND c.Fecha_Vencimiento < CAST('2026-11-26' AS DATE)
ORDER BY c.Fecha_Vencimiento, c.ID_CuentaPagar;
```

### Resultados observados

Cada consulta se ejecutó con `consulta_portable()` en los dos motores. Se registró únicamente el número de filas para no incluir datos de clientes en el informe. Los conteos describen los datos disponibles en cada base durante la revisión; no constituyen un resultado fijo de la consulta.

| Consulta | Filas de MariaDB | Filas de SQL Server |
| --- | --- | --- |
| C01 | 6 | 5 |
| C02 | 40 | 35 |
| C03 | 7 | 6 |
| C04 | 5 | 5 |
| C05 | 6 | 5 |
| C06 | 21 | 20 |
| C07 | 6 | 6 |
| C08 | 5 | 3 |
| C09 | 2 | 2 |
| C10 | 7 | 7 |

Los dos esquemas aceptaron las diez consultas. Las diferencias de conteo reflejan que la copia de SQL Server y MariaDB no parten del mismo corte de datos. Activar `sqlsrv` para una consulta no actualiza la copia. Para una comparación de resultados fila a fila se necesita importar a un destino de prueba un respaldo generado desde el mismo corte de MariaDB.

## Anexo A. Scripts de creación y carga

| Origen | Contenido y ubicación |
|---|---|
| MariaDB / MySQL | Respaldo vigente desde phpMyAdmin de `refacciones_textilnet`. Al exportarlo, incluir estructura, datos, índices, FK y triggers. Se guarda fuera de la aplicación. |
| SQL Server | `sincronizar_sqlserver.php` genera un archivo T-SQL a partir de la base activa. `includes/exportar_tsql.php` contiene la conversión de tipos, índices, restricciones y triggers. El archivo T-SQL se genera fuera de `htdocs`. |
| Configuración | `config/conexion.php` contiene los nombres predeterminados de las bases, la selección de motor y el auxiliar de consulta. No se incluyen credenciales en el informe. |

La revisión no encontró respaldos `.sql` en la raíz ni en subcarpetas del proyecto. El archivo externo anterior del 17 de noviembre de 2026 contiene solo 53 tablas y no contiene `bitacora_acceso` ni los seis triggers. No se utiliza como respaldo vigente. Para reproducir la entrega, generar un respaldo nuevo mediante los pasos del Anexo C.

## Anexo C. Instalación y demostración del Hot Swap

### C.1 Levantar la aplicación en XAMPP e importar MariaDB

1. Colocar el proyecto en `C:\xampp\htdocs\proyecto_refacciones` y arrancar **Apache** y **MySQL** desde el panel de XAMPP.
2. En la instalación que ya tiene activa la base, abrir `http://localhost/phpmyadmin` y seleccionar `refacciones_textilnet`. En **Exportar**, elegir el formato SQL y la modalidad personalizada. Seleccionar las 54 tablas, estructura y datos, e incluir los triggers. Guardar el respaldo fuera de `htdocs`. Verificar que el archivo contenga `bitacora_acceso` y las seis definiciones de trigger. Los hashes de acceso y demás datos del respaldo se conservan fuera del repositorio.
3. En una instalación nueva de XAMPP, crear en phpMyAdmin la base vacía `refacciones_textilnet` con el juego de caracteres `utf8mb4`. Si ya existe una base de trabajo con datos, no importar encima: usar otra instalación o una base separada para ensayar la carga. Si el respaldo contiene definidores de trigger de la instalación de origen, la cuenta importadora debe tener permisos para crearlos en destino.
4. Dentro de la base de destino, usar **Importar**, seleccionar el respaldo SQL vigente y ejecutar. Confirmar que no haya errores y comprobar estas consultas en la pestaña **SQL**:

```sql
SELECT COUNT(*) AS tablas
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'refacciones_textilnet' AND TABLE_TYPE = 'BASE TABLE';

SELECT COUNT(*) AS restricciones_fk
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'refacciones_textilnet';

SHOW TRIGGERS FROM refacciones_textilnet;
```

Los valores esperados son 54 tablas, 68 FK y seis triggers. La base configurada en `config/conexion.php` debe corresponder al nombre importado. Abrir la tienda en `http://localhost/proyecto_refacciones/` y probar el inicio de sesión con una cuenta válida.

### C.2 Generar e importar la copia en SSMS

1. Abrir SSMS y conectar a la instancia que aloja la copia. La configuración PHP usa por defecto `localhost\SQLEXPRESS`. La verificación local se hizo en `SQLEXPRESS` por memoria compartida con `lpc:.\SQLEXPRESS`. En otro equipo, usar la instancia que realmente muestre SSMS.
2. Desde SSMS, crear una base de destino vacía. Para la primera instalación puede llamarse `RefaccionesTextilNet`. Si esa base ya contiene tablas, conservarla y crear una base de prueba separada, por ejemplo `RefaccionesTextilNet_Prueba`. El script de importación requiere una base existente y vacía; si detecta tablas de usuario, cancela la carga.
3. En PowerShell, configurar el mismo nombre de destino que se eligió y generar el T-SQL. El ejemplo usa Documentos como carpeta privada fuera de `htdocs`:

```powershell
$env:TEXTILNET_SQL_DATABASE = 'RefaccionesTextilNet_Prueba'
$archivo = Join-Path ([Environment]::GetFolderPath('MyDocuments')) ('TextilNet-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.sql')

& 'C:\xampp\php\php.exe' 'C:\xampp\htdocs\proyecto_refacciones\sincronizar_sqlserver.php' "--export=$archivo"
```

4. En SSMS, abrir el archivo indicado por el script. Seleccionar en el desplegable de la consulta la misma base vacía indicada en `TEXTILNET_SQL_DATABASE` y ejecutar. El archivo no selecciona automáticamente la base. Si el nombre no coincide, el propio lote cancela la operación antes de crear las tablas.
5. En la base importada verificar el resultado:

```sql
SELECT DB_NAME() AS base_actual;

SELECT COUNT(*) AS tablas
FROM sys.tables
WHERE is_ms_shipped = 0;

SELECT COUNT(*) AS restricciones_fk
FROM sys.foreign_keys;

SELECT OBJECT_NAME(t.parent_id) AS tabla, t.name AS trigger_auditoria, e.type_desc AS evento
FROM sys.triggers t
INNER JOIN sys.trigger_events e ON e.object_id = t.object_id
WHERE t.parent_class = 1 AND t.is_instead_of_trigger = 0 AND t.is_disabled = 0
ORDER BY t.name;

SELECT COUNT(*) AS fk_deshabilitadas_o_sin_validar
FROM sys.foreign_keys
WHERE is_disabled = 1 OR is_not_trusted = 1;
```

Se esperan 54 tablas, 68 FK, seis triggers de evento `UPDATE` y cero FK deshabilitadas o sin validar. La carga no elimina una base existente. Para un corte nuevo, repetir la exportación y la carga en otro destino vacío.

**Alternativa con PHP.** Al comando de generación se puede añadir `--aplicar` para que PHP genere el archivo y, además, ejecute los lotes directamente en la base de destino. Antes, configurar `TEXTILNET_SQL_SERVER`, verificar que `TEXTILNET_SQL_DATABASE` identifica la base vacía y comprobar que el PHP de consola tiene `sqlsrv` habilitado:

```powershell
& 'C:\xampp\php\php.exe' -m | Select-String '^sqlsrv$'
```

Esta opción usa una transacción en SQL Server y los mismos lotes de la exportación. Importar el archivo en SSMS no requiere la extensión de PHP.

#### Actualización de la copia en SQL Server (reimportación limpia)

1. Generar primero el nuevo archivo `.sql` con `sincronizar_sqlserver.php`, sin `--aplicar`, y con `TEXTILNET_SQL_DATABASE=RefaccionesTextilNet`.
2. En SSMS, confirmar que la instancia y la base corresponden a la **copia secundaria**. Si hay datos de esa copia que deban conservarse, hacer un respaldo antes de continuar. El siguiente bloque desconecta las sesiones, revierte sus transacciones abiertas y elimina la copia anterior. Ejecutarlo fuera de una transacción. `ALTER DATABASE` y `DROP DATABASE` se mantienen en el mismo lote para evitar que otra conexión tome el acceso exclusivo. [Documentación de DROP DATABASE en SQL Server](https://learn.microsoft.com/en-us/sql/t-sql/statements/drop-database-transact-sql).

```sql
USE master;
GO
ALTER DATABASE RefaccionesTextilNet SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE RefaccionesTextilNet;
GO
CREATE DATABASE RefaccionesTextilNet;
GO
```

3. Confirmar que la base nueva esté vacía, abrir el archivo `.sql` recién generado, seleccionar `RefaccionesTextilNet` en SSMS y ejecutarlo. La carga parte de un destino sin objetos, por lo que no intenta duplicar las tablas, índices ni triggers de la copia anterior.

### C.3 Ejecutar y revertir el Hot Swap

1. Mantener ambas bases accesibles y preparar una copia en SQL Server. Para la lectura de auditoría, el proceso de PHP que sirve la aplicación debe cargar `sqlsrv` y poder autenticarse en esa instancia. La configuración sin `TEXTILNET_SQL_USER` utiliza la identidad de Windows del proceso. Si se usa autenticación SQL, proporcionar `TEXTILNET_SQL_USER` y `TEXTILNET_SQL_PASSWORD` al proceso y conservarlas fuera de la documentación.
2. Con `$motor_activo = 'mysql';` en `config/conexion.php`, iniciar sesión como administrador y abrir **Panel → Auditoría y Bitácora** (`panel_admin.php?tab=auditoria`). Debe aparecer **Motor de lectura: MySQL**. Se pueden comprobar las tablas de bitácora, usuarios, pedidos y facturas.
3. Configurar la instancia y base de SQL Server que leerá Apache. `TEXTILNET_SQL_SERVER` y `TEXTILNET_SQL_DATABASE` sustituyen los valores predeterminados si el proceso los recibe. La consola puede tener variables distintas de Apache. Si se cambia el entorno del servicio, reiniciar Apache para aplicar sus variables.
4. Cambiar a `$motor_activo = 'sqlsrv';` en `config/conexion.php` o configurar `TEXTILNET_MOTOR=sqlsrv` para el proceso de Apache. Si existe la variable `TEXTILNET_MOTOR`, tiene prioridad sobre la línea de configuración. El identificador aceptado es `sqlsrv`.
5. Recargar la pestaña de auditoría. Debe aparecer **Motor de lectura: SQL Server** y las tablas deben mostrar los registros del corte secundario. Las vistas del panel conservan el formato porque `consulta_portable($sql_mysql, $parametros, $sql_sqlsrv)` devuelve un arreglo de filas asociativas con ambos motores. El tercer argumento es opcional cuando el SQL es común. En auditoría, `$solo_consultas_portables` permite abrir únicamente la conexión secundaria cuando el motor seleccionado es SQL Server.
6. Volver a `mysql` en la misma configuración que se usó para el cambio y recargar. Verificar **Motor de lectura: MySQL**. Los números pueden diferir entre los dos motores si la copia secundaria se obtuvo en otro corte.

Este Hot Swap intercambia el motor de las lecturas portables del panel al recargar la página. El catálogo público, el inicio de sesión, el checkout y las escrituras administrativas siguen utilizando MariaDB mediante `mysqli`. El proyecto no activa replicación continua ni conmuta automáticamente transacciones de escritura. Si el motor secundario no responde, el panel avisa del fallo; el regreso a MySQL se hace mediante el mismo selector.

### C.4 Verificaciones ante errores de instalación

| Síntoma | Comprobación |
|---|---|
| La exportación no inicia por credenciales sin hash. | Verificar la migración de contraseñas en la base principal. No publicar ni imprimir las contraseñas o hashes para comprobarlo. |
| SSMS indica que el destino debe estar vacío. | Revisar en el desplegable de SSMS el nombre activo y usar una base vacía distinta. El script verifica el nombre y rechaza sobrescribir datos. |
| El panel no puede abrir SQL Server. | Confirmar primero que SSMS abre la instancia y la base. Después verificar que el PHP de Apache cargue `sqlsrv` y que la identidad utilizada por Apache tenga acceso al destino. `php -m` en consola solo verifica ese proceso. |
| Al seleccionar `sqlsrv` sigue apareciendo MySQL. | Revisar si `TEXTILNET_MOTOR` tiene prioridad sobre `$motor_activo` y confirmar que la vista sea **Auditoría y Bitácora**. |
| Hay menos filas en uno de los motores. | Revisar la fecha del corte importado. Cargar un respaldo del mismo corte en un destino vacío para comparar resultados equivalentes. |

La configuración revisada cifra la conexión de SQL Server con `Encrypt = true` y confía en el certificado del servidor mediante `TrustServerCertificate = true`. Es la configuración actual de la práctica local. El texto de ayuda de `sincronizar_sqlserver.php` menciona `TEXTILNET_SQL_TRUST_CERT`, pero `config/conexion.php` no lee esa variable en la versión revisada.
