# Capítulo III. Diseño y normalización de la base de datos

## 3.1 Alcance y fuentes

Refacciones TextilNet emplea una base principal `refacciones_textilnet` en MariaDB 10.4.32 de XAMPP, identificada como MySQL en la aplicación, y una copia `RefaccionesTextilNet` en Microsoft SQL Server 17.0.1000.7. Se consultaron los metadatos de ambas bases. La revisión encontró **54 tablas, 259 columnas, 54 claves primarias y 68 claves foráneas**. Cinco FK son compuestas, por lo que los metadatos contienen 73 pares de columnas de referencia. Las 54 tablas de origen usan InnoDB.

En la carpeta del proyecto no se encontraron archivos `.sql` al recorrerla sin aplicar reglas de exclusión de Git. El respaldo externo `refacciones_textilnet.sql` del 17 de noviembre de 2026 contiene 53 tablas y carece de `bitacora_acceso` y de los seis triggers de auditoría. Sirvió para identificar la versión anterior. Para el diccionario se usaron los metadatos activos de MariaDB y SQL Server, y se revisaron `sincronizar_sqlserver.php`, `includes/exportar_tsql.php` y `config/conexion.php` para comprobar las equivalencias y la configuración.

## 3.2 Arquitectura del modelo relacional

La tabla presenta la asignación funcional de cada entidad. Las relaciones entre módulos se describen a continuación. Cada tabla aparece una vez en la clasificación.

| Módulo | Tablas | Total | Propósito |
| --- | --- | --- | --- |
| Catálogo y productos | `productos`, `marcas_maquinas`, `modelos_maquina`, `tipos_maquinas`, `compatibilidad_pieza_modelo` | 5 | Describe el artículo comercial, clasifica las máquinas y registra qué piezas funcionan en cada modelo. |
| Inventario y almacenes | `almacenes`, `inventario_fisico`, `historial_movimientos_inventario`, `tipos_movimiento_inventario` | 4 | Distingue la existencia disponible del historial de entradas y salidas. La existencia se identifica por pieza y almacén cuando ambos valores están informados. |
| Clientes, direcciones y geografía | `clientes`, `tipos_cliente`, `direcciones_envio`, `direcciones_facturacion`, `paises`, `estados`, `municipios`, `colonias` | 8 | Separa la identidad comercial del cliente de sus domicilios y reutiliza la jerarquía geográfica en ambos tipos de dirección. |
| Ventas y facturación | `pedidos`, `detalle_pedidos`, `facturas`, `guias_envio`, `pagos_cliente`, `estatus_pedidos`, `estatusenvio`, `paqueterias`, `metodos_pago`, `impuestos` | 10 | Encadena pedido, partidas y entrega. La factura es opcional. Los cobros pueden registrarse sin una factura y quedan identificados mediante la referencia de comprobante. |
| Seguridad y auditoría | `usuarios`, `roles`, `bitacora_acceso` | 3 | Separa las cuentas, los perfiles de acceso y los intentos de inicio de sesión. Los campos de auditoría de otras entidades se documentan donde se almacenan. |
| Compras y recepción | `proveedores`, `condiciones_pago`, `ordenes_compra`, `estatus_orden_compra`, `detalle_orden_compra`, `recepciones_mercancia`, `detalle_recepcion`, `motivos_rechazo` | 8 | Representa el aprovisionamiento desde el proveedor hasta la recepción por partida e identifica las causas de rechazo. |
| Finanzas y moneda | `cuentas_por_pagar`, `pagos_proveedor`, `estatus_financiero`, `monedas`, `tipos_cambio` | 5 | Registra obligaciones y abonos a proveedores y separa las cotizaciones de moneda por fecha. |
| Servicio técnico | `equiposcliente`, `ordenesservicio`, `tiposservicio_tecnico`, `estatusservicio`, `refaccionesusadas_servicio`, `tecnicosasignados` | 6 | Organiza la atención de maquinaria por orden, identifica piezas consumidas y asigna empleados. |
| Personal y estado de entidades | `empleados`, `departamentos`, `puestos`, `turnos`, `estatus_entidad` | 5 | Relaciona al personal con puestos, departamentos y turnos. El catálogo de habilitación también se reutiliza en clientes y proveedores. |

### Cardinalidades y reglas de referencia

- Un producto puede ser compatible con cero o muchos modelos y un modelo puede admitir cero o muchas piezas. La PK de `compatibilidad_pieza_modelo` evita repetir una pareja de IDs. Un modelo puede enlazar una marca y un tipo de máquina.
- Un cliente puede tener varias cuentas y varios domicilios de cada tipo. Una dirección referencia una colonia. La colonia pertenece a un municipio, el municipio a un estado y el estado a un país. Estas FK geográficas permiten `NULL`. La aplicación exige seleccionar una colonia al capturar un domicilio.
- Cada pedido exige un usuario y un cliente. La FK compuesta `(id_usuario, idCliente)` de `pedidos` impide registrar el pedido para una pareja distinta de la cuenta y el cliente de `usuarios`. Cada partida identifica un pedido y un producto. La BD permite que un encabezado exista antes de crear sus partidas y el checkout crea ambos dentro de la misma transacción.
- Un pedido tiene cero o una factura cuando su ID está informado en `facturas`, por `uk_factura_pedido`. La guía puede vincularse al pedido y la BD no limita las guías a una por pedido. Las FK compuestas de factura y guía verifican el cliente que corresponde al pedido y al domicilio seleccionado. Cuando la columna que identifica el domicilio o el pedido es nula, esa FK compuesta no exige una fila padre.
- Una factura puede recibir varios pagos. `pagos_cliente.IdFactura` admite `NULL` para compras sin factura. Estos pagos conservan en `Comprobante` la referencia textual al pedido que registra el checkout. El esquema actual no declara una FK directa entre esos pagos y `pedidos`.
- Un almacén puede contener varias piezas y una pieza puede existir en varios almacenes. `uk_pieza_almacen` impide duplicar un par informado. El historial registra pieza, tipo y cantidad; las observaciones pueden incluir el almacén o el pedido, pero no son llaves foráneas hacia esas tablas.
- Una orden de compra admite varias partidas y recepciones. La orden se relaciona con el proveedor y la moneda. Una recepción registra el almacén y sus partidas; una cuenta por pagar puede recibir varios abonos.
- Un equipo puede tener varias órdenes de servicio. Las piezas usadas y el personal asignado se registran por separado para que cada orden admita varios consumos y asignaciones.

### Comprobación de conectividad e integridad

Se representó cada tabla como vértice y cada restricción FK como una arista de la tabla hija a la padre. Para probar la conectividad se ignoró el sentido de las aristas y se recorrieron las tablas a partir de `productos`. Las **54 tablas** quedaron en un solo componente conexo. No hubo vértices de grado cero. Por ejemplo, `puestos → departamentos` conecta con `empleados` y `tecnicosasignados`; esta última tabla llega a `ordenesservicio` y al cliente por `equiposcliente`.

Además, en MariaDB se comprobaron las 68 FK mediante una prueba de ausencia de padre. Para cada restricción se consideraron las filas cuyos componentes de la FK estaban todos informados y se verificó con `NOT EXISTS` que no hubiera referencias sin padre. Las 68 comprobaciones devolvieron cero filas sin correspondencia. En la copia de SQL Server, todas las FK estaban habilitadas y marcadas como confiables en `sys.foreign_keys`. Esta evidencia se refiere a referencias declaradas; una columna nullable sin valor no constituye una referencia inválida.

### Proporción de catálogos planos y referencias jerárquicas

Se hicieron dos conteos a partir de `information_schema.COLUMNS` y `information_schema.KEY_COLUMN_USAGE`. El primero aplica el criterio literal de la guía de Fundamentos de Base de Datos: una tabla con identificador y un único nombre o descripción. El segundo conserva ese requisito y excluye las tablas que reciben una FK **estructural de otra entidad de referencia**, porque encabezan una jerarquía o clasificación. Una FK de uso operativo, por ejemplo, un pedido que elige su estado, no convierte un catálogo plano en jerárquico.

**Catálogos planos independientes (12):**

