# Capítulo II. Modelado UML de Refacciones TextilNet

## 2.1 Criterios de representación

Los diagramas describen el código PHP y las relaciones de persistencia actualmente implementados. Los participantes de lógica, sesión y hash representan responsabilidades del mismo proceso PHP. Los identificadores RF, RNF y CU remiten al [Capítulo I de AMSI](03_AMSI_Requisitos_Casos_Uso.md). El diagrama de casos de uso y los de arquitectura se representan con `flowchart` de Mermaid. Los flujos de compra y de inventario operan en MySQL de XAMPP; «MySQL» designa aquí la instancia MariaDB del proyecto.

## 2.2 Diagrama general de casos de uso

El límite central contiene las funciones de la aplicación. Las flechas desde los actores representan acceso o participación. Los tres perfiles pueden consultar el catálogo público. El servidor reserva el carrito, el perfil y la confirmación de compra para el rol Cliente, y las operaciones administrativas para el rol Administrador. Si un visitante intenta abrir el carrito o agregar una pieza, se redirige a CU-01 con un aviso y un enlace a CU-02 para quien ya tiene cuenta. El administrador consulta pedidos en CU-07 y gestiona empleados en CU-08.

```mermaid
flowchart LR
    V["Visitante"]
    C["Cliente · rol 2"]
    A["Administrador · rol 1"]
    subgraph Sistema["Refacciones TextilNet"]
        UC1(["CU-01 · Registrar cliente"])
        UC2(["CU-02 · Autenticar y cerrar sesión"])
        UC3(["CU-03 · Consultar catálogo, buscar y revisar compatibilidad"])
        UC4(["CU-04 · Gestionar carrito"])
        UC5(["CU-05 · Completar perfil y confirmar compra"])
        UC6(["CU-06 · Crear o editar producto"])
        UC7(["CU-07 · Consultar pedidos y detalle"])
        UC8(["CU-08 · Gestionar empleados"])
        Datos(["Guardar datos fiscales y domicilios · RF-07 y RF-08"])
        Entrada(["Registrar entrada de inventario · RF-14"])
        Audit(["Consultar auditoría y bitácora · RF-15"])
    end
    V --> UC1
    V --> UC2
    V --> UC3
    C --> UC2
    C --> UC3
    C --> UC4
    C --> UC5
    C --> Datos
    UC5 -.->|Si falta el perfil básico| Datos
    A --> UC2
    A --> UC3
    A --> UC6
    A --> UC7
    A --> UC8
    A --> Entrada
    A --> Audit
```

## 2.3 Diagramas de secuencia

### 2.3.1 Autenticación unificada y bitácora

Corresponde a CU-02 y RNF-01 a RNF-03. `password_verify()` forma parte de PHP 8.2. El acceso se comunica por un mensaje uniforme cuando falla la validación. Un fallo de bitácora durante una autenticación impide que se conceda una sesión válida.

```mermaid
sequenceDiagram
    actor U as Usuario
    participant L as login.php
    participant H as Funciones de hash de PHP
    participant S as Sesión PHP
    participant M as MySQL
    U->>L: Enviar correo y contraseña por POST
    L->>S: Retirar datos previos de autenticación
    L->>M: Consultar usuarios por correo con parámetro
    M-->>L: Cuenta con hash y rol o sin coincidencia
    opt Cuenta encontrada con rol admitido
        L->>H: password_verify con credencial y hash guardado
        H-->>L: Contraseña válida o inválida
        opt Contraseña válida y cliente vinculado
            L->>M: Consultar estado de clientes
            M-->>L: Activo o no habilitado
        end
    end
    alt Autenticación válida
        L->>S: Regenerar ID y guardar cuenta, rol y cliente
        L->>M: Guardar bitacora_acceso con exito igual a 1
        alt Registro de acceso aceptado
            L-->>U: Redirigir a panel_admin.php o index.php según el rol
        else Fallo de persistencia
            L->>S: Retirar datos de autenticación
            L->>M: Intentar registrar el rechazo
            L-->>U: Mostrar Acceso denegado
        end
    else Credenciales o estado no válidos
        L->>M: Registrar bitacora_acceso con exito igual a 0
        Note over L,M: El ID de usuario admite NULL si no se identificó la cuenta
        L-->>U: Mostrar Acceso denegado
    end
```

