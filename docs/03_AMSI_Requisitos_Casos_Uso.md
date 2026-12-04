# Capítulo I. Requisitos y casos de uso de Refacciones TextilNet

## 1.1 Descripción general y alcance

Refacciones TextilNet es una aplicación web para consultar refacciones de maquinaria industrial, comprobar sus compatibilidades y registrar pedidos. El comprador puede buscar por número de referencia o nombre, consultar el catálogo, modificar un carrito y seleccionar su domicilio de entrega. El personal administrador mantiene productos, inventario y empleados, consulta pedidos y revisa los registros de acceso y auditoría.

La aplicación utiliza HTML, CSS y JavaScript en la presentación y PHP 8.2 en el servidor. MariaDB de XAMPP es la base operativa; SQL Server es un destino de copia y un motor alternativo para las lecturas portables del panel. El flujo actual registra un pago simulado y genera folios internos. La factura es opcional, y el folio de guía permite identificar el registro local. La aplicación actual no integra cobro bancario, timbrado fiscal ni rastreo externo de paquetería.

### Actores

| Actor | Identificación | Interacciones |
| --- | --- | --- |
| Visitante | Navegante sin sesión autenticada. | Consulta destacados, categorías y fichas, y busca repuestos. Si intenta abrir el carrito o agregar una pieza, el sistema lo redirige al registro, donde también puede iniciar sesión. |
| Cliente | Cuenta con `usuarios.id_rol = 2`. Para comprar debe corresponder a un cliente activo vinculado. | Conserva el acceso al catálogo y al carrito, administra su perfil y domicilios, confirma pedidos y consulta el comprobante de la compra vigente en sesión. |
| Administrador | Cuenta con `usuarios.id_rol = 1`, verificada en el servidor. | Accede al panel, crea o edita productos y empleados, registra entradas de inventario y consulta la bitácora. En Pedidos consulta partidas, guías, facturas y pagos, incluidos los de demostración. |

El operador de despliegue prepara la copia de SQL Server y configura el motor fuera de la interfaz web. En los casos de uso comerciales se consideran únicamente los tres actores anteriores.

## 1.2 Requisitos funcionales