- `estatusenvio`
- `estatusservicio`
- `estatus_entidad`
- `estatus_financiero`
- `estatus_orden_compra`
- `estatus_pedidos`
- `metodos_pago`
- `motivos_rechazo`
- `paqueterias`
- `tiposservicio_tecnico`
- `tipos_cliente`
- `tipos_movimiento_inventario`

**Entidades de referencia jerárquica:**

| Referencia | FK estructural comprobada | Efecto en el conteo |
| --- | --- | --- |
| `marcas_maquinas → modelos_maquina` | `modelos_maquina.Id_MarcaMaquina → marcas_maquinas.Id_MarcaMaquina` | La marca agrupa modelos. Se excluye del conteo plano. |
| `tipos_maquinas → modelos_maquina` | `modelos_maquina.Id_TipoMaquina → tipos_maquinas.Id_TipoMaquina` | El tipo clasifica los modelos en el mismo nivel de referencia. Se excluye del conteo plano por el mismo criterio aplicado a las marcas. |
| `paises → estados → municipios → colonias` | `estados.id_pais → paises.ID_Pais`, `municipios.id_Estado → estados.Id_estado` y `colonias.Id_Municipio → municipios.Id_municipio` | Sus cuatro tablas ya quedaban fuera de las 14 iniciales. `paises` incluye un código ISO; los otros niveles tienen una FK al nivel superior. |

Las 14 tablas de dos campos se reparten en **12 catálogos planos y 2 referencias estructurales**. `metodos_pago` se cuenta como plano porque su único atributo aparte del identificador es la descripción; el valor más largo observado fue de 18 caracteres.

| Criterio | Conteo sobre 54 tablas | Resultado |
| --- | ---: | ---: |
| Catálogos planos sin referencias jerárquicas entrantes | 12 de 54 | **22.22 %**, menor al 25 % |
| Criterio literal de dos campos, con independencia de su función estructural | 14 de 54 | **25.93 %** |

El resultado inferior al 25 % corresponde a la clasificación funcional. Si se evalúa exclusivamente por número y significado de columnas, se conserva el resultado literal. Los dos conteos usan el mismo esquema de 54 tablas y ninguna entidad queda aislada en el grafo de FK.

## 3.3 Justificación de normalización

Una dependencia funcional `X → Y` expresa que dos filas con el mismo `X` deben tener el mismo `Y` en toda instancia válida del modelo. La 1FN requiere valores atómicos para el dominio elegido y separa los grupos repetitivos. La 2FN elimina dependencias parciales de atributos no primos sobre una parte de una clave candidata compuesta. En 3FN, para cada dependencia no trivial, el determinante debe ser superclave o el atributo determinado debe ser primo. BCNF exige una superclave como determinante de toda dependencia no trivial. El análisis usa las restricciones declaradas y las reglas de negocio explícitas; la coincidencia de valores en una muestra no basta para imponer una dependencia.

### 3.3.1 Productos, marcas, modelos y compatibilidad

1. **1FN.** Un registro comercial hipotético con una lista de modelos compatibles dentro de una celda produciría un grupo repetitivo. El modelo real lo convierte en filas de `compatibilidad_pieza_modelo` con dos IDs atómicos. El nombre de producto sigue siendo texto. Algunos registros históricos incorporan un sufijo descriptivo de marca; las vistas lo separan para su presentación.
2. **2FN.** La clave de compatibilidad es `(Id_Pieza, Id_ModeloMaquina)`. El nombre de la pieza depende únicamente de `Id_Pieza` y el del modelo únicamente de `Id_ModeloMaquina`; por eso se almacenan en `productos` y `modelos_maquina`. Las notas de compatibilidad describen la pareja completa. No se repiten en cada vínculo atributos de la pieza o del modelo.
3. **3FN.** Se elimina la dependencia transitiva `Id_ModeloMaquina → Id_MarcaMaquina → Nombre_Marca` de la ficha de modelo. En `modelos_maquina` se conserva el ID de marca. `marcas_maquinas` almacena el nombre. `tipos_maquinas` separa de la misma manera la descripción del tipo de máquina.
4. **BCNF.** Para las dependencias declaradas de `marcas_maquinas`, `modelos_maquina`, `tipos_maquinas` y la tabla puente, cada determinante analizado es su PK. La descomposición permite reconstruir las compatibilidades por reunión usando las claves de pieza y modelo. Los nombres de marca y de modelo no se consideran claves candidatas, pues carecen de la unicidad correspondiente. En `productos`, `sku` identifica un artículo únicamente cuando tiene valor. La marca obtenida por la tabla puente corresponde a la maquinaria compatible; el modelo no declara un atributo separado de fabricante de la pieza.

### 3.3.2 Geografía y direcciones

1. **1FN.** En lugar de guardar varias direcciones dentro de un cliente, cada domicilio tiene su fila en `direcciones_envio` o `direcciones_facturacion`. `CalleNumero` se trata como un solo dato de domicilio para los usos de la aplicación. `Codigo_Postal` tiene un valor textual por fila de `colonias`.
2. **2FN.** Las tablas de ubicación y los domicilios tienen PK individuales; no hay una parte propia de esas claves que pueda determinar sus atributos. Los índices compuestos de los domicilios incluyen su identificador primario y respaldan FK compuestas; no representan una segunda clave candidata mínima.
3. **3FN.** Si un domicilio repitiera los nombres de municipio, estado y país, aparecería la cadena transitiva `ID de dirección → IdColonia → Id_Municipio → Id_estado → ID_Pais`. El esquema conserva el enlace inmediato en cada nivel y obtiene las descripciones por reunión. Un cambio en el nombre del país se registra una vez en `paises`.
4. **BCNF.** En cada relación geográfica, la dependencia declarada del ID hacia su nombre, padre y atributos propios parte de una superclave. **No existe la tabla `codigos_postales`**: el campo real es `colonias.Codigo_Postal`, sin UQ ni FK propias. No se postuló que el código postal determine una colonia o un municipio, porque el modelo no impone esa regla. Bajo este conjunto de dependencias declaradas, la descomposición geográfica refleja BCNF.

### 3.3.3 Encabezado y partidas de pedidos

1. **1FN.** Un pedido con una lista de piezas, cantidades y precios dentro de una columna se descompone en un encabezado y una fila de `detalle_pedidos` por partida. Cada partida registra una cantidad y un precio unitario.
2. **2FN.** La partida tiene la PK simple `id_detalle`. Los datos que corresponden al encabezado permanecen en `pedidos`; los de la operación de una pieza permanecen en la partida. No hay restricción UQ por `(id_pedido, id_producto)`, por lo que no se asume que sea una clave candidata. El precio unitario histórico pertenece a la operación y no depende del precio vigente de `productos`.
3. **3FN y BCNF.** Si se limita el análisis de partidas a la dependencia declarada `id_detalle → id_pedido, id_producto, cantidad, precio_unitario, subtotal`, el determinante es clave. Al incorporar la regla usual del checkout `(cantidad, precio_unitario) → subtotal`, se identifica una redundancia: el determinante de ese cálculo no es superclave. El importe se conserva físicamente como dato de la partida. El CHECK solo exige que sea no negativo. En la revisión, ningún subtotal de partida difirió de su cálculo. Para obtener BCNF bajo esa regla en un diseño de referencia, se podría proyectar el detalle base sin `subtotal` y reconstruirlo en una consulta como `cantidad × precio_unitario`. No se aplicó esta modificación.
4. **Coherencia de cliente.** En `pedidos`, la FK compuesta y la PK de `usuarios` implican que `id_usuario → idCliente` para las filas válidas actuales. `id_usuario` no es superclave de pedidos. `idCliente` se conserva para que las FK compuestas de factura y guía comprueben la titularidad. Es una redundancia controlada que impide certificar BCNF estricta en el encabezado. En un modelo lógico de referencia, se podría proyectar el cliente por reunión con `usuarios` y revisar cómo se conservaría la titularidad histórica de la operación.

### 3.3.4 Extensión a otras relaciones y límites de la prueba