### 2.3.2 Búsqueda por referencia y consulta de compatibilidad

Corresponde a CU-03. La primera consulta busca por SKU o nombre. La compatibilidad se obtiene en la ficha mediante la relación entre producto, tabla puente, modelo y marca. El buscador actual no filtra directamente por marca o modelo.

```mermaid
sequenceDiagram
    actor V as Navegante
    participant B as busqueda.php
    participant D as detalle_producto.php
    participant P as includes/productos.php
    participant M as MySQL
    V->>B: Buscar por parte del SKU o del nombre
    B->>M: Buscar en productos por coincidencia LIKE
    M-->>B: Productos coincidentes o lista vacía
    alt Hay coincidencias
        B-->>V: Mostrar resultados con enlace a ficha
        V->>D: Abrir ficha por id_producto
        D->>M: Consultar producto con ID parametrizado
        M-->>D: Datos del producto
        alt Producto disponible
            D->>P: Solicitar vínculos y resolver ficha
            P->>M: Reunir compatibilidad, modelos y marcas
            M-->>P: Modelos y marcas vinculados
            P-->>D: Nombre limpio, marca resuelta y compatibilidades
            D-->>V: Mostrar referencia, marca y modelos disponibles
        else ID no válido o producto inexistente
            D-->>V: Producto no encontrado con estado 404
        end
    else Sin coincidencias
        B-->>V: Mostrar aviso y permitir nueva búsqueda
    end
```

### 2.3.3 Checkout transaccional con existencias y auditoría

Corresponde a CU-05 y RNF-05. El descuento actualiza `inventario_fisico` en MariaDB. El trigger `trg_inventario_audit_bu` es `BEFORE UPDATE` y se ejecuta dentro de la misma transacción. `modificado_por` lo asigna el PHP; el trigger conserva los datos de creación y fija la fecha de modificación.

```mermaid
sequenceDiagram
    actor C as Cliente
    participant K as checkout.php
    participant P as perfil.php
    participant O as includes/compra.php
    participant M as MySQL InnoDB
    participant T as trg_inventario_audit_bu
    participant S as Sesión PHP
    C->>K: Abrir checkout con carrito y rol de cliente
    K->>M: Verificar cuenta activa, datos básicos y dirección de envío
    opt Perfil incompleto
        K->>S: Activar bandera de regreso
        K-->>C: Redirigir a Mi perfil
        C->>P: Guardar datos básicos o domicilio de envío
        P->>M: Guardar y comprobar requisitos
        P-->>C: Redirigir a checkout al completar requisitos
        C->>K: Retomar compra
    end
    K-->>C: Mostrar resumen y opciones de entrega y pago
    C->>K: Confirmar con factura opcional
    K->>O: Enviar selecciones validadas y resumen
    O->>M: Bloquear folios de inventario y abrir transacción
    O->>M: Revalidar perfil y consultar stock por almacén con FOR UPDATE
    alt Confirmación válida con stock suficiente
        O->>M: Insertar pedido y partidas
        opt Dirección fiscal válida seleccionada
            O->>M: Insertar factura del mismo cliente y pedido
        end
        O->>M: Insertar guía y pago con factura nullable
        loop Cada salida de almacén
            O->>M: Descontar existencias y registrar modificado_por
            M->>T: Ejecutar BEFORE UPDATE
            T-->>M: Conservar autor y fecha de creación y fijar fecha de modificación
            O->>M: Insertar movimiento de salida
        end
        alt Escrituras aceptadas
            O->>M: COMMIT y liberar bloqueo
            O-->>K: Devolver folios y total confirmado
            K->>S: Guardar comprobante y vaciar carrito
            K-->>C: Mostrar Compra confirmada
        else Falla una escritura o la confirmación
            O->>M: ROLLBACK y liberar bloqueo
            K-->>C: Informar el problema y conservar carrito
        end
    else Stock insuficiente o validación transaccional fallida
        O->>M: ROLLBACK y liberar bloqueo
        K-->>C: Mostrar error sin confirmar pedido
    end
```

### 2.3.4 Alta de producto y resolución de marca y modelo