| ID | Actor | Requisito verificable | Implementación |
| --- | --- | --- | --- |
| RF-01 | Visitante | Registrar un cliente con nombres y apellido paterno obligatorios, apellido materno opcional, correo válido y no repetido, y confirmación de contraseña. Unir los componentes del nombre con espacios simples y crear en una transacción el perfil Particular activo y su cuenta de cliente. | `registro.php`, `clientes`, `usuarios` |
| RF-02 | Visitante, Cliente, Administrador | Autenticar con un inicio de sesión común, verificar el rol en el servidor y dirigir al cliente a Inicio y al administrador al panel. Al cerrar sesión se destruye la sesión PHP. | `login.php`, `logout.php` |
| RF-03 | Visitante, Cliente, Administrador | Mostrar productos destacados en Inicio y permitir consultar el catálogo completo o filtrado por una categoría seleccionada. | `index.php`, `catalogo.php`, `includes/header.php` |
| RF-04 | Visitante, Cliente, Administrador | Buscar repuestos por coincidencia parcial de SKU o nombre y mostrar resultados o un estado sin coincidencias. | `busqueda.php`, `productos.sku`, `productos.nombre` |
| RF-05 | Visitante, Cliente, Administrador | Mostrar en Inicio, Catálogo y ficha el título limpio, referencia, marca y modelos compatibles. Resolver la relación pieza–modelo–marca y recurrir al sufijo histórico cuando falte una marca vinculada. | `detalle_producto.php`, `includes/productos.php`, `includes/producto_datos.php` |
| RF-06 | Cliente | Mostrar el enlace Carrito únicamente a clientes autenticados. Permitirles agregar, actualizar cantidades enteras positivas y retirar productos. Conservar el carrito al pasar al checkout, hasta una compra confirmada o el cierre de sesión. Redirigir al visitante que intenta usarlo a CU-01 con un aviso de una sola visualización. | `detalle_producto.php`, `carrito.php`, `acciones_carrito.php`, `includes/acceso_carrito.php` |
| RF-07 | Cliente | Consultar o guardar nombre o razón social y tipo de cliente en su perfil. El RFC puede quedar vacío y, si se informa, debe ser único. | `perfil.php`, `clientes`, `tipos_cliente` |
| RF-08 | Cliente | Registrar domicilios propios de envío o facturación mediante país, estado, municipio y colonia con código postal. Guardar el ID de colonia seleccionado. | `perfil.php`, `direcciones_envio`, `direcciones_facturacion`, `colonias` |
| RF-09 | Cliente | Exigir perfil comercial básico y una dirección de envío para comprar. Cuando falten, dirigir a Mi perfil y volver automáticamente después de guardar el último requisito faltante. RFC y domicilio fiscal son opcionales. | `checkout.php`, `perfil.php`, `compra_perfil_listo()` |
| RF-10 | Cliente | Mostrar resumen calculado en servidor y permitir seleccionar dirección de envío, paquetería y método de pago, además de dirección fiscal opcional. Validar que las selecciones pertenezcan al cliente o al catálogo respectivo. | `checkout.php`, `checkout_opciones()`, `compra_resumen()` |
| RF-11 | Cliente | Confirmar la venta dentro de una transacción: guardar pedido, partidas, guía, pago simulado y salidas de almacén. Emitir factura solo cuando se proporcionó domicilio fiscal válido. Sin factura, el pago admite `IdFactura = NULL` y conserva la referencia textual del pedido. | `includes/compra.php`, `pedidos`, `detalle_pedidos`, `guias_envio`, `facturas`, `pagos_cliente`, `inventario_fisico` |
| RF-12 | Cliente | Mostrar el comprobante solo después de confirmar la transacción, con folio de pedido, folio interno de seguimiento y factura o «No solicitada». Vaciar el carrito entonces. | `checkout.php`, comprobante guardado en sesión |
| RF-13 | Administrador | Crear y editar productos, seleccionar categoría e imagen y, opcionalmente, asociar un modelo existente o buscar o crear el par marca y modelo por nombre. | `panel_admin.php`, `includes/admin_operaciones.php`, `compatibilidad_pieza_modelo` |
| RF-14 | Administrador | Registrar una entrada positiva por producto y almacén, crear la fila de inventario si hace falta y guardar el movimiento junto al cambio de existencias. | `panel_admin.php`, `admin_entrada()`, `inventario_fisico`, `historial_movimientos_inventario` |
| RF-15 | Administrador | Consultar los intentos de acceso y los campos de auditoría de usuarios, pedidos y facturas desde la pestaña de solo lectura e identificar el motor de lectura activo. | `panel_admin.php?tab=auditoria`, `bitacora_acceso`, `consulta_portable()` |
| RF-16 | Administrador | Consultar pedidos en orden descendente de folio y combinar filtros por folio, estatus del catálogo y rango inclusivo de fechas. La lista presenta cliente, cuenta, unidades, importe en MXN, estatus y folios disponibles de factura y guía. | `panel_admin.php?tab=pedidos`, `admin_listar_pedidos()`, `estatus_pedidos` |
| RF-17 | Administrador | Consultar el detalle de un folio válido, con datos de auditoría, partidas, envío, factura y pago. Si falta factura, mostrar «No solicitada» y localizar el pago de demostración por la referencia interna `SIM-PED-` seguida del folio. | `panel_admin.php?tab=pedidos&ver=34`, `admin_detalle_pedido()`, `pagos_cliente` |
| RF-18 | Administrador | Consultar empleados por ID, registrar altas y editar datos o estatus con token CSRF. Exigir nombres y apellido paterno, y validar puesto, turno y estatus contra sus catálogos. | `panel_admin.php?tab=empleados`, `admin_guardar_empleado()`, `empleados` |

El buscador público filtra por SKU o nombre. La compatibilidad se consulta al abrir la ficha y en las vistas que usan `producto_vinculos()`. El formulario de búsqueda no incorpora un filtro directo por marca o modelo. Agregar un producto que ya está en el carrito reemplaza la cantidad de esa partida con la cantidad enviada.

## 1.3 Requisitos no funcionales