| Caso del esquema | Dependencia y consecuencia |
|---|---|
| `detalle_orden_compra` y `detalle_recepcion` | Los campos de cantidad, precio pactado y rechazo describen una combinación de documento y pieza. Los datos de orden, recepción y producto están separados. La PK compuesta y las dependencias declaradas por partida satisfacen 2FN, 3FN y BCNF en ese conjunto. |
| `inventario_fisico` y `tipos_cambio` | El ID primario determina los campos. El par pieza–almacén o moneda–fecha funciona como identificador adicional cuando sus dos valores existen. El diseño no supone que un componente aislado determine la existencia o el valor de cambio. |
| Catálogos, personal y seguridad | Los catálogos simples guardan identificador y descripción. En el resto de estas entidades, las descripciones de estados, puesto, departamento, turno y rol se consultan por FK. El correo de `usuarios` es una clave candidata adicional no nula. La bitácora guarda cada intento y su correo observado como dato histórico. |
| `equiposcliente` | Se guardan marca y modelo. Si todo modelo informado tiene una marca y el negocio exige que coincida con la del equipo, se obtiene la dependencia `IdModeloMaquina → IdMarcaMaquina` en esa población. Dos FK independientes no la hacen cumplir. No hubo discrepancias observadas, pero eso no demuestra una restricción del esquema. Un diseño de referencia podría derivar la marca desde el modelo. |
| `guias_envio` y `facturas` | Una dirección informada determina su cliente. Las FK compuestas conservan explícitamente la coincidencia de cliente para el flujo comercial. Para guías con pedido informado, el pedido también determina el cliente sin ser necesariamente una superclave de guías. Estas dependencias explican la redundancia preservada por integridad. |
| Totales de venta y compra | Los encabezados e importes se conservan para el seguimiento de operaciones. El subtotal del encabezado de venta coincidió con la suma de partidas en la revisión. La base no declara una restricción que imponga esa suma entre tablas. La transacción de checkout calcula los importes para las compras creadas por la aplicación. |

### 3.3.5 Desnormalizaciones Controladas Justificadas

| Dato materializado | Justificación y control |
| --- | --- |
| `detalle_pedidos.precio_unitario` | Conserva el precio pactado al comprar. Sustituirlo por el precio vigente de `productos` alteraría el significado de pedidos anteriores. Aunque ambos campos almacenan precios, el primero es un hecho de la partida y depende de `id_detalle`. Por sí solo no rompe la 3FN ni BCNF. |
| `detalle_pedidos.subtotal` y totales de `pedidos` | Se materializan para consultar y conciliar la operación. La aplicación calcula los valores al registrar la compra y guarda encabezado y partidas en la misma transacción. `subtotal` es derivable de la cantidad y del precio de la partida; el CHECK de la tabla por sí solo no comprueba esa igualdad. |
| `idCliente` en `pedidos`, `facturas` y `guias_envio` | Se conserva explícitamente para validar titularidad mediante FK compuestas. Se acepta la redundancia del cliente ya determinado por la cuenta, el pedido o el domicilio cuando se informa la referencia. |
| `creado_por`, `fecha_creacion`, `modificado_por` y `fecha_modificacion` | Guardan el contexto de la operación aunque después cambie el nombre de la cuenta. Son instantáneas de auditoría y no se reconstruyen desde `usuarios`. Los triggers preservan los dos datos de creación y asignan la fecha de la última actualización. `modificado_por` puede cambiar con una nueva operación autorizada. El panel presenta los cuatro campos en modo de solo lectura; el esquema conserva el último cambio y no una versión por cada edición. |

**Cierre técnico.** Las entidades nucleares de referencia y asociación analizadas —las tablas de marcas, modelos, tipos, compatibilidad y la jerarquía geográfica— cumplen estrictamente 3FN y BCNF respecto de las dependencias funcionales documentadas. En ellas, toda dependencia no trivial parte de una superclave. Esa conclusión se aplica a esas relaciones y no se extiende a los encabezados e importes materializados ni a las redundancias comerciales descritas. La separación permite justificar la normalización del núcleo y documentar con precisión las decisiones de persistencia del esquema físico.

## 3.4 Diccionario de datos completo

Los tipos se presentan en el orden **MariaDB / SQL Server**. `PK` identifica la clave primaria; `FK` identifica una clave foránea; `UQ` indica una restricción o índice de unicidad. «Sí» en la columna Nulo indica que el esquema admite `NULL`. Las referencias compuestas se documentan también como tupla al pie de la tabla. Las reglas atribuibles al checkout y al perfil se distinguen de las restricciones SQL. Un guion en la columna Clave indica que el campo no pertenece a una PK, FK o UQ.

### 3.4.1 Catálogo y productos

#### `productos`

Catálogo de refacciones y otros artículos. La compatibilidad se resuelve con la tabla puente.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_producto` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del producto. Generación automática. |
| `sku` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | UQ `sku` | Referencia comercial o SKU. Si existe, es única. |
| `nombre` | `VARCHAR(150)` / `NVARCHAR(150)` | No | — | Nombre comercial. Los datos antiguos pueden incluir un sufijo de marca mostrado por separado en la aplicación. |
| `precio` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | No | — | Precio vigente en el catálogo. |
| `categoria` | `VARCHAR(50)` / `NVARCHAR(50)` | No | — | Categoría comercial almacenada como texto. No existe una FK de categoría. |
| `descripcion` | `TEXT` / `NVARCHAR(MAX)` | No | — | Descripción de la pieza. |
| `imagen` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Nombre del archivo de imagen que usa la tienda. |
| `creado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Autor registrado al crear la fila. El trigger restaura el valor original cuando se actualiza la fila. Predeterminado `'Sistema'`. |
| `fecha_creacion` | `DATETIME` / `DATETIME2(0)` | No | — | Fecha y hora del alta. El trigger conserva el valor original. Predeterminado `current_timestamp()`. |
| `modificado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Autor de la modificación proporcionado por la aplicación. |
| `fecha_modificacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de última modificación. El trigger marca el momento de actualización. |

- UQ `sku` sobre `(sku)`.

#### `marcas_maquinas`

Marcas de maquinaria usadas en compatibilidad y equipos del cliente.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_MarcaMaquina` | `INT(11)` / `INT` | No | PK | Identificador de marca asignado manualmente. |
| `Nombre_Marca` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre de la marca. La BD no impone unicidad por nombre. |

#### `modelos_maquina`

Modelos de maquinaria organizados por marca y tipo.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_ModeloMaquina` | `INT(11)` / `INT` | No | PK | Identificador de modelo asignado manualmente. |
| `Id_MarcaMaquina` | `INT(11)` / `INT` | Sí | FK `modelos_maquina_ibfk_1` → `marcas_maquinas.Id_MarcaMaquina` | Marca fabricante del modelo. |
| `Id_TipoMaquina` | `INT(11)` / `INT` | Sí | FK `modelos_maquina_ibfk_2` → `tipos_maquinas.Id_TipoMaquina` | Clasificación o tipo de máquina. |
| `Nombre_Modelo` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre comercial del modelo. No hay UQ por marca y nombre. |
| `anio_Lanzamiento` | `INT(11)` / `INT` | Sí | — | Año de introducción del modelo. |

#### `tipos_maquinas`

Clasificación de maquinaria usada por los modelos.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_TipoMaquina` | `INT(11)` / `INT` | No | PK | Identificador del tipo de máquina. |
| `Descripcion` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre descriptivo de la clase de máquina. |

#### `compatibilidad_pieza_modelo`

Relación muchos a muchos entre productos y modelos de máquina.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_Pieza` | `INT(11)` / `INT` | No | PK compuesta; FK `compatibilidad_pieza_modelo_ibfk_1` → `productos.id_producto` | Producto que puede utilizarse en el modelo. |
| `Id_ModeloMaquina` | `INT(11)` / `INT` | No | PK compuesta; FK `compatibilidad_pieza_modelo_ibfk_2` → `modelos_maquina.Id_ModeloMaquina` | Modelo con el que es compatible el producto. |
| `Notas_Compatibilidad` | `VARCHAR(200)` / `NVARCHAR(200)` | Sí | — | Observaciones específicas sobre la combinación de producto y modelo. |