Corresponde a CU-06. Los catálogos usan IDs manuales. El auxiliar protege la búsqueda y asignación de folios con un bloqueo cuando se capturan nombres. Las escrituras del producto y el vínculo se confirman conjuntamente.

```mermaid
sequenceDiagram
    actor A as Administrador
    participant P as panel_admin.php
    participant O as includes/admin_operaciones.php
    participant M as MySQL
    A->>P: Abrir Productos con rol 1
    P-->>A: Mostrar formulario y modelos existentes
    A->>P: Enviar datos, imagen y compatibilidad opcional
    P->>P: Verificar sesión y token CSRF
    P->>O: admin_guardar_producto
    O->>O: Validar SKU, categoría, imagen y campos de compatibilidad
    opt Se capturaron marca y modelo por nombre
        O->>M: Adquirir bloqueo del catálogo
    end
    O->>M: Abrir transacción
    alt Captura por nombre
        O->>M: Buscar marca por Nombre_Marca
        opt Marca inexistente
            O->>M: Asignar ID e insertar en marcas_maquinas
        end
        O->>M: Buscar modelo por nombre y marca
        opt Modelo inexistente para esa marca
            O->>M: Asignar ID e insertar en modelos_maquina
        end
    else Selección desde el catálogo o compatibilidad vacía
        O->>O: Usar el ID validado si se seleccionó modelo
    end
    O->>M: Insertar producto con nombre limpio y creado_por
    opt Modelo indicado
        O->>M: Vincular pieza y modelo sin duplicar la pareja
    end
    alt Operación exitosa
        O->>M: COMMIT y liberar bloqueo si se adquirió
        O-->>P: Devolver ID del producto
        P-->>A: Mostrar producto guardado
    else Error de persistencia
        O->>M: ROLLBACK y liberar bloqueo si se adquirió
        P-->>A: Mostrar error de guardado
    end
```

### 2.3.5 Conmutación de las lecturas del panel entre motores

Corresponde a RF-15 y RNF-08. El operador establece `TEXTILNET_MOTOR` o el valor predeterminado en `config/conexion.php`. Los datos en SQL Server son los de una copia preparada previamente. El administrador comprueba el resultado recargando la auditoría; no existe selector web de motor.

```mermaid
sequenceDiagram
    actor O as Operador de despliegue
    actor A as Administrador
    participant P as Panel de auditoría
    participant X as config/conexion.php
    participant M as MariaDB de XAMPP
    participant S as SQL Server
    O->>X: Configurar mysql para las lecturas portables
    A->>P: Abrir Auditoría y Bitácora
    P->>X: Ejecutar consulta_portable
    X->>M: Consultar con mysqli
    M-->>X: Resultados de la base operativa
    X-->>P: Filas asociativas
    P-->>A: Mostrar motor MySQL y registros
    O->>X: Configurar sqlsrv y la base secundaria
    A->>P: Recargar auditoría
    P->>X: Ejecutar la misma consulta portable
    X->>S: Conectar mediante sqlsrv y solicitar filas
    alt Copia accesible
        S-->>X: Resultados del corte secundario
        X-->>P: Filas con la misma forma
        P-->>A: Mostrar motor SQL Server y registros
    else Motor no accesible
        X-->>P: Devolver error de conexión o consulta
        P-->>A: Mostrar aviso de SQL Server
    end
    O->>X: Restablecer mysql cuando corresponda
    Note over X,M: Las escrituras operativas permanecen en MySQL durante la demostración
```

## 2.4 Diagrama de clases de seguridad y auditoría

Representa entidades del dominio y su correspondencia con tablas. El proyecto está escrito en PHP principalmente procedimental; estas clases son un modelo de análisis y no clases PHP adicionales. `Permiso` es una regla conceptual asociada a un rol y una operación. El esquema no tiene una tabla `permisos`. Las autorizaciones se implementan con validaciones de rol en las rutas.