| ID | Atributo | Criterio de aceptación y alcance observado |
| --- | --- | --- |
| RNF-01 | Protección de credenciales | Registrar contraseñas mediante `password_hash(..., PASSWORD_BCRYPT)` y comparar mediante `password_verify()`. bcrypt es un hash unidireccional. En el login, correo inexistente, contraseña incorrecta y cuenta no habilitada deben recibir el mismo texto `Acceso denegado`. El alcance comprobable es el mensaje: el registro público sí reconoce correos repetidos y no hay validación de uniformidad de tiempos de autenticación. |
| RNF-02 | Control de acceso y sesión | Regenerar el ID de sesión al autenticar. Evaluar rol 1 al entrar al panel y rol 2 al entrar al carrito, al ejecutar sus acciones o al entrar a perfil o checkout. Para comprar, volver a validar la relación usuario–cliente y su estado en la BD. El cierre destruye la sesión. |
| RNF-03 | Trazabilidad de acceso | Registrar éxitos y rechazos de autenticación en `bitacora_acceso` con correo intentado, referencia de cuenta cuando exista, IP, resultado y fecha. Si falla el registro al conceder acceso, la aplicación no mantiene una sesión autenticada. Si la BD no puede guardar el rechazo, queda un error en el registro del servidor. |
| RNF-04 | Integridad de auditoría | Exponer `creado_por`, `fecha_creacion`, `modificado_por` y `fecha_modificacion` en modo de solo lectura en el panel. En las seis tablas auditadas, una actualización debe conservar los dos datos de creación. Los triggers actualizan la fecha de modificación y la aplicación registra al nuevo autor, por lo que esos dos datos de última modificación cambian cuando corresponde. |
| RNF-05 | Atomicidad e integridad ante concurrencia | Confirmar las operaciones de venta como unidad ACID en InnoDB. Bloquear filas de existencias, comprobar el saldo y revertir encabezado, partidas, movimientos, guía, factura y pago si falla un paso. La aceptación requiere que dos confirmaciones concurrentes no descuenten más unidades que las disponibles. |
| RNF-06 | Protección CSRF | Validar tokens de sesión en perfil, checkout, panel y actualización de cantidades. Una solicitud inválida no debe escribir datos de esas operaciones. La cobertura actual es parcial: registro, login y alta de partida no muestran la misma comprobación, y retirar una partida todavía usa GET. |
| RNF-07 | Parámetros SQL y manejo de entradas | Los criterios de búsqueda, identificadores y operaciones de escritura deben tratar entradas como datos. Las operaciones centrales usan sentencias preparadas y parámetros. `busqueda.php` aún escapa el texto con `real_escape_string()` y lo interpola en `LIKE`; parametrizar esa vista queda pendiente. Las fichas y las vistas actualizadas escapan datos al producir HTML; el buscador conserva su renderizado anterior. |
| RNF-08 | Portabilidad y disponibilidad de la lectura | El panel de auditoría debe funcionar con las mismas vistas tras alternar manualmente entre `mysql` y `sqlsrv` si el destino está disponible. Verificar la visualización en ambos y que el panel presente un error si el secundario no está accesible. La escritura sigue en MariaDB. No hay conmutación automática ni garantía de sincronización inmediata. |

**Criterio de rendimiento para la validación del proyecto.** Medir por separado el tiempo de respuesta de catálogo y búsqueda, así como el tiempo de confirmación de checkout, con el catálogo de prueba y concurrencia declarada. Anotar equipos, volumen y percentil 95 en la evidencia de pruebas. El código inspeccionado no establece un umbral contractual de latencia ni aporta un resultado reproducible de carga.

## 1.4 Especificación expandida de casos de uso

### CU-01 Registrar una cuenta de cliente