### 3.4.2 Inventario y almacenes

#### `almacenes`

Ubicaciones físicas que concentran existencias y reciben mercancía.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_Almacen` | `INT(11)` / `INT` | No | PK | Identificador del almacén. |
| `Nombre_Almacen` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre operativo del almacén. |
| `Id_Municipio` | `INT(11)` / `INT` | Sí | FK `almacenes_ibfk_1` → `municipios.Id_municipio` | Municipio donde se ubica. |

#### `inventario_fisico`

Existencia y umbrales de control de piezas por almacén.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_Inventario` | `INT(11)` / `INT` | No | PK | Identificador de inventario asignado manualmente. |
| `Id_Pieza` | `INT(11)` / `INT` | Sí | UQ `uk_pieza_almacen`; FK `inventario_fisico_ibfk_1` → `productos.id_producto` | Producto almacenado. |
| `Id_Almacen` | `INT(11)` / `INT` | Sí | UQ `uk_pieza_almacen`; FK `inventario_fisico_ibfk_2` → `almacenes.Id_Almacen` | Almacén que contiene el producto. |
| `Cantidad_Actual` | `INT(11)` / `INT` | Sí | — | Unidades disponibles. No pueden ser negativas cuando la comparación es evaluable. Aplica `chk_inv_stock`. |
| `Stock_Minimo` | `INT(11)` / `INT` | Sí | — | Umbral mínimo de referencia para abastecer. Aplica `chk_inv_stock`. |
| `Stock_Maximo` | `INT(11)` / `INT` | Sí | — | Umbral máximo de referencia. El CHECK exige que sea al menos el mínimo cuando ambos están informados. Aplica `chk_inv_stock`. |
| `creado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Autor registrado al crear la fila. El trigger restaura el valor original cuando se actualiza la fila. Predeterminado `'Sistema'`. |
| `fecha_creacion` | `DATETIME` / `DATETIME2(0)` | No | — | Fecha y hora del alta. El trigger conserva el valor original. Predeterminado `current_timestamp()`. |
| `modificado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Autor de la modificación proporcionado por la aplicación. |
| `fecha_modificacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de última modificación. El trigger marca el momento de actualización. |

- UQ `uk_pieza_almacen` sobre `(Id_Pieza, Id_Almacen)`.
- CHECK `chk_inv_stock`: `Stock_Minimo <= Stock_Maximo and Cantidad_Actual >= 0`.

#### `historial_movimientos_inventario`

Bitácora de entradas, salidas y otros movimientos sobre piezas.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_Movimiento` | `INT(11)` / `INT` | No | PK | Folio de movimiento asignado manualmente. |
| `Id_Pieza` | `INT(11)` / `INT` | Sí | FK `historial_movimientos_inventario_ibfk_1` → `productos.id_producto` | Pieza cuya existencia se movió. |
| `Id_TipoMovimiento` | `INT(11)` / `INT` | Sí | FK `historial_movimientos_inventario_ibfk_2` → `tipos_movimiento_inventario.Id_TipoMovimiento` | Clase de movimiento que distingue entradas y salidas. ID 1 es entrada por compra e ID 2 salida por venta. |
| `Cantidad` | `INT(11)` / `INT` | Sí | — | Número de unidades del movimiento. |
| `Fecha_Movimiento` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora del movimiento. |
| `Observaciones` | `VARCHAR(255)` / `NVARCHAR(255)` | Sí | — | Detalle del evento. La aplicación puede anotar el pedido o almacén como texto. |

#### `tipos_movimiento_inventario`

Clasificación de los movimientos documentados en inventario.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_TipoMovimiento` | `INT(11)` / `INT` | No | PK | Identificador del tipo de movimiento. |
| `Descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Descripción del origen o naturaleza del movimiento. |

### 3.4.3 Clientes, direcciones y geografía

#### `clientes`

Perfil comercial y fiscal utilizado para comprar.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `idCliente` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del cliente. Generación automática. |
| `RazonSocial_o_Nombre` | `VARCHAR(150)` / `NVARCHAR(150)` | Sí | — | Nombre de persona o razón social. El checkout exige que tenga contenido. |
| `RFC` | `VARCHAR(20)` / `NVARCHAR(20)` | Sí | UQ `uk_clientes_rfc` | Registro Federal de Contribuyentes. Es opcional y los valores informados no se repiten. |
| `IdTipoCliente` | `INT(11)` / `INT` | Sí | FK `clientes_ibfk_1` → `tipos_cliente.idTipoCliente` | Clasificación comercial. El checkout exige que esté registrada. |
| `IdEstatus` | `INT(11)` / `INT` | Sí | FK `fk_clientes_estatus` → `estatus_entidad.id_estatus_entidad` | Estado del cliente. El flujo de compra exige el estado activo, ID 1. |
| `Limite_Credito` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Límite de crédito asignado. |
| `creado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Autor registrado al crear la fila. El trigger restaura el valor original cuando se actualiza la fila. Predeterminado `'Sistema'`. |
| `fecha_creacion` | `DATETIME` / `DATETIME2(0)` | No | — | Fecha y hora del alta. El trigger conserva el valor original. Predeterminado `current_timestamp()`. |
| `modificado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Autor de la modificación proporcionado por la aplicación. |
| `fecha_modificacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de última modificación. El trigger marca el momento de actualización. |

- UQ `uk_clientes_rfc` sobre `(RFC)`.

#### `tipos_cliente`

Clasificación comercial de clientes.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `idTipoCliente` | `INT(11)` / `INT` | No | PK | Identificador del tipo de cliente. |
| `Descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Descripción de la clasificación. El perfil público ofrece Distribuidor (4) y Particular (5). |

#### `direcciones_envio`

Domicilios de entrega por cliente. El checkout requiere al menos un registro de envío.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdDirecciones_Envio` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK; UQ `uk_direnv_cliente` | Identificador de la dirección de envío. Generación automática. |
| `IdCliente` | `INT(11)` / `INT` | Sí | UQ `uk_direnv_cliente`; FK `direcciones_envio_ibfk_1` → `clientes.idCliente` | Cliente titular del domicilio. |
| `IdColonia` | `INT(11)` / `INT` | Sí | FK `direcciones_envio_ibfk_2` → `colonias.Id_Colonia` | Colonia del domicilio de entrega. |
| `CalleNumero` | `VARCHAR(150)` / `NVARCHAR(150)` | Sí | — | Calle y número de entrega. |
| `Referencias` | `VARCHAR(255)` / `NVARCHAR(255)` | Sí | — | Referencias opcionales para localizar el domicilio. |

- UQ `uk_direnv_cliente` sobre `(IdDirecciones_Envio, IdCliente)`.

#### `direcciones_facturacion`

Domicilios vinculables a una factura cuando el cliente la solicita.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdDireccion_Facturacion` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK; UQ `uk_dirfac_cliente` | Identificador de la dirección fiscal. Generación automática. |
| `IdCliente` | `INT(11)` / `INT` | Sí | UQ `uk_dirfac_cliente`; FK `direcciones_facturacion_ibfk_1` → `clientes.idCliente` | Cliente titular del domicilio. |
| `IdColonia` | `INT(11)` / `INT` | Sí | FK `direcciones_facturacion_ibfk_2` → `colonias.Id_Colonia` | Colonia del domicilio fiscal. |
| `CalleNumero` | `VARCHAR(150)` / `NVARCHAR(150)` | Sí | — | Calle y número de facturación. |

- UQ `uk_dirfac_cliente` sobre `(IdDireccion_Facturacion, IdCliente)`.

#### `paises`

Raíz de la jerarquía geográfica, con código ISO como atributo.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Pais` | `INT(11)` / `INT` | No | PK | Identificador del país. |
| `Nombre_Pais` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre del país. |
| `Codigo_ISO` | `VARCHAR(10)` / `NVARCHAR(10)` | Sí | — | Código ISO almacenado como texto. El esquema no impone formato ni unicidad. |

#### `estados`

Divisiones geográficas que pertenecen a un país.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_estado` | `INT(11)` / `INT` | No | PK | Identificador del estado. |
| `id_pais` | `INT(11)` / `INT` | Sí | FK `estados_ibfk_1` → `paises.ID_Pais` | País al que pertenece. |
| `Nombre_Estado` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre del estado. |