```mermaid
classDiagram
    direction LR
    class Usuario {
        +int id_usuario
        +string nombre
        +string correo
        +string password
        +int id_rol
        +int idCliente
    }
    class Rol {
        +int id_rol
        +string rol
        +string Descripcion
    }
    class Permiso {
        +string codigo
        +string operacion
        +permite(rol)
    }
    class BitacoraAcceso {
        +int id_bitacora
        +int id_usuario
        +string correo_intento
        +int exito
        +string ip_origen
        +datetime fecha_evento
    }
    class EntidadAuditada {
        <<abstract>>
        +string creado_por
        +datetime fecha_creacion
        +string modificado_por
        +datetime fecha_modificacion
    }
    class Cliente {
        +int idCliente
        +string RazonSocial_o_Nombre
        +int IdEstatus
    }
    class Producto {
        +int id_producto
        +string sku
        +string nombre
    }
    class InventarioFisico {
        +int Id_Inventario
        +int Id_Pieza
        +int Id_Almacen
        +int Cantidad_Actual
    }
    class Pedido {
        +int id_pedido
        +int id_usuario
        +int idCliente
    }
    class Factura {
        +int IdFactura
        +int IdPedido
        +int idCliente
    }
    Rol "1" -- "0..*" Usuario : asigna rol
    Rol ..> Permiso : determina operaciones
    Usuario "0..1" -- "0..*" BitacoraAcceso : identifica intento
    Cliente "0..1" -- "0..*" Usuario : vincula cuenta
    Usuario "1" -- "0..*" Pedido : registra
    Cliente "1" -- "0..*" Pedido : es titular
    Producto "0..1" -- "0..*" InventarioFisico : tiene existencias
    Pedido "0..1" -- "0..1" Factura : se factura opcionalmente
    EntidadAuditada <|-- Usuario
    EntidadAuditada <|-- Cliente
    EntidadAuditada <|-- Producto
    EntidadAuditada <|-- InventarioFisico
    EntidadAuditada <|-- Pedido
    EntidadAuditada <|-- Factura
```

`Usuario` se corresponde con `usuarios` y `BitacoraAcceso` con `bitacora_acceso`. El ID de la cuenta en bitácora puede ser nulo. `EntidadAuditada` agrupa los cuatro campos de las seis tablas provistas de trigger. El panel de auditoría presenta los campos de usuarios, pedidos y facturas, así como los eventos de acceso.

## 2.5 Diagrama de componentes

La capa de presentación contiene controles y vistas de la tienda. Las rutas y auxiliares PHP aplican las reglas de operación. `config/conexion.php` expone la conexión operativa y el adaptador de lectura portable. La copia se carga mediante el exportador independiente.

```mermaid
flowchart TB
    subgraph Pres["Presentación"]
        Web["Tienda y navegación"]
        Perfil["Carrito, Mi perfil y checkout"]
        Panel["Panel de productos, inventario y auditoría"]
    end
    subgraph Logica["Lógica PHP 8.2"]
        Auth["login.php, registro.php y logout.php"]
        Productos["includes/productos.php"]
        Compras["includes/compra.php y acciones_carrito.php"]
        Admin["includes/admin_operaciones.php"]
        Audit["panel_admin.php · lecturas de auditoría"]
        Copia["sincronizar_sqlserver.php e includes/exportar_tsql.php"]
    end
    subgraph Adapt["Abstracción de acceso"]
        Cfg["config/conexion.php"]
        My["mysqli · acceso operativo"]
        Portable["consulta_portable · lectura de auditoría"]
        Sql["sqlsrv · acceso secundario"]
    end
    subgraph Data["Persistencia en dos motores"]
        M["MariaDB/MySQL · base principal"]
        S["SQL Server · copia importada"]
    end
    Web --> Auth
    Web --> Productos
    Perfil --> Compras
    Panel --> Admin
    Panel --> Audit
    Auth --> Cfg
    Productos --> Cfg
    Compras --> Cfg
    Admin --> Cfg
    Cfg --> My
    Audit --> Portable
    Portable --> Cfg
    Portable -->|mysql| My
    Portable -->|sqlsrv| Sql
    My --> M
    Sql --> S
    Copia -->|Lee origen| My
    Copia -->|Genera T-SQL para SSMS o aplica con sqlsrv| S
```

### 2.5.1 Diagrama de paquetes

Las dependencias reúnen las vistas, los auxiliares de negocio, los adaptadores de datos y la configuración del proyecto.