| Elemento | Especificación |
| --- | --- |
| Actor | Visitante. |
| Precondiciones | El registro público está disponible. El visitante cuenta con un correo utilizable y proporciona nombre y contraseña. MySQL está accesible. |
| Flujo principal | 1. El visitante abre `registro.php` y captura nombres, apellido paterno, apellido materno opcional, correo, contraseña y confirmación.<br>2. El servidor valida los campos obligatorios y el correo, comprueba la coincidencia de contraseñas y reúne los componentes del nombre eliminando espacios sobrantes.<br>3. Genera el hash bcrypt y abre una transacción.<br>4. Guarda el nombre completo en el perfil Particular activo y en la cuenta de rol 2 vinculada.<br>5. Confirma los dos registros y comunica que ya puede iniciar sesión. |
| Flujos alternos o excepciones | A1. Entrada inválida o contraseñas distintas: muestra la validación y no crea registros.<br>A2. Correo existente: informa que ya está registrado.<br>E1. Excepción durante las escrituras: revierte la transacción abierta y muestra un error general.<br>Ante un error, el formulario conserva los nombres y apellidos capturados. |
| Postcondiciones | En éxito existen un cliente y una cuenta vinculados. La contraseña almacenada es un hash y el usuario todavía debe iniciar sesión. |
| Trazabilidad | RF-01, RNF-01, RNF-07. |

### CU-02 Autenticar y cerrar sesión

| Elemento | Especificación |
| --- | --- |
| Actor | Visitante al autenticarse. Cliente o Administrador al cerrar sesión. |
| Precondiciones | Existe una cuenta vigente con rol 1 o 2. Si la cuenta tiene cliente asociado, su estado debe ser Activo. El formulario se sirve desde `login.php`. |
| Flujo principal | 1. El usuario presenta correo y contraseña.<br>2. PHP consulta la cuenta por correo y verifica rol, hash y el estado del cliente cuando corresponde.<br>3. Regenera el ID de sesión y coloca los datos de cuenta, rol y cliente en la sesión.<br>4. Registra el acceso con `exito = 1` y dirige al panel o a Inicio según el rol.<br>5. Al elegir cerrar sesión, `logout.php` destruye la sesión y redirige a Inicio. |
| Flujos alternos o excepciones | A1. Correo inexistente, contraseña incorrecta, cliente inactivo o rol inválido: se intenta registrar `exito = 0` y se muestra `Acceso denegado`.<br>E1. Falla al conceder el acceso o guardar su bitácora: la aplicación elimina los datos de autenticación de sesión y registra el incidente del lado del servidor. |
| Postcondiciones | En éxito, existe una sesión con rol determinado por el servidor. El rechazo deja al actor sin autenticación. Después de cerrar sesión no se conservan sus datos de sesión. |
| Trazabilidad | RF-02, RNF-01, RNF-02, RNF-03. |

### CU-03 Buscar un repuesto y revisar compatibilidad

| Elemento | Especificación |
| --- | --- |
| Actor | Visitante, Cliente o Administrador. |
| Precondiciones | El catálogo es consultable. El usuario cuenta con una referencia, parte del nombre o un producto que desea abrir desde Inicio o Catálogo. |
| Flujo principal | 1. El usuario busca en `busqueda.php` por SKU o nombre, o consulta una categoría.<br>2. La vista recupera las coincidencias de `productos`.<br>3. El usuario abre la ficha e identifica el producto por su ID.<br>4. `producto_vinculos()` consulta las relaciones de pieza, modelo y marca.<br>5. La ficha presenta el nombre limpio, SKU, marca, compatibilidades, precio y descripción. |
| Flujos alternos o excepciones | A1. Sin coincidencias: el buscador lo comunica y permite otra búsqueda.<br>A2. Sin marca vinculada: la ficha usa la marca histórica si existe. Si no hay modelos vinculados, omite esa lista.<br>E1. ID de detalle inexistente o inválido: muestra «Producto no encontrado» con estado 404. |
| Postcondiciones | El actor ha consultado el artículo y su posible compatibilidad. La consulta no modifica productos, inventario ni carrito. |
| Trazabilidad | RF-03, RF-04, RF-05, RNF-07. |

### CU-04 Gestionar el carrito