#### `municipios`

Unidades geográficas que pertenecen a un estado.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_municipio` | `INT(11)` / `INT` | No | PK | Identificador del municipio. |
| `id_Estado` | `INT(11)` / `INT` | Sí | FK `municipios_ibfk_1` → `estados.Id_estado` | Estado al que pertenece. |
| `Nombre_municipio` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre del municipio. |

#### `colonias`

Asentamientos, registrados dentro de la jerarquía geográfica. El código postal se guarda en la misma fila.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_Colonia` | `INT(11)` / `INT` | No | PK | Identificador de la colonia. |
| `Id_Municipio` | `INT(11)` / `INT` | Sí | FK `colonias_ibfk_1` → `municipios.Id_municipio` | Municipio al que pertenece. |
| `Nombre_Colonia` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre del asentamiento. |
| `Codigo_Postal` | `VARCHAR(10)` / `NVARCHAR(10)` | Sí | — | Código postal como texto para conservar ceros iniciales. No tiene restricción UQ. |

### 3.4.4 Ventas y facturación

#### `pedidos`

Encabezado de venta con usuario, cliente, estado y totales.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_pedido` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK; UQ `uk_pedido_cliente` | Folio de pedido. Generación automática. |
| `id_usuario` | `INT(11)` / `INT` | No | FK `fk_pedidos_usuario_cliente` → `usuarios.id_usuario` | Cuenta que realiza el pedido. El par usuario–cliente se comprueba mediante una FK compuesta. |
| `idCliente` | `INT(11)` / `INT` | No | UQ `uk_pedido_cliente`; FK `fk_pedidos_usuario_cliente` → `usuarios.idCliente`; FK `pedidos_ibfk_2` → `clientes.idCliente` | Cliente asociado al pedido. |
| `total` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | No | — | Importe total registrado. En el checkout suma mercancía, IVA y envío. |
| `fecha` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de la operación. Predeterminado `current_timestamp()`. |
| `id_estatus_pedido` | `INT(11)` / `INT` | No | FK `fk_pedidos_estatus` → `estatus_pedidos.id_estatus_pedido` | Estado del pedido. El checkout asigna 2 al registrarlo como pagado. Predeterminado `1`. |
| `cantidad` | `INT(11)` / `INT` | No | — | Cantidad total de unidades al momento de la compra. |
| `subtotal` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | No | — | Importe de mercancía antes de IVA y envío. |
| `creado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Autor registrado al crear la fila. El trigger restaura el valor original cuando se actualiza la fila. Predeterminado `'Sistema'`. |
| `fecha_creacion` | `DATETIME` / `DATETIME2(0)` | No | — | Fecha y hora del alta. El trigger conserva el valor original. Predeterminado `current_timestamp()`. |
| `modificado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Autor de la modificación proporcionado por la aplicación. |
| `fecha_modificacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de última modificación. El trigger marca el momento de actualización. |

- UQ `uk_pedido_cliente` sobre `(id_pedido, idCliente)`.
- FK compuesta `fk_pedidos_usuario_cliente`: `pedidos(id_usuario, idCliente)` → `usuarios(id_usuario, idCliente)`.

#### `detalle_pedidos`

Partidas de venta. Conserva el precio de la operación aunque cambie el catálogo.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_detalle` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador de la partida. Generación automática. |
| `id_pedido` | `INT(11)` / `INT` | No | FK `detalle_pedidos_ibfk_1` → `pedidos.id_pedido` | Pedido al que pertenece. |
| `id_producto` | `INT(11)` / `INT` | No | FK `detalle_pedidos_ibfk_2` → `productos.id_producto` | Producto incluido. |
| `cantidad` | `INT(11)` / `INT` | No | — | Unidades pedidas en esa partida. Aplica `chk_detped_cantidad`. |
| `precio_unitario` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | No | — | Precio unitario aplicado a la partida. |
| `subtotal` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | No | — | Importe de la partida. La aplicación calcula cantidad por precio. Aplica `chk_detped_subtotal`. |

- CHECK `chk_detped_cantidad`: `cantidad > 0`.
- CHECK `chk_detped_subtotal`: `subtotal >= 0`.

#### `facturas`

Facturas opcionales asociadas a pedidos. El impuesto y el domicilio referenciado se registran en el documento.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdFactura` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio de factura. Generación automática. |
| `IdPedido` | `INT(11)` / `INT` | Sí | UQ `uk_factura_pedido`; FK `fk_factura_pedido_cliente` → `pedidos.id_pedido` | Pedido asociado. Un pedido informado puede tener como máximo una factura. |
| `idCliente` | `INT(11)` / `INT` | No | FK `fk_factura_dir_cliente` → `direcciones_facturacion.IdCliente`; FK `fk_factura_pedido_cliente` → `pedidos.idCliente` | Cliente de la factura. Las FK compuestas exigen el mismo cliente que en el pedido y en el domicilio fiscal referenciado. |
| `idImpuesto` | `INT(11)` / `INT` | Sí | FK `facturas_ibfk_2` → `impuestos.IdImpuesto` | Impuesto aplicable. |
| `Fecha_Facturacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de facturación. |
| `IdDireccion_Facturacion` | `INT(11)` / `INT` | Sí | FK `fk_factura_dir_cliente` → `direcciones_facturacion.IdDireccion_Facturacion` | Identificador del domicilio fiscal del mismo cliente, si se registra. |
| `SubTotal` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Subtotal que sirve de base para el documento. |
| `IdEstatus` | `INT(11)` / `INT` | Sí | FK `fk_facturas_estatus` → `estatus_financiero.id_estatus_financiero` | Estado financiero de la factura. |
| `creado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Autor registrado al crear la fila. El trigger restaura el valor original cuando se actualiza la fila. Predeterminado `'Sistema'`. |
| `fecha_creacion` | `DATETIME` / `DATETIME2(0)` | No | — | Fecha y hora del alta. El trigger conserva el valor original. Predeterminado `current_timestamp()`. |
| `modificado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Autor de la modificación proporcionado por la aplicación. |
| `fecha_modificacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de última modificación. El trigger marca el momento de actualización. |

- UQ `uk_factura_pedido` sobre `(IdPedido)`.
- FK compuesta `fk_factura_dir_cliente`: `facturas(IdDireccion_Facturacion, idCliente)` → `direcciones_facturacion(IdDireccion_Facturacion, IdCliente)`.
- FK compuesta `fk_factura_pedido_cliente`: `facturas(IdPedido, idCliente)` → `pedidos(id_pedido, idCliente)`.

#### `guias_envio`