```mermaid
flowchart LR
    subgraph PRE["Presentación"]
        P["Vistas PHP y assets/css"]
    end
    subgraph LOG["Lógica de Negocio"]
        N["includes/compra.php · admin_operaciones.php · productos.php"]
    end
    subgraph DATA["Acceso a Datos"]
        D["mysqli · consulta_portable · sqlsrv"]
    end
    subgraph CONF["Configuración"]
        C["config/conexion.php"]
    end
    P --> N
    N --> D
    D --> C
```

## 2.6 Diagrama de despliegue cliente-servidor

El acceso de demostración es HTTP sobre IPv4 entre el navegador y Apache. En la instalación local, el navegador y el servidor pueden ejecutarse en el mismo equipo mediante `localhost`. SQL Server es un servicio separado de XAMPP y se representa en el mismo equipo de práctica, con una conexión de base de datos desde PHP cuando se selecciona el secundario.

```mermaid
flowchart LR
    subgraph Clientes["Dispositivos cliente"]
        L["Laptop · navegador web"]
        T["Móvil · navegador web"]
    end
    subgraph Host["Equipo servidor de práctica"]
        subgraph XAMPP["XAMPP"]
            Apache["Apache · aplicación Refacciones TextilNet"]
            PHP["Intérprete PHP 8.2 · sesiones"]
            M["MariaDB/MySQL · refacciones_textilnet"]
        end
        S["Servicio SQL Server · RefaccionesTextilNet"]
        SSMS["SSMS · instalación y verificación de copia"]
    end
    L -->|HTTP sobre IPv4| Apache
    T -->|HTTP sobre IPv4| Apache
    Apache --> PHP
    PHP -->|mysqli · operación principal| M
    PHP -->|sqlsrv · lectura secundaria| S
    SSMS -->|Conexión local de administración| S
```

**Fuentes primarias.** Código de las rutas y auxiliares identificados en los diagramas, `config/conexion.php`, [requisitos y casos de uso](03_AMSI_Requisitos_Casos_Uso.md), [diccionario FBD](01_FBD_Diseno_Diccionario_Normalizacion.md) y [manual de instalación y Hot Swap](02_FBD_Algebra_Relacional_MultiSGBD.md).

## 2.7 Capturas de las interfaces de usuario

Las capturas corresponden al prototipo funcional desplegado en el entorno local de Refacciones TextilNet. Las Figuras 11 a 23 conservan la evidencia del prototipo anterior a esta ampliación. Las Figuras 24 a 27 documentan las vistas nuevas o actualizadas. Los identificadores personales y los datos de contacto y entrega se reservaron en las capturas administrativas nuevas. Las imágenes se incluyen en la entrega de Word.

| Vista | Ruta y referencia | Actor |
| --- | --- | --- |
| Inicio | `index.php` · Figura 11 | Visitante |
| Catálogo | `catalogo.php` · Figura 12 | Visitante |
| Búsqueda por referencia | `busqueda.php?sku=AP30E` · Figura 13 | Visitante |
| Ficha de producto | `detalle_producto.php?id=1` · Figura 14 | Visitante |
| Registro | `registro.php` · Figura 15 | Visitante |
| Inicio de sesión | `login.php` · Figura 16 | Visitante |
| Carrito | `carrito.php` · Figura 17 | Cliente |
| Mi perfil | `perfil.php` · Figura 18 | Cliente |
| Finalizar compra | `checkout.php` · Figura 19 | Cliente |
| Comprobante | `checkout.php?confirmado=1` · Figura 20 | Cliente |
| Administración de productos | `panel_admin.php?tab=productos` · Figura 21 | Administrador |
| Administración de inventario | `panel_admin.php?tab=inventario` · Figura 22 | Administrador |
| Auditoría y bitácora | `panel_admin.php?tab=auditoria` · Figura 23 | Administrador |
| Administración de pedidos | `panel_admin.php?tab=pedidos` · Figura 24 | Administrador |
| Detalle de pedido | `panel_admin.php?tab=pedidos&ver=34` · Figura 25 | Administrador |
| Administración de empleados | `panel_admin.php?tab=empleados` · Figura 26 | Administrador |
| Registro actualizado | `registro.php` · Figura 27 | Visitante |