| Elemento | Especificación |
| --- | --- |
| Actor | Cliente. |
| Precondiciones | Sesión autenticada con ID de usuario y rol de cliente (2). Para agregar, el producto existe y la cantidad es un entero positivo. |
| Flujo principal | 1. El actor indica la cantidad y agrega el artículo desde la ficha.<br>2. `acciones_carrito.php` lee los datos del producto y registra la partida en la sesión.<br>3. El carrito muestra partidas, importes estimados y controles para retirar productos o modificar cantidades.<br>4. Al proceder al pago, se verifican el token y las cantidades, se actualiza el carrito y se redirige a checkout. |
| Flujos alternos o excepciones | A1. Si agrega un producto presente, se sustituye la cantidad de esa partida.<br>A2. Si retira una partida, se elimina de la sesión.<br>E1. Cantidad inválida o token de actualización incorrecto: se muestra el error y no se aplican las nuevas cantidades.<br>E2. Si un visitante intenta abrir el carrito o agregar una pieza, el servidor rechaza la operación y redirige con 303 a `registro.php` (CU-01). El registro muestra una sola vez el aviso y ofrece un enlace a CU-02 para quien ya tiene cuenta.<br>E3. Si lo intenta un administrador, vuelve al panel. |
| Postcondiciones | Se conservan en sesión las partidas aceptadas. Aún no existe pedido ni se ha reservado stock. |
| Trazabilidad | RF-06, RF-09, RNF-02, RNF-06, RNF-07. |

### CU-05 Completar perfil y confirmar una compra

| Elemento | Especificación |
| --- | --- |
| Actor | Cliente. |
| Precondiciones | Sesión de rol 2, cuenta vinculada a cliente activo y carrito con productos. Para confirmar, se necesita nombre o razón social, tipo de cliente y al menos un domicilio de envío. |
| Flujo principal | 1. Checkout comprueba los requisitos. Si falta alguno, dirige al perfil y activa la bandera de regreso.<br>2. El cliente guarda datos fiscales básicos o el domicilio de envío. El perfil vuelve a checkout al quedar ambos requisitos cumplidos.<br>3. El cliente revisa los importes, selecciona envío, paquetería y método de pago y decide si solicita factura.<br>4. El servidor valida token, selecciones, resumen y existencias.<br>5. Dentro de la transacción guarda encabezado, partidas, factura condicional, guía, pago y movimientos, y descuenta stock.<br>6. Confirma, vacía el carrito y muestra el comprobante. |
| Flujos alternos o excepciones | A1. Sin domicilio fiscal: no se emite factura. El pago tiene `IdFactura = NULL` y el comprobante muestra «No solicitada».<br>A2. Aún faltan requisitos después de guardar en perfil: permanece en perfil.<br>E1. Cambió el resumen, no hay cantidad suficiente, la dirección no pertenece al cliente o falla una escritura: no se confirma la venta; si se abrió la transacción, se revierte. |
| Postcondiciones | En éxito, los registros de compra y las existencias quedan consistentes. La guía y el pago son registros de la aplicación. En fallo, el carrito no se vacía y no se confirma una venta parcial. |
| Trazabilidad | RF-07 a RF-12, RNF-02, RNF-04 a RNF-07. |

### CU-06 Dar de alta o editar un producto

| Elemento | Especificación |
| --- | --- |
| Actor | Administrador. |
| Precondiciones | Sesión administrativa válida y catálogo de categorías disponible. Al crear un producto se selecciona una imagen existente o se adjunta una permitida; al editar puede mantenerse la actual. |
| Flujo principal | 1. El administrador abre Productos en `panel_admin.php` y captura o edita datos.<br>2. Selecciona categoría e imagen, y opcionalmente elige un modelo o escribe marca y modelo.<br>3. El servidor valida token y datos. Si se usa la captura por nombre, adquiere el bloqueo de catálogo.<br>4. En la transacción, busca o crea marca y modelo, guarda el producto y su vínculo de compatibilidad cuando corresponde.<br>5. Confirma y muestra el producto con su marca resuelta en la lista. |
| Flujos alternos o excepciones | A1. Sin compatibilidad indicada: solo se guarda el producto.<br>A2. Si marca y modelo existen, se usan sus IDs. Si ambos campos por nombre se llenan, tienen prioridad sobre el selector.<br>E1. SKU repetido, par marca/modelo incompleto, imagen inválida o fallo de persistencia: no se confirma el cambio; la transacción revierte si se abrió. |
| Postcondiciones | El producto y el vínculo indicado quedan persistidos de manera coherente. La creación registra `creado_por` y la edición registra `modificado_por`. |
| Trazabilidad | RF-13, RNF-02, RNF-04, RNF-06, RNF-07. |