Registro logístico de entrega asociado al pedido y a una dirección de envío.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_Guia` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio interno de guía. Generación automática. |
| `IdPedido` | `INT(11)` / `INT` | Sí | FK `fk_guia_pedido_cliente` → `pedidos.id_pedido` | Pedido asociado. |
| `idCliente` | `INT(11)` / `INT` | No | FK `fk_guia_dir_cliente` → `direcciones_envio.IdCliente`; FK `fk_guia_pedido_cliente` → `pedidos.idCliente` | Cliente de la guía, que debe coincidir con los componentes de las FK compuestas cuando se informa la guía para un pedido o domicilio. |
| `IdDirecciones_Envio` | `INT(11)` / `INT` | Sí | FK `fk_guia_dir_cliente` → `direcciones_envio.IdDirecciones_Envio` | Domicilio de entrega. |
| `IdPaqueteria` | `INT(11)` / `INT` | Sí | FK `guias_envio_ibfk_2` → `paqueterias.IdPaqueteria` | Empresa de paquetería. |
| `Numero_Rastreo` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Código de rastreo del transportista si se captura. No equivale al folio interno. |
| `Costo_Envio` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | Sí | — | Costo de envío registrado. |
| `Fecha_Envio` | `DATE` / `DATE` | Sí | — | Fecha efectiva de envío. |
| `FechaEntrega_Estimada` | `DATE` / `DATE` | Sí | — | Fecha prevista de entrega. |
| `IdEstatusEnvio` | `INT(11)` / `INT` | Sí | FK `guias_envio_ibfk_3` → `estatusenvio.IdEstatusEnvio` | Estado de envío. |

- FK compuesta `fk_guia_dir_cliente`: `guias_envio(IdDirecciones_Envio, idCliente)` → `direcciones_envio(IdDirecciones_Envio, IdCliente)`.
- FK compuesta `fk_guia_pedido_cliente`: `guias_envio(IdPedido, idCliente)` → `pedidos(id_pedido, idCliente)`.

#### `pagos_cliente`

Cobros de clientes, con vínculo de factura únicamente si se emitió.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdPago` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio del pago. Generación automática. |
| `IdFactura` | `INT(11)` / `INT` | Sí | FK `pagos_cliente_ibfk_1` → `facturas.IdFactura` | Factura liquidada, si se emitió. Para un pedido sin factura se permite NULL. |
| `FechaPago` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora del pago. |
| `Monto_Pagado` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Monto recibido. |
| `Id_MetodoPago` | `INT(11)` / `INT` | Sí | FK `pagos_cliente_ibfk_2` → `metodos_pago.Id_MetodoPago` | Método utilizado. |
| `Comprobante` | `VARCHAR(200)` / `NVARCHAR(200)` | Sí | — | Referencia textual del pago. El checkout usa el prefijo SIM-PED- seguido del folio del pedido; no es una FK. |

#### `estatus_pedidos`

Estados del ciclo de venta.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_estatus_pedido` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del estado del pedido. Generación automática. |
| `descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | No | — | Descripción del estado. IDs 2, 3 y 4 corresponden a Pagado, Enviado y Entregado. |

#### `estatusenvio`

Estados del seguimiento logístico de guías.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdEstatusEnvio` | `INT(11)` / `INT` | No | PK | Identificador del estado de envío. |
| `Descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Descripción del estado de envío. |

#### `paqueterias`

Empresas que pueden transportar los pedidos.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdPaqueteria` | `INT(11)` / `INT` | No | PK | Identificador de la paquetería. |
| `Nombre_Empresa` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre comercial de la empresa. |

#### `metodos_pago`

Formas de pago compartidas por cobros de clientes y pagos a proveedores.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_MetodoPago` | `INT(11)` / `INT` | No | PK | Identificador del método. |
| `Descripcion` | `VARCHAR(500)` / `NVARCHAR(500)` | Sí | — | Descripción del método de pago. |

#### `impuestos`

Conceptos tributarios y tasas de referencia.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdImpuesto` | `INT(11)` / `INT` | No | PK | Identificador del impuesto. |
| `Nombre_Impuesto` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Nombre del concepto tributario. |
| `Porcentaje` | `DECIMAL(5,2)` / `DECIMAL(5,2)` | Sí | — | Tasa expresada como porcentaje. El ID 1 representa IVA del 16 %. |

### 3.4.5 Seguridad y auditoría

#### `usuarios`

Cuentas de acceso con rol y, cuando corresponde, vínculo al cliente comercial.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_usuario` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK; UQ `uk_usuario_cliente` | Identificador de la cuenta. Generación automática. |
| `nombre` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Nombre de la persona que usa la cuenta. |
| `correo` | `VARCHAR(100)` / `NVARCHAR(100)` | No | UQ `correo` | Correo de acceso, obligatorio y único. |
| `password` | `VARCHAR(255)` / `NVARCHAR(255)` | No | — | Cadena que contiene el hash de la contraseña. La aplicación usa bcrypt. |
| `id_rol` | `INT(11)` / `INT` | No | FK `usuarios_ibfk_1` → `roles.id_rol` | Rol de acceso registrado en el servidor. Predeterminado `2`. |
| `idCliente` | `INT(11)` / `INT` | Sí | UQ `uk_usuario_cliente`; FK `fk_usuarios_cliente` → `clientes.idCliente` | Cliente comercial asociado. Puede ser nulo cuando la cuenta no pertenece a un cliente. |
| `creado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | No | — | Autor registrado al crear la fila. El trigger restaura el valor original cuando se actualiza la fila. Predeterminado `'Sistema'`. |
| `fecha_creacion` | `DATETIME` / `DATETIME2(0)` | No | — | Fecha y hora del alta. El trigger conserva el valor original. Predeterminado `current_timestamp()`. |
| `modificado_por` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Autor de la modificación proporcionado por la aplicación. |
| `fecha_modificacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de última modificación. El trigger marca el momento de actualización. |

- UQ `correo` sobre `(correo)`.
- UQ `uk_usuario_cliente` sobre `(id_usuario, idCliente)`.

#### `roles`

Perfiles de acceso del sistema.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_rol` | `INT(11)` / `INT` | No | PK | Identificador de rol. La aplicación usa 1 para administrador y 2 para cliente. |
| `rol` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Nombre corto del rol. |
| `Descripcion` | `VARCHAR(150)` / `NVARCHAR(150)` | Sí | — | Descripción de las funciones de acceso. |

#### `bitacora_acceso`

Intentos de autenticación. Puede conservar un intento sin usuario identificado o después de eliminar su cuenta.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_bitacora` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio del intento. Generación automática. |
| `id_usuario` | `INT(11)` / `INT` | Sí | FK `fk_bitacora_usuario` → `usuarios.id_usuario` | Cuenta identificada en el intento, cuando se conoce. |
| `correo_intento` | `VARCHAR(150)` / `NVARCHAR(150)` | No | — | Correo presentado al iniciar sesión. |
| `exito` | `TINYINT(1)` / `SMALLINT` | No | — | Resultado usado por la aplicación: 1 permitido y 0 denegado. MariaDB admite el intervalo de TINYINT con signo. SQL Server restringe el rango a −128…127. Predeterminado `0`. |
| `ip_origen` | `VARCHAR(45)` / `NVARCHAR(45)` | No | — | Dirección IP de origen, con espacio para IPv4 o IPv6. |
| `fecha_evento` | `DATETIME` / `DATETIME2(0)` | No | — | Fecha y hora del intento. Predeterminado `current_timestamp()`. |

- `fk_bitacora_usuario` aplica `ON DELETE SET NULL`.

### 3.4.6 Compras y recepción

#### `proveedores`

Empresas que suministran mercancía.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Proveedor` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del proveedor. Generación automática. |
| `Razon_Social` | `VARCHAR(150)` / `NVARCHAR(150)` | Sí | — | Razón social del proveedor. |
| `RFC` | `VARCHAR(20)` / `NVARCHAR(20)` | Sí | — | Registro Federal de Contribuyentes del proveedor. No tiene UQ declarada. |
| `ID_Condicion` | `INT(11)` / `INT` | Sí | FK `proveedores_ibfk_1` → `condiciones_pago.ID_Condicion` | Condición de pago acordada. |
| `ID_Estatus` | `INT(11)` / `INT` | Sí | FK `fk_proveedores_estatus` → `estatus_entidad.id_estatus_entidad` | Estado de habilitación del proveedor. |

#### `condiciones_pago`

Términos comerciales aplicables a proveedores.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Condicion` | `INT(11)` / `INT` | No | PK | Identificador de la condición comercial. |
| `Descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Nombre o descripción de las condiciones pactadas. |
| `Dias_Credito` | `INT(11)` / `INT` | Sí | — | Plazo pactado en días para pagar a crédito. |

#### `ordenes_compra`

Encabezados de compras de mercancía a proveedores.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Orden` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio de la orden de compra. Generación automática. |
| `ID_Proveedor` | `INT(11)` / `INT` | Sí | FK `ordenes_compra_ibfk_1` → `proveedores.ID_Proveedor` | Proveedor al que se solicita la mercancía. |
| `Fecha_Emision` | `DATE` / `DATE` | Sí | — | Fecha de emisión de la orden. |
| `ID_Moneda` | `INT(11)` / `INT` | Sí | FK `ordenes_compra_ibfk_2` → `monedas.Id_Moneda` | Moneda pactada para la orden. |
| `ID_Estatus` | `INT(11)` / `INT` | Sí | FK `fk_oc_estatus` → `estatus_orden_compra.id_estatus_oc` | Estado de la orden. |
| `Total_Orden` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Importe total registrado de la orden. |

#### `estatus_orden_compra`

Estados del ciclo de aprovisionamiento.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_estatus_oc` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del estado de la orden de compra. Generación automática. |
| `descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | No | — | Descripción del estado de la orden de compra. |

#### `detalle_orden_compra`

Partidas solicitadas de una orden de compra.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Orden` | `INT(11)` / `INT` | No | PK compuesta; FK `detalle_orden_compra_ibfk_1` → `ordenes_compra.ID_Orden` | Folio de la orden que contiene la partida. |
| `ID_Pieza` | `INT(11)` / `INT` | No | PK compuesta; FK `detalle_orden_compra_ibfk_2` → `productos.id_producto` | Pieza solicitada. Solo puede aparecer una vez por orden, por la PK compuesta. |
| `Cantidad_Solicitada` | `INT(11)` / `INT` | Sí | — | Unidades de la pieza solicitadas. |
| `Precio_Unitario` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | Sí | — | Precio unitario pactado en esa orden. |

#### `recepciones_mercancia`

Encabezado de recepción de una compra en almacén.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Recepcion` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio de recepción. Generación automática. |
| `ID_Orden` | `INT(11)` / `INT` | Sí | FK `recepciones_mercancia_ibfk_1` → `ordenes_compra.ID_Orden` | Orden de compra a la que corresponde. |
| `Fecha_Recepcion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de llegada de la mercancía. |
| `ID_Almacen` | `INT(11)` / `INT` | Sí | FK `recepciones_mercancia_ibfk_2` → `almacenes.Id_Almacen` | Almacén receptor. |
| `Numero_Remision_Proveedor` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Número de remisión entregado por el proveedor. |

#### `detalle_recepcion`

Partidas desglosadas de una recepción de mercancía.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Recepcion` | `INT(11)` / `INT` | No | PK compuesta; FK `detalle_recepcion_ibfk_1` → `recepciones_mercancia.ID_Recepcion` | Folio de la recepción. |
| `ID_Pieza` | `INT(11)` / `INT` | No | PK compuesta; FK `detalle_recepcion_ibfk_2` → `productos.id_producto` | Pieza recibida. Solo puede aparecer una vez por recepción, por la PK compuesta. |
| `Cantidad_Recibida` | `INT(11)` / `INT` | Sí | — | Unidades recibidas de la pieza. |
| `Cantidad_Rechazada` | `INT(11)` / `INT` | Sí | — | Unidades rechazadas de la recepción. |
| `ID_MotivoRechazo` | `INT(11)` / `INT` | Sí | FK `detalle_recepcion_ibfk_3` → `motivos_rechazo.ID_MotivoRechazo` | Motivo registrado del rechazo. |

#### `motivos_rechazo`

Causas de rechazo que pueden registrarse en recepción.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_MotivoRechazo` | `INT(11)` / `INT` | No | PK | Identificador del motivo. |
| `Descripcion` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Descripción de la causa de rechazo. |

### 3.4.7 Finanzas y moneda

#### `cuentas_por_pagar`

Obligaciones financieras de compras a proveedores.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_CuentaPagar` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador de la obligación. Generación automática. |
| `ID_Proveedor` | `INT(11)` / `INT` | Sí | FK `cuentas_por_pagar_ibfk_1` → `proveedores.ID_Proveedor` | Proveedor acreedor. |
| `ID_Orden` | `INT(11)` / `INT` | Sí | FK `cuentas_por_pagar_ibfk_2` → `ordenes_compra.ID_Orden` | Orden de compra que origina la obligación. |
| `Monto_Total` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Monto original de la obligación. |
| `Saldo_Pendiente` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Importe que queda por liquidar. |
| `Fecha_Vencimiento` | `DATE` / `DATE` | Sí | — | Fecha límite de pago. |
| `ID_Estatus` | `INT(11)` / `INT` | Sí | FK `fk_cxp_estatus` → `estatus_financiero.id_estatus_financiero` | Estado financiero de la obligación. |

#### `pagos_proveedor`

Abonos o liquidaciones aplicadas a obligaciones de proveedor.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `ID_Pago` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio del pago a proveedor. Generación automática. |
| `ID_CuentaPagar` | `INT(11)` / `INT` | Sí | FK `pagos_proveedor_ibfk_1` → `cuentas_por_pagar.ID_CuentaPagar` | Cuenta por pagar a la que se aplica. |
| `Fecha_Pago` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora del pago. |
| `Monto_Pagado` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Importe entregado al proveedor. |
| `ID_MetodoPago` | `INT(11)` / `INT` | Sí | FK `pagos_proveedor_ibfk_2` → `metodos_pago.Id_MetodoPago` | Método utilizado. |
| `Referencia_Pago` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Referencia textual del pago. |

#### `estatus_financiero`

Estados admitidos en facturas y cuentas por pagar.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_estatus_financiero` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del estado financiero. Generación automática. |
| `descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | No | — | Nombre descriptivo del estado. ID 5 corresponde a Pagada. |

#### `monedas`

Unidades monetarias usadas en órdenes y tipos de cambio.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_Moneda` | `INT(11)` / `INT` | No | PK | Identificador de la moneda. |
| `Nombre_Moneda` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Nombre de la unidad monetaria. |
| `Simbolo` | `VARCHAR(5)` / `NVARCHAR(5)` | Sí | — | Signo o símbolo de presentación. |

#### `tipos_cambio`

Valores de conversión clasificados por moneda y fecha.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `Id_TipoCambio` | `INT(11)` / `INT` | No | PK | Identificador del tipo de cambio. |
| `Id_Moneda` | `INT(11)` / `INT` | Sí | UQ `uk_moneda_fecha`; FK `tipos_cambio_ibfk_1` → `monedas.Id_Moneda` | Moneda a la que corresponde la cotización. |
| `Valor_Cambio` | `DECIMAL(10,4)` / `DECIMAL(10,4)` | Sí | — | Factor de conversión almacenado con cuatro decimales. |
| `Fecha_Cambio` | `DATE` / `DATE` | Sí | UQ `uk_moneda_fecha` | Fecha de vigencia de la cotización. |

- UQ `uk_moneda_fecha` sobre `(Id_Moneda, Fecha_Cambio)`.

### 3.4.8 Servicio técnico

#### `equiposcliente`

Máquinas registradas para clientes y utilizadas en el proceso de servicio.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdEquipo` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del equipo. Generación automática. |
| `IdCliente` | `INT(11)` / `INT` | Sí | FK `equiposcliente_ibfk_1` → `clientes.idCliente` | Cliente a quien corresponde el equipo. |
| `IdMarcaMaquina` | `INT(11)` / `INT` | Sí | FK `equiposcliente_ibfk_2` → `marcas_maquinas.Id_MarcaMaquina` | Marca declarada del equipo. Su coherencia con el modelo no se impone mediante una FK compuesta. |
| `IdModeloMaquina` | `INT(11)` / `INT` | Sí | FK `equiposcliente_ibfk_3` → `modelos_maquina.Id_ModeloMaquina` | Modelo de la máquina. |
| `NumeroSerie` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Número de serie, sin restricción UQ en este esquema. |

#### `ordenesservicio`

Órdenes de reparación o mantenimiento de equipos de clientes.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdOrdenServicio` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Folio de la orden de servicio. Generación automática. |
| `IdEquipo` | `INT(11)` / `INT` | Sí | FK `ordenesservicio_ibfk_1` → `equiposcliente.IdEquipo` | Equipo intervenido. |
| `IdTipoServicios` | `INT(11)` / `INT` | Sí | FK `ordenesservicio_ibfk_2` → `tiposservicio_tecnico.IdTipoServicios` | Clase de servicio solicitado. |
| `Fecha_Recepcion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de recepción del equipo. |
| `FechaEntrega_Estimada` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora estimadas de entrega. |
| `IdEstatusServicio` | `INT(11)` / `INT` | Sí | FK `ordenesservicio_ibfk_3` → `estatusservicio.IdEstatusServicio` | Estado de atención de la orden. |
| `FallaReportada` | `VARCHAR(255)` / `NVARCHAR(255)` | Sí | — | Descripción del problema reportado. |
| `Costo_Mano_Obra` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | Sí | — | Costo de la mano de obra. |