### CU-07 Consultar pedidos y su detalle

| Elemento | Especificación |
| --- | --- |
| Actor | Administrador. |
| Precondiciones | Sesión administrativa de rol 1 y base operativa disponible. El detalle requiere el folio de un pedido existente. |
| Flujo principal | 1. El administrador abre la pestaña Pedidos y revisa el listado ordenado por folio descendente.<br>2. Aplica filtros por folio, estatus o fechas, o limpia los filtros para recuperar el listado completo.<br>3. Selecciona «Ver detalle». El sistema muestra el resumen, la cuenta del comprador, la auditoría, las partidas, las guías y la facturación.<br>4. Si hay factura, consulta los pagos por su ID. El administrador vuelve al listado conservando los filtros. |
| Flujos alternos o excepciones | A1. Sin factura: muestra «No solicitada» y, si existe, el pago de demostración por la referencia exacta `SIM-PED-` más folio.<br>A2. Sin guía, rastreo o pago registrado: la vista indica el dato pendiente o ausente.<br>E1. Folio inválido o inexistente, fechas fuera de orden o filtros inválidos: muestra un aviso. Un listado sin coincidencias muestra un estado vacío. |
| Postcondiciones | La información del pedido queda disponible para consulta. Se ejecutan únicamente lecturas preparadas. |
| Trazabilidad | RF-16, RF-17, RNF-02 y RNF-07. Figuras 24 y 25. |

### CU-08 Gestionar empleados

| Elemento | Especificación |
| --- | --- |
| Actor | Administrador. |
| Precondiciones | Sesión administrativa de rol 1 y catálogos de puestos, departamentos, turnos y estatus disponibles. El formulario incluye un token CSRF de la sesión. |
| Flujo principal | 1. El administrador abre Empleados y consulta el listado por ID.<br>2. Captura un alta o elige «Editar» para recuperar los datos del empleado.<br>3. Captura nombres, apellido paterno y selecciones de puesto, turno y estatus. Puede completar apellido materno, RFC, CURP, NSS y fecha de ingreso.<br>4. El sistema valida el token, los campos y los catálogos, guarda y vuelve a la ficha de edición con un mensaje de confirmación. |
| Flujos alternos o excepciones | A1. Para desactivar a un empleado, el administrador cambia su estatus a Inactivo desde la edición.<br>E1. Token inválido, campos obligatorios vacíos, fecha o catálogo inválido, o empleado inexistente: muestra un error y rechaza el cambio. |
| Postcondiciones | El empleado queda registrado o actualizado. Un cambio de estatus conserva su ID y sus vínculos con asignaciones de servicio. |
| Trazabilidad | RF-18, RNF-02 y RNF-07. Figura 26. |

## 1.5 Trazabilidad de interfaces y documentación

- Inicio, Catálogo, Búsqueda y Detalle cubren la consulta pública.
- Registro (RF-01, CU-01) y Acceso (RF-02, CU-02) cubren los flujos de identidad. La Figura 27 documenta el formulario de registro con los nombres y apellidos separados.
- Carrito, Mi perfil, Finalizar compra y Comprobante cubren el flujo del cliente.
- Productos (RF-13, CU-06), Inventario (RF-14) y Auditoría y Bitácora (RF-15) conservan sus flujos administrativos.
- Administración de pedidos y Detalle de pedido (RF-16, RF-17 y CU-07) documentan la consulta de ventas en las Figuras 24 y 25.
- Administración de empleados (RF-18 y CU-08) documenta el alta, la edición y el cambio de estatus en la Figura 26.
- Los [diagramas del Capítulo II](04_AMSI_Modelado_UML.md) detallan las interacciones y el despliegue. El [Capítulo II de FBD y sus anexos](02_FBD_Algebra_Relacional_MultiSGBD.md) documentan la instalación y el cambio del motor de lectura.

**Fuentes primarias.** Vistas PHP identificadas en la matriz de requisitos, auxiliares en `includes/`, configuración en `config/conexion.php` y diccionario de datos de Refacciones TextilNet.