#### `tiposservicio_tecnico`

Clasificación del trabajo técnico ofrecido.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdTipoServicios` | `INT(11)` / `INT` | No | PK | Identificador del tipo de servicio. |
| `Descripcion` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Descripción del tipo de trabajo. |

#### `estatusservicio`

Estados de la orden de servicio técnico.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdEstatusServicio` | `INT(11)` / `INT` | No | PK | Identificador del estado de servicio. |
| `Descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Descripción del estado de servicio. |

#### `refaccionesusadas_servicio`

Piezas consumidas durante una orden de servicio técnico.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdUsoRefaccion` | `INT(11)` / `INT` | No | PK | Identificador del registro de consumo. |
| `IdOrdenServicio` | `INT(11)` / `INT` | Sí | FK `refaccionesusadas_servicio_ibfk_1` → `ordenesservicio.IdOrdenServicio` | Orden de servicio atendida. |
| `IdPieza` | `INT(11)` / `INT` | Sí | FK `refaccionesusadas_servicio_ibfk_2` → `productos.id_producto` | Pieza utilizada. |
| `Cantidad` | `INT(11)` / `INT` | Sí | — | Número de piezas empleadas. |
| `subtotal` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | Sí | — | Importe registrado por las piezas utilizadas. |

#### `tecnicosasignados`

Asociación de personal con órdenes de servicio.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdAsignacion` | `INT(11)` / `INT` | No | PK | Identificador de la asignación. |
| `IdOrdenServicio` | `INT(11)` / `INT` | Sí | FK `tecnicosasignados_ibfk_1` → `ordenesservicio.IdOrdenServicio` | Orden de servicio asignada. |
| `IdEmpleado` | `INT(11)` / `INT` | Sí | FK `tecnicosasignados_ibfk_2` → `empleados.IdEmpleado` | Empleado que realizará el trabajo. |
| `FechaAsignacion` | `DATETIME` / `DATETIME2(0)` | Sí | — | Fecha y hora de asignación. |
| `HorasTrabajadas` | `DECIMAL(5,2)` / `DECIMAL(5,2)` | Sí | — | Horas de trabajo registradas. |

### 3.4.9 Personal y estado de entidades

#### `empleados`

Personal de la empresa que puede recibir asignaciones técnicas.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdEmpleado` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del empleado. Generación automática. |
| `Nombres` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombres del empleado. |
| `App` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Apellido paterno. |
| `Apm` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Apellido materno. |
| `RFC` | `VARCHAR(20)` / `NVARCHAR(20)` | Sí | — | Registro Federal de Contribuyentes del empleado. |
| `CURP` | `VARCHAR(20)` / `NVARCHAR(20)` | Sí | — | Clave Única de Registro de Población. |
| `NSS` | `VARCHAR(20)` / `NVARCHAR(20)` | Sí | — | Número de Seguridad Social. |
| `IdPuesto` | `INT(11)` / `INT` | Sí | FK `empleados_ibfk_1` → `puestos.IdPuesto` | Puesto asignado. |
| `IdTurno` | `INT(11)` / `INT` | Sí | FK `empleados_ibfk_2` → `turnos.IdTurno` | Turno asignado. |
| `IdEstatus` | `INT(11)` / `INT` | Sí | FK `fk_empleados_estatus` → `estatus_entidad.id_estatus_entidad` | Estado del empleado. |
| `Fecha_Ingreso` | `DATE` / `DATE` | Sí | — | Fecha de ingreso. |

#### `departamentos`

Unidades organizativas a las que pertenecen los puestos.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdDepartamento` | `INT(11)` / `INT` | No | PK | Identificador del departamento. |
| `Nombre_Departamento` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre del departamento. |
| `PresupuestoMensual` | `DECIMAL(12,2)` / `DECIMAL(12,2)` | Sí | — | Presupuesto mensual asignado. |

#### `puestos`

Puestos de personal asociados a departamentos.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdPuesto` | `INT(11)` / `INT` | No | PK | Identificador del puesto. |
| `IdDepartamento` | `INT(11)` / `INT` | Sí | FK `puestos_ibfk_1` → `departamentos.IdDepartamento` | Departamento al que pertenece. |
| `NombrePuesto` | `VARCHAR(100)` / `NVARCHAR(100)` | Sí | — | Nombre del puesto. |
| `SalarioBase` | `DECIMAL(10,2)` / `DECIMAL(10,2)` | Sí | — | Salario base de referencia. |

#### `turnos`

Horarios asignables a empleados.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `IdTurno` | `INT(11)` / `INT` | No | PK | Identificador del turno. |
| `Descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | Sí | — | Descripción del turno. |
| `Hora_Entrada` | `TIME` / `TIME(0)` | Sí | — | Hora prevista de entrada. |
| `Hora_Salida` | `TIME` / `TIME(0)` | Sí | — | Hora prevista de salida. |

#### `estatus_entidad`

Estados de habilitación compartidos entre clientes, proveedores y empleados.

| Campo | Tipo de Dato (MySQL / SQL Server) | Nulo | Clave (PK/FK/UQ) | Descripción y Regla de Integridad |
| --- | --- | --- | --- | --- |
| `id_estatus_entidad` | `INT(11) AUTO_INCREMENT` / `INT IDENTITY(1,1)` | No | PK | Identificador del estado de entidad. Generación automática. |
| `descripcion` | `VARCHAR(50)` / `NVARCHAR(50)` | No | — | Nombre descriptivo del estado. ID 1 corresponde a Activo. |

## 3.5 Auditoría y conservación de autoría

| Tabla | Nombre del trigger | MariaDB | SQL Server |
| --- | --- | --- | --- |
| `clientes` | `trg_clientes_audit_bu` | `BEFORE UPDATE` | `AFTER UPDATE` |
| `facturas` | `trg_facturas_audit_bu` | `BEFORE UPDATE` | `AFTER UPDATE` |
| `inventario_fisico` | `trg_inventario_audit_bu` | `BEFORE UPDATE` | `AFTER UPDATE` |
| `pedidos` | `trg_pedidos_audit_bu` | `BEFORE UPDATE` | `AFTER UPDATE` |
| `productos` | `trg_productos_audit_bu` | `BEFORE UPDATE` | `AFTER UPDATE` |
| `usuarios` | `trg_usuarios_audit_bu` | `BEFORE UPDATE` | `AFTER UPDATE` |

En MariaDB, los seis triggers son `BEFORE UPDATE` y trabajan por fila. Copian `OLD.creado_por` y `OLD.fecha_creacion` a `NEW` y fijan `NEW.fecha_modificacion` a `CURRENT_TIMESTAMP`. En SQL Server, el exportador crea los mismos objetos por nombre como `AFTER UPDATE`. La versión comprobada reúne `inserted`, `deleted` y la tabla destino por su PK para restaurar la autoría y fecha inicial en todas las filas afectadas, actualiza `fecha_modificacion` con `SYSDATETIME()` y evita recursión. El trigger de SQL Server protege también la correspondencia de filas al rechazar cambios de clave que hagan imposible la reconciliación con `deleted`.

`modificado_por` registra el nombre que proporciona la aplicación para la operación. El trigger fija el momento de modificación y protege los campos de creación. No convierte `modificado_por` en un atributo inmutable. `bitacora_acceso`, por su parte, registra intentos de autenticación y no forma parte de las seis tablas con trigger de actualización.

**Fuentes.** Guía técnica del Proyecto Integrador de V Semestre, secciones 2.1 y 4.2; metadatos `information_schema` de MariaDB y catálogos `sys` de SQL Server; [documentación de CREATE TRIGGER en MariaDB](https://mariadb.com/docs/server/server-usage/triggers-events/triggers/create-trigger) y [documentación de inserted y deleted en SQL Server](https://learn.microsoft.com/en-us/sql/relational-databases/triggers/use-the-inserted-and-deleted-tables).
