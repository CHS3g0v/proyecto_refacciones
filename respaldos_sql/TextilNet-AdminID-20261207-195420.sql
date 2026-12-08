-- Refacciones TextilNet. Selecciona en SSMS la base vacía configurada.

-- Incluye datos y hashes de acceso. Mantén este archivo fuera del sitio web y del repositorio.

SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRANSACTION;

SET NOCOUNT ON; SET ANSI_NULLS ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON;
         SET CONCAT_NULL_YIELDS_NULL ON; SET QUOTED_IDENTIFIER ON; SET NUMERIC_ROUNDABORT OFF;
IF DB_NAME() <> N'RefaccionesTextilNet' THROW 51000, 'Selecciona la base de destino configurada para TextilNet.', 1;
DECLARE @resultado int;
         EXEC @resultado = sys.sp_getapplock @Resource = N'TextilNet.Importacion', @LockMode = 'Exclusive',
              @LockOwner = 'Transaction', @LockTimeout = 5000;
         IF @resultado < 0 THROW 51001, 'Ya hay una importacion en curso.', 1;
         IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
             THROW 51002, 'La base de destino debe estar vacia. No se sobreescriben datos.', 1;
CREATE TABLE [dbo].[almacenes] (
    [Id_Almacen] int NOT NULL,
    [Nombre_Almacen] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Id_Municipio] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_Almacen])
);
CREATE INDEX [fk_aud_c_almacenes] ON [dbo].[almacenes] ([creado_por]);
CREATE INDEX [fk_aud_m_almacenes] ON [dbo].[almacenes] ([modificado_por]);
CREATE INDEX [Id_Municipio] ON [dbo].[almacenes] ([Id_Municipio]);
CREATE TABLE [dbo].[bitacora_acceso] (
    [id_bitacora] int IDENTITY(1,1) NOT NULL,
    [id_usuario] int NULL,
    [correo_intento] nvarchar(150) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [exito] smallint NOT NULL DEFAULT 0 CHECK ([exito] BETWEEN -128 AND 127),
    [ip_origen] nvarchar(45) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [fecha_evento] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_bitacora])
);
CREATE INDEX [fk_aud_c_bitacora_acceso] ON [dbo].[bitacora_acceso] ([creado_por]);
CREATE INDEX [fk_aud_m_bitacora_acceso] ON [dbo].[bitacora_acceso] ([modificado_por]);
CREATE INDEX [fk_bitacora_usuario] ON [dbo].[bitacora_acceso] ([id_usuario]);
CREATE TABLE [dbo].[clientes] (
    [idCliente] int IDENTITY(1,1) NOT NULL,
    [RazonSocial_o_Nombre] nvarchar(150) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [RFC] nvarchar(20) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [IdTipoCliente] int NULL,
    [IdEstatus] int NULL,
    [Limite_Credito] decimal(12,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([idCliente])
);
CREATE INDEX [fk_aud_c_clientes] ON [dbo].[clientes] ([creado_por]);
CREATE INDEX [fk_aud_m_clientes] ON [dbo].[clientes] ([modificado_por]);
CREATE INDEX [fk_clientes_estatus] ON [dbo].[clientes] ([IdEstatus]);
CREATE INDEX [IdTipoCliente] ON [dbo].[clientes] ([IdTipoCliente]);
CREATE UNIQUE INDEX [uk_clientes_rfc] ON [dbo].[clientes] ([RFC]) WHERE [RFC] IS NOT NULL;
CREATE TABLE [dbo].[colonias] (
    [Id_Colonia] int NOT NULL,
    [Id_Municipio] int NULL,
    [Nombre_Colonia] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Codigo_Postal] nvarchar(10) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_Colonia])
);
CREATE INDEX [fk_aud_c_colonias] ON [dbo].[colonias] ([creado_por]);
CREATE INDEX [fk_aud_m_colonias] ON [dbo].[colonias] ([modificado_por]);
CREATE INDEX [Id_Municipio] ON [dbo].[colonias] ([Id_Municipio]);
CREATE TABLE [dbo].[compatibilidad_pieza_modelo] (
    [Id_Pieza] int NOT NULL,
    [Id_ModeloMaquina] int NOT NULL,
    [Notas_Compatibilidad] nvarchar(200) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_Pieza], [Id_ModeloMaquina])
);
CREATE INDEX [fk_aud_c_compatibilidad_pieza_modelo] ON [dbo].[compatibilidad_pieza_modelo] ([creado_por]);
CREATE INDEX [fk_aud_m_compatibilidad_pieza_modelo] ON [dbo].[compatibilidad_pieza_modelo] ([modificado_por]);
CREATE INDEX [Id_ModeloMaquina] ON [dbo].[compatibilidad_pieza_modelo] ([Id_ModeloMaquina]);
CREATE TABLE [dbo].[condiciones_pago] (
    [ID_Condicion] int NOT NULL,
    [Descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Dias_Credito] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Condicion])
);
CREATE INDEX [fk_aud_c_condiciones_pago] ON [dbo].[condiciones_pago] ([creado_por]);
CREATE INDEX [fk_aud_m_condiciones_pago] ON [dbo].[condiciones_pago] ([modificado_por]);
CREATE TABLE [dbo].[cuentas_por_pagar] (
    [ID_CuentaPagar] int IDENTITY(1,1) NOT NULL,
    [ID_Proveedor] int NULL,
    [ID_Orden] int NULL,
    [Monto_Total] decimal(12,2) NULL,
    [Saldo_Pendiente] decimal(12,2) NULL,
    [Fecha_Vencimiento] date NULL,
    [ID_Estatus] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_CuentaPagar])
);
CREATE INDEX [fk_aud_c_cuentas_por_pagar] ON [dbo].[cuentas_por_pagar] ([creado_por]);
CREATE INDEX [fk_aud_m_cuentas_por_pagar] ON [dbo].[cuentas_por_pagar] ([modificado_por]);
CREATE INDEX [fk_cxp_estatus] ON [dbo].[cuentas_por_pagar] ([ID_Estatus]);
CREATE INDEX [ID_Orden] ON [dbo].[cuentas_por_pagar] ([ID_Orden]);
CREATE INDEX [ID_Proveedor] ON [dbo].[cuentas_por_pagar] ([ID_Proveedor]);
CREATE TABLE [dbo].[departamentos] (
    [IdDepartamento] int NOT NULL,
    [Nombre_Departamento] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [PresupuestoMensual] decimal(12,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdDepartamento])
);
CREATE INDEX [fk_aud_c_departamentos] ON [dbo].[departamentos] ([creado_por]);
CREATE INDEX [fk_aud_m_departamentos] ON [dbo].[departamentos] ([modificado_por]);
CREATE TABLE [dbo].[detalle_orden_compra] (
    [ID_Orden] int NOT NULL,
    [ID_Pieza] int NOT NULL,
    [Cantidad_Solicitada] int NULL,
    [Precio_Unitario] decimal(10,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Orden], [ID_Pieza])
);
CREATE INDEX [fk_aud_c_detalle_orden_compra] ON [dbo].[detalle_orden_compra] ([creado_por]);
CREATE INDEX [fk_aud_m_detalle_orden_compra] ON [dbo].[detalle_orden_compra] ([modificado_por]);
CREATE INDEX [ID_Pieza] ON [dbo].[detalle_orden_compra] ([ID_Pieza]);
CREATE TABLE [dbo].[detalle_pedidos] (
    [id_detalle] int IDENTITY(1,1) NOT NULL,
    [id_pedido] int NOT NULL,
    [id_producto] int NOT NULL,
    [cantidad] int NOT NULL,
    [precio_unitario] decimal(10,2) NOT NULL,
    [subtotal] decimal(10,2) NOT NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_detalle]),
    CONSTRAINT [chk_detped_cantidad] CHECK ([cantidad] > 0),
    CONSTRAINT [chk_detped_subtotal] CHECK ([subtotal] >= 0)
);
CREATE INDEX [fk_aud_c_detalle_pedidos] ON [dbo].[detalle_pedidos] ([creado_por]);
CREATE INDEX [fk_aud_m_detalle_pedidos] ON [dbo].[detalle_pedidos] ([modificado_por]);
CREATE INDEX [id_pedido] ON [dbo].[detalle_pedidos] ([id_pedido]);
CREATE INDEX [id_producto] ON [dbo].[detalle_pedidos] ([id_producto]);
CREATE TABLE [dbo].[detalle_recepcion] (
    [ID_Recepcion] int NOT NULL,
    [ID_Pieza] int NOT NULL,
    [Cantidad_Recibida] int NULL,
    [Cantidad_Rechazada] int NULL,
    [ID_MotivoRechazo] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Recepcion], [ID_Pieza])
);
CREATE INDEX [fk_aud_c_detalle_recepcion] ON [dbo].[detalle_recepcion] ([creado_por]);
CREATE INDEX [fk_aud_m_detalle_recepcion] ON [dbo].[detalle_recepcion] ([modificado_por]);
CREATE INDEX [ID_MotivoRechazo] ON [dbo].[detalle_recepcion] ([ID_MotivoRechazo]);
CREATE INDEX [ID_Pieza] ON [dbo].[detalle_recepcion] ([ID_Pieza]);
CREATE TABLE [dbo].[direcciones_envio] (
    [IdDirecciones_Envio] int IDENTITY(1,1) NOT NULL,
    [IdCliente] int NULL,
    [IdColonia] int NULL,
    [CalleNumero] nvarchar(150) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Referencias] nvarchar(255) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdDirecciones_Envio])
);
CREATE INDEX [fk_aud_c_direcciones_envio] ON [dbo].[direcciones_envio] ([creado_por]);
CREATE INDEX [fk_aud_m_direcciones_envio] ON [dbo].[direcciones_envio] ([modificado_por]);
CREATE INDEX [IdCliente] ON [dbo].[direcciones_envio] ([IdCliente]);
CREATE INDEX [IdColonia] ON [dbo].[direcciones_envio] ([IdColonia]);
CREATE UNIQUE INDEX [uk_direnv_cliente] ON [dbo].[direcciones_envio] ([IdDirecciones_Envio], [IdCliente]);
CREATE TABLE [dbo].[direcciones_facturacion] (
    [IdDireccion_Facturacion] int IDENTITY(1,1) NOT NULL,
    [IdCliente] int NULL,
    [IdColonia] int NULL,
    [CalleNumero] nvarchar(150) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdDireccion_Facturacion])
);
CREATE INDEX [fk_aud_c_direcciones_facturacion] ON [dbo].[direcciones_facturacion] ([creado_por]);
CREATE INDEX [fk_aud_m_direcciones_facturacion] ON [dbo].[direcciones_facturacion] ([modificado_por]);
CREATE INDEX [IdCliente] ON [dbo].[direcciones_facturacion] ([IdCliente]);
CREATE INDEX [IdColonia] ON [dbo].[direcciones_facturacion] ([IdColonia]);
CREATE UNIQUE INDEX [uk_dirfac_cliente] ON [dbo].[direcciones_facturacion] ([IdDireccion_Facturacion], [IdCliente]);
CREATE TABLE [dbo].[empleados] (
    [IdEmpleado] int IDENTITY(1,1) NOT NULL,
    [Nombres] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [App] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Apm] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [RFC] nvarchar(20) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [CURP] nvarchar(20) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [NSS] nvarchar(20) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [IdPuesto] int NULL,
    [IdTurno] int NULL,
    [IdEstatus] int NULL,
    [Fecha_Ingreso] date NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdEmpleado])
);
CREATE INDEX [fk_aud_c_empleados] ON [dbo].[empleados] ([creado_por]);
CREATE INDEX [fk_aud_m_empleados] ON [dbo].[empleados] ([modificado_por]);
CREATE INDEX [fk_empleados_estatus] ON [dbo].[empleados] ([IdEstatus]);
CREATE INDEX [IdPuesto] ON [dbo].[empleados] ([IdPuesto]);
CREATE INDEX [IdTurno] ON [dbo].[empleados] ([IdTurno]);
CREATE TABLE [dbo].[equiposcliente] (
    [IdEquipo] int IDENTITY(1,1) NOT NULL,
    [IdCliente] int NULL,
    [IdMarcaMaquina] int NULL,
    [IdModeloMaquina] int NULL,
    [NumeroSerie] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdEquipo])
);
CREATE INDEX [fk_aud_c_equiposcliente] ON [dbo].[equiposcliente] ([creado_por]);
CREATE INDEX [fk_aud_m_equiposcliente] ON [dbo].[equiposcliente] ([modificado_por]);
CREATE INDEX [IdCliente] ON [dbo].[equiposcliente] ([IdCliente]);
CREATE INDEX [IdMarcaMaquina] ON [dbo].[equiposcliente] ([IdMarcaMaquina]);
CREATE INDEX [IdModeloMaquina] ON [dbo].[equiposcliente] ([IdModeloMaquina]);
CREATE TABLE [dbo].[estados] (
    [Id_estado] int NOT NULL,
    [id_pais] int NULL,
    [Nombre_Estado] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_estado])
);
CREATE INDEX [fk_aud_c_estados] ON [dbo].[estados] ([creado_por]);
CREATE INDEX [fk_aud_m_estados] ON [dbo].[estados] ([modificado_por]);
CREATE INDEX [id_pais] ON [dbo].[estados] ([id_pais]);
CREATE TABLE [dbo].[estatusenvio] (
    [IdEstatusEnvio] int NOT NULL,
    [Descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdEstatusEnvio])
);
CREATE INDEX [fk_aud_c_estatusenvio] ON [dbo].[estatusenvio] ([creado_por]);
CREATE INDEX [fk_aud_m_estatusenvio] ON [dbo].[estatusenvio] ([modificado_por]);
CREATE TABLE [dbo].[estatusservicio] (
    [IdEstatusServicio] int NOT NULL,
    [Descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdEstatusServicio])
);
CREATE INDEX [fk_aud_c_estatusservicio] ON [dbo].[estatusservicio] ([creado_por]);
CREATE INDEX [fk_aud_m_estatusservicio] ON [dbo].[estatusservicio] ([modificado_por]);
CREATE TABLE [dbo].[estatus_entidad] (
    [id_estatus_entidad] int IDENTITY(1,1) NOT NULL,
    [descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_estatus_entidad])
);
CREATE INDEX [fk_aud_c_estatus_entidad] ON [dbo].[estatus_entidad] ([creado_por]);
CREATE INDEX [fk_aud_m_estatus_entidad] ON [dbo].[estatus_entidad] ([modificado_por]);
CREATE TABLE [dbo].[estatus_financiero] (
    [id_estatus_financiero] int IDENTITY(1,1) NOT NULL,
    [descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_estatus_financiero])
);
CREATE INDEX [fk_aud_c_estatus_financiero] ON [dbo].[estatus_financiero] ([creado_por]);
CREATE INDEX [fk_aud_m_estatus_financiero] ON [dbo].[estatus_financiero] ([modificado_por]);
CREATE TABLE [dbo].[estatus_orden_compra] (
    [id_estatus_oc] int IDENTITY(1,1) NOT NULL,
    [descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_estatus_oc])
);
CREATE INDEX [fk_aud_c_estatus_orden_compra] ON [dbo].[estatus_orden_compra] ([creado_por]);
CREATE INDEX [fk_aud_m_estatus_orden_compra] ON [dbo].[estatus_orden_compra] ([modificado_por]);
CREATE TABLE [dbo].[estatus_pedidos] (
    [id_estatus_pedido] int IDENTITY(1,1) NOT NULL,
    [descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_estatus_pedido])
);
CREATE INDEX [fk_aud_c_estatus_pedidos] ON [dbo].[estatus_pedidos] ([creado_por]);
CREATE INDEX [fk_aud_m_estatus_pedidos] ON [dbo].[estatus_pedidos] ([modificado_por]);
CREATE TABLE [dbo].[facturas] (
    [IdFactura] int IDENTITY(1,1) NOT NULL,
    [IdPedido] int NULL,
    [idCliente] int NOT NULL,
    [idImpuesto] int NULL,
    [Fecha_Facturacion] datetime2(0) NULL,
    [IdDireccion_Facturacion] int NULL,
    [SubTotal] decimal(12,2) NULL,
    [IdEstatus] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdFactura])
);
CREATE INDEX [fk_aud_c_facturas] ON [dbo].[facturas] ([creado_por]);
CREATE INDEX [fk_aud_m_facturas] ON [dbo].[facturas] ([modificado_por]);
CREATE INDEX [fk_facturas_estatus] ON [dbo].[facturas] ([IdEstatus]);
CREATE INDEX [fk_factura_dir_cliente] ON [dbo].[facturas] ([IdDireccion_Facturacion], [idCliente]);
CREATE INDEX [fk_factura_pedido_cliente] ON [dbo].[facturas] ([IdPedido], [idCliente]);
CREATE INDEX [idImpuesto] ON [dbo].[facturas] ([idImpuesto]);
CREATE UNIQUE INDEX [uk_factura_pedido] ON [dbo].[facturas] ([IdPedido]) WHERE [IdPedido] IS NOT NULL;
CREATE TABLE [dbo].[guias_envio] (
    [Id_Guia] int IDENTITY(1,1) NOT NULL,
    [IdPedido] int NULL,
    [idCliente] int NOT NULL,
    [IdDirecciones_Envio] int NULL,
    [IdPaqueteria] int NULL,
    [Numero_Rastreo] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Costo_Envio] decimal(10,2) NULL,
    [Fecha_Envio] date NULL,
    [FechaEntrega_Estimada] date NULL,
    [IdEstatusEnvio] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_Guia])
);
CREATE INDEX [fk_aud_c_guias_envio] ON [dbo].[guias_envio] ([creado_por]);
CREATE INDEX [fk_aud_m_guias_envio] ON [dbo].[guias_envio] ([modificado_por]);
CREATE INDEX [fk_guia_dir_cliente] ON [dbo].[guias_envio] ([IdDirecciones_Envio], [idCliente]);
CREATE INDEX [fk_guia_pedido_cliente] ON [dbo].[guias_envio] ([IdPedido], [idCliente]);
CREATE INDEX [IdEstatusEnvio] ON [dbo].[guias_envio] ([IdEstatusEnvio]);
CREATE INDEX [IdPaqueteria] ON [dbo].[guias_envio] ([IdPaqueteria]);
CREATE TABLE [dbo].[historial_movimientos_inventario] (
    [Id_Movimiento] int NOT NULL,
    [Id_Pieza] int NULL,
    [Id_TipoMovimiento] int NULL,
    [Cantidad] int NULL,
    [Fecha_Movimiento] datetime2(0) NULL,
    [Observaciones] nvarchar(255) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_Movimiento])
);
CREATE INDEX [fk_aud_c_historial_movimientos_inventario] ON [dbo].[historial_movimientos_inventario] ([creado_por]);
CREATE INDEX [fk_aud_m_historial_movimientos_inventario] ON [dbo].[historial_movimientos_inventario] ([modificado_por]);
CREATE INDEX [Id_Pieza] ON [dbo].[historial_movimientos_inventario] ([Id_Pieza]);
CREATE INDEX [Id_TipoMovimiento] ON [dbo].[historial_movimientos_inventario] ([Id_TipoMovimiento]);
CREATE TABLE [dbo].[impuestos] (
    [IdImpuesto] int NOT NULL,
    [Nombre_Impuesto] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Porcentaje] decimal(5,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdImpuesto])
);
CREATE INDEX [fk_aud_c_impuestos] ON [dbo].[impuestos] ([creado_por]);
CREATE INDEX [fk_aud_m_impuestos] ON [dbo].[impuestos] ([modificado_por]);
CREATE TABLE [dbo].[inventario_fisico] (
    [Id_Inventario] int NOT NULL,
    [Id_Pieza] int NULL,
    [Id_Almacen] int NULL,
    [Cantidad_Actual] int NULL,
    [Stock_Minimo] int NULL,
    [Stock_Maximo] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_Inventario]),
    CONSTRAINT [chk_inv_stock] CHECK ([Stock_Minimo] <= [Stock_Maximo] and [Cantidad_Actual] >= 0)
);
CREATE INDEX [fk_aud_c_inventario_fisico] ON [dbo].[inventario_fisico] ([creado_por]);
CREATE INDEX [fk_aud_m_inventario_fisico] ON [dbo].[inventario_fisico] ([modificado_por]);
CREATE INDEX [Id_Almacen] ON [dbo].[inventario_fisico] ([Id_Almacen]);
CREATE UNIQUE INDEX [uk_pieza_almacen] ON [dbo].[inventario_fisico] ([Id_Pieza], [Id_Almacen]) WHERE [Id_Pieza] IS NOT NULL AND [Id_Almacen] IS NOT NULL;
CREATE TABLE [dbo].[marcas_maquinas] (
    [Id_MarcaMaquina] int NOT NULL,
    [Nombre_Marca] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_MarcaMaquina])
);
CREATE INDEX [fk_aud_c_marcas_maquinas] ON [dbo].[marcas_maquinas] ([creado_por]);
CREATE INDEX [fk_aud_m_marcas_maquinas] ON [dbo].[marcas_maquinas] ([modificado_por]);
CREATE TABLE [dbo].[metodos_pago] (
    [Id_MetodoPago] int NOT NULL,
    [Descripcion] nvarchar(500) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_MetodoPago])
);
CREATE INDEX [fk_aud_c_metodos_pago] ON [dbo].[metodos_pago] ([creado_por]);
CREATE INDEX [fk_aud_m_metodos_pago] ON [dbo].[metodos_pago] ([modificado_por]);
CREATE TABLE [dbo].[modelos_maquina] (
    [Id_ModeloMaquina] int NOT NULL,
    [Id_MarcaMaquina] int NULL,
    [Id_TipoMaquina] int NULL,
    [Nombre_Modelo] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [anio_Lanzamiento] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_ModeloMaquina])
);
CREATE INDEX [fk_aud_c_modelos_maquina] ON [dbo].[modelos_maquina] ([creado_por]);
CREATE INDEX [fk_aud_m_modelos_maquina] ON [dbo].[modelos_maquina] ([modificado_por]);
CREATE INDEX [Id_MarcaMaquina] ON [dbo].[modelos_maquina] ([Id_MarcaMaquina]);
CREATE INDEX [Id_TipoMaquina] ON [dbo].[modelos_maquina] ([Id_TipoMaquina]);
CREATE TABLE [dbo].[monedas] (
    [Id_Moneda] int NOT NULL,
    [Nombre_Moneda] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Simbolo] nvarchar(5) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_Moneda])
);
CREATE INDEX [fk_aud_c_monedas] ON [dbo].[monedas] ([creado_por]);
CREATE INDEX [fk_aud_m_monedas] ON [dbo].[monedas] ([modificado_por]);
CREATE TABLE [dbo].[motivos_rechazo] (
    [ID_MotivoRechazo] int NOT NULL,
    [Descripcion] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_MotivoRechazo])
);
CREATE INDEX [fk_aud_c_motivos_rechazo] ON [dbo].[motivos_rechazo] ([creado_por]);
CREATE INDEX [fk_aud_m_motivos_rechazo] ON [dbo].[motivos_rechazo] ([modificado_por]);
CREATE TABLE [dbo].[municipios] (
    [Id_municipio] int NOT NULL,
    [id_Estado] int NULL,
    [Nombre_municipio] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_municipio])
);
CREATE INDEX [fk_aud_c_municipios] ON [dbo].[municipios] ([creado_por]);
CREATE INDEX [fk_aud_m_municipios] ON [dbo].[municipios] ([modificado_por]);
CREATE INDEX [id_Estado] ON [dbo].[municipios] ([id_Estado]);
CREATE TABLE [dbo].[ordenesservicio] (
    [IdOrdenServicio] int IDENTITY(1,1) NOT NULL,
    [IdEquipo] int NULL,
    [IdTipoServicios] int NULL,
    [Fecha_Recepcion] datetime2(0) NULL,
    [FechaEntrega_Estimada] datetime2(0) NULL,
    [IdEstatusServicio] int NULL,
    [FallaReportada] nvarchar(255) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Costo_Mano_Obra] decimal(10,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdOrdenServicio])
);
CREATE INDEX [fk_aud_c_ordenesservicio] ON [dbo].[ordenesservicio] ([creado_por]);
CREATE INDEX [fk_aud_m_ordenesservicio] ON [dbo].[ordenesservicio] ([modificado_por]);
CREATE INDEX [IdEquipo] ON [dbo].[ordenesservicio] ([IdEquipo]);
CREATE INDEX [IdEstatusServicio] ON [dbo].[ordenesservicio] ([IdEstatusServicio]);
CREATE INDEX [IdTipoServicios] ON [dbo].[ordenesservicio] ([IdTipoServicios]);
CREATE TABLE [dbo].[ordenes_compra] (
    [ID_Orden] int IDENTITY(1,1) NOT NULL,
    [ID_Proveedor] int NULL,
    [Fecha_Emision] date NULL,
    [ID_Moneda] int NULL,
    [ID_Estatus] int NULL,
    [Total_Orden] decimal(12,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Orden])
);
CREATE INDEX [fk_aud_c_ordenes_compra] ON [dbo].[ordenes_compra] ([creado_por]);
CREATE INDEX [fk_aud_m_ordenes_compra] ON [dbo].[ordenes_compra] ([modificado_por]);
CREATE INDEX [fk_oc_estatus] ON [dbo].[ordenes_compra] ([ID_Estatus]);
CREATE INDEX [ID_Moneda] ON [dbo].[ordenes_compra] ([ID_Moneda]);
CREATE INDEX [ID_Proveedor] ON [dbo].[ordenes_compra] ([ID_Proveedor]);
CREATE TABLE [dbo].[pagos_cliente] (
    [IdPago] int IDENTITY(1,1) NOT NULL,
    [IdFactura] int NULL,
    [FechaPago] datetime2(0) NULL,
    [Monto_Pagado] decimal(12,2) NULL,
    [Id_MetodoPago] int NULL,
    [Comprobante] nvarchar(200) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdPago])
);
CREATE INDEX [fk_aud_c_pagos_cliente] ON [dbo].[pagos_cliente] ([creado_por]);
CREATE INDEX [fk_aud_m_pagos_cliente] ON [dbo].[pagos_cliente] ([modificado_por]);
CREATE INDEX [IdFactura] ON [dbo].[pagos_cliente] ([IdFactura]);
CREATE INDEX [Id_MetodoPago] ON [dbo].[pagos_cliente] ([Id_MetodoPago]);
CREATE TABLE [dbo].[pagos_proveedor] (
    [ID_Pago] int IDENTITY(1,1) NOT NULL,
    [ID_CuentaPagar] int NULL,
    [Fecha_Pago] datetime2(0) NULL,
    [Monto_Pagado] decimal(12,2) NULL,
    [ID_MetodoPago] int NULL,
    [Referencia_Pago] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Pago])
);
CREATE INDEX [fk_aud_c_pagos_proveedor] ON [dbo].[pagos_proveedor] ([creado_por]);
CREATE INDEX [fk_aud_m_pagos_proveedor] ON [dbo].[pagos_proveedor] ([modificado_por]);
CREATE INDEX [ID_CuentaPagar] ON [dbo].[pagos_proveedor] ([ID_CuentaPagar]);
CREATE INDEX [ID_MetodoPago] ON [dbo].[pagos_proveedor] ([ID_MetodoPago]);
CREATE TABLE [dbo].[paises] (
    [ID_Pais] int NOT NULL,
    [Nombre_Pais] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Codigo_ISO] nvarchar(10) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Pais])
);
CREATE INDEX [fk_aud_c_paises] ON [dbo].[paises] ([creado_por]);
CREATE INDEX [fk_aud_m_paises] ON [dbo].[paises] ([modificado_por]);
CREATE TABLE [dbo].[paqueterias] (
    [IdPaqueteria] int NOT NULL,
    [Nombre_Empresa] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdPaqueteria])
);
CREATE INDEX [fk_aud_c_paqueterias] ON [dbo].[paqueterias] ([creado_por]);
CREATE INDEX [fk_aud_m_paqueterias] ON [dbo].[paqueterias] ([modificado_por]);
CREATE TABLE [dbo].[pedidos] (
    [id_pedido] int IDENTITY(1,1) NOT NULL,
    [id_usuario] int NOT NULL,
    [idCliente] int NOT NULL,
    [total] decimal(10,2) NOT NULL,
    [fecha] datetime2(0) NULL DEFAULT SYSDATETIME(),
    [id_estatus_pedido] int NOT NULL DEFAULT 1,
    [cantidad] int NOT NULL,
    [subtotal] decimal(10,2) NOT NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_pedido])
);
CREATE INDEX [fk_aud_c_pedidos] ON [dbo].[pedidos] ([creado_por]);
CREATE INDEX [fk_aud_m_pedidos] ON [dbo].[pedidos] ([modificado_por]);
CREATE INDEX [fk_pedidos_estatus] ON [dbo].[pedidos] ([id_estatus_pedido]);
CREATE INDEX [fk_pedidos_usuario_cliente] ON [dbo].[pedidos] ([id_usuario], [idCliente]);
CREATE INDEX [pedidos_ibfk_2] ON [dbo].[pedidos] ([idCliente]);
CREATE UNIQUE INDEX [uk_pedido_cliente] ON [dbo].[pedidos] ([id_pedido], [idCliente]);
CREATE TABLE [dbo].[productos] (
    [id_producto] int IDENTITY(1,1) NOT NULL,
    [sku] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [nombre] nvarchar(150) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [precio] decimal(10,2) NOT NULL,
    [categoria] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [descripcion] nvarchar(max) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [imagen] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_producto])
);
CREATE INDEX [fk_aud_c_productos] ON [dbo].[productos] ([creado_por]);
CREATE INDEX [fk_aud_m_productos] ON [dbo].[productos] ([modificado_por]);
CREATE UNIQUE INDEX [sku] ON [dbo].[productos] ([sku]) WHERE [sku] IS NOT NULL;
CREATE TABLE [dbo].[proveedores] (
    [ID_Proveedor] int IDENTITY(1,1) NOT NULL,
    [Razon_Social] nvarchar(150) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [RFC] nvarchar(20) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [ID_Condicion] int NULL,
    [ID_Estatus] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Proveedor])
);
CREATE INDEX [fk_aud_c_proveedores] ON [dbo].[proveedores] ([creado_por]);
CREATE INDEX [fk_aud_m_proveedores] ON [dbo].[proveedores] ([modificado_por]);
CREATE INDEX [fk_proveedores_estatus] ON [dbo].[proveedores] ([ID_Estatus]);
CREATE INDEX [ID_Condicion] ON [dbo].[proveedores] ([ID_Condicion]);
CREATE TABLE [dbo].[puestos] (
    [IdPuesto] int NOT NULL,
    [IdDepartamento] int NULL,
    [NombrePuesto] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [SalarioBase] decimal(10,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdPuesto])
);
CREATE INDEX [fk_aud_c_puestos] ON [dbo].[puestos] ([creado_por]);
CREATE INDEX [fk_aud_m_puestos] ON [dbo].[puestos] ([modificado_por]);
CREATE INDEX [IdDepartamento] ON [dbo].[puestos] ([IdDepartamento]);
CREATE TABLE [dbo].[recepciones_mercancia] (
    [ID_Recepcion] int IDENTITY(1,1) NOT NULL,
    [ID_Orden] int NULL,
    [Fecha_Recepcion] datetime2(0) NULL,
    [ID_Almacen] int NULL,
    [Numero_Remision_Proveedor] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([ID_Recepcion])
);
CREATE INDEX [fk_aud_c_recepciones_mercancia] ON [dbo].[recepciones_mercancia] ([creado_por]);
CREATE INDEX [fk_aud_m_recepciones_mercancia] ON [dbo].[recepciones_mercancia] ([modificado_por]);
CREATE INDEX [ID_Almacen] ON [dbo].[recepciones_mercancia] ([ID_Almacen]);
CREATE INDEX [ID_Orden] ON [dbo].[recepciones_mercancia] ([ID_Orden]);
CREATE TABLE [dbo].[refaccionesusadas_servicio] (
    [IdUsoRefaccion] int NOT NULL,
    [IdOrdenServicio] int NULL,
    [IdPieza] int NULL,
    [Cantidad] int NULL,
    [subtotal] decimal(10,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdUsoRefaccion])
);
CREATE INDEX [fk_aud_c_refaccionesusadas_servicio] ON [dbo].[refaccionesusadas_servicio] ([creado_por]);
CREATE INDEX [fk_aud_m_refaccionesusadas_servicio] ON [dbo].[refaccionesusadas_servicio] ([modificado_por]);
CREATE INDEX [IdOrdenServicio] ON [dbo].[refaccionesusadas_servicio] ([IdOrdenServicio]);
CREATE INDEX [IdPieza] ON [dbo].[refaccionesusadas_servicio] ([IdPieza]);
CREATE TABLE [dbo].[roles] (
    [id_rol] int NOT NULL,
    [rol] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Descripcion] nvarchar(150) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_rol])
);
CREATE INDEX [fk_aud_c_roles] ON [dbo].[roles] ([creado_por]);
CREATE INDEX [fk_aud_m_roles] ON [dbo].[roles] ([modificado_por]);
CREATE TABLE [dbo].[tecnicosasignados] (
    [IdAsignacion] int NOT NULL,
    [IdOrdenServicio] int NULL,
    [IdEmpleado] int NULL,
    [FechaAsignacion] datetime2(0) NULL,
    [HorasTrabajadas] decimal(5,2) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdAsignacion])
);
CREATE INDEX [fk_aud_c_tecnicosasignados] ON [dbo].[tecnicosasignados] ([creado_por]);
CREATE INDEX [fk_aud_m_tecnicosasignados] ON [dbo].[tecnicosasignados] ([modificado_por]);
CREATE INDEX [IdEmpleado] ON [dbo].[tecnicosasignados] ([IdEmpleado]);
CREATE INDEX [IdOrdenServicio] ON [dbo].[tecnicosasignados] ([IdOrdenServicio]);
CREATE TABLE [dbo].[tiposservicio_tecnico] (
    [IdTipoServicios] int NOT NULL,
    [Descripcion] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdTipoServicios])
);
CREATE INDEX [fk_aud_c_tiposservicio_tecnico] ON [dbo].[tiposservicio_tecnico] ([creado_por]);
CREATE INDEX [fk_aud_m_tiposservicio_tecnico] ON [dbo].[tiposservicio_tecnico] ([modificado_por]);
CREATE TABLE [dbo].[tipos_cambio] (
    [Id_TipoCambio] int NOT NULL,
    [Id_Moneda] int NULL,
    [Valor_Cambio] decimal(10,4) NULL,
    [Fecha_Cambio] date NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_TipoCambio])
);
CREATE INDEX [fk_aud_c_tipos_cambio] ON [dbo].[tipos_cambio] ([creado_por]);
CREATE INDEX [fk_aud_m_tipos_cambio] ON [dbo].[tipos_cambio] ([modificado_por]);
CREATE UNIQUE INDEX [uk_moneda_fecha] ON [dbo].[tipos_cambio] ([Id_Moneda], [Fecha_Cambio]) WHERE [Id_Moneda] IS NOT NULL AND [Fecha_Cambio] IS NOT NULL;
CREATE TABLE [dbo].[tipos_cliente] (
    [idTipoCliente] int NOT NULL,
    [Descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([idTipoCliente])
);
CREATE INDEX [fk_aud_c_tipos_cliente] ON [dbo].[tipos_cliente] ([creado_por]);
CREATE INDEX [fk_aud_m_tipos_cliente] ON [dbo].[tipos_cliente] ([modificado_por]);
CREATE TABLE [dbo].[tipos_maquinas] (
    [Id_TipoMaquina] int NOT NULL,
    [Descripcion] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_TipoMaquina])
);
CREATE INDEX [fk_aud_c_tipos_maquinas] ON [dbo].[tipos_maquinas] ([creado_por]);
CREATE INDEX [fk_aud_m_tipos_maquinas] ON [dbo].[tipos_maquinas] ([modificado_por]);
CREATE TABLE [dbo].[tipos_movimiento_inventario] (
    [Id_TipoMovimiento] int NOT NULL,
    [Descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([Id_TipoMovimiento])
);
CREATE INDEX [fk_aud_c_tipos_movimiento_inventario] ON [dbo].[tipos_movimiento_inventario] ([creado_por]);
CREATE INDEX [fk_aud_m_tipos_movimiento_inventario] ON [dbo].[tipos_movimiento_inventario] ([modificado_por]);
CREATE TABLE [dbo].[turnos] (
    [IdTurno] int NOT NULL,
    [Descripcion] nvarchar(50) COLLATE Latin1_General_100_CI_AI_SC NULL,
    [Hora_Entrada] time(0) NULL,
    [Hora_Salida] time(0) NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([IdTurno])
);
CREATE INDEX [fk_aud_c_turnos] ON [dbo].[turnos] ([creado_por]);
CREATE INDEX [fk_aud_m_turnos] ON [dbo].[turnos] ([modificado_por]);
CREATE TABLE [dbo].[usuarios] (
    [id_usuario] int IDENTITY(1,1) NOT NULL,
    [nombre] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [correo] nvarchar(100) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [password] nvarchar(255) COLLATE Latin1_General_100_CI_AI_SC NOT NULL,
    [id_rol] int NOT NULL DEFAULT 2,
    [idCliente] int NULL,
    [creado_por] int NOT NULL DEFAULT 7,
    [fecha_creacion] datetime2(0) NOT NULL DEFAULT SYSDATETIME(),
    [modificado_por] int NULL,
    [fecha_modificacion] datetime2(0) NULL,
    PRIMARY KEY ([id_usuario])
);
CREATE UNIQUE INDEX [correo] ON [dbo].[usuarios] ([correo]);
CREATE INDEX [fk_aud_c_usuarios] ON [dbo].[usuarios] ([creado_por]);
CREATE INDEX [fk_aud_m_usuarios] ON [dbo].[usuarios] ([modificado_por]);
CREATE INDEX [fk_usuarios_cliente] ON [dbo].[usuarios] ([idCliente]);
CREATE UNIQUE INDEX [uk_usuario_cliente] ON [dbo].[usuarios] ([id_usuario], [idCliente]);
CREATE INDEX [usuarios_ibfk_1] ON [dbo].[usuarios] ([id_rol]);
INSERT INTO [dbo].[almacenes] ([Id_Almacen], [Nombre_Almacen], [Id_Municipio], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Almacén Central', 26, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (2, N'Almacén Norte', 24, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (3, N'Almacén Sur', 15, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (4, N'Almacén de Refacciones Pesadas', 9, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (5, N'Almacén Sucursal Bajío', 33, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[bitacora_acceso] ON;
INSERT INTO [dbo].[bitacora_acceso] ([id_bitacora], [id_usuario], [correo_intento], [exito], [ip_origen], [fecha_evento], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, N'MAAURI666@gmail.com', 0, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:30:48', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (2, 7, N'admin@textilnet.com', 0, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:31:57', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (3, 7, N'admin@textilnet.com', 0, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:32:22', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (4, 7, N'admin@textilnet.com', 0, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:32:26', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (5, 7, N'admin@textilnet.com', 0, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:32:37', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (6, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:36:01', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (7, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:36:01', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (8, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:36:55', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (9, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-23T15:53:29', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (10, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-24T12:56:58', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (11, 8, N'soporte@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-24T20:58:00', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (12, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T09:46:29', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (13, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T10:10:20', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (14, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T10:15:55', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (15, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T12:09:19', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (16, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T14:25:48', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (17, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T14:27:30', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (18, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T14:29:02', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (19, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T15:22:16', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (20, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T16:43:25', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (21, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-26T16:52:38', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (22, NULL, N'ahtg@gmail.com', 0, N'192.168.1.207', CONVERT(datetime2(0), N'2026-11-26T18:23:18', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (23, 11, N'juanP@gmail.com', 1, N'192.168.1.207', CONVERT(datetime2(0), N'2026-11-26T18:24:50', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (24, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-27T13:31:19', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (25, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-27T13:33:50', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (26, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-27T14:28:37', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (27, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-27T15:37:35', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (28, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-29T13:12:26', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (29, 12, N'Alexis45ibarra@gmail.com', 1, N'192.168.1.160', CONVERT(datetime2(0), N'2026-11-29T13:39:53', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (30, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-29T16:03:58', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (31, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-11-29T16:09:06', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (32, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-01T14:27:36', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (33, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-01T14:27:36', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (34, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-01T15:00:50', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (35, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T16:22:34', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (36, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T16:25:09', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (37, 7, N'admin@textilnet.com', 0, N'::1', CONVERT(datetime2(0), N'2026-12-02T16:25:27', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (38, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T16:25:35', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (39, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T16:41:05', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (40, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:05:41', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (41, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:10:38', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (42, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:10:45', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (43, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:10:45', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (44, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:18:05', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (45, 13, N'homero@gmail.com', 1, N'192.168.1.212', CONVERT(datetime2(0), N'2026-12-02T17:19:40', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (46, 14, N'hola34@gmail.com', 0, N'192.168.1.114', CONVERT(datetime2(0), N'2026-12-02T17:22:33', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (47, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:22:42', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (48, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:26:49', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (49, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:27:09', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (50, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:33:46', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (51, 15, N'ignacio23@gmail.com', 1, N'172.20.10.1', CONVERT(datetime2(0), N'2026-12-02T17:37:59', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (52, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:45:38', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (53, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:48:30', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (54, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T17:53:13', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (55, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T18:14:45', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (56, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T18:26:43', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (57, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T18:26:43', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (58, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T18:27:35', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (59, 13, N'homero@gmail.com', 1, N'172.20.10.2', CONVERT(datetime2(0), N'2026-12-02T18:27:53', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (60, 1, N'MAAURI666@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T18:59:49', 126), 1, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (61, 16, N'Gaelmartinez@gmial.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T19:00:38', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (62, 16, N'Gaelmartinez@gmial.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-02T21:23:59', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (63, 16, N'Gaelmartinez@gmial.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-03T07:30:58', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (64, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-03T07:31:17', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (65, 16, N'Gaelmartinez@gmial.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-03T07:31:28', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (66, 16, N'Gaelmartinez@gmial.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-04T16:34:34', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (67, 4, N'Hector54@gmail.com', 0, N'::1', CONVERT(datetime2(0), N'2026-12-07T09:35:16', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (68, 16, N'Gaelmartinez@gmial.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T10:05:52', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (69, 16, N'Gaelmartinez@gmial.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T10:23:32', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (70, 18, N'Azul123@Gmail.com', 0, N'::1', CONVERT(datetime2(0), N'2026-12-07T11:33:52', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (71, 18, N'Azul123@Gmail.com', 0, N'::1', CONVERT(datetime2(0), N'2026-12-07T11:33:58', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (72, 18, N'Azul123@Gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T11:34:04', 126), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:32', 126), NULL, NULL),
    (73, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T14:01:02', 126), 7, CONVERT(datetime2(0), N'2026-12-07T14:01:02', 126), NULL, NULL),
    (74, 18, N'Azul123@Gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T14:46:05', 126), 18, CONVERT(datetime2(0), N'2026-12-07T14:46:05', 126), NULL, NULL),
    (75, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T14:46:35', 126), 10, CONVERT(datetime2(0), N'2026-12-07T14:46:35', 126), NULL, NULL),
    (76, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T14:48:00', 126), 7, CONVERT(datetime2(0), N'2026-12-07T14:48:00', 126), NULL, NULL),
    (77, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T14:48:17', 126), 10, CONVERT(datetime2(0), N'2026-12-07T14:48:17', 126), NULL, NULL),
    (78, 10, N'katy123genial@gmail.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T14:50:36', 126), 10, CONVERT(datetime2(0), N'2026-12-07T14:50:36', 126), NULL, NULL),
    (79, 7, N'admin@textilnet.com', 1, N'::1', CONVERT(datetime2(0), N'2026-12-07T14:52:16', 126), 7, CONVERT(datetime2(0), N'2026-12-07T14:52:16', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[bitacora_acceso] OFF;
SET IDENTITY_INSERT [dbo].[clientes] ON;
INSERT INTO [dbo].[clientes] ([idCliente], [RazonSocial_o_Nombre], [RFC], [IdTipoCliente], [IdEstatus], [Limite_Credito], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Bordados Mercado S.A. de C.V.', N'NZV170506421', 5, 1, 0.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 1, CONVERT(datetime2(0), N'2026-11-24T13:06:32', 126)),
    (2, N'Hilados Guzmán S.A. de C.V.', N'FZW4703058U7', 5, 3, 100000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (3, N'Tejidos Cardenas S. de R.L. de C.V.', N'BPH621205A7A', 3, 1, 0.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (4, N'Tejidos Feliciano S.A.P.I. de C.V.', N'OLJ211231OPC', 1, 1, 500000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (5, N'Maquilas Gil S.A. de C.V.', N'AVG410315J72', 3, 1, 500000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (6, N'Bordados Ozuna S.A. de C.V.', N'ICY550716WL0', 4, 1, 0.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (7, N'Industrias Textiles Leiva S. de R.L. de C.V.', N'UQM580827T9R', 2, 1, 500000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (8, N'Tejidos Terán S.A.P.I. de C.V.', N'ADI551207YUT', 4, 1, 250000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (9, N'Tejidos Domínguez S. de R.L. de C.V.', N'IBD891118F5H', 4, 1, 100000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (10, N'Industrias Textiles Ybarra S. de R.L. de C.V.', N'LXZ7001031VK', 2, 1, 50000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (11, N'Tejidos Martínez S. de R.L. de C.V.', N'TQD700404HHZ', 1, 1, 25000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (12, N'Confecciones Olmos S.A. de C.V.', N'GIB890503QVZ', 2, 1, 500000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (13, N'Manufacturas Pulido S. de R.L. de C.V.', N'QZR11020415I', 2, 1, 25000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (14, N'Tejidos Estrada S.A.P.I. de C.V.', N'NCV600607NUZ', 5, 1, 500000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (15, N'Bordados Menéndez S. de R.L. de C.V.', N'KVD950904THJ', 3, 1, 500000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (16, N'Maquilas Macías S. de R.L. de C.V.', N'JVN7911197YB', 2, 1, 100000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (17, N'Tejidos Mena S.A.P.I. de C.V.', N'WJR650818XI6', 2, 1, 50000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (18, N'Hilados Cavazos S. de R.L. de C.V.', N'NVM3612210Y8', 3, 1, 0.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (19, N'Tejidos Delgado S.A.P.I. de C.V.', N'SJM9408208V6', 1, 1, 100000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (20, N'Manufacturas Ulibarri S. de R.L. de C.V.', N'AJJ240501LB3', 3, 3, 100000.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (21, N'Ketzy madai castellanos linares', NULL, 5, 1, 0.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (22, N'Katia lizbeth', N'3ERFUUBU3J', 5, 1, 0.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 10, CONVERT(datetime2(0), N'2026-12-02T17:53:25', 126)),
    (23, N'Juan Perez', NULL, 5, 1, 0.00, 7, CONVERT(datetime2(0), N'2026-11-26T18:24:12', 126), NULL, NULL),
    (24, N'Alexis Yahir Ibarra Palos', NULL, 5, 1, 0.00, 12, CONVERT(datetime2(0), N'2026-11-29T13:39:03', 126), NULL, NULL),
    (25, N'Homeor Zertuche Zuñiga', N'FGSFHFGHSTRHSFGH', 5, 1, 0.00, 13, CONVERT(datetime2(0), N'2026-12-02T17:19:15', 126), 13, CONVERT(datetime2(0), N'2026-12-02T18:29:01', 126)),
    (26, N'Hola Dhd Dhd', NULL, 5, 1, 0.00, 14, CONVERT(datetime2(0), N'2026-12-02T17:22:10', 126), NULL, NULL),
    (27, N'Ignacio Segovia Torres', NULL, 5, 1, 0.00, 15, CONVERT(datetime2(0), N'2026-12-02T17:37:40', 126), NULL, NULL),
    (28, N'Gael Martinez Martinez', NULL, 5, 1, 0.00, 16, CONVERT(datetime2(0), N'2026-12-02T19:00:33', 126), 16, CONVERT(datetime2(0), N'2026-12-02T19:27:15', 126)),
    (29, N'Azul Celeste Ramirez', NULL, 5, 1, 0.00, 17, CONVERT(datetime2(0), N'2026-12-07T11:31:25', 126), NULL, NULL),
    (30, N'Celeste Azul Castillo', NULL, 5, 1, 0.00, 18, CONVERT(datetime2(0), N'2026-12-07T11:33:41', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[clientes] OFF;
INSERT INTO [dbo].[colonias] ([Id_Colonia], [Id_Municipio], [Nombre_Colonia], [Codigo_Postal], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 30, N'Zona Industrial Norte', N'04332', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 8, N'Jardines del Norte', N'81960', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 6, N'Zona Industrial Norte', N'13389', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 19, N'Santa Elena', N'83863', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 24, N'Guadalupe', N'94026-5423', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 13, N'Las Flores', N'11615-5940', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 3, N'Mirasol', N'81618-4959', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 19, N'Las Flores', N'10341', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 15, N'Los Pinos', N'16475', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 25, N'Lomas del Sol', N'55341', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 30, N'Nuevo Amanecer', N'83276', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 11, N'Nuevo Amanecer', N'83503-0564', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 23, N'La Fuente', N'39537', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 18, N'Las Flores', N'72423-8849', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 11, N'Zona Industrial Norte', N'96532-8710', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 16, N'Del Valle', N'22691', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 30, N'Jardines del Norte', N'69784-8018', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 18, N'Zona Industrial Norte', N'51462-7048', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 15, N'Valle Verde', N'81489', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 4, N'Mirasol', N'25288', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 3, N'Valle Verde', N'95701', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 26, N'Lomas del Sol', N'43039-1171', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 5, N'La Fuente', N'27824', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 21, N'La Fuente', N'38346-5787', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 32, N'Jardines del Norte', N'33150', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (26, 30, N'San Miguel', N'93010', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (27, 17, N'San Miguel', N'10518', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (28, 16, N'Zona Industrial Norte', N'47382', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (29, 17, N'Guadalupe', N'37631-1656', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (30, 28, N'Guadalupe', N'70106-5133', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
INSERT INTO [dbo].[compatibilidad_pieza_modelo] ([Id_Pieza], [Id_ModeloMaquina], [Notas_Compatibilidad], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 4, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (1, 5, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 6, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 8, N'Instalación sin modificaciones', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 1, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 6, N'Requiere adaptador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 9, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 15, N'Instalación sin modificaciones', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 1, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 4, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 6, N'Compatible desde 2015', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 9, N'Requiere adaptador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 13, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 14, N'Instalación sin modificaciones', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 6, N'Compatible desde 2015', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 5, N'Requiere adaptador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 7, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 11, N'Instalación sin modificaciones', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 13, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 18, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 2, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 11, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 17, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 19, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 9, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 13, N'Compatible desde 2015', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 14, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 10, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 15, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 7, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 11, N'Requiere adaptador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 4, N'Compatible desde 2015', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 8, N'Compatible desde 2015', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 5, N'Instalación sin modificaciones', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 6, N'Instalación sin modificaciones', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 6, N'Requiere adaptador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 11, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 13, N'Requiere adaptador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 4, N'Verificar número de serie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 11, N'Compatible directo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 16, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
INSERT INTO [dbo].[condiciones_pago] ([ID_Condicion], [Descripcion], [Dias_Credito], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Contado', 0, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'Crédito 15 días', 15, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'Crédito 30 días', 30, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Crédito 45 días', 45, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Crédito 60 días', 60, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[cuentas_por_pagar] ON;
INSERT INTO [dbo].[cuentas_por_pagar] ([ID_CuentaPagar], [ID_Proveedor], [ID_Orden], [Monto_Total], [Saldo_Pendiente], [Fecha_Vencimiento], [ID_Estatus], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 5, 1, 11787.69, 0.00, CONVERT(date, N'2026-07-07', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 2, 2, 30258.86, 0.00, CONVERT(date, N'2026-11-16', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 4, 3, 56347.62, 36029.56, CONVERT(date, N'2026-08-31', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 10, 4, 18654.66, 0.00, CONVERT(date, N'2026-05-12', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 4, 6, 54012.02, 0.00, CONVERT(date, N'2026-04-23', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 1, 7, 29684.76, 29684.76, CONVERT(date, N'2026-10-21', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 2, 8, 7878.26, 0.00, CONVERT(date, N'2026-12-04', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 11, 9, 25299.45, 0.00, CONVERT(date, N'2026-08-11', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 5, 10, 93431.99, 93431.99, CONVERT(date, N'2026-11-02', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 9, 11, 26468.62, 26468.62, CONVERT(date, N'2026-12-24', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 12, 12, 9750.70, 0.00, CONVERT(date, N'2026-07-17', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 5, 13, 20942.92, 0.00, CONVERT(date, N'2026-09-20', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 1, 14, 7577.32, 0.00, CONVERT(date, N'2026-12-04', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 1, 15, 30677.57, 30677.57, CONVERT(date, N'2026-10-27', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 7, 16, 33271.48, 33271.48, CONVERT(date, N'2026-10-07', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 8, 17, 10827.53, 6430.89, CONVERT(date, N'2026-11-26', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 12, 18, 18045.17, 18045.17, CONVERT(date, N'2026-07-06', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 3, 19, 16191.26, 0.00, CONVERT(date, N'2026-06-06', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 9, 20, 23813.02, 0.00, CONVERT(date, N'2026-06-20', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 6, 21, 7243.23, 0.00, CONVERT(date, N'2026-11-29', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 11, 22, 63280.67, 0.00, CONVERT(date, N'2026-10-08', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 1, 23, 30058.86, 0.00, CONVERT(date, N'2026-11-18', 23), 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 7, 25, 37424.55, 21072.15, CONVERT(date, N'2026-11-02', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[cuentas_por_pagar] OFF;
INSERT INTO [dbo].[departamentos] ([IdDepartamento], [Nombre_Departamento], [PresupuestoMensual], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Ventas', 170673.90, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'Compras', 35502.37, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'Almacén', 90506.45, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Servicio Técnico', 79106.36, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Administración', 192023.67, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, N'Logística', 178873.89, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, N'Contabilidad', 226279.50, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
INSERT INTO [dbo].[detalle_orden_compra] ([ID_Orden], [ID_Pieza], [Cantidad_Solicitada], [Precio_Unitario], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 8, 19, 220.27, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (1, 10, 32, 237.58, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 5, 47, 10.49, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 16, 19, 465.04, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 19, 21, 996.67, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 1, 41, 75.86, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 9, 8, 131.42, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 13, 54, 58.16, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 20, 52, 943.18, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 6, 52, 99.02, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 9, 56, 97.82, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 10, 19, 228.75, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 16, 9, 409.05, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 3, 7, 30.68, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 8, 31, 173.17, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 15, 24, 39.15, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 20, 49, 875.14, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 5, 22, 10.61, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 14, 36, 55.61, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 18, 46, 574.18, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 19, 28, 905.87, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 7, 60, 72.38, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 18, 42, 603.38, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 1, 13, 72.81, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 2, 54, 57.01, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 6, 38, 74.62, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 9, 9, 113.07, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 4, 9, 16.86, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 13, 9, 61.21, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 14, 25, 55.46, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 15, 40, 35.67, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 16, 44, 495.08, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 3, 11, 28.71, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 14, 47, 45.86, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 18, 40, 689.73, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 19, 40, 846.93, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 20, 28, 1053.37, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 17, 35, 302.42, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 19, 18, 882.44, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 1, 26, 63.14, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 6, 16, 99.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 9, 41, 120.72, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 10, 9, 175.06, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 4, 36, 19.77, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 7, 32, 68.75, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 12, 24, 33.12, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 17, 48, 359.09, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 1, 41, 64.46, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 3, 12, 25.40, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 11, 25, 34.99, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 14, 44, 52.54, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 15, 45, 32.07, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 17, 17, 387.46, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 20, 27, 892.25, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 5, 27, 12.86, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 11, 45, 36.92, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 15, 24, 32.61, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 19, 9, 1000.18, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 20, 22, 976.30, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 2, 33, 60.61, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 8, 44, 176.32, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 15, 28, 38.19, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 3, 49, 29.53, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 5, 57, 11.06, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 10, 52, 238.99, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 11, 47, 38.70, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 13, 38, 45.30, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 5, 56, 14.74, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 13, 49, 58.68, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 20, 15, 832.70, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 7, 54, 76.81, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 12, 38, 38.63, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 15, 15, 36.96, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 16, 34, 518.91, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 1, 37, 63.71, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 2, 28, 53.95, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 13, 25, 61.83, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 14, 29, 63.09, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 3, 20, 28.46, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 4, 23, 19.06, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 15, 45, 33.26, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 16, 44, 446.10, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 20, 43, 956.93, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 6, 34, 72.14, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 15, 56, 28.60, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 16, 50, 520.09, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 6, 10, 94.40, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 11, 38, 36.38, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 13, 28, 61.71, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 16, 10, 459.70, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 17, 57, 296.96, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 6, 44, 103.14, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 12, 55, 46.43, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 14, 60, 61.45, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 15, 22, 34.78, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 20, 33, 784.26, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[detalle_pedidos] ON;
INSERT INTO [dbo].[detalle_pedidos] ([id_detalle], [id_pedido], [id_producto], [cantidad], [precio_unitario], [subtotal], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 11, 1, 59.00, 59.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 1, 9, 2, 169.00, 338.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 1, 8, 4, 299.00, 1196.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 1, 4, 5, 29.00, 145.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 2, 3, 5, 39.00, 195.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 2, 11, 5, 59.00, 295.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 2, 12, 3, 59.00, 177.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 2, 20, 3, 1399.00, 4197.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 3, 20, 1, 1399.00, 1399.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 3, 3, 3, 39.00, 117.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 4, 5, 5, 19.00, 95.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 4, 14, 1, 79.00, 79.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 5, 17, 2, 499.00, 998.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 6, 20, 3, 1399.00, 4197.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 6, 1, 4, 99.00, 396.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 6, 16, 2, 699.00, 1398.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 6, 10, 4, 299.00, 1196.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 7, 11, 2, 59.00, 118.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 7, 12, 3, 59.00, 177.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 7, 13, 5, 79.00, 395.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 8, 11, 3, 59.00, 177.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 8, 19, 2, 1499.00, 2998.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 9, 16, 4, 699.00, 2796.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 9, 1, 5, 99.00, 495.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 9, 3, 4, 39.00, 156.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (26, 10, 13, 4, 79.00, 316.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (27, 10, 12, 1, 59.00, 59.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (28, 10, 2, 5, 89.00, 445.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (29, 11, 4, 3, 29.00, 87.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (30, 11, 13, 3, 79.00, 237.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (31, 12, 11, 2, 59.00, 118.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (32, 12, 20, 4, 1399.00, 5596.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (33, 13, 20, 4, 1399.00, 5596.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (34, 14, 2, 1, 89.00, 89.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (35, 14, 19, 2, 1499.00, 2998.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (36, 15, 17, 4, 499.00, 1996.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (37, 15, 13, 5, 79.00, 395.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (38, 15, 11, 3, 59.00, 177.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (39, 15, 6, 5, 129.00, 645.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (40, 16, 11, 3, 59.00, 177.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (41, 16, 16, 1, 699.00, 699.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (42, 16, 12, 5, 59.00, 295.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (43, 16, 9, 5, 169.00, 845.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (44, 17, 16, 5, 699.00, 3495.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (45, 17, 7, 3, 119.00, 357.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (46, 17, 19, 5, 1499.00, 7495.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (47, 18, 1, 2, 99.00, 198.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (48, 18, 18, 4, 999.00, 3996.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (49, 19, 11, 1, 59.00, 59.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (50, 19, 10, 5, 299.00, 1495.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (51, 19, 2, 2, 89.00, 178.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (52, 20, 11, 3, 59.00, 177.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (53, 21, 9, 3, 169.00, 507.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (54, 21, 6, 5, 129.00, 645.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (55, 21, 1, 2, 99.00, 198.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (56, 21, 11, 2, 59.00, 118.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (57, 22, 9, 4, 169.00, 676.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (58, 23, 9, 3, 169.00, 507.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (59, 24, 10, 3, 299.00, 897.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (60, 25, 8, 5, 299.00, 1495.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (61, 25, 3, 4, 39.00, 156.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (62, 26, 19, 2, 1499.00, 2998.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (63, 26, 18, 2, 999.00, 1998.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (64, 27, 3, 4, 39.00, 156.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (65, 27, 17, 2, 499.00, 998.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (66, 27, 15, 5, 49.00, 245.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (67, 27, 2, 4, 89.00, 356.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (68, 28, 18, 1, 999.00, 999.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (69, 29, 13, 3, 79.00, 237.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (70, 29, 3, 1, 39.00, 39.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (71, 29, 18, 2, 999.00, 1998.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (72, 29, 5, 5, 19.00, 95.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (73, 30, 9, 1, 169.00, 169.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (74, 30, 7, 1, 119.00, 119.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (75, 31, 3, 1, 39.00, 39.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (76, 31, 19, 1, 1499.00, 1499.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (77, 32, 17, 1, 499.00, 499.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (78, 33, 2, 1, 89.00, 89.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (79, 34, 1, 1, 99.00, 99.00, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (80, 35, 2, 4, 89.00, 356.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (81, 36, 12, 1, 59.00, 59.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (82, 37, 3, 10, 39.00, 390.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (83, 38, 2, 1, 89.00, 89.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (84, 39, 3, 5, 39.00, 195.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (85, 40, 2, 4, 89.00, 356.00, 10, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), NULL, NULL),
    (86, 41, 4, 8, 29.00, 232.00, 10, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), NULL, NULL),
    (87, 42, 7, 1, 119.00, 119.00, 10, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[detalle_pedidos] OFF;
INSERT INTO [dbo].[detalle_recepcion] ([ID_Recepcion], [ID_Pieza], [Cantidad_Recibida], [Cantidad_Rechazada], [ID_MotivoRechazo], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 8, 19, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (1, 10, 32, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 5, 47, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 16, 19, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 19, 18, 3, 3, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 1, 41, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 9, 8, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 13, 54, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 20, 52, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 6, 52, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 9, 56, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 10, 19, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 16, 9, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 5, 22, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 14, 36, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 18, 46, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 19, 27, 1, 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 7, 60, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 18, 39, 3, 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 4, 8, 1, 5, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 13, 9, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 14, 25, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 15, 40, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 16, 44, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 17, 35, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 19, 18, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 1, 26, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 6, 16, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 9, 41, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 10, 9, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 4, 36, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 7, 32, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 12, 24, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 17, 48, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 17, 17, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 20, 27, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 5, 27, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 11, 45, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 15, 24, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 19, 9, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 20, 22, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 2, 33, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 8, 44, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 15, 28, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 3, 49, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 5, 57, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 10, 52, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 11, 47, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 13, 35, 3, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 7, 54, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 12, 38, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 15, 12, 3, 3, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 16, 34, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 1, 37, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 2, 28, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 13, 25, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 14, 29, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 3, 20, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 4, 23, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 15, 45, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 16, 37, 7, 3, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 20, 43, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 6, 34, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 15, 56, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 16, 50, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 6, 44, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 12, 55, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 14, 60, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 15, 22, 0, NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 20, 28, 5, 2, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[direcciones_envio] ON;
INSERT INTO [dbo].[direcciones_envio] ([IdDirecciones_Envio], [IdCliente], [IdColonia], [CalleNumero], [Referencias], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 20, N'Avenida Michoacán de Ocampo 433 Edif. 200 , Depto. 379', N'Nave industrial, acceso por puerta 2', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 2, 1, N'Periférico Mozambique 831 727', N'Nave industrial, acceso por puerta 2', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 3, 30, N'Calle Federación de Rusia 231 Interior 665', N'Esquina con Av. Industrial', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 4, 30, N'Diagonal Tabasco 893 Edif. 734 , Depto. 670', N'Nave industrial, acceso por puerta 2', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 4, 28, N'Diagonal Guanajuato 298 Interior 069', N'Esquina con Av. Industrial', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 5, 27, N'Cerrada Coahuila de Zaragoza 003 Edif. 309 , Depto. 232', N'Portón negro, junto a la tienda', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 6, 22, N'Boulevard Baja California 966 Interior 319', N'Entre calle Hidalgo y Juárez', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 6, 30, N'Circunvalación Zapata 905 865', N'Frente a la plaza principal', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 7, 2, N'Retorno Yucatán 694 Interior 531', N'Frente a la plaza principal', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 7, 2, N'Cerrada Norte Vargas 650 Edif. 752 , Depto. 735', N'Nave industrial, acceso por puerta 2', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 8, 10, N'Pasaje Sur Cabán 363 Interior 495', N'Nave industrial, acceso por puerta 2', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 9, 10, N'Boulevard Guerrero 374 989', N'Portón negro, junto a la tienda', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 10, 15, N'Andador Uribe 271 Interior 094', N'Portón negro, junto a la tienda', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 11, 25, N'Pasaje Norte Luevano 649 Edif. 909 , Depto. 133', N'Frente a la plaza principal', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 11, 27, N'Callejón Grijalva 812 067', N'Entre calle Hidalgo y Juárez', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 12, 6, N'Boulevard Sur Córdova 210 Interior 249', N'Frente a la plaza principal', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 13, 24, N'Retorno Morelos 139 904', N'A un costado de la gasolinera', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 13, 11, N'Peatonal Papua Nueva Guinea 742 Edif. 967 , Depto. 175', N'Nave industrial, acceso por puerta 2', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 14, 9, N'Calzada Sisneros 977 Interior 034', N'A un costado de la gasolinera', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 15, 14, N'Avenida Sur Carrera 127 Interior 484', N'Esquina con Av. Industrial', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 16, 22, N'Ampliación Nuevo León 499 Edif. 727 , Depto. 875', N'Portón negro, junto a la tienda', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 16, 24, N'Pasaje Norte Esparza 396 Edif. 360 , Depto. 576', N'Portón negro, junto a la tienda', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 17, 11, N'Calle Parra 217 Edif. 459 , Depto. 615', N'Nave industrial, acceso por puerta 2', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 17, 8, N'Viaducto Zacatecas 091 Edif. 343 , Depto. 161', N'Entre calle Hidalgo y Juárez', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 18, 21, N'Pasaje Singapur 740 Interior 748', N'Frente a la plaza principal', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (26, 19, 6, N'Prolongación Norte Velasco 406 Interior 409', N'Frente a la plaza principal', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (27, 20, 20, N'Callejón Morelos 451 Interior 712', N'Esquina con Av. Industrial', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (28, 20, 16, N'Privada Norte Bustamante 048 Interior 175', N'Esquina con Av. Industrial', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (29, 1, 20, N'Almapola', N'Casa blanca porton cafe', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (30, 22, 23, N'Las Torres #5773', N'Casa marron de dos pisos', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (31, 22, 2, N'alamo', N'casa de 2 pisos naranja', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (32, 28, 25, N'csydgi', NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (33, 30, 23, N'Parras #564, Col. Sinfuegos', N'Casa blanca, porton cafe', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[direcciones_envio] OFF;
SET IDENTITY_INSERT [dbo].[direcciones_facturacion] ON;
INSERT INTO [dbo].[direcciones_facturacion] ([IdDireccion_Facturacion], [IdCliente], [IdColonia], [CalleNumero], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 20, N'Prolongación Norte Rivero 738 Interior 721', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 2, 21, N'Eje vial Sur Olivo 632 Interior 016', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 3, 20, N'Retorno Norte Ulibarri 277 Interior 434', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 3, 15, N'Circuito Mauritania 434 558', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 4, 1, N'Andador Sur Peres 909 Interior 670', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 5, 9, N'Viaducto Porras 720 465', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 5, 17, N'Continuación Norte Ojeda 641 Interior 708', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 6, 21, N'Prolongación Gamez 452 Interior 991', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 7, 6, N'Ampliación Tabasco 165 Interior 726', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 8, 7, N'Circuito Nayarit 083 Edif. 136 , Depto. 783', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 9, 21, N'Eje vial Querétaro 744 Interior 431', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 10, 29, N'Calzada Lucio 524 082', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 11, 13, N'Pasaje Norte Enríquez 471 167', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 11, 8, N'Calle Córdova 413 Edif. 186 , Depto. 999', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 12, 13, N'Andador México 471 Interior 349', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 13, 2, N'Boulevard Norte Maestas 648 Edif. 877 , Depto. 190', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 14, 29, N'Continuación Chiapas 567 468', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 14, 23, N'Avenida Norte Hernádez 168 Interior 087', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 15, 6, N'Pasaje Zacatecas 093 248', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 16, 21, N'Peatonal Sur Reyes 263 Edif. 982 , Depto. 146', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 17, 15, N'Peatonal Armenia 895 171', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 18, 5, N'Callejón Norte Anaya 504 556', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 18, 11, N'Periférico Malasia 222 Edif. 196 , Depto. 937', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 19, 13, N'Pasaje Montaño 464 Edif. 743 , Depto. 671', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 20, 27, N'Circunvalación Sur Zepeda 339 Interior 421', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (26, 20, 13, N'Pasaje Baja California Sur 521 Edif. 456 , Depto. 232', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (27, 1, 23, N'Manuel de la Fuente#1004', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[direcciones_facturacion] OFF;
SET IDENTITY_INSERT [dbo].[empleados] ON;
INSERT INTO [dbo].[empleados] ([IdEmpleado], [Nombres], [App], [Apm], [RFC], [CURP], [NSS], [IdPuesto], [IdTurno], [IdEstatus], [Fecha_Ingreso], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Juan', N'Terán', N'Rangel', N'YADE291210AR4', N'MOTO680412MASFWY02', N'24593540933', 11, 3, 1, CONVERT(date, N'2026-04-20', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'Eduardo', N'Quintero', N'Urbina', N'JOFO2403100GW', N'YEQD170930MNEYJE07', N'84016915294', 10, 3, 1, CONVERT(date, N'2026-09-29', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'Nicolás', N'de la Crúz', N'Palomo', N'YUAT761216KV1', N'DIZJ760517HCCKXC01', N'28075126988', 11, 1, 1, CONVERT(date, N'2022-02-01', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Abelardo', N'Orellana', N'Jaimes', N'YUYE1707298UZ', N'FIQT170919MJCWJWA6', N'59543691063', 14, 3, 1, CONVERT(date, N'2024-06-29', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Inés', N'Correa', N'Espinal', N'LOQO5103317FE', N'CIAS400628HMCBDW01', N'08947488840', 12, 1, 1, CONVERT(date, N'2019-05-20', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, N'Zeferino', N'Báez', N'Arteaga', N'KAQH900515HVD', N'REXS751003MMNTRG09', N'65206709324', 16, 1, 1, CONVERT(date, N'2023-03-08', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, N'Emiliano', N'Escamilla', N'Barrientos', N'NOOX911106363', N'MIZD200211HHGJWO05', N'87513019650', 10, 2, 1, CONVERT(date, N'2026-06-09', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, N'Mercedes', N'Gurule', N'Véliz', N'HAOZ911011Z63', N'UUAC160409HGTRTP02', N'80531095638', 8, 2, 1, CONVERT(date, N'2023-09-03', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, N'Liliana', N'Mata', N'Ibarra', N'FOAM380830GTI', N'NUVW020105MDGJMGA6', N'92304043521', 16, 1, 1, CONVERT(date, N'2022-03-25', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, N'Guillermo', N'Macías', N'Reyna', N'XIBB531123UWX', N'FAQC130311HCSYDVA6', N'10580192259', 11, 2, 1, CONVERT(date, N'2019-09-18', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, N'Diego', N'Terrazas', N'Gallardo', N'SEST79091825Q', N'VUSQ461216MMSJNH04', N'17084440035', 17, 3, 1, CONVERT(date, N'2022-01-03', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, N'Rufino', N'Cotto', N'Quezada', N'JOKY24050240T', N'TUDC841017HNELGL03', N'91783886673', 12, 1, 1, CONVERT(date, N'2018-12-06', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, N'Virginia', N'Urrutia', N'Luna', N'FORW010224JX0', N'VUJV241217HCMLFD00', N'18143317545', 10, 2, 1, CONVERT(date, N'2025-03-06', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, N'María Luisa', N'Cortés', N'Jurado', N'WIGV490318GWV', N'IACU930307MNTCBK07', N'27439133367', 11, 2, 1, CONVERT(date, N'2024-09-16', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, N'Sandra', N'Jaime', N'Santiago', N'XORW770509RZ0', N'DAWE450115HSPXWE02', N'07811169403', 8, 4, 1, CONVERT(date, N'2025-12-01', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, N'Rodolfo', N'Armendáriz', N'Acosta', N'ZALG560405F6M', N'YUNT151024HMNHHNA8', N'17338126489', 9, 1, 1, CONVERT(date, N'2025-03-02', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, N'Esparta', N'Ureña', N'Ponce', N'ZOZV870315FHA', N'ZAMB120306MMCJSL02', N'15880924434', 16, 3, 1, CONVERT(date, N'2023-07-04', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, N'Arturo', N'Negrón', N'Verduzco', N'HAVG860123PLH', N'CILU310107MQOBFI04', N'56051650515', 15, 2, 1, CONVERT(date, N'2021-12-18', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, N'Aurelio', N'Muñiz', N'Gaitán', N'BATN030910MKR', N'TUDM441028HMSCRA07', N'86451391741', 18, 2, 1, CONVERT(date, N'2026-05-20', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, N'Cristina', N'Correa', N'Granado', N'VITK3212247JW', N'JOKM190923MCMJRVA1', N'23035229394', 2, 4, 1, CONVERT(date, N'2025-02-16', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, N'Ketzy Madai', N'Castellanos', N'Linares', N'35172787BN3', N'KMCL74856675FSGQ', N'35172663kdn', 15, 1, 1, CONVERT(date, N'2018-04-12', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, N'Gael', N'Martinez', N'Alvarado', N'15R3GSKUG7', N'AQWDEDYGHGD', N'QJWTF362HUQ', 7, 2, 1, CONVERT(date, N'2026-12-02', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, N'Gael', N'Martinez', N'Alvarado', N'15R3GSKUG7', N'AQWDEDYGHGD', N'QJWTF362HUQ', 7, 2, 1, CONVERT(date, N'2026-12-02', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[empleados] OFF;
SET IDENTITY_INSERT [dbo].[equiposcliente] ON;
INSERT INTO [dbo].[equiposcliente] ([IdEquipo], [IdCliente], [IdMarcaMaquina], [IdModeloMaquina], [NumeroSerie], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 5, 7, N'SN-4965-GROE', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 1, 9, 2, N'SN-0985-NOPE', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 2, 10, 9, N'SN-7461-ICCT', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 3, 5, 7, N'SN-7113-IIYD', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 4, 9, 6, N'SN-5869-VUJA', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 4, 8, 4, N'SN-1796-RCSX', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 5, 9, 2, N'SN-3773-XGRX', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 5, 7, 11, N'SN-8506-RMHD', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 6, 1, 8, N'SN-1390-DYVP', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 6, 8, 4, N'SN-2931-WJNL', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 6, 2, 12, N'SN-3352-YMAR', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 7, 4, 14, N'SN-2284-ZLHQ', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 7, 5, 7, N'SN-0205-YYPL', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 8, 9, 13, N'SN-5024-DIVA', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 9, 10, 9, N'SN-8117-CXXG', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 9, 8, 5, N'SN-9178-ONCU', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 10, 9, 2, N'SN-8470-DEZB', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 11, 8, 4, N'SN-1771-FUMJ', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 11, 7, 11, N'SN-1249-OLJT', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 11, 1, 8, N'SN-5698-SDGM', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 12, 8, 5, N'SN-6118-UNBC', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 13, 8, 15, N'SN-3657-ZAUG', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 13, 9, 13, N'SN-5654-XJRE', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 14, 9, 2, N'SN-1111-BGVV', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 14, 8, 4, N'SN-5280-LJJV', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (26, 15, 4, 3, N'SN-1656-UDSM', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (27, 16, 8, 5, N'SN-4519-GNJQ', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (28, 16, 3, 1, N'SN-7315-JXHW', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (29, 17, 8, 4, N'SN-4936-JXNN', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (30, 17, 10, 10, N'SN-8094-BLRS', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (31, 18, 8, 4, N'SN-4550-LJKQ', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (32, 18, 2, 12, N'SN-6120-FVHN', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (33, 18, 1, 8, N'SN-6675-KXTU', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (34, 19, 8, 15, N'SN-5991-DJKW', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (35, 19, 9, 13, N'SN-9014-CQBF', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (36, 19, 4, 3, N'SN-9764-NWGH', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (37, 20, 3, 1, N'SN-5614-RRLF', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (38, 20, 4, 14, N'SN-8403-ZMDA', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (39, 20, 8, 5, N'SN-3432-WQSU', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[equiposcliente] OFF;
INSERT INTO [dbo].[estados] ([Id_estado], [id_pais], [Nombre_Estado], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, N'Coahuila', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 1, N'Nuevo León', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 1, N'Jalisco', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 1, N'Puebla', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 1, N'Tlaxcala', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 1, N'Guanajuato', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 1, N'Estado de México', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 1, N'Ciudad de México', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 1, N'Querétaro', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 2, N'Texas', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
INSERT INTO [dbo].[estatusenvio] ([IdEstatusEnvio], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Preparando', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'En tránsito', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'En reparto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Entregado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Devuelto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, N'Retrasado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
INSERT INTO [dbo].[estatusservicio] ([IdEstatusServicio], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Recibido', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'En diagnóstico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'En reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Esperando refacción', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Terminado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, N'Entregado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, N'Cancelado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[estatus_entidad] ON;
INSERT INTO [dbo].[estatus_entidad] ([id_estatus_entidad], [descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Activo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'Inactivo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'Suspendido', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[estatus_entidad] OFF;
SET IDENTITY_INSERT [dbo].[estatus_financiero] ON;
INSERT INTO [dbo].[estatus_financiero] ([id_estatus_financiero], [descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (4, N'Pendiente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Pagada', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, N'Vencida', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, N'Cancelada', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[estatus_financiero] OFF;
SET IDENTITY_INSERT [dbo].[estatus_orden_compra] ON;
INSERT INTO [dbo].[estatus_orden_compra] ([id_estatus_oc], [descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (4, N'Pendiente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, N'Cancelada', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, N'Recibida', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[estatus_orden_compra] OFF;
SET IDENTITY_INSERT [dbo].[estatus_pedidos] ON;
INSERT INTO [dbo].[estatus_pedidos] ([id_estatus_pedido], [descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Pendiente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'Pagado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'Enviado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Entregado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Cancelado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[estatus_pedidos] OFF;
SET IDENTITY_INSERT [dbo].[facturas] ON;
INSERT INTO [dbo].[facturas] ([IdFactura], [IdPedido], [idCliente], [idImpuesto], [Fecha_Facturacion], [IdDireccion_Facturacion], [SubTotal], [IdEstatus], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 2, 1, CONVERT(datetime2(0), N'2026-10-02T22:43:09', 126), 2, 1738.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (2, 2, 1, 1, CONVERT(datetime2(0), N'2026-10-06T02:40:09', 126), 1, 4864.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (3, 3, 2, 1, CONVERT(datetime2(0), N'2026-01-25T05:22:09', 126), 2, 1516.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (4, 4, 1, 1, CONVERT(datetime2(0), N'2026-02-21T05:43:09', 126), 1, 174.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (5, 5, 1, 1, CONVERT(datetime2(0), N'2026-02-03T08:43:09', 126), 1, 998.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (6, 6, 2, 2, CONVERT(datetime2(0), N'2026-01-23T08:10:09', 126), 2, 7187.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (7, 7, 1, 1, CONVERT(datetime2(0), N'2026-03-21T10:30:09', 126), 1, 690.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (8, 9, 1, 1, CONVERT(datetime2(0), N'2026-03-02T00:22:09', 126), 1, 3447.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (9, 10, 1, 1, CONVERT(datetime2(0), N'2026-04-07T11:55:09', 126), 1, 820.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (10, 11, 2, 1, CONVERT(datetime2(0), N'2026-06-21T21:08:09', 126), 2, 324.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (11, 12, 2, 1, CONVERT(datetime2(0), N'2026-02-21T02:42:09', 126), 2, 5714.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (12, 13, 2, 1, CONVERT(datetime2(0), N'2026-09-17T03:14:09', 126), 2, 5596.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (13, 14, 1, 1, CONVERT(datetime2(0), N'2026-01-01T04:42:09', 126), 1, 3087.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (14, 15, 2, 1, CONVERT(datetime2(0), N'2026-09-04T00:38:09', 126), 2, 3213.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (15, 16, 2, 1, CONVERT(datetime2(0), N'2026-06-19T18:38:09', 126), 2, 2016.00, 6, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (16, 17, 2, 1, CONVERT(datetime2(0), N'2026-10-03T04:52:09', 126), 2, 11347.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (17, 19, 1, 1, CONVERT(datetime2(0), N'2026-03-12T20:39:09', 126), 1, 1732.00, 6, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (18, 20, 2, 1, CONVERT(datetime2(0), N'2026-06-19T15:51:09', 126), 2, 177.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (19, 21, 2, 1, CONVERT(datetime2(0), N'2026-08-08T13:30:09', 126), 2, 1468.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (20, 23, 1, 1, CONVERT(datetime2(0), N'2026-03-28T08:30:09', 126), 1, 507.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (21, 24, 1, 1, CONVERT(datetime2(0), N'2026-02-27T18:02:09', 126), 1, 897.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (22, 27, 2, 1, CONVERT(datetime2(0), N'2026-02-18T02:44:09', 126), 2, 1755.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (23, 28, 1, 2, CONVERT(datetime2(0), N'2026-10-08T15:24:09', 126), 1, 999.00, 5, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (24, 29, 2, 1, CONVERT(datetime2(0), N'2026-04-11T04:54:09', 126), 2, 2369.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (25, 30, 2, 1, CONVERT(datetime2(0), N'2026-05-01T09:36:09', 126), 2, 288.00, 5, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (26, 31, 1, 1, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126), 27, 1538.00, 5, 1, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126), NULL, NULL),
    (27, 32, 1, 1, CONVERT(datetime2(0), N'2026-11-26T10:08:10', 126), 27, 499.00, 5, 1, CONVERT(datetime2(0), N'2026-11-26T10:08:10', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[facturas] OFF;
SET IDENTITY_INSERT [dbo].[guias_envio] ON;
INSERT INTO [dbo].[guias_envio] ([Id_Guia], [IdPedido], [idCliente], [IdDirecciones_Envio], [IdPaqueteria], [Numero_Rastreo], [Costo_Envio], [Fecha_Envio], [FechaEntrega_Estimada], [IdEstatusEnvio], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 2, 2, 4, N'1883552312', 286.15, CONVERT(date, N'2026-10-05', 23), CONVERT(date, N'2026-10-08', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 2, 1, 1, 4, N'4329212779', 141.82, CONVERT(date, N'2026-10-07', 23), CONVERT(date, N'2026-10-13', 23), 4, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 3, 2, 2, 6, N'9799552717', 181.56, CONVERT(date, N'2026-01-25', 23), CONVERT(date, N'2026-01-30', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 4, 1, 1, 1, N'7449058147', 328.00, CONVERT(date, N'2026-02-23', 23), CONVERT(date, N'2026-03-02', 23), 4, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 5, 1, 1, 1, N'7005411998', 187.41, CONVERT(date, N'2026-02-03', 23), CONVERT(date, N'2026-02-10', 23), 4, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 7, 1, 1, 1, N'6798079359', 360.88, CONVERT(date, N'2026-03-20', 23), CONVERT(date, N'2026-03-25', 23), 4, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 9, 1, 1, 5, N'7820715182', 126.79, CONVERT(date, N'2026-03-05', 23), CONVERT(date, N'2026-03-07', 23), 3, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 11, 2, 2, 2, N'0377889255', 712.28, CONVERT(date, N'2026-06-21', 23), CONVERT(date, N'2026-06-26', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 12, 2, 2, 1, N'4665905151', 425.74, CONVERT(date, N'2026-02-23', 23), CONVERT(date, N'2026-03-02', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 14, 1, 1, 6, N'8644925192', 723.74, CONVERT(date, N'2026-01-02', 23), CONVERT(date, N'2026-01-09', 23), 4, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 15, 2, 2, 2, N'5462914865', 901.43, CONVERT(date, N'2026-09-05', 23), CONVERT(date, N'2026-09-09', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 16, 2, 2, 3, N'2816850542', 154.92, CONVERT(date, N'2026-06-18', 23), CONVERT(date, N'2026-06-25', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 17, 2, 2, 2, N'3573322141', 163.57, CONVERT(date, N'2026-10-04', 23), CONVERT(date, N'2026-10-09', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 19, 1, 1, 4, N'8880592962', 274.64, CONVERT(date, N'2026-03-15', 23), CONVERT(date, N'2026-03-22', 23), 4, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 27, 2, 2, 1, N'2292706537', 739.02, CONVERT(date, N'2026-02-21', 23), CONVERT(date, N'2026-02-27', 23), 4, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 29, 2, 2, 6, N'9473834735', 571.89, CONVERT(date, N'2026-04-14', 23), CONVERT(date, N'2026-04-20', 23), 6, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 30, 2, 2, 6, N'9774688623', 156.72, CONVERT(date, N'2026-05-02', 23), CONVERT(date, N'2026-05-07', 23), 2, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 31, 1, 29, 1, NULL, 0.00, NULL, NULL, 1, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 32, 1, 29, 4, NULL, 150.00, NULL, NULL, 1, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 33, 22, 30, 1, NULL, 150.00, NULL, NULL, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 34, 1, 1, 1, NULL, 150.00, NULL, NULL, 1, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 35, 28, 32, 3, NULL, 150.00, NULL, NULL, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 36, 28, 32, 3, NULL, 150.00, NULL, NULL, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 37, 28, 32, 2, NULL, 150.00, NULL, NULL, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 38, 28, 32, 3, NULL, 150.00, NULL, NULL, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (26, 39, 30, 33, 1, NULL, 150.00, NULL, NULL, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (27, 40, 22, 30, 3, NULL, 150.00, NULL, NULL, 1, 10, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), NULL, NULL),
    (28, 41, 22, 30, 1, NULL, 150.00, NULL, NULL, 1, 10, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), NULL, NULL),
    (29, 42, 22, 31, 3, NULL, 150.00, NULL, NULL, 1, 10, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[guias_envio] OFF;
INSERT INTO [dbo].[historial_movimientos_inventario] ([Id_Movimiento], [Id_Pieza], [Id_TipoMovimiento], [Cantidad], [Fecha_Movimiento], [Observaciones], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 2, 6, 5, CONVERT(datetime2(0), N'2026-02-14T16:28:09', 126), N'Material obsoleto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, 20, 2, 37, CONVERT(datetime2(0), N'2026-04-10T05:17:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, 6, 4, 2, CONVERT(datetime2(0), N'2026-10-08T16:35:09', 126), N'Ajuste tras conteo cíclico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, 5, 1, 26, CONVERT(datetime2(0), N'2026-02-25T07:11:09', 126), N'Reposición de stock', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, 20, 4, 6, CONVERT(datetime2(0), N'2026-02-09T23:12:09', 126), N'Ajuste tras conteo cíclico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, 6, 3, 20, CONVERT(datetime2(0), N'2026-10-01T23:53:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, 15, 2, 21, CONVERT(datetime2(0), N'2026-04-24T22:11:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, 19, 3, 47, CONVERT(datetime2(0), N'2026-07-12T15:36:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, 7, 4, 30, CONVERT(datetime2(0), N'2026-10-14T07:09:09', 126), N'Ajuste tras conteo cíclico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, 4, 1, 46, CONVERT(datetime2(0), N'2026-09-01T18:51:09', 126), N'Recepción de orden de compra', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, 17, 4, 34, CONVERT(datetime2(0), N'2026-02-19T17:35:09', 126), N'Ajuste tras conteo cíclico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, 8, 3, 48, CONVERT(datetime2(0), N'2026-06-26T16:55:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (13, 18, 1, 28, CONVERT(datetime2(0), N'2026-06-25T00:47:09', 126), N'Reposición de stock', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (14, 13, 6, 41, CONVERT(datetime2(0), N'2026-10-03T01:22:09', 126), N'Material obsoleto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (15, 14, 1, 37, CONVERT(datetime2(0), N'2026-08-18T05:41:09', 126), N'Reposición de stock', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (16, 13, 1, 44, CONVERT(datetime2(0), N'2026-09-13T09:04:09', 126), N'Recepción de orden de compra', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (17, 4, 1, 16, CONVERT(datetime2(0), N'2026-10-19T01:28:09', 126), N'Reposición de stock', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (18, 3, 2, 3, CONVERT(datetime2(0), N'2026-01-31T18:04:09', 126), N'Venta en mostrador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (19, 18, 2, 16, CONVERT(datetime2(0), N'2026-04-11T17:31:09', 126), N'Venta en mostrador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (20, 13, 1, 24, CONVERT(datetime2(0), N'2026-09-11T00:08:09', 126), N'Recepción de orden de compra', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (21, 9, 2, 34, CONVERT(datetime2(0), N'2026-10-19T04:47:09', 126), N'Venta en mostrador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (22, 16, 3, 21, CONVERT(datetime2(0), N'2026-09-27T23:22:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (23, 1, 3, 19, CONVERT(datetime2(0), N'2026-01-27T07:04:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (24, 17, 4, 38, CONVERT(datetime2(0), N'2026-03-04T10:05:09', 126), N'Ajuste tras conteo cíclico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (25, 4, 2, 27, CONVERT(datetime2(0), N'2026-10-30T09:17:09', 126), N'Venta en mostrador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (26, 4, 6, 22, CONVERT(datetime2(0), N'2026-11-10T19:27:09', 126), N'Material obsoleto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (27, 1, 1, 34, CONVERT(datetime2(0), N'2026-07-13T03:20:09', 126), N'Recepción de orden de compra', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (28, 10, 2, 6, CONVERT(datetime2(0), N'2026-10-20T08:54:09', 126), N'Venta en mostrador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (29, 17, 6, 30, CONVERT(datetime2(0), N'2026-09-28T22:45:09', 126), N'Pieza dañada en almacén', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (30, 20, 6, 5, CONVERT(datetime2(0), N'2026-01-25T15:24:09', 126), N'Pieza dañada en almacén', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (31, 16, 2, 17, CONVERT(datetime2(0), N'2026-06-03T04:07:09', 126), N'Venta en mostrador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (32, 11, 3, 18, CONVERT(datetime2(0), N'2026-07-15T14:39:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (33, 7, 5, 10, CONVERT(datetime2(0), N'2026-09-18T11:23:09', 126), N'Pieza no compatible', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (34, 19, 3, 8, CONVERT(datetime2(0), N'2026-02-10T05:02:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (35, 16, 4, 30, CONVERT(datetime2(0), N'2026-06-29T13:46:09', 126), N'Ajuste tras conteo cíclico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (36, 16, 6, 46, CONVERT(datetime2(0), N'2026-10-22T09:58:09', 126), N'Material obsoleto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (37, 6, 2, 46, CONVERT(datetime2(0), N'2026-07-07T05:26:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (38, 16, 6, 17, CONVERT(datetime2(0), N'2026-08-14T16:26:09', 126), N'Material obsoleto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (39, 15, 5, 16, CONVERT(datetime2(0), N'2026-09-24T02:45:09', 126), N'Devolución por garantía', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (40, 4, 1, 4, CONVERT(datetime2(0), N'2026-07-21T12:39:09', 126), N'Reposición de stock', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (41, 6, 3, 38, CONVERT(datetime2(0), N'2026-07-02T14:50:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (42, 11, 2, 9, CONVERT(datetime2(0), N'2026-09-25T06:44:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (43, 5, 4, 11, CONVERT(datetime2(0), N'2026-01-22T02:59:09', 126), N'Corrección de existencias', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (44, 4, 4, 25, CONVERT(datetime2(0), N'2026-04-07T11:29:09', 126), N'Ajuste tras conteo cíclico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (45, 10, 2, 18, CONVERT(datetime2(0), N'2026-03-28T12:49:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (46, 16, 6, 32, CONVERT(datetime2(0), N'2026-04-14T23:21:09', 126), N'Pieza dañada en almacén', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (47, 10, 1, 25, CONVERT(datetime2(0), N'2026-09-02T03:39:09', 126), N'Recepción de orden de compra', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (48, 15, 6, 2, CONVERT(datetime2(0), N'2026-04-29T18:29:09', 126), N'Material obsoleto', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (49, 14, 5, 23, CONVERT(datetime2(0), N'2026-01-26T00:31:09', 126), N'Pieza no compatible', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (50, 3, 3, 2, CONVERT(datetime2(0), N'2026-05-31T21:37:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (51, 5, 3, 31, CONVERT(datetime2(0), N'2026-02-13T05:02:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (52, 7, 2, 16, CONVERT(datetime2(0), N'2026-07-11T08:17:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (53, 13, 2, 25, CONVERT(datetime2(0), N'2026-05-14T11:40:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (54, 18, 5, 48, CONVERT(datetime2(0), N'2026-05-11T22:50:09', 126), N'Pieza no compatible', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (55, 13, 5, 10, CONVERT(datetime2(0), N'2026-01-27T09:58:09', 126), N'Pieza no compatible', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (56, 16, 5, 12, CONVERT(datetime2(0), N'2026-03-05T15:46:09', 126), N'Devolución por garantía', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (57, 2, 2, 15, CONVERT(datetime2(0), N'2026-11-01T00:21:09', 126), N'Pedido de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (58, 2, 3, 13, CONVERT(datetime2(0), N'2026-09-06T06:06:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (59, 5, 3, 2, CONVERT(datetime2(0), N'2026-08-27T22:06:09', 126), N'Refacción usada en reparación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (60, 12, 1, 24, CONVERT(datetime2(0), N'2026-10-05T05:06:09', 126), N'Reposición de stock', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (61, 3, 2, 1, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126), N'Pedido 31, almacén 1', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (62, 19, 2, 1, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126), N'Pedido 31, almacén 1', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (63, 17, 2, 1, CONVERT(datetime2(0), N'2026-11-26T10:08:10', 126), N'Pedido 32, almacén 1', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (64, 13, 1, 100, CONVERT(datetime2(0), N'2026-11-26T10:11:39', 126), N'Entrada en almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (65, 2, 2, 1, CONVERT(datetime2(0), N'2026-11-26T15:21:51', 126), N'Pedido 33, almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (66, 1, 2, 1, CONVERT(datetime2(0), N'2026-11-27T13:32:57', 126), N'Pedido 34, almacén 2', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (67, 9, 1, 50, CONVERT(datetime2(0), N'2026-11-29T13:15:24', 126), N'Entrada en almacén 1. Inventario', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (68, 21, 1, 25, CONVERT(datetime2(0), N'2026-12-01T15:01:24', 126), N'Entrada en almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (69, 12, 1, 2, CONVERT(datetime2(0), N'2026-12-02T17:46:33', 126), N'Entrada en almacén 2', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (70, 2, 2, 4, CONVERT(datetime2(0), N'2026-12-02T19:28:04', 126), N'Pedido 35, almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (71, 12, 2, 1, CONVERT(datetime2(0), N'2026-12-04T16:35:13', 126), N'Pedido 36, almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (72, 3, 2, 10, CONVERT(datetime2(0), N'2026-12-04T16:35:40', 126), N'Pedido 37, almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (73, 2, 2, 1, CONVERT(datetime2(0), N'2026-12-07T10:23:58', 126), N'Pedido 38, almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (74, 3, 2, 5, CONVERT(datetime2(0), N'2026-12-07T11:38:01', 126), N'Pedido 39, almacén 1', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (75, 2, 2, 4, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), N'Pedido 40, almacén 1', 10, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), NULL, NULL),
    (76, 4, 2, 8, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), N'Pedido 41, almacén 2', 10, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), NULL, NULL),
    (77, 7, 2, 1, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), N'Pedido 42, almacén 1', 10, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), NULL, NULL);
INSERT INTO [dbo].[impuestos] ([IdImpuesto], [Nombre_Impuesto], [Porcentaje], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'IVA 16%', 16.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'IVA 8% (frontera)', 8.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'IVA tasa 0%', 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Retención ISR', 10.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Retención IVA', 10.67, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
INSERT INTO [dbo].[inventario_fisico] ([Id_Inventario], [Id_Pieza], [Id_Almacen], [Cantidad_Actual], [Stock_Minimo], [Stock_Maximo], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 13, 1, 175, 17, 68, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-26T10:11:39', 126)),
    (2, 7, 1, 44, 16, 112, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 10, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126)),
    (3, 15, 1, 104, 10, 60, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (4, 3, 1, 70, 7, 35, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 18, CONVERT(datetime2(0), N'2026-12-07T11:38:01', 126)),
    (5, 17, 1, 14, 15, 75, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-26T10:08:10', 126)),
    (6, 12, 1, 13, 14, 70, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 16, CONVERT(datetime2(0), N'2026-12-04T16:35:13', 126)),
    (7, 2, 1, 78, 16, 80, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 10, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126)),
    (8, 9, 1, 103, 17, 136, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-29T13:15:24', 126)),
    (9, 5, 1, 73, 9, 63, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (10, 8, 1, 23, 18, 126, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (11, 20, 1, 71, 10, 50, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (12, 10, 1, 36, 20, 100, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (13, 11, 1, 40, 10, 70, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (14, 18, 1, 110, 6, 36, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (15, 19, 1, 61, 5, 25, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126)),
    (16, 1, 2, 36, 12, 48, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-27T13:32:57', 126)),
    (17, 20, 2, 28, 13, 104, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (18, 15, 2, 21, 14, 98, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (19, 12, 2, 72, 20, 160, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-12-02T17:46:33', 126)),
    (20, 14, 2, 73, 8, 32, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (21, 2, 2, 99, 13, 104, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (22, 18, 2, 69, 16, 64, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (23, 9, 2, 69, 19, 95, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (24, 11, 2, 13, 18, 90, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (25, 13, 2, 111, 14, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (26, 19, 2, 33, 19, 114, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (27, 6, 2, 56, 7, 28, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (28, 5, 2, 26, 12, 96, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (29, 8, 2, 110, 16, 128, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (30, 4, 2, 13, 18, 144, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 10, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126)),
    (31, 8, 3, 17, 8, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (32, 1, 3, 35, 6, 30, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (33, 13, 3, 31, 9, 45, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (34, 5, 3, 106, 15, 75, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (35, 17, 3, 62, 17, 85, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (36, 10, 3, 80, 13, 91, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (37, 2, 3, 57, 17, 68, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (38, 16, 3, 51, 7, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (39, 11, 3, 88, 13, 78, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (40, 6, 3, 62, 19, 114, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (41, 3, 3, 111, 5, 20, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (42, 19, 3, 81, 19, 114, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (43, 14, 3, 101, 7, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (44, 9, 3, 27, 17, 119, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (45, 18, 3, 63, 11, 66, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (46, 18, 4, 58, 19, 76, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (47, 16, 4, 25, 18, 90, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (48, 2, 4, 20, 14, 84, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (49, 8, 4, 83, 7, 42, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (50, 14, 4, 10, 13, 78, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (51, 20, 4, 6, 10, 70, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (52, 3, 4, 92, 14, 70, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (53, 15, 4, 83, 18, 72, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (54, 4, 4, 0, 8, 40, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (55, 17, 4, 9, 20, 100, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (56, 5, 4, 66, 12, 84, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (57, 9, 4, 1, 5, 30, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (58, 11, 4, 110, 8, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (59, 10, 4, 61, 9, 36, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (60, 13, 4, 49, 12, 48, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (61, 7, 5, 56, 10, 60, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (62, 2, 5, 80, 11, 55, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (63, 18, 5, 78, 18, 126, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (64, 17, 5, 11, 11, 44, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (65, 16, 5, 96, 9, 36, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (66, 6, 5, 44, 17, 119, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (67, 1, 5, 101, 15, 75, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (68, 20, 5, 35, 12, 48, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (69, 11, 5, 70, 12, 96, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (70, 15, 5, 99, 14, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (71, 12, 5, 26, 14, 112, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (72, 5, 5, 95, 11, 77, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (73, 4, 5, 82, 14, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (74, 8, 5, 63, 12, 84, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (75, 3, 5, 30, 8, 56, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (76, 21, 1, 25, NULL, NULL, 7, CONVERT(datetime2(0), N'2026-12-01T15:01:24', 126), 7, NULL);
INSERT INTO [dbo].[marcas_maquinas] ([Id_MarcaMaquina], [Nombre_Marca], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Picanol', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (2, N'Itema', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (3, N'Dornier', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (4, N'Tsudakoma', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (5, N'Toyota', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (6, N'Karl Mayer', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (7, N'Santoni', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (8, N'Mayer & Cie', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (9, N'Jakob Müller', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (10, N'Juki', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (11, N'TOWA', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL),
    (12, N'Casa Diaz', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:33', 126), NULL, NULL);
INSERT INTO [dbo].[metodos_pago] ([Id_MetodoPago], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Efectivo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Transferencia SPEI', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Tarjeta de crédito', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Tarjeta de débito', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Cheque', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, N'Depósito bancario', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[modelos_maquina] ([Id_ModeloMaquina], [Id_MarcaMaquina], [Id_TipoMaquina], [Nombre_Modelo], [anio_Lanzamiento], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 3, 5, N'DO-9424', 2017, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 9, 5, N'JA-106', 2014, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 4, 6, N'TS-7143', 2019, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 8, 4, N'MA-7344', 2021, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 8, 2, N'MA-2880', 2014, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 9, 2, N'JA-5591', 2012, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 5, 4, N'TO-3780', 2009, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 1, 4, N'PI-857', 2020, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 10, 8, N'JU-1293', 2018, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 10, 7, N'JU-3285', 2020, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 7, 3, N'SA-4097', 2005, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 2, 4, N'IT-7065', 2010, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 9, 1, N'JA-7711', 2022, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 4, 8, N'TS-2088', 2009, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 8, 9, N'MA-8802', 2024, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 11, NULL, N'601 T', NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 12, NULL, N'CD-4L', NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 12, NULL, N'CD-20L', NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 10, NULL, N'JU-4005', NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 10, NULL, N'JU-4473', NULL, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[monedas] ([Id_Moneda], [Nombre_Moneda], [Simbolo], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Peso mexicano', N'$', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Dólar estadounidense', N'US$', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Euro', N'€', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[motivos_rechazo] ([ID_MotivoRechazo], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Pieza dañada', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Cantidad incorrecta', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Pieza equivocada', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Empaque dañado', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Fuera de especificación', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[municipios] ([Id_municipio], [id_Estado], [Nombre_municipio], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, N'Monclova', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 1, N'Saltillo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 1, N'Torreón', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 1, N'Frontera', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 1, N'Castaños', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 1, N'Ramos Arizpe', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 2, N'Monterrey', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 2, N'San Nicolás de los Garza', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 2, N'Guadalupe', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 2, N'Apodaca', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 2, N'San Pedro Garza García', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 3, N'Guadalajara', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 3, N'Zapopan', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 3, N'Tlaquepaque', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 4, N'Puebla', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 4, N'Tehuacán', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 4, N'San Martín Texmelucan', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 5, N'Tlaxcala', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 5, N'Apizaco', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 5, N'Chiautempan', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 6, N'León', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 6, N'Celaya', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 6, N'Irapuato', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 7, N'Toluca', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (25, 7, N'Naucalpan de Juárez', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (26, 7, N'Tlalnepantla de Baz', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (27, 8, N'Iztapalapa', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (28, 8, N'Benito Juárez', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (29, 8, N'Azcapotzalco', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (30, 9, N'Querétaro', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (31, 9, N'San Juan del Río', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (32, 10, N'Laredo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (33, 10, N'San Antonio', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[ordenesservicio] ON;
INSERT INTO [dbo].[ordenesservicio] ([IdOrdenServicio], [IdEquipo], [IdTipoServicios], [Fecha_Recepcion], [FechaEntrega_Estimada], [IdEstatusServicio], [FallaReportada], [Costo_Mano_Obra], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 4, 2, CONVERT(datetime2(0), N'2026-09-12T23:38:09', 126), CONVERT(datetime2(0), N'2026-09-30T23:38:09', 126), 6, N'Fuga de aire en el sistema neumático', 1790.09, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 12, 6, CONVERT(datetime2(0), N'2026-06-21T21:55:09', 126), CONVERT(datetime2(0), N'2026-07-06T21:55:09', 126), 6, N'Sensor de paro no responde', 3398.07, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 4, 5, CONVERT(datetime2(0), N'2026-08-26T18:42:09', 126), CONVERT(datetime2(0), N'2026-09-10T18:42:09', 126), 6, N'Sobrecalentamiento del motor', 3777.31, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 18, 4, CONVERT(datetime2(0), N'2026-06-26T16:58:09', 126), CONVERT(datetime2(0), N'2026-06-29T16:58:09', 126), 2, N'Ruido anormal en el motor', 1507.20, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 8, 6, CONVERT(datetime2(0), N'2026-08-26T16:38:09', 126), CONVERT(datetime2(0), N'2026-09-12T16:38:09', 126), 6, N'Fallo de sincronía en el cabezal', 4628.10, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 31, 3, CONVERT(datetime2(0), N'2026-07-15T13:00:09', 126), CONVERT(datetime2(0), N'2026-07-23T13:00:09', 126), 7, N'Desajuste en la tensión del tejido', 2274.47, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 38, 6, CONVERT(datetime2(0), N'2026-11-07T08:16:09', 126), CONVERT(datetime2(0), N'2026-11-22T08:16:09', 126), 6, N'Fuga de aire en el sistema neumático', 1287.33, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 9, 6, CONVERT(datetime2(0), N'2026-09-28T17:01:09', 126), CONVERT(datetime2(0), N'2026-10-17T17:01:09', 126), 3, N'Salto de puntada', 1481.89, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 31, 6, CONVERT(datetime2(0), N'2026-07-18T05:48:09', 126), CONVERT(datetime2(0), N'2026-08-04T05:48:09', 126), 5, N'No enciende / falla eléctrica', 390.67, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 18, 4, CONVERT(datetime2(0), N'2026-06-06T00:35:09', 126), CONVERT(datetime2(0), N'2026-06-10T00:35:09', 126), 6, N'Desajuste en la tensión del tejido', 6249.68, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 1, 6, CONVERT(datetime2(0), N'2026-08-06T23:21:09', 126), CONVERT(datetime2(0), N'2026-08-13T23:21:09', 126), 1, N'Ruido anormal en el motor', 3424.13, 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 37, 4, CONVERT(datetime2(0), N'2026-09-14T09:54:09', 126), CONVERT(datetime2(0), N'2026-09-24T09:54:09', 126), 6, N'No enciende / falla eléctrica', 6033.58, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 16, 5, CONVERT(datetime2(0), N'2026-08-02T14:32:09', 126), CONVERT(datetime2(0), N'2026-08-16T14:32:09', 126), 2, N'Sensor de paro no responde', 2390.14, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 5, 3, CONVERT(datetime2(0), N'2026-10-29T13:24:09', 126), CONVERT(datetime2(0), N'2026-11-12T13:24:09', 126), 3, N'Desajuste en la tensión del tejido', 532.20, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 18, 2, CONVERT(datetime2(0), N'2026-08-28T09:06:09', 126), CONVERT(datetime2(0), N'2026-09-11T09:06:09', 126), 1, N'Rotura constante de hilo', 4898.88, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 7, 2, CONVERT(datetime2(0), N'2026-08-25T02:28:09', 126), CONVERT(datetime2(0), N'2026-08-29T02:28:09', 126), 6, N'Rotura constante de hilo', 3000.52, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 36, 2, CONVERT(datetime2(0), N'2026-08-29T03:27:09', 126), CONVERT(datetime2(0), N'2026-09-18T03:27:09', 126), 6, N'Sensor de paro no responde', 1392.93, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 16, 6, CONVERT(datetime2(0), N'2026-07-11T14:28:09', 126), CONVERT(datetime2(0), N'2026-07-28T14:28:09', 126), 3, N'Vibración excesiva', 4142.51, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 39, 6, CONVERT(datetime2(0), N'2026-05-28T21:43:09', 126), CONVERT(datetime2(0), N'2026-06-05T21:43:09', 126), 3, N'Salto de puntada', 2282.23, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 36, 1, CONVERT(datetime2(0), N'2026-09-20T22:17:09', 126), CONVERT(datetime2(0), N'2026-10-06T22:17:09', 126), 2, N'Fallo de sincronía en el cabezal', 3046.50, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 25, 1, CONVERT(datetime2(0), N'2026-09-07T19:42:09', 126), CONVERT(datetime2(0), N'2026-09-23T19:42:09', 126), 6, N'Vibración excesiva', 3297.29, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 26, 3, CONVERT(datetime2(0), N'2026-09-29T20:12:09', 126), CONVERT(datetime2(0), N'2026-10-14T20:12:09', 126), 1, N'Ruido anormal en el motor', 414.87, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 33, 2, CONVERT(datetime2(0), N'2026-08-03T02:02:09', 126), CONVERT(datetime2(0), N'2026-08-16T02:02:09', 126), 5, N'No enciende / falla eléctrica', 3319.04, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 29, 3, CONVERT(datetime2(0), N'2026-07-13T13:23:09', 126), CONVERT(datetime2(0), N'2026-07-17T13:23:09', 126), 6, N'Fuga de aire en el sistema neumático', 624.80, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (25, 12, 2, CONVERT(datetime2(0), N'2026-07-25T02:37:09', 126), CONVERT(datetime2(0), N'2026-08-09T02:37:09', 126), 6, N'Sobrecalentamiento del motor', 529.53, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[ordenesservicio] OFF;
SET IDENTITY_INSERT [dbo].[ordenes_compra] ON;
INSERT INTO [dbo].[ordenes_compra] ([ID_Orden], [ID_Proveedor], [Fecha_Emision], [ID_Moneda], [ID_Estatus], [Total_Orden], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 5, CONVERT(date, N'2026-05-08', 23), 2, 8, 11787.69, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 2, CONVERT(date, N'2026-10-17', 23), 2, 8, 30258.86, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 4, CONVERT(date, N'2026-08-01', 23), 3, 8, 56347.62, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 10, CONVERT(date, N'2026-03-28', 23), 2, 8, 18654.66, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 4, CONVERT(date, N'2026-07-10', 23), 1, 7, 49404.49, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 4, CONVERT(date, N'2026-03-24', 23), 1, 8, 54012.02, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 1, CONVERT(date, N'2026-09-06', 23), 2, 8, 29684.76, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 2, CONVERT(date, N'2026-11-04', 23), 1, 4, 7878.26, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 11, CONVERT(date, N'2026-07-12', 23), 1, 8, 25299.45, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 5, CONVERT(date, N'2026-09-03', 23), 1, 4, 93431.99, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 9, CONVERT(date, N'2026-10-25', 23), 1, 8, 26468.62, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 12, CONVERT(date, N'2026-06-02', 23), 1, 8, 9750.70, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 5, CONVERT(date, N'2026-07-22', 23), 1, 8, 20942.92, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 1, CONVERT(date, N'2026-10-20', 23), 1, 4, 7577.32, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 1, CONVERT(date, N'2026-09-12', 23), 3, 8, 30677.57, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 7, CONVERT(date, N'2026-09-22', 23), 1, 8, 33271.48, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 8, CONVERT(date, N'2026-10-12', 23), 1, 8, 10827.53, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 12, CONVERT(date, N'2026-05-22', 23), 1, 8, 18045.17, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 3, CONVERT(date, N'2026-05-22', 23), 2, 4, 16191.26, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 9, CONVERT(date, N'2026-04-21', 23), 2, 8, 23813.02, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 6, CONVERT(date, N'2026-10-15', 23), 2, 8, 7243.23, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 11, CONVERT(date, N'2026-09-08', 23), 1, 8, 63280.67, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 1, CONVERT(date, N'2026-10-04', 23), 1, 8, 30058.86, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 7, CONVERT(date, N'2026-04-17', 23), 1, 7, 25578.04, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (25, 7, CONVERT(date, N'2026-10-18', 23), 1, 8, 37424.55, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[ordenes_compra] OFF;
SET IDENTITY_INSERT [dbo].[pagos_cliente] ON;
INSERT INTO [dbo].[pagos_cliente] ([IdPago], [IdFactura], [FechaPago], [Monto_Pagado], [Id_MetodoPago], [Comprobante], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, CONVERT(datetime2(0), N'2026-10-08T22:43:09', 126), 2016.08, 5, N'COMP-00001.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 2, CONVERT(datetime2(0), N'2026-10-12T02:40:09', 126), 5642.24, 2, N'COMP-00002.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 3, CONVERT(datetime2(0), N'2026-01-27T05:22:09', 126), 1758.56, 2, N'COMP-00003.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 4, CONVERT(datetime2(0), N'2026-02-28T05:43:09', 126), 201.84, 3, N'COMP-00004.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 5, CONVERT(datetime2(0), N'2026-02-13T08:43:09', 126), 1157.68, 5, N'COMP-00005.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 6, CONVERT(datetime2(0), N'2026-02-05T08:10:09', 126), 7761.96, 4, N'COMP-00006.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 7, CONVERT(datetime2(0), N'2026-03-28T10:30:09', 126), 800.40, 2, N'COMP-00007.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 8, CONVERT(datetime2(0), N'2026-03-17T00:22:09', 126), 3998.52, 5, N'COMP-00008.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 9, CONVERT(datetime2(0), N'2026-04-21T11:55:09', 126), 951.20, 5, N'COMP-00009.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 10, CONVERT(datetime2(0), N'2026-06-22T21:08:09', 126), 375.84, 1, N'COMP-00010.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 11, CONVERT(datetime2(0), N'2026-03-11T02:42:09', 126), 6628.24, 3, N'COMP-00011.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 12, CONVERT(datetime2(0), N'2026-10-03T03:14:09', 126), 6491.36, 6, N'COMP-00012.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 13, CONVERT(datetime2(0), N'2026-01-07T04:42:09', 126), 3580.92, 4, N'COMP-00013.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 14, CONVERT(datetime2(0), N'2026-09-12T00:38:09', 126), 3727.08, 5, N'COMP-00014.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 16, CONVERT(datetime2(0), N'2026-10-10T04:52:09', 126), 13162.52, 1, N'COMP-00016.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 18, CONVERT(datetime2(0), N'2026-07-03T15:51:09', 126), 205.32, 3, N'COMP-00018.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 19, CONVERT(datetime2(0), N'2026-08-11T13:30:09', 126), 1702.88, 2, N'COMP-00019.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 20, CONVERT(datetime2(0), N'2026-04-09T08:30:09', 126), 588.12, 6, N'COMP-00020.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 21, CONVERT(datetime2(0), N'2026-03-18T18:02:09', 126), 1040.52, 3, N'COMP-00021.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 22, CONVERT(datetime2(0), N'2026-02-18T02:44:09', 126), 2035.80, 4, N'COMP-00022.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 23, CONVERT(datetime2(0), N'2026-10-12T15:24:09', 126), 1078.92, 6, N'COMP-00023.pdf', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 24, CONVERT(datetime2(0), N'2026-04-11T04:54:09', 126), 2748.04, 3, N'COMP-00024.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 25, CONVERT(datetime2(0), N'2026-05-02T09:36:09', 126), 334.08, 4, N'COMP-00025.pdf', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 26, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126), 1784.08, 1, N'SIM-PED-31', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (25, 27, CONVERT(datetime2(0), N'2026-11-26T10:08:10', 126), 728.84, 2, N'SIM-PED-32', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (26, NULL, CONVERT(datetime2(0), N'2026-11-26T15:21:51', 126), 253.24, 3, N'SIM-PED-33', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (27, NULL, CONVERT(datetime2(0), N'2026-11-27T13:32:57', 126), 264.84, 3, N'SIM-PED-34', 1, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (28, NULL, CONVERT(datetime2(0), N'2026-12-02T19:28:04', 126), 562.96, 3, N'SIM-PED-35', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (29, NULL, CONVERT(datetime2(0), N'2026-12-04T16:35:13', 126), 218.44, 3, N'SIM-PED-36', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (30, NULL, CONVERT(datetime2(0), N'2026-12-04T16:35:40', 126), 602.40, 3, N'SIM-PED-37', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (31, NULL, CONVERT(datetime2(0), N'2026-12-07T10:23:58', 126), 253.24, 3, N'SIM-PED-38', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (32, NULL, CONVERT(datetime2(0), N'2026-12-07T11:38:01', 126), 376.20, 3, N'SIM-PED-39', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (33, NULL, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), 562.96, 3, N'SIM-PED-40', 10, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), NULL, NULL),
    (34, NULL, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), 419.12, 1, N'SIM-PED-41', 10, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), NULL, NULL),
    (35, NULL, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), 288.04, 3, N'SIM-PED-42', 10, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[pagos_cliente] OFF;
SET IDENTITY_INSERT [dbo].[pagos_proveedor] ON;
INSERT INTO [dbo].[pagos_proveedor] ([ID_Pago], [ID_CuentaPagar], [Fecha_Pago], [Monto_Pagado], [ID_MetodoPago], [Referencia_Pago], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, CONVERT(datetime2(0), N'2026-06-11T00:56:09', 126), 4222.68, 4, N'REF-693418', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 1, CONVERT(datetime2(0), N'2026-06-21T00:56:09', 126), 7565.01, 2, N'REF-278240', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 2, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 30258.86, 4, N'REF-211834', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 3, CONVERT(datetime2(0), N'2026-08-25T22:29:09', 126), 8493.85, 4, N'REF-284171', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 3, CONVERT(datetime2(0), N'2026-08-08T22:29:09', 126), 11824.21, 2, N'REF-924718', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 4, CONVERT(datetime2(0), N'2026-04-21T05:18:09', 126), 18654.66, 1, N'REF-807617', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 5, CONVERT(datetime2(0), N'2026-03-25T23:43:09', 126), 54012.02, 1, N'REF-925013', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 7, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 7878.26, 6, N'REF-646781', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 8, CONVERT(datetime2(0), N'2026-07-23T20:50:09', 126), 25299.45, 4, N'REF-427704', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 11, CONVERT(datetime2(0), N'2026-07-12T19:10:09', 126), 3539.15, 1, N'REF-806707', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 11, CONVERT(datetime2(0), N'2026-06-08T19:10:09', 126), 6211.55, 3, N'REF-564637', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 12, CONVERT(datetime2(0), N'2026-08-06T01:13:09', 126), 10744.41, 5, N'REF-685864', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 12, CONVERT(datetime2(0), N'2026-09-14T01:13:09', 126), 10198.51, 6, N'REF-945362', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 13, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 3593.70, 5, N'REF-182467', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 13, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 3983.62, 3, N'REF-882033', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 16, CONVERT(datetime2(0), N'2026-10-22T06:06:09', 126), 4396.64, 3, N'REF-185461', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 18, CONVERT(datetime2(0), N'2026-05-30T05:55:09', 126), 16191.26, 5, N'REF-398768', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 19, CONVERT(datetime2(0), N'2026-05-24T02:37:09', 126), 23813.02, 2, N'REF-971415', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 20, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 4592.10, 6, N'REF-738457', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 20, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 2651.13, 4, N'REF-216587', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 21, CONVERT(datetime2(0), N'2026-09-30T07:44:09', 126), 25087.65, 6, N'REF-208699', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 21, CONVERT(datetime2(0), N'2026-10-03T07:44:09', 126), 38193.02, 5, N'REF-870899', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 22, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 30058.86, 3, N'REF-386488', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 23, CONVERT(datetime2(0), N'2026-10-24T06:09:09', 126), 16352.40, 3, N'REF-565504', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[pagos_proveedor] OFF;
INSERT INTO [dbo].[paises] ([ID_Pais], [Nombre_Pais], [Codigo_ISO], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'México', N'MX', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Estados Unidos', N'US', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Alemania', N'DE', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Italia', N'IT', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'China', N'CN', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, N'Japón', N'JP', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, N'España', N'ES', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[paqueterias] ([IdPaqueteria], [Nombre_Empresa], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Estafeta', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'DHL Express', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'FedEx', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Paquetexpress', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Redpack', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, N'Tres Guerras', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[pedidos] ON;
INSERT INTO [dbo].[pedidos] ([id_pedido], [id_usuario], [idCliente], [total], [fecha], [id_estatus_pedido], [cantidad], [subtotal], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 4, 2, 2016.08, CONVERT(datetime2(0), N'2026-10-02T22:43:09', 126), 3, 12, 1738.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (2, 1, 1, 5642.24, CONVERT(datetime2(0), N'2026-10-05T02:40:09', 126), 4, 16, 4864.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (3, 4, 2, 1758.56, CONVERT(datetime2(0), N'2026-01-22T05:22:09', 126), 4, 4, 1516.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (4, 1, 1, 201.84, CONVERT(datetime2(0), N'2026-02-20T05:43:09', 126), 4, 6, 174.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (5, 1, 1, 1157.68, CONVERT(datetime2(0), N'2026-02-02T08:43:09', 126), 4, 2, 998.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (6, 4, 2, 8336.92, CONVERT(datetime2(0), N'2026-01-20T08:10:09', 126), 2, 13, 7187.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (7, 1, 1, 800.40, CONVERT(datetime2(0), N'2026-03-19T10:30:09', 126), 4, 10, 690.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (8, 1, 1, 3683.00, CONVERT(datetime2(0), N'2025-12-31T03:36:09', 126), 5, 5, 3175.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (9, 1, 1, 3998.52, CONVERT(datetime2(0), N'2026-03-01T00:22:09', 126), 3, 13, 3447.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (10, 1, 1, 951.20, CONVERT(datetime2(0), N'2026-04-05T11:55:09', 126), 2, 10, 820.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (11, 4, 2, 375.84, CONVERT(datetime2(0), N'2026-06-20T21:08:09', 126), 4, 6, 324.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (12, 4, 2, 6628.24, CONVERT(datetime2(0), N'2026-02-19T02:42:09', 126), 4, 6, 5714.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (13, 4, 2, 6491.36, CONVERT(datetime2(0), N'2026-09-16T03:14:09', 126), 2, 4, 5596.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (14, 1, 1, 3580.92, CONVERT(datetime2(0), N'2025-12-29T04:42:09', 126), 4, 3, 3087.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (15, 4, 2, 3727.08, CONVERT(datetime2(0), N'2026-09-02T00:38:09', 126), 4, 17, 3213.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (16, 4, 2, 2338.56, CONVERT(datetime2(0), N'2026-06-16T18:38:09', 126), 4, 14, 2016.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (17, 4, 2, 13162.52, CONVERT(datetime2(0), N'2026-10-02T04:52:09', 126), 3, 13, 11347.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (18, 4, 2, 4865.04, CONVERT(datetime2(0), N'2026-05-25T18:21:09', 126), 1, 6, 4194.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (19, 1, 1, 2009.12, CONVERT(datetime2(0), N'2026-03-11T20:39:09', 126), 4, 8, 1732.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (20, 4, 2, 205.32, CONVERT(datetime2(0), N'2026-06-16T15:51:09', 126), 2, 3, 177.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (21, 4, 2, 1702.88, CONVERT(datetime2(0), N'2026-08-05T13:30:09', 126), 2, 12, 1468.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (22, 1, 1, 784.16, CONVERT(datetime2(0), N'2026-09-01T01:31:09', 126), 5, 4, 676.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (23, 1, 1, 588.12, CONVERT(datetime2(0), N'2026-03-28T08:30:09', 126), 2, 3, 507.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (24, 1, 1, 1040.52, CONVERT(datetime2(0), N'2026-02-26T18:02:09', 126), 2, 3, 897.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (25, 4, 2, 1915.16, CONVERT(datetime2(0), N'2026-04-12T18:16:09', 126), 5, 9, 1651.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (26, 4, 2, 5795.36, CONVERT(datetime2(0), N'2026-10-02T22:44:09', 126), 1, 4, 4996.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (27, 4, 2, 2035.80, CONVERT(datetime2(0), N'2026-02-18T02:44:09', 126), 4, 15, 1755.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (28, 1, 1, 1158.84, CONVERT(datetime2(0), N'2026-10-05T15:24:09', 126), 2, 1, 999.00, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (29, 4, 2, 2748.04, CONVERT(datetime2(0), N'2026-04-10T04:54:09', 126), 3, 11, 2369.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (30, 4, 2, 334.08, CONVERT(datetime2(0), N'2026-05-01T09:36:09', 126), 3, 2, 288.00, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (31, 1, 1, 1784.08, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126), 2, 2, 1538.00, 1, CONVERT(datetime2(0), N'2026-11-24T13:26:10', 126), NULL, NULL),
    (32, 1, 1, 728.84, CONVERT(datetime2(0), N'2026-11-26T10:08:10', 126), 2, 1, 499.00, 1, CONVERT(datetime2(0), N'2026-11-26T10:08:10', 126), NULL, NULL),
    (33, 10, 22, 253.24, CONVERT(datetime2(0), N'2026-11-26T15:21:51', 126), 2, 1, 89.00, 10, CONVERT(datetime2(0), N'2026-11-26T15:21:51', 126), NULL, NULL),
    (34, 1, 1, 264.84, CONVERT(datetime2(0), N'2026-11-27T13:32:57', 126), 2, 1, 99.00, 1, CONVERT(datetime2(0), N'2026-11-27T13:32:57', 126), NULL, NULL),
    (35, 16, 28, 562.96, CONVERT(datetime2(0), N'2026-12-02T19:28:04', 126), 2, 4, 356.00, 16, CONVERT(datetime2(0), N'2026-12-02T19:28:04', 126), NULL, NULL),
    (36, 16, 28, 218.44, CONVERT(datetime2(0), N'2026-12-04T16:35:13', 126), 2, 1, 59.00, 16, CONVERT(datetime2(0), N'2026-12-04T16:35:13', 126), NULL, NULL),
    (37, 16, 28, 602.40, CONVERT(datetime2(0), N'2026-12-04T16:35:40', 126), 2, 10, 390.00, 16, CONVERT(datetime2(0), N'2026-12-04T16:35:40', 126), NULL, NULL),
    (38, 16, 28, 253.24, CONVERT(datetime2(0), N'2026-12-07T10:23:58', 126), 2, 1, 89.00, 16, CONVERT(datetime2(0), N'2026-12-07T10:23:58', 126), NULL, NULL),
    (39, 18, 30, 376.20, CONVERT(datetime2(0), N'2026-12-07T11:38:01', 126), 2, 5, 195.00, 18, CONVERT(datetime2(0), N'2026-12-07T11:38:01', 126), NULL, NULL),
    (40, 10, 22, 562.96, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), 2, 4, 356.00, 10, CONVERT(datetime2(0), N'2026-12-07T14:46:52', 126), NULL, NULL),
    (41, 10, 22, 419.12, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), 2, 8, 232.00, 10, CONVERT(datetime2(0), N'2026-12-07T14:48:45', 126), NULL, NULL),
    (42, 10, 22, 288.04, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), 2, 1, 119.00, 10, CONVERT(datetime2(0), N'2026-12-07T14:50:48', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[pedidos] OFF;
SET IDENTITY_INSERT [dbo].[productos] ON;
INSERT INTO [dbo].[productos] ([id_producto], [sku], [nombre], [precio], [categoria], [descripcion], [imagen], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'AP30E', N'Dosificador de silicon líquido para hilo (Marca: LUNA INDUSTRIAL)', 99.00, N'Refacciones máquinas de coser industriales', N'Dosificador de silicon líquido para hilo, con base imantada para colocar en cualquier modelo y marca de máquinas de coser industriales, rectas, over y collarete. (no incluye silicon)', N'dosificador.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (2, N'UMD-EA1506', N'Gauge de costura y regla calibre (Marca: LUNA INDUSTRIAL)', 89.00, N'Refacciones máquinas de coser industriales', N'Kit de gauge de costura y calibre /regla de costura. UMD: medida de 1/16" A 1" (metal). EA-1506: regla/calibre de 10 cm (metal).', N'regla_gauge.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (3, N'AP11E', N'Aparato tensor de elástico (Marca: LUNA INDUSTRIAL)', 39.00, N'Refacciones máquinas de coser industriales', N'Accesorio para tensar elástico, se coloca en la tabla para orientar la posición y tensarlo con 2 tornillos. Para máquina recta, over o collarete.', N'tensor.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (4, N'2T-TOWA', N'Carretes De Metal Para Máquina Recta (Marca: TOWA)', 29.00, N'Refacciones máquinas de coser industriales', N'Paquete de 10 carretes metálicos original (Towa Japonesa) para bobinas de máquinas de coser rectas industriales Brother.', N'carretes.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (5, N'329-H', N'Cangrejo Para Máquina De Coser Recta Industrial', 19.00, N'Refacciones máquinas de coser industriales', N'Cangrejo de acero reforzado de alta resistencia para costura recta.', N'cangrejo-hirose.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (6, N'71400002', N'Aceitera Accesorios (Marca: TAJIMA)', 129.00, N'Aceites y lubricantes', N'Aceitera accesorios original Tajima.', N'aceitera.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (7, N'75010102', N'Aceite Tajima 1 Litro', 119.00, N'Aceites y lubricantes', N'Aceite especial para bordadoras Tajima. Presentación de 1 litro.', N'aceite_tajima.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (8, N'ALB-3014', N'Aceite Zoom Spout Lubricante (Marca: ALBACHEM)', 299.00, N'Aceites y lubricantes', N'Aceite mineral transparente. No mancha ni deja residuos. Boquilla telescópica patentada que penetra en partes mecánicas.', N'aceite_zoom.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (9, N'CD-20L', N'Aceite Para Máquinas Casa Díaz 20 Litros', 169.00, N'Aceites y lubricantes', N'Aceite base parafínica de alta calidad para mejor estabilidad ante altas temperaturas por trabajo continuo. Transparente y brillante.', N'aceite_cd20.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-26T14:13:31', 126)),
    (10, N'CD-4L', N'Aceite Para Máquinas Casa Díaz 4 Litros', 299.00, N'Aceites y lubricantes', N'Aceite base parafínica de alta calidad. Presentación de 1 Galón (4 Litros). Transparente y brillante.', N'aceite_cd4.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-26T14:17:07', 126)),
    (11, N'TUK-100520', N'Cinta Masking Tape Rojo 10 Pack 6mmx50m', 59.00, N'Cintas Adhesivas', N'Cinta de papel crepado con adhesivo de hule-resina de alta adhesión. Color Rojo. 1 paquete con 10 unidades.', N'masking_rojo.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), 7, CONVERT(datetime2(0), N'2026-11-29T13:14:03', 126)),
    (12, N'TUK-101102', N'Cinta Masking Tape 18 Pack 12mmx50m', 59.00, N'Cintas Adhesivas', N'Cinta de uso general papelero y ferretero de alta adhesión y fuerza de retención. 18 unidades.', N'masking_12mm.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (13, N'TUK-231235', N'Cinta De Empaque Transparente 6 Pack 72mmx150m', 79.00, N'Cintas Adhesivas', N'Cinta de empaque de polipropileno muy resistente a la tensión. Para cerrado de cajas de cartón. 6 unidades.', N'cinta_empaque.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (14, N'TUK-101035', N'Cinta Masking Tape 48mmx50m', 79.00, N'Cintas Adhesivas', N'Cinta masking tape de uso general 48mm x 50m. Alta fuerza de retención.', N'masking_48mm.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (15, N'TUK-101166', N'Cinta Masking Tape 10 Pack 6mmx50m', 49.00, N'Cintas Adhesivas', N'Cinta masking tape uso general 6mm x 50m. 1 paquete con 10 unidades.', N'masking_6mm.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (16, N'K-DS-1', N'Guía Láser Forma De Cruz (Marca: KEQIDS)', 699.00, N'Lámparas LED y punteros láser', N'Láser de alineación en forma de cruz. Para luz monofásica o trifásica. Incrementa la calidad en la costura o bordado.', N'laser_cruz.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (17, N'K-DS-1-PT', N'Guía Láser Forma De Punto (Marca: KEQIDS)', 499.00, N'Lámparas LED y punteros láser', N'Láser de alineación en forma de punto. Su precisión incrementa la calidad en los procesos textiles.', N'laser_punto.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (18, N'K-DS-1-LN', N'Guía Láser Forma De Línea (Marca: KEQIDS)', 999.00, N'Lámparas LED y punteros láser', N'Láser de alineación en forma de línea. Ideal para alinear cortes y costuras rectas.', N'laser_linea.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (19, N'K-DS-10DC', N'Lámpara de Led c/brazo móvil (Marca: KEQIDS)', 1499.00, N'Lámparas LED y punteros láser', N'Ahorra hasta un 90% de consumo. Más de 60,000 horas, no emite calor. Base magnética.', N'lampara_led1.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (20, N'K-DS-10-OH', N'Lámpara de Led c/brazo móvil Modelo OH', 1399.00, N'Lámparas LED y punteros láser', N'Alta durabilidad, base magnética, encendido instantáneo a su máxima potencia.', N'lampara_led2.jpg', 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, NULL),
    (21, N'BCI-601', N'Bobina Para Máquinas De Coser Recta Industrial', 79.00, N'Refacciones máquinas de coser industriales', N'Bobina Towa original, para máquinas de coser rectas industriales.', N'producto-8078a043d0faa95f4919712ee735fd38.jpg', 7, CONVERT(datetime2(0), N'2026-11-26T13:35:19', 126), 7, CONVERT(datetime2(0), N'2026-11-26T13:55:52', 126));
SET IDENTITY_INSERT [dbo].[productos] OFF;
DBCC CHECKIDENT (N'[dbo].[productos]', RESEED, 22) WITH NO_INFOMSGS;
SET IDENTITY_INSERT [dbo].[proveedores] ON;
INSERT INTO [dbo].[proveedores] ([ID_Proveedor], [Razon_Social], [RFC], [ID_Condicion], [ID_Estatus], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Refacciones Casares S. de R.L. de C.V.', N'PXN1112015E7', 4, 2, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Comercializadora del Río S.A. de C.V.', N'MRW280611VIW', 3, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Distribuidora Godínez S. de R.L. de C.V.', N'RVZ781213FTZ', 2, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Maquinaria y Repuestos Moreno S.A. de C.V.', N'MXB2009024HQ', 3, 2, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Maquinaria y Repuestos Pulido S. de R.L. de C.V.', N'OCK1305310IJ', 5, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, N'Comercializadora Velásquez S. de R.L. de C.V.', N'SMW6904159SY', 4, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, N'Maquinaria y Repuestos Perales S. de R.L. de C.V.', N'DMA500407TKC', 2, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, N'Suministros Industriales Meléndez S. de R.L. de C.V.', N'ZTO3404032KU', 4, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, N'Comercializadora Nájera S.A. de C.V.', N'NDH221109V28', 5, 2, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, N'Importadora Pulido S.A. de C.V.', N'MQC910103S6X', 4, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, N'Suministros Industriales Ortiz S. de R.L. de C.V.', N'XKH53020294U', 3, 1, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, N'Comercializadora Merino S. de R.L. de C.V.', N'FCQ1611255LY', 4, 2, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[proveedores] OFF;
INSERT INTO [dbo].[puestos] ([IdPuesto], [IdDepartamento], [NombrePuesto], [SalarioBase], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, N'Gerente de ventas', 28000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 1, N'Ejecutivo de ventas', 14000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 1, N'Asesor de refacciones', 11000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 2, N'Jefe de compras', 25000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 2, N'Comprador', 15000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 3, N'Jefe de almacén', 18000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 3, N'Almacenista', 10000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 3, N'Montacarguista', 11000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 4, N'Supervisor de servicio', 24000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 4, N'Técnico mecánico', 16000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 4, N'Técnico electricista', 16500.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 4, N'Técnico de telares', 17000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 5, N'Director general', 60000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 5, N'Asistente administrativo', 9500.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 6, N'Coordinador de logística', 17000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 6, N'Chofer repartidor', 10500.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 7, N'Contador general', 26000.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 7, N'Auxiliar contable', 11500.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[recepciones_mercancia] ON;
INSERT INTO [dbo].[recepciones_mercancia] ([ID_Recepcion], [ID_Orden], [Fecha_Recepcion], [ID_Almacen], [Numero_Remision_Proveedor], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, CONVERT(datetime2(0), N'2026-06-02T00:56:09', 126), 1, N'REM-68153', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 2, CONVERT(datetime2(0), N'2026-10-29T20:56:09', 126), 5, N'REM-30706', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 3, CONVERT(datetime2(0), N'2026-08-13T22:29:09', 126), 2, N'REM-89569', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 4, CONVERT(datetime2(0), N'2026-04-12T05:18:09', 126), 5, N'REM-57942', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 6, CONVERT(datetime2(0), N'2026-04-03T23:43:09', 126), 3, N'REM-23022', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 7, CONVERT(datetime2(0), N'2026-09-28T12:01:09', 126), 1, N'REM-46342', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 9, CONVERT(datetime2(0), N'2026-08-03T20:50:09', 126), 5, N'REM-48652', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 11, CONVERT(datetime2(0), N'2026-11-12T16:51:09', 126), 3, N'REM-25058', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 12, CONVERT(datetime2(0), N'2026-06-05T19:10:09', 126), 1, N'REM-79531', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 13, CONVERT(datetime2(0), N'2026-08-13T01:13:09', 126), 1, N'REM-11007', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 15, CONVERT(datetime2(0), N'2026-10-05T06:02:09', 126), 2, N'REM-40968', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 16, CONVERT(datetime2(0), N'2026-10-06T20:20:09', 126), 3, N'REM-20057', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 17, CONVERT(datetime2(0), N'2026-10-25T06:06:09', 126), 5, N'REM-16863', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 18, CONVERT(datetime2(0), N'2026-06-05T11:53:09', 126), 3, N'REM-33627', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 20, CONVERT(datetime2(0), N'2026-04-28T02:37:09', 126), 3, N'REM-16839', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 21, CONVERT(datetime2(0), N'2026-11-07T08:59:09', 126), 3, N'REM-29142', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 22, CONVERT(datetime2(0), N'2026-09-16T07:44:09', 126), 1, N'REM-78614', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 23, CONVERT(datetime2(0), N'2026-10-13T15:29:09', 126), 1, N'REM-51365', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 25, CONVERT(datetime2(0), N'2026-11-10T06:09:09', 126), 4, N'REM-57619', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[recepciones_mercancia] OFF;
INSERT INTO [dbo].[refaccionesusadas_servicio] ([IdUsoRefaccion], [IdOrdenServicio], [IdPieza], [Cantidad], [subtotal], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 19, 2, 2998.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 1, 11, 3, 177.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 1, 20, 2, 2798.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 2, 13, 3, 237.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 2, 17, 4, 1996.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 3, 13, 2, 158.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 5, 7, 3, 357.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 5, 13, 3, 237.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 5, 8, 4, 1196.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 7, 8, 2, 598.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 7, 13, 4, 316.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 8, 2, 1, 89.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 8, 17, 1, 499.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 8, 20, 1, 1399.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 9, 14, 3, 237.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 9, 1, 3, 297.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 9, 19, 1, 1499.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 10, 19, 2, 2998.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 10, 8, 3, 897.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 12, 9, 2, 338.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 12, 18, 3, 2997.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 12, 2, 1, 89.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 14, 15, 2, 98.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 14, 16, 3, 2097.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (25, 16, 18, 1, 999.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (26, 16, 17, 1, 499.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (27, 16, 14, 1, 79.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (28, 17, 6, 3, 387.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (29, 17, 5, 3, 57.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (30, 18, 4, 3, 87.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (31, 18, 5, 1, 19.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (32, 19, 11, 4, 236.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (33, 19, 10, 2, 598.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (34, 21, 18, 4, 3996.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (35, 21, 17, 1, 499.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (36, 23, 14, 1, 79.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (37, 23, 3, 2, 78.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (38, 24, 4, 1, 29.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (39, 24, 1, 2, 198.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (40, 24, 11, 2, 118.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (41, 25, 7, 4, 476.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (42, 25, 15, 1, 49.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (43, 25, 14, 2, 158.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[roles] ([id_rol], [rol], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Admin', N'Acceso total: agrega, edita y elimina productos y usuarios', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Cliente', N'Inicia sesión y compra refacciones en la tienda en línea', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[tecnicosasignados] ([IdAsignacion], [IdOrdenServicio], [IdEmpleado], [FechaAsignacion], [HorasTrabajadas], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 14, CONVERT(datetime2(0), N'2026-09-13T04:38:09', 126), 12.72, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 2, 13, CONVERT(datetime2(0), N'2026-06-23T09:55:09', 126), 15.68, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 2, 3, CONVERT(datetime2(0), N'2026-06-22T13:55:09', 126), 19.47, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 3, 1, CONVERT(datetime2(0), N'2026-08-28T00:42:09', 126), 26.22, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 3, 10, CONVERT(datetime2(0), N'2026-08-27T01:42:09', 126), 34.04, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 4, 5, CONVERT(datetime2(0), N'2026-06-27T15:58:09', 126), 9.15, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 5, 12, CONVERT(datetime2(0), N'2026-08-27T17:38:09', 126), 13.03, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 5, 10, CONVERT(datetime2(0), N'2026-08-28T01:38:09', 126), 21.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 6, 1, CONVERT(datetime2(0), N'2026-07-16T00:00:09', 126), 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 7, 3, CONVERT(datetime2(0), N'2026-11-09T03:16:09', 126), 38.69, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 7, 5, CONVERT(datetime2(0), N'2026-11-08T15:16:09', 126), 29.84, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 8, 13, CONVERT(datetime2(0), N'2026-09-29T04:01:09', 126), 3.65, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 8, 1, CONVERT(datetime2(0), N'2026-09-30T03:01:09', 126), 1.36, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 9, 13, CONVERT(datetime2(0), N'2026-07-19T16:48:09', 126), 36.80, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 9, 7, CONVERT(datetime2(0), N'2026-07-18T19:48:09', 126), 6.81, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 10, 2, CONVERT(datetime2(0), N'2026-06-07T02:35:09', 126), 4.65, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 11, 10, CONVERT(datetime2(0), N'2026-08-08T10:21:09', 126), 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 11, 7, CONVERT(datetime2(0), N'2026-08-07T03:21:09', 126), 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 12, 13, CONVERT(datetime2(0), N'2026-09-16T08:54:09', 126), 30.34, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 13, 7, CONVERT(datetime2(0), N'2026-08-03T14:32:09', 126), 20.53, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 14, 14, CONVERT(datetime2(0), N'2026-10-31T09:24:09', 126), 27.51, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 14, 13, CONVERT(datetime2(0), N'2026-10-31T06:24:09', 126), 15.82, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 15, 10, CONVERT(datetime2(0), N'2026-08-28T16:06:09', 126), 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 15, 7, CONVERT(datetime2(0), N'2026-08-28T11:06:09', 126), 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (25, 16, 12, CONVERT(datetime2(0), N'2026-08-26T00:28:09', 126), 24.28, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (26, 16, 7, CONVERT(datetime2(0), N'2026-08-25T04:28:09', 126), 34.69, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (27, 17, 5, CONVERT(datetime2(0), N'2026-08-30T08:27:09', 126), 3.47, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (28, 17, 13, CONVERT(datetime2(0), N'2026-08-30T00:27:09', 126), 11.76, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (29, 18, 10, CONVERT(datetime2(0), N'2026-07-12T13:28:09', 126), 32.36, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (30, 18, 14, CONVERT(datetime2(0), N'2026-07-12T19:28:09', 126), 18.17, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (31, 19, 14, CONVERT(datetime2(0), N'2026-05-30T00:43:09', 126), 32.84, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (32, 19, 3, CONVERT(datetime2(0), N'2026-05-30T11:43:09', 126), 15.24, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (33, 20, 7, CONVERT(datetime2(0), N'2026-09-21T08:17:09', 126), 27.25, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (34, 20, 14, CONVERT(datetime2(0), N'2026-09-21T15:17:09', 126), 25.70, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (35, 21, 12, CONVERT(datetime2(0), N'2026-09-08T12:42:09', 126), 5.27, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (36, 21, 7, CONVERT(datetime2(0), N'2026-09-08T19:42:09', 126), 26.65, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (37, 22, 1, CONVERT(datetime2(0), N'2026-10-01T02:12:09', 126), 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (38, 22, 12, CONVERT(datetime2(0), N'2026-09-30T21:12:09', 126), 0.00, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (39, 23, 3, CONVERT(datetime2(0), N'2026-08-03T17:02:09', 126), 18.76, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (40, 23, 10, CONVERT(datetime2(0), N'2026-08-04T02:02:09', 126), 21.32, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (41, 24, 12, CONVERT(datetime2(0), N'2026-07-15T02:23:09', 126), 7.25, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (42, 25, 3, CONVERT(datetime2(0), N'2026-07-25T08:37:09', 126), 30.34, 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[tiposservicio_tecnico] ([IdTipoServicios], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Mantenimiento preventivo', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Reparación correctiva', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Instalación y puesta en marcha', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Calibración', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Diagnóstico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, N'Capacitación de operadores', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[tipos_cambio] ([Id_TipoCambio], [Id_Moneda], [Valor_Cambio], [Fecha_Cambio], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, 1, 1.0000, CONVERT(date, N'2026-11-12', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, 1, 1.0000, CONVERT(date, N'2026-11-05', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, 1, 1.0000, CONVERT(date, N'2026-10-29', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, 1, 1.0000, CONVERT(date, N'2026-10-22', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, 1, 1.0000, CONVERT(date, N'2026-10-15', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, 1, 1.0000, CONVERT(date, N'2026-10-08', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, 1, 1.0000, CONVERT(date, N'2026-10-01', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, 1, 1.0000, CONVERT(date, N'2026-09-24', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, 2, 19.1348, CONVERT(date, N'2026-11-12', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (10, 2, 18.1613, CONVERT(date, N'2026-11-05', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (11, 2, 19.2678, CONVERT(date, N'2026-10-29', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (12, 2, 19.9283, CONVERT(date, N'2026-10-22', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (13, 2, 17.5195, CONVERT(date, N'2026-10-15', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (14, 2, 19.9175, CONVERT(date, N'2026-10-08', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (15, 2, 19.5944, CONVERT(date, N'2026-10-01', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (16, 2, 18.5208, CONVERT(date, N'2026-09-24', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (17, 3, 20.0442, CONVERT(date, N'2026-11-12', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (18, 3, 22.8502, CONVERT(date, N'2026-11-05', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (19, 3, 20.6781, CONVERT(date, N'2026-10-29', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (20, 3, 19.8246, CONVERT(date, N'2026-10-22', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (21, 3, 19.8385, CONVERT(date, N'2026-10-15', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (22, 3, 22.4662, CONVERT(date, N'2026-10-08', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (23, 3, 21.6130, CONVERT(date, N'2026-10-01', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (24, 3, 22.3249, CONVERT(date, N'2026-09-24', 23), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[tipos_cliente] ([idTipoCliente], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Maquilador', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Taller de confección', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Fábrica textil', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Distribuidor', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Particular', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[tipos_maquinas] ([Id_TipoMaquina], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Telar de pinzas', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Telar de aire', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Telar de proyectil', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Tejedora circular', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Urdidora', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, N'Máquina de coser industrial', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (7, N'Overlock', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (8, N'Bordadora', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (9, N'Tricotosa', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[tipos_movimiento_inventario] ([Id_TipoMovimiento], [Descripcion], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Entrada por compra', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Salida por venta', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Salida por servicio técnico', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Ajuste de inventario', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (5, N'Devolución de cliente', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (6, N'Merma', 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
INSERT INTO [dbo].[turnos] ([IdTurno], [Descripcion], [Hora_Entrada], [Hora_Salida], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'Matutino', CONVERT(time(0), N'07:00:00', 108), CONVERT(time(0), N'15:00:00', 108), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (2, N'Vespertino', CONVERT(time(0), N'15:00:00', 108), CONVERT(time(0), N'23:00:00', 108), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (3, N'Mixto', CONVERT(time(0), N'09:00:00', 108), CONVERT(time(0), N'18:00:00', 108), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL),
    (4, N'Nocturno', CONVERT(time(0), N'23:00:00', 108), CONVERT(time(0), N'07:00:00', 108), 7, CONVERT(datetime2(0), N'2026-12-07T13:15:34', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[usuarios] ON;
INSERT INTO [dbo].[usuarios] ([id_usuario], [nombre], [correo], [password], [id_rol], [idCliente], [creado_por], [fecha_creacion], [modificado_por], [fecha_modificacion]) VALUES
    (1, N'christian alonso segovia ambriz', N'MAAURI666@gmail.com', N'$2y$10$1/wgcG5LrdzTXy7zUd4fJuLFXvptHdaE9XNfb9esN20Lb3Zw2bhbW', 2, 1, 1, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (4, N'Hector Saucedo Chaves ', N'Hector54@gmail.com', N'$2y$10$Qow1wwJcbFL37MbwKxDTf.3O0iYyzjGWj91KbMDYcTKDmFX7Srs3G', 2, 2, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (5, N'Jose arnulfo', N'arnulf67@gmail.com', N'$2y$10$ivNl0PApC.S7BYev7ZsWqe2G4/OHbBORe9MSlIYGQHyutMgW.ahjm', 2, 3, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (6, N'juan perez', N'juan87per@gmail.com', N'$2y$10$.zFfBKeHi1.LygNjTYjYeOL6/8FCGwqK5oScSnGwR2NN1O8fLM9OS', 2, 3, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (7, N'Admin Principal', N'admin@textilnet.com', N'$2y$10$f4dqtHTPpJTknCQ4psG2AOYYB9d0WkC4lFwW45CuPOudni0MW0gdy', 1, NULL, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (8, N'Admin2', N'soporte@textilnet.com', N'$2y$10$fc0XZ.9La7NGzvXYlOyTFeY6UIL432IT.iQ66wU1axZ9IEC7akwRK', 1, NULL, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (9, N'Ketzy madai castellanos linares', N'KetzyMadai24@gmail.com', N'$2y$10$aYieJTTm5p/PInMBSbqREOOOLncOBOr0cETeIy9Kvze.7lEefOsXa', 2, 21, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (10, N'Katia lizbeth', N'katy123genial@gmail.com', N'$2y$10$S./M3QBrMTUy9DwwmMY28.WBaCOoOGTKyAxJkRspRoHSr7aFctpn.', 2, 22, 7, CONVERT(datetime2(0), N'2026-11-23T14:52:10', 126), NULL, CONVERT(datetime2(0), N'2026-11-23T15:33:37', 126)),
    (11, N'Juan Perez', N'juanP@gmail.com', N'$2y$10$zIAXAWb2H2PxY93UVNQM7eQE9EPDyrUq8akZ59arDpTB0BwGaVxja', 2, 23, 7, CONVERT(datetime2(0), N'2026-11-26T18:24:12', 126), NULL, NULL),
    (12, N'Alexis Yahir Ibarra Palos', N'Alexis45ibarra@gmail.com', N'$2y$10$0MT0y3wuuhdvEHHDtY9CBO3TM2xUfuXFPluAj/YskfoEcHg2.IpZS', 2, 24, 12, CONVERT(datetime2(0), N'2026-11-29T13:39:03', 126), NULL, NULL),
    (13, N'Homeor Zertuche Zuñiga', N'homero@gmail.com', N'$2y$10$RMt6IyLGlmMYWzhKDAJmKO7nwV./ROcTZZgT5FKLBlcFokjdJMRwe', 2, 25, 13, CONVERT(datetime2(0), N'2026-12-02T17:19:15', 126), NULL, NULL),
    (14, N'Hola Dhd Dhd', N'hola34@gmail.com', N'$2y$10$dtZ/Sy3nQPH21rbiTN5oyufyY7pK2ILPPCDOxNBAn1jQ/CGnkvf2S', 2, 26, 14, CONVERT(datetime2(0), N'2026-12-02T17:22:10', 126), NULL, NULL),
    (15, N'Ignacio Segovia Torres', N'ignacio23@gmail.com', N'$2y$10$wA5gAHv9xkTzRs/Cy2vueevAZCEQoxEL98fg4Yee5ZN4eDERt3xgy', 2, 27, 15, CONVERT(datetime2(0), N'2026-12-02T17:37:40', 126), NULL, NULL),
    (16, N'Gael Martinez Martinez', N'Gaelmartinez@gmial.com', N'$2y$10$ANnPCgZIKiTOBLaa8bnnjO.uGhv2JheQ83ssvMf1.a34Em3t9OhAS', 2, 28, 16, CONVERT(datetime2(0), N'2026-12-02T19:00:33', 126), NULL, NULL),
    (17, N'Azul Celeste Ramirez', N'ASDFgf@gmai.com', N'$2y$10$ZQSaU3C6n6CZYOg38DD89.vjlinzKvlwpjlj585VEiJlwIIHZRtSy', 2, 29, 17, CONVERT(datetime2(0), N'2026-12-07T11:31:25', 126), NULL, NULL),
    (18, N'Celeste Azul Castillo', N'Azul123@Gmail.com', N'$2y$10$cg2gb/tktraFlOsUmkfRueDE47n/fJUVzemV5YbMFg/G9ckn2vaMK', 2, 30, 18, CONVERT(datetime2(0), N'2026-12-07T11:33:41', 126), NULL, NULL);
SET IDENTITY_INSERT [dbo].[usuarios] OFF;
ALTER TABLE [dbo].[almacenes] WITH CHECK ADD CONSTRAINT [almacenes_ibfk_1] FOREIGN KEY ([Id_Municipio]) REFERENCES [dbo].[municipios] ([Id_municipio]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[almacenes] WITH CHECK ADD CONSTRAINT [fk_aud_c_almacenes] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[almacenes] WITH CHECK ADD CONSTRAINT [fk_aud_m_almacenes] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[bitacora_acceso] WITH CHECK ADD CONSTRAINT [fk_aud_c_bitacora_acceso] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[bitacora_acceso] WITH CHECK ADD CONSTRAINT [fk_aud_m_bitacora_acceso] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[bitacora_acceso] WITH CHECK ADD CONSTRAINT [fk_bitacora_usuario] FOREIGN KEY ([id_usuario]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE SET NULL ON UPDATE NO ACTION;
ALTER TABLE [dbo].[clientes] WITH CHECK ADD CONSTRAINT [clientes_ibfk_1] FOREIGN KEY ([IdTipoCliente]) REFERENCES [dbo].[tipos_cliente] ([idTipoCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[clientes] WITH CHECK ADD CONSTRAINT [fk_aud_c_clientes] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[clientes] WITH CHECK ADD CONSTRAINT [fk_aud_m_clientes] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[clientes] WITH CHECK ADD CONSTRAINT [fk_clientes_estatus] FOREIGN KEY ([IdEstatus]) REFERENCES [dbo].[estatus_entidad] ([id_estatus_entidad]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[colonias] WITH CHECK ADD CONSTRAINT [colonias_ibfk_1] FOREIGN KEY ([Id_Municipio]) REFERENCES [dbo].[municipios] ([Id_municipio]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[colonias] WITH CHECK ADD CONSTRAINT [fk_aud_c_colonias] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[colonias] WITH CHECK ADD CONSTRAINT [fk_aud_m_colonias] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[compatibilidad_pieza_modelo] WITH CHECK ADD CONSTRAINT [compatibilidad_pieza_modelo_ibfk_1] FOREIGN KEY ([Id_Pieza]) REFERENCES [dbo].[productos] ([id_producto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[compatibilidad_pieza_modelo] WITH CHECK ADD CONSTRAINT [compatibilidad_pieza_modelo_ibfk_2] FOREIGN KEY ([Id_ModeloMaquina]) REFERENCES [dbo].[modelos_maquina] ([Id_ModeloMaquina]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[compatibilidad_pieza_modelo] WITH CHECK ADD CONSTRAINT [fk_aud_c_compatibilidad_pieza_modelo] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[compatibilidad_pieza_modelo] WITH CHECK ADD CONSTRAINT [fk_aud_m_compatibilidad_pieza_modelo] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[condiciones_pago] WITH CHECK ADD CONSTRAINT [fk_aud_c_condiciones_pago] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[condiciones_pago] WITH CHECK ADD CONSTRAINT [fk_aud_m_condiciones_pago] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[cuentas_por_pagar] WITH CHECK ADD CONSTRAINT [cuentas_por_pagar_ibfk_1] FOREIGN KEY ([ID_Proveedor]) REFERENCES [dbo].[proveedores] ([ID_Proveedor]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[cuentas_por_pagar] WITH CHECK ADD CONSTRAINT [cuentas_por_pagar_ibfk_2] FOREIGN KEY ([ID_Orden]) REFERENCES [dbo].[ordenes_compra] ([ID_Orden]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[cuentas_por_pagar] WITH CHECK ADD CONSTRAINT [fk_aud_c_cuentas_por_pagar] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[cuentas_por_pagar] WITH CHECK ADD CONSTRAINT [fk_aud_m_cuentas_por_pagar] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[cuentas_por_pagar] WITH CHECK ADD CONSTRAINT [fk_cxp_estatus] FOREIGN KEY ([ID_Estatus]) REFERENCES [dbo].[estatus_financiero] ([id_estatus_financiero]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[departamentos] WITH CHECK ADD CONSTRAINT [fk_aud_c_departamentos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[departamentos] WITH CHECK ADD CONSTRAINT [fk_aud_m_departamentos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_orden_compra] WITH CHECK ADD CONSTRAINT [detalle_orden_compra_ibfk_1] FOREIGN KEY ([ID_Orden]) REFERENCES [dbo].[ordenes_compra] ([ID_Orden]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_orden_compra] WITH CHECK ADD CONSTRAINT [detalle_orden_compra_ibfk_2] FOREIGN KEY ([ID_Pieza]) REFERENCES [dbo].[productos] ([id_producto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_orden_compra] WITH CHECK ADD CONSTRAINT [fk_aud_c_detalle_orden_compra] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_orden_compra] WITH CHECK ADD CONSTRAINT [fk_aud_m_detalle_orden_compra] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_pedidos] WITH CHECK ADD CONSTRAINT [detalle_pedidos_ibfk_1] FOREIGN KEY ([id_pedido]) REFERENCES [dbo].[pedidos] ([id_pedido]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_pedidos] WITH CHECK ADD CONSTRAINT [detalle_pedidos_ibfk_2] FOREIGN KEY ([id_producto]) REFERENCES [dbo].[productos] ([id_producto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_pedidos] WITH CHECK ADD CONSTRAINT [fk_aud_c_detalle_pedidos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_pedidos] WITH CHECK ADD CONSTRAINT [fk_aud_m_detalle_pedidos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_recepcion] WITH CHECK ADD CONSTRAINT [detalle_recepcion_ibfk_1] FOREIGN KEY ([ID_Recepcion]) REFERENCES [dbo].[recepciones_mercancia] ([ID_Recepcion]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_recepcion] WITH CHECK ADD CONSTRAINT [detalle_recepcion_ibfk_2] FOREIGN KEY ([ID_Pieza]) REFERENCES [dbo].[productos] ([id_producto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_recepcion] WITH CHECK ADD CONSTRAINT [detalle_recepcion_ibfk_3] FOREIGN KEY ([ID_MotivoRechazo]) REFERENCES [dbo].[motivos_rechazo] ([ID_MotivoRechazo]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_recepcion] WITH CHECK ADD CONSTRAINT [fk_aud_c_detalle_recepcion] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[detalle_recepcion] WITH CHECK ADD CONSTRAINT [fk_aud_m_detalle_recepcion] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_envio] WITH CHECK ADD CONSTRAINT [direcciones_envio_ibfk_1] FOREIGN KEY ([IdCliente]) REFERENCES [dbo].[clientes] ([idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_envio] WITH CHECK ADD CONSTRAINT [direcciones_envio_ibfk_2] FOREIGN KEY ([IdColonia]) REFERENCES [dbo].[colonias] ([Id_Colonia]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_envio] WITH CHECK ADD CONSTRAINT [fk_aud_c_direcciones_envio] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_envio] WITH CHECK ADD CONSTRAINT [fk_aud_m_direcciones_envio] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_facturacion] WITH CHECK ADD CONSTRAINT [direcciones_facturacion_ibfk_1] FOREIGN KEY ([IdCliente]) REFERENCES [dbo].[clientes] ([idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_facturacion] WITH CHECK ADD CONSTRAINT [direcciones_facturacion_ibfk_2] FOREIGN KEY ([IdColonia]) REFERENCES [dbo].[colonias] ([Id_Colonia]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_facturacion] WITH CHECK ADD CONSTRAINT [fk_aud_c_direcciones_facturacion] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[direcciones_facturacion] WITH CHECK ADD CONSTRAINT [fk_aud_m_direcciones_facturacion] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[empleados] WITH CHECK ADD CONSTRAINT [empleados_ibfk_1] FOREIGN KEY ([IdPuesto]) REFERENCES [dbo].[puestos] ([IdPuesto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[empleados] WITH CHECK ADD CONSTRAINT [empleados_ibfk_2] FOREIGN KEY ([IdTurno]) REFERENCES [dbo].[turnos] ([IdTurno]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[empleados] WITH CHECK ADD CONSTRAINT [fk_aud_c_empleados] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[empleados] WITH CHECK ADD CONSTRAINT [fk_aud_m_empleados] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[empleados] WITH CHECK ADD CONSTRAINT [fk_empleados_estatus] FOREIGN KEY ([IdEstatus]) REFERENCES [dbo].[estatus_entidad] ([id_estatus_entidad]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[equiposcliente] WITH CHECK ADD CONSTRAINT [equiposcliente_ibfk_1] FOREIGN KEY ([IdCliente]) REFERENCES [dbo].[clientes] ([idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[equiposcliente] WITH CHECK ADD CONSTRAINT [equiposcliente_ibfk_2] FOREIGN KEY ([IdMarcaMaquina]) REFERENCES [dbo].[marcas_maquinas] ([Id_MarcaMaquina]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[equiposcliente] WITH CHECK ADD CONSTRAINT [equiposcliente_ibfk_3] FOREIGN KEY ([IdModeloMaquina]) REFERENCES [dbo].[modelos_maquina] ([Id_ModeloMaquina]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[equiposcliente] WITH CHECK ADD CONSTRAINT [fk_aud_c_equiposcliente] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[equiposcliente] WITH CHECK ADD CONSTRAINT [fk_aud_m_equiposcliente] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estados] WITH CHECK ADD CONSTRAINT [estados_ibfk_1] FOREIGN KEY ([id_pais]) REFERENCES [dbo].[paises] ([ID_Pais]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estados] WITH CHECK ADD CONSTRAINT [fk_aud_c_estados] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estados] WITH CHECK ADD CONSTRAINT [fk_aud_m_estados] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatusenvio] WITH CHECK ADD CONSTRAINT [fk_aud_c_estatusenvio] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatusenvio] WITH CHECK ADD CONSTRAINT [fk_aud_m_estatusenvio] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatusservicio] WITH CHECK ADD CONSTRAINT [fk_aud_c_estatusservicio] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatusservicio] WITH CHECK ADD CONSTRAINT [fk_aud_m_estatusservicio] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_entidad] WITH CHECK ADD CONSTRAINT [fk_aud_c_estatus_entidad] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_entidad] WITH CHECK ADD CONSTRAINT [fk_aud_m_estatus_entidad] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_financiero] WITH CHECK ADD CONSTRAINT [fk_aud_c_estatus_financiero] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_financiero] WITH CHECK ADD CONSTRAINT [fk_aud_m_estatus_financiero] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_orden_compra] WITH CHECK ADD CONSTRAINT [fk_aud_c_estatus_orden_compra] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_orden_compra] WITH CHECK ADD CONSTRAINT [fk_aud_m_estatus_orden_compra] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_pedidos] WITH CHECK ADD CONSTRAINT [fk_aud_c_estatus_pedidos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[estatus_pedidos] WITH CHECK ADD CONSTRAINT [fk_aud_m_estatus_pedidos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[facturas] WITH CHECK ADD CONSTRAINT [facturas_ibfk_2] FOREIGN KEY ([idImpuesto]) REFERENCES [dbo].[impuestos] ([IdImpuesto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[facturas] WITH CHECK ADD CONSTRAINT [fk_aud_c_facturas] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[facturas] WITH CHECK ADD CONSTRAINT [fk_aud_m_facturas] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[facturas] WITH CHECK ADD CONSTRAINT [fk_facturas_estatus] FOREIGN KEY ([IdEstatus]) REFERENCES [dbo].[estatus_financiero] ([id_estatus_financiero]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[facturas] WITH CHECK ADD CONSTRAINT [fk_factura_dir_cliente] FOREIGN KEY ([IdDireccion_Facturacion], [idCliente]) REFERENCES [dbo].[direcciones_facturacion] ([IdDireccion_Facturacion], [IdCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[facturas] WITH CHECK ADD CONSTRAINT [fk_factura_pedido_cliente] FOREIGN KEY ([IdPedido], [idCliente]) REFERENCES [dbo].[pedidos] ([id_pedido], [idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[guias_envio] WITH CHECK ADD CONSTRAINT [fk_aud_c_guias_envio] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[guias_envio] WITH CHECK ADD CONSTRAINT [fk_aud_m_guias_envio] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[guias_envio] WITH CHECK ADD CONSTRAINT [fk_guia_dir_cliente] FOREIGN KEY ([IdDirecciones_Envio], [idCliente]) REFERENCES [dbo].[direcciones_envio] ([IdDirecciones_Envio], [IdCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[guias_envio] WITH CHECK ADD CONSTRAINT [fk_guia_pedido_cliente] FOREIGN KEY ([IdPedido], [idCliente]) REFERENCES [dbo].[pedidos] ([id_pedido], [idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[guias_envio] WITH CHECK ADD CONSTRAINT [guias_envio_ibfk_2] FOREIGN KEY ([IdPaqueteria]) REFERENCES [dbo].[paqueterias] ([IdPaqueteria]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[guias_envio] WITH CHECK ADD CONSTRAINT [guias_envio_ibfk_3] FOREIGN KEY ([IdEstatusEnvio]) REFERENCES [dbo].[estatusenvio] ([IdEstatusEnvio]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[historial_movimientos_inventario] WITH CHECK ADD CONSTRAINT [fk_aud_c_historial_movimientos_inventario] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[historial_movimientos_inventario] WITH CHECK ADD CONSTRAINT [fk_aud_m_historial_movimientos_inventario] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[historial_movimientos_inventario] WITH CHECK ADD CONSTRAINT [historial_movimientos_inventario_ibfk_1] FOREIGN KEY ([Id_Pieza]) REFERENCES [dbo].[productos] ([id_producto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[historial_movimientos_inventario] WITH CHECK ADD CONSTRAINT [historial_movimientos_inventario_ibfk_2] FOREIGN KEY ([Id_TipoMovimiento]) REFERENCES [dbo].[tipos_movimiento_inventario] ([Id_TipoMovimiento]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[impuestos] WITH CHECK ADD CONSTRAINT [fk_aud_c_impuestos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[impuestos] WITH CHECK ADD CONSTRAINT [fk_aud_m_impuestos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[inventario_fisico] WITH CHECK ADD CONSTRAINT [fk_aud_c_inventario_fisico] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[inventario_fisico] WITH CHECK ADD CONSTRAINT [fk_aud_m_inventario_fisico] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[inventario_fisico] WITH CHECK ADD CONSTRAINT [inventario_fisico_ibfk_1] FOREIGN KEY ([Id_Pieza]) REFERENCES [dbo].[productos] ([id_producto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[inventario_fisico] WITH CHECK ADD CONSTRAINT [inventario_fisico_ibfk_2] FOREIGN KEY ([Id_Almacen]) REFERENCES [dbo].[almacenes] ([Id_Almacen]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[marcas_maquinas] WITH CHECK ADD CONSTRAINT [fk_aud_c_marcas_maquinas] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[marcas_maquinas] WITH CHECK ADD CONSTRAINT [fk_aud_m_marcas_maquinas] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[metodos_pago] WITH CHECK ADD CONSTRAINT [fk_aud_c_metodos_pago] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[metodos_pago] WITH CHECK ADD CONSTRAINT [fk_aud_m_metodos_pago] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[modelos_maquina] WITH CHECK ADD CONSTRAINT [fk_aud_c_modelos_maquina] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[modelos_maquina] WITH CHECK ADD CONSTRAINT [fk_aud_m_modelos_maquina] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[modelos_maquina] WITH CHECK ADD CONSTRAINT [modelos_maquina_ibfk_1] FOREIGN KEY ([Id_MarcaMaquina]) REFERENCES [dbo].[marcas_maquinas] ([Id_MarcaMaquina]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[modelos_maquina] WITH CHECK ADD CONSTRAINT [modelos_maquina_ibfk_2] FOREIGN KEY ([Id_TipoMaquina]) REFERENCES [dbo].[tipos_maquinas] ([Id_TipoMaquina]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[monedas] WITH CHECK ADD CONSTRAINT [fk_aud_c_monedas] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[monedas] WITH CHECK ADD CONSTRAINT [fk_aud_m_monedas] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[motivos_rechazo] WITH CHECK ADD CONSTRAINT [fk_aud_c_motivos_rechazo] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[motivos_rechazo] WITH CHECK ADD CONSTRAINT [fk_aud_m_motivos_rechazo] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[municipios] WITH CHECK ADD CONSTRAINT [fk_aud_c_municipios] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[municipios] WITH CHECK ADD CONSTRAINT [fk_aud_m_municipios] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[municipios] WITH CHECK ADD CONSTRAINT [municipios_ibfk_1] FOREIGN KEY ([id_Estado]) REFERENCES [dbo].[estados] ([Id_estado]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenesservicio] WITH CHECK ADD CONSTRAINT [fk_aud_c_ordenesservicio] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenesservicio] WITH CHECK ADD CONSTRAINT [fk_aud_m_ordenesservicio] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenesservicio] WITH CHECK ADD CONSTRAINT [ordenesservicio_ibfk_1] FOREIGN KEY ([IdEquipo]) REFERENCES [dbo].[equiposcliente] ([IdEquipo]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenesservicio] WITH CHECK ADD CONSTRAINT [ordenesservicio_ibfk_2] FOREIGN KEY ([IdTipoServicios]) REFERENCES [dbo].[tiposservicio_tecnico] ([IdTipoServicios]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenesservicio] WITH CHECK ADD CONSTRAINT [ordenesservicio_ibfk_3] FOREIGN KEY ([IdEstatusServicio]) REFERENCES [dbo].[estatusservicio] ([IdEstatusServicio]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenes_compra] WITH CHECK ADD CONSTRAINT [fk_aud_c_ordenes_compra] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenes_compra] WITH CHECK ADD CONSTRAINT [fk_aud_m_ordenes_compra] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenes_compra] WITH CHECK ADD CONSTRAINT [fk_oc_estatus] FOREIGN KEY ([ID_Estatus]) REFERENCES [dbo].[estatus_orden_compra] ([id_estatus_oc]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenes_compra] WITH CHECK ADD CONSTRAINT [ordenes_compra_ibfk_1] FOREIGN KEY ([ID_Proveedor]) REFERENCES [dbo].[proveedores] ([ID_Proveedor]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[ordenes_compra] WITH CHECK ADD CONSTRAINT [ordenes_compra_ibfk_2] FOREIGN KEY ([ID_Moneda]) REFERENCES [dbo].[monedas] ([Id_Moneda]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_cliente] WITH CHECK ADD CONSTRAINT [fk_aud_c_pagos_cliente] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_cliente] WITH CHECK ADD CONSTRAINT [fk_aud_m_pagos_cliente] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_cliente] WITH CHECK ADD CONSTRAINT [pagos_cliente_ibfk_1] FOREIGN KEY ([IdFactura]) REFERENCES [dbo].[facturas] ([IdFactura]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_cliente] WITH CHECK ADD CONSTRAINT [pagos_cliente_ibfk_2] FOREIGN KEY ([Id_MetodoPago]) REFERENCES [dbo].[metodos_pago] ([Id_MetodoPago]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_proveedor] WITH CHECK ADD CONSTRAINT [fk_aud_c_pagos_proveedor] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_proveedor] WITH CHECK ADD CONSTRAINT [fk_aud_m_pagos_proveedor] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_proveedor] WITH CHECK ADD CONSTRAINT [pagos_proveedor_ibfk_1] FOREIGN KEY ([ID_CuentaPagar]) REFERENCES [dbo].[cuentas_por_pagar] ([ID_CuentaPagar]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pagos_proveedor] WITH CHECK ADD CONSTRAINT [pagos_proveedor_ibfk_2] FOREIGN KEY ([ID_MetodoPago]) REFERENCES [dbo].[metodos_pago] ([Id_MetodoPago]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[paises] WITH CHECK ADD CONSTRAINT [fk_aud_c_paises] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[paises] WITH CHECK ADD CONSTRAINT [fk_aud_m_paises] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[paqueterias] WITH CHECK ADD CONSTRAINT [fk_aud_c_paqueterias] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[paqueterias] WITH CHECK ADD CONSTRAINT [fk_aud_m_paqueterias] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pedidos] WITH CHECK ADD CONSTRAINT [fk_aud_c_pedidos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pedidos] WITH CHECK ADD CONSTRAINT [fk_aud_m_pedidos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pedidos] WITH CHECK ADD CONSTRAINT [fk_pedidos_estatus] FOREIGN KEY ([id_estatus_pedido]) REFERENCES [dbo].[estatus_pedidos] ([id_estatus_pedido]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pedidos] WITH CHECK ADD CONSTRAINT [fk_pedidos_usuario_cliente] FOREIGN KEY ([id_usuario], [idCliente]) REFERENCES [dbo].[usuarios] ([id_usuario], [idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[pedidos] WITH CHECK ADD CONSTRAINT [pedidos_ibfk_2] FOREIGN KEY ([idCliente]) REFERENCES [dbo].[clientes] ([idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[productos] WITH CHECK ADD CONSTRAINT [fk_aud_c_productos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[productos] WITH CHECK ADD CONSTRAINT [fk_aud_m_productos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[proveedores] WITH CHECK ADD CONSTRAINT [fk_aud_c_proveedores] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[proveedores] WITH CHECK ADD CONSTRAINT [fk_aud_m_proveedores] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[proveedores] WITH CHECK ADD CONSTRAINT [fk_proveedores_estatus] FOREIGN KEY ([ID_Estatus]) REFERENCES [dbo].[estatus_entidad] ([id_estatus_entidad]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[proveedores] WITH CHECK ADD CONSTRAINT [proveedores_ibfk_1] FOREIGN KEY ([ID_Condicion]) REFERENCES [dbo].[condiciones_pago] ([ID_Condicion]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[puestos] WITH CHECK ADD CONSTRAINT [fk_aud_c_puestos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[puestos] WITH CHECK ADD CONSTRAINT [fk_aud_m_puestos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[puestos] WITH CHECK ADD CONSTRAINT [puestos_ibfk_1] FOREIGN KEY ([IdDepartamento]) REFERENCES [dbo].[departamentos] ([IdDepartamento]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[recepciones_mercancia] WITH CHECK ADD CONSTRAINT [fk_aud_c_recepciones_mercancia] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[recepciones_mercancia] WITH CHECK ADD CONSTRAINT [fk_aud_m_recepciones_mercancia] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[recepciones_mercancia] WITH CHECK ADD CONSTRAINT [recepciones_mercancia_ibfk_1] FOREIGN KEY ([ID_Orden]) REFERENCES [dbo].[ordenes_compra] ([ID_Orden]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[recepciones_mercancia] WITH CHECK ADD CONSTRAINT [recepciones_mercancia_ibfk_2] FOREIGN KEY ([ID_Almacen]) REFERENCES [dbo].[almacenes] ([Id_Almacen]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[refaccionesusadas_servicio] WITH CHECK ADD CONSTRAINT [fk_aud_c_refaccionesusadas_servicio] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[refaccionesusadas_servicio] WITH CHECK ADD CONSTRAINT [fk_aud_m_refaccionesusadas_servicio] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[refaccionesusadas_servicio] WITH CHECK ADD CONSTRAINT [refaccionesusadas_servicio_ibfk_1] FOREIGN KEY ([IdOrdenServicio]) REFERENCES [dbo].[ordenesservicio] ([IdOrdenServicio]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[refaccionesusadas_servicio] WITH CHECK ADD CONSTRAINT [refaccionesusadas_servicio_ibfk_2] FOREIGN KEY ([IdPieza]) REFERENCES [dbo].[productos] ([id_producto]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[roles] WITH CHECK ADD CONSTRAINT [fk_aud_c_roles] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[roles] WITH CHECK ADD CONSTRAINT [fk_aud_m_roles] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tecnicosasignados] WITH CHECK ADD CONSTRAINT [fk_aud_c_tecnicosasignados] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tecnicosasignados] WITH CHECK ADD CONSTRAINT [fk_aud_m_tecnicosasignados] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tecnicosasignados] WITH CHECK ADD CONSTRAINT [tecnicosasignados_ibfk_1] FOREIGN KEY ([IdOrdenServicio]) REFERENCES [dbo].[ordenesservicio] ([IdOrdenServicio]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tecnicosasignados] WITH CHECK ADD CONSTRAINT [tecnicosasignados_ibfk_2] FOREIGN KEY ([IdEmpleado]) REFERENCES [dbo].[empleados] ([IdEmpleado]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tiposservicio_tecnico] WITH CHECK ADD CONSTRAINT [fk_aud_c_tiposservicio_tecnico] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tiposservicio_tecnico] WITH CHECK ADD CONSTRAINT [fk_aud_m_tiposservicio_tecnico] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_cambio] WITH CHECK ADD CONSTRAINT [fk_aud_c_tipos_cambio] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_cambio] WITH CHECK ADD CONSTRAINT [fk_aud_m_tipos_cambio] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_cambio] WITH CHECK ADD CONSTRAINT [tipos_cambio_ibfk_1] FOREIGN KEY ([Id_Moneda]) REFERENCES [dbo].[monedas] ([Id_Moneda]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_cliente] WITH CHECK ADD CONSTRAINT [fk_aud_c_tipos_cliente] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_cliente] WITH CHECK ADD CONSTRAINT [fk_aud_m_tipos_cliente] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_maquinas] WITH CHECK ADD CONSTRAINT [fk_aud_c_tipos_maquinas] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_maquinas] WITH CHECK ADD CONSTRAINT [fk_aud_m_tipos_maquinas] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_movimiento_inventario] WITH CHECK ADD CONSTRAINT [fk_aud_c_tipos_movimiento_inventario] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[tipos_movimiento_inventario] WITH CHECK ADD CONSTRAINT [fk_aud_m_tipos_movimiento_inventario] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[turnos] WITH CHECK ADD CONSTRAINT [fk_aud_c_turnos] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[turnos] WITH CHECK ADD CONSTRAINT [fk_aud_m_turnos] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[usuarios] WITH CHECK ADD CONSTRAINT [fk_aud_c_usuarios] FOREIGN KEY ([creado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[usuarios] WITH CHECK ADD CONSTRAINT [fk_aud_m_usuarios] FOREIGN KEY ([modificado_por]) REFERENCES [dbo].[usuarios] ([id_usuario]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[usuarios] WITH CHECK ADD CONSTRAINT [fk_usuarios_cliente] FOREIGN KEY ([idCliente]) REFERENCES [dbo].[clientes] ([idCliente]) ON DELETE NO ACTION ON UPDATE NO ACTION;
ALTER TABLE [dbo].[usuarios] WITH CHECK ADD CONSTRAINT [usuarios_ibfk_1] FOREIGN KEY ([id_rol]) REFERENCES [dbo].[roles] ([id_rol]) ON DELETE NO ACTION ON UPDATE NO ACTION;
DECLARE @trigger_515 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0061006c006d006100630065006e00650073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0061006c006d006100630065006e00650073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0061006c006d006100630065006e00650073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f0041006c006d006100630065006e005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f0041006c006d006100630065006e005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0061006c006d006100630065006e00650073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f0041006c006d006100630065006e005d0020003d00200069002e005b00490064005f0041006c006d006100630065006e005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f0041006c006d006100630065006e005d0020003d00200064002e005b00490064005f0041006c006d006100630065006e005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_515;
DECLARE @trigger_516 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00620069007400610063006f00720061005f00610063006300650073006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00620069007400610063006f00720061005f00610063006300650073006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00620069007400610063006f00720061005f00610063006300650073006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f00620069007400610063006f00720061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f00620069007400610063006f00720061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00620069007400610063006f00720061005f00610063006300650073006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f00620069007400610063006f00720061005d0020003d00200069002e005b00690064005f00620069007400610063006f00720061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f00620069007400610063006f00720061005d0020003d00200064002e005b00690064005f00620069007400610063006f00720061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_516;
DECLARE @trigger_517 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0063006c00690065006e007400650073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0063006c00690065006e007400650073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0063006c00690065006e007400650073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b006900640043006c00690065006e00740065005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b006900640043006c00690065006e00740065005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0063006c00690065006e007400650073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b006900640043006c00690065006e00740065005d0020003d00200069002e005b006900640043006c00690065006e00740065005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b006900640043006c00690065006e00740065005d0020003d00200064002e005b006900640043006c00690065006e00740065005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_517;
DECLARE @trigger_518 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0063006f006c006f006e006900610073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0063006f006c006f006e006900610073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0063006f006c006f006e006900610073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f0043006f006c006f006e00690061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f0043006f006c006f006e00690061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0063006f006c006f006e006900610073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f0043006f006c006f006e00690061005d0020003d00200069002e005b00490064005f0043006f006c006f006e00690061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f0043006f006c006f006e00690061005d0020003d00200064002e005b00490064005f0043006f006c006f006e00690061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_518;
DECLARE @trigger_519 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0063006f006d007000610074006900620069006c0069006400610064005f007000690065007a0061005f006d006f00640065006c006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0063006f006d007000610074006900620069006c0069006400610064005f007000690065007a0061005f006d006f00640065006c006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0063006f006d007000610074006900620069006c0069006400610064005f007000690065007a0061005f006d006f00640065006c006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f005000690065007a0061005d002c0020005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f005000690065007a0061005d002c0020005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0063006f006d007000610074006900620069006c0069006400610064005f007000690065007a0061005f006d006f00640065006c006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f005000690065007a0061005d0020003d00200069002e005b00490064005f005000690065007a0061005d00200041004e004400200074002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d0020003d00200069002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f005000690065007a0061005d0020003d00200064002e005b00490064005f005000690065007a0061005d00200041004e004400200069002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d0020003d00200064002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_519;
DECLARE @trigger_520 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0063006f006e0064006900630069006f006e00650073005f007000610067006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0063006f006e0064006900630069006f006e00650073005f007000610067006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0063006f006e0064006900630069006f006e00650073005f007000610067006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f0043006f006e0064006900630069006f006e005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f0043006f006e0064006900630069006f006e005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0063006f006e0064006900630069006f006e00650073005f007000610067006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f0043006f006e0064006900630069006f006e005d0020003d00200069002e005b00490044005f0043006f006e0064006900630069006f006e005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f0043006f006e0064006900630069006f006e005d0020003d00200064002e005b00490044005f0043006f006e0064006900630069006f006e005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_520;
DECLARE @trigger_521 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006300750065006e007400610073005f0070006f0072005f00700061006700610072005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006300750065006e007400610073005f0070006f0072005f00700061006700610072005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006300750065006e007400610073005f0070006f0072005f00700061006700610072005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f004300750065006e0074006100500061006700610072005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f004300750065006e0074006100500061006700610072005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006300750065006e007400610073005f0070006f0072005f00700061006700610072005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f004300750065006e0074006100500061006700610072005d0020003d00200069002e005b00490044005f004300750065006e0074006100500061006700610072005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f004300750065006e0074006100500061006700610072005d0020003d00200064002e005b00490044005f004300750065006e0074006100500061006700610072005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_521;
DECLARE @trigger_522 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0064006500700061007200740061006d0065006e0074006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0064006500700061007200740061006d0065006e0074006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0064006500700061007200740061006d0065006e0074006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640044006500700061007200740061006d0065006e0074006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640044006500700061007200740061006d0065006e0074006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0064006500700061007200740061006d0065006e0074006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640044006500700061007200740061006d0065006e0074006f005d0020003d00200069002e005b004900640044006500700061007200740061006d0065006e0074006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640044006500700061007200740061006d0065006e0074006f005d0020003d00200064002e005b004900640044006500700061007200740061006d0065006e0074006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_522;
DECLARE @trigger_523 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0064006500740061006c006c0065005f006f007200640065006e005f0063006f006d007000720061005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0064006500740061006c006c0065005f006f007200640065006e005f0063006f006d007000720061005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0064006500740061006c006c0065005f006f007200640065006e005f0063006f006d007000720061005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f004f007200640065006e005d002c0020005b00490044005f005000690065007a0061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f004f007200640065006e005d002c0020005b00490044005f005000690065007a0061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0064006500740061006c006c0065005f006f007200640065006e005f0063006f006d007000720061005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f004f007200640065006e005d0020003d00200069002e005b00490044005f004f007200640065006e005d00200041004e004400200074002e005b00490044005f005000690065007a0061005d0020003d00200069002e005b00490044005f005000690065007a0061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f004f007200640065006e005d0020003d00200064002e005b00490044005f004f007200640065006e005d00200041004e004400200069002e005b00490044005f005000690065007a0061005d0020003d00200064002e005b00490044005f005000690065007a0061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_523;
DECLARE @trigger_524 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0064006500740061006c006c0065005f00700065006400690064006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0064006500740061006c006c0065005f00700065006400690064006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0064006500740061006c006c0065005f00700065006400690064006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f0064006500740061006c006c0065005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f0064006500740061006c006c0065005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0064006500740061006c006c0065005f00700065006400690064006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f0064006500740061006c006c0065005d0020003d00200069002e005b00690064005f0064006500740061006c006c0065005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f0064006500740061006c006c0065005d0020003d00200064002e005b00690064005f0064006500740061006c006c0065005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_524;
DECLARE @trigger_525 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0064006500740061006c006c0065005f0072006500630065007000630069006f006e005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0064006500740061006c006c0065005f0072006500630065007000630069006f006e005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0064006500740061006c006c0065005f0072006500630065007000630069006f006e005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f0052006500630065007000630069006f006e005d002c0020005b00490044005f005000690065007a0061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f0052006500630065007000630069006f006e005d002c0020005b00490044005f005000690065007a0061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0064006500740061006c006c0065005f0072006500630065007000630069006f006e005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f0052006500630065007000630069006f006e005d0020003d00200069002e005b00490044005f0052006500630065007000630069006f006e005d00200041004e004400200074002e005b00490044005f005000690065007a0061005d0020003d00200069002e005b00490044005f005000690065007a0061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f0052006500630065007000630069006f006e005d0020003d00200064002e005b00490044005f0052006500630065007000630069006f006e005d00200041004e004400200069002e005b00490044005f005000690065007a0061005d0020003d00200064002e005b00490044005f005000690065007a0061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_525;
DECLARE @trigger_526 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0064006900720065006300630069006f006e00650073005f0065006e00760069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0064006900720065006300630069006f006e00650073005f0065006e00760069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0064006900720065006300630069006f006e00650073005f0065006e00760069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640044006900720065006300630069006f006e00650073005f0045006e00760069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640044006900720065006300630069006f006e00650073005f0045006e00760069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0064006900720065006300630069006f006e00650073005f0065006e00760069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640044006900720065006300630069006f006e00650073005f0045006e00760069006f005d0020003d00200069002e005b004900640044006900720065006300630069006f006e00650073005f0045006e00760069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640044006900720065006300630069006f006e00650073005f0045006e00760069006f005d0020003d00200064002e005b004900640044006900720065006300630069006f006e00650073005f0045006e00760069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_526;
DECLARE @trigger_527 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0064006900720065006300630069006f006e00650073005f006600610063007400750072006100630069006f006e005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0064006900720065006300630069006f006e00650073005f006600610063007400750072006100630069006f006e005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0064006900720065006300630069006f006e00650073005f006600610063007400750072006100630069006f006e005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640044006900720065006300630069006f006e005f004600610063007400750072006100630069006f006e005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640044006900720065006300630069006f006e005f004600610063007400750072006100630069006f006e005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0064006900720065006300630069006f006e00650073005f006600610063007400750072006100630069006f006e005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640044006900720065006300630069006f006e005f004600610063007400750072006100630069006f006e005d0020003d00200069002e005b004900640044006900720065006300630069006f006e005f004600610063007400750072006100630069006f006e005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640044006900720065006300630069006f006e005f004600610063007400750072006100630069006f006e005d0020003d00200064002e005b004900640044006900720065006300630069006f006e005f004600610063007400750072006100630069006f006e005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_527;
DECLARE @trigger_528 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0065006d0070006c006500610064006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0065006d0070006c006500610064006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0065006d0070006c006500610064006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640045006d0070006c006500610064006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640045006d0070006c006500610064006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0065006d0070006c006500610064006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640045006d0070006c006500610064006f005d0020003d00200069002e005b004900640045006d0070006c006500610064006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640045006d0070006c006500610064006f005d0020003d00200064002e005b004900640045006d0070006c006500610064006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_528;
DECLARE @trigger_529 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00650071007500690070006f00730063006c00690065006e00740065005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00650071007500690070006f00730063006c00690065006e00740065005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00650071007500690070006f00730063006c00690065006e00740065005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b0049006400450071007500690070006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b0049006400450071007500690070006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00650071007500690070006f00730063006c00690065006e00740065005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b0049006400450071007500690070006f005d0020003d00200069002e005b0049006400450071007500690070006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b0049006400450071007500690070006f005d0020003d00200064002e005b0049006400450071007500690070006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_529;
DECLARE @trigger_530 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00650073007400610064006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00650073007400610064006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00650073007400610064006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f00650073007400610064006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f00650073007400610064006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00650073007400610064006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f00650073007400610064006f005d0020003d00200069002e005b00490064005f00650073007400610064006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f00650073007400610064006f005d0020003d00200064002e005b00490064005f00650073007400610064006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_530;
DECLARE @trigger_531 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00650073007400610074007500730065006e00760069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00650073007400610074007500730065006e00760069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00650073007400610074007500730065006e00760069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b0049006400450073007400610074007500730045006e00760069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b0049006400450073007400610074007500730045006e00760069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00650073007400610074007500730065006e00760069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b0049006400450073007400610074007500730045006e00760069006f005d0020003d00200069002e005b0049006400450073007400610074007500730045006e00760069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b0049006400450073007400610074007500730045006e00760069006f005d0020003d00200064002e005b0049006400450073007400610074007500730045006e00760069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_531;
DECLARE @trigger_532 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00650073007400610074007500730073006500720076006900630069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00650073007400610074007500730073006500720076006900630069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00650073007400610074007500730073006500720076006900630069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b0049006400450073007400610074007500730053006500720076006900630069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b0049006400450073007400610074007500730053006500720076006900630069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00650073007400610074007500730073006500720076006900630069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b0049006400450073007400610074007500730053006500720076006900630069006f005d0020003d00200069002e005b0049006400450073007400610074007500730053006500720076006900630069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b0049006400450073007400610074007500730053006500720076006900630069006f005d0020003d00200064002e005b0049006400450073007400610074007500730053006500720076006900630069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_532;
DECLARE @trigger_533 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f0065006e00740069006400610064005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0065007300740061007400750073005f0065006e00740069006400610064005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f0065006e00740069006400610064005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f0065007300740061007400750073005f0065006e00740069006400610064005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f0065007300740061007400750073005f0065006e00740069006400610064005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0065007300740061007400750073005f0065006e00740069006400610064005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f0065007300740061007400750073005f0065006e00740069006400610064005d0020003d00200069002e005b00690064005f0065007300740061007400750073005f0065006e00740069006400610064005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f0065007300740061007400750073005f0065006e00740069006400610064005d0020003d00200064002e005b00690064005f0065007300740061007400750073005f0065006e00740069006400610064005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_533;
DECLARE @trigger_534 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d0020003d00200069002e005b00690064005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d0020003d00200064002e005b00690064005f0065007300740061007400750073005f00660069006e0061006e0063006900650072006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_534;
DECLARE @trigger_535 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f006f007200640065006e005f0063006f006d007000720061005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0065007300740061007400750073005f006f007200640065006e005f0063006f006d007000720061005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f006f007200640065006e005f0063006f006d007000720061005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f0065007300740061007400750073005f006f0063005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f0065007300740061007400750073005f006f0063005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0065007300740061007400750073005f006f007200640065006e005f0063006f006d007000720061005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f0065007300740061007400750073005f006f0063005d0020003d00200069002e005b00690064005f0065007300740061007400750073005f006f0063005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f0065007300740061007400750073005f006f0063005d0020003d00200064002e005b00690064005f0065007300740061007400750073005f006f0063005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_535;
DECLARE @trigger_536 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f00700065006400690064006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0065007300740061007400750073005f00700065006400690064006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0065007300740061007400750073005f00700065006400690064006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f0065007300740061007400750073005f00700065006400690064006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f0065007300740061007400750073005f00700065006400690064006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0065007300740061007400750073005f00700065006400690064006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f0065007300740061007400750073005f00700065006400690064006f005d0020003d00200069002e005b00690064005f0065007300740061007400750073005f00700065006400690064006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f0065007300740061007400750073005f00700065006400690064006f005d0020003d00200064002e005b00690064005f0065007300740061007400750073005f00700065006400690064006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_536;
DECLARE @trigger_537 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00660061006300740075007200610073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00660061006300740075007200610073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00660061006300740075007200610073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640046006100630074007500720061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640046006100630074007500720061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00660061006300740075007200610073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640046006100630074007500720061005d0020003d00200069002e005b004900640046006100630074007500720061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640046006100630074007500720061005d0020003d00200064002e005b004900640046006100630074007500720061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_537;
DECLARE @trigger_538 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00670075006900610073005f0065006e00760069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00670075006900610073005f0065006e00760069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00670075006900610073005f0065006e00760069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f0047007500690061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f0047007500690061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00670075006900610073005f0065006e00760069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f0047007500690061005d0020003d00200069002e005b00490064005f0047007500690061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f0047007500690061005d0020003d00200064002e005b00490064005f0047007500690061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_538;
DECLARE @trigger_539 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0068006900730074006f007200690061006c005f006d006f00760069006d00690065006e0074006f0073005f0069006e00760065006e0074006100720069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0068006900730074006f007200690061006c005f006d006f00760069006d00690065006e0074006f0073005f0069006e00760065006e0074006100720069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0068006900730074006f007200690061006c005f006d006f00760069006d00690065006e0074006f0073005f0069006e00760065006e0074006100720069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f004d006f00760069006d00690065006e0074006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f004d006f00760069006d00690065006e0074006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0068006900730074006f007200690061006c005f006d006f00760069006d00690065006e0074006f0073005f0069006e00760065006e0074006100720069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f004d006f00760069006d00690065006e0074006f005d0020003d00200069002e005b00490064005f004d006f00760069006d00690065006e0074006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f004d006f00760069006d00690065006e0074006f005d0020003d00200064002e005b00490064005f004d006f00760069006d00690065006e0074006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_539;
DECLARE @trigger_540 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0069006d00700075006500730074006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0069006d00700075006500730074006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0069006d00700075006500730074006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640049006d00700075006500730074006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640049006d00700075006500730074006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0069006d00700075006500730074006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640049006d00700075006500730074006f005d0020003d00200069002e005b004900640049006d00700075006500730074006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640049006d00700075006500730074006f005d0020003d00200064002e005b004900640049006d00700075006500730074006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_540;
DECLARE @trigger_541 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0069006e00760065006e0074006100720069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0069006e00760065006e0074006100720069006f005f00660069007300690063006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0069006e00760065006e0074006100720069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f0049006e00760065006e0074006100720069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f0049006e00760065006e0074006100720069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0069006e00760065006e0074006100720069006f005f00660069007300690063006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f0049006e00760065006e0074006100720069006f005d0020003d00200069002e005b00490064005f0049006e00760065006e0074006100720069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f0049006e00760065006e0074006100720069006f005d0020003d00200064002e005b00490064005f0049006e00760065006e0074006100720069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_541;
DECLARE @trigger_542 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006d00610072006300610073005f006d0061007100750069006e00610073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006d00610072006300610073005f006d0061007100750069006e00610073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006d00610072006300610073005f006d0061007100750069006e00610073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f004d0061007200630061004d0061007100750069006e0061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f004d0061007200630061004d0061007100750069006e0061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006d00610072006300610073005f006d0061007100750069006e00610073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f004d0061007200630061004d0061007100750069006e0061005d0020003d00200069002e005b00490064005f004d0061007200630061004d0061007100750069006e0061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f004d0061007200630061004d0061007100750069006e0061005d0020003d00200064002e005b00490064005f004d0061007200630061004d0061007100750069006e0061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_542;
DECLARE @trigger_543 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006d00650074006f0064006f0073005f007000610067006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006d00650074006f0064006f0073005f007000610067006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006d00650074006f0064006f0073005f007000610067006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f004d00650074006f0064006f005000610067006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f004d00650074006f0064006f005000610067006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006d00650074006f0064006f0073005f007000610067006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f004d00650074006f0064006f005000610067006f005d0020003d00200069002e005b00490064005f004d00650074006f0064006f005000610067006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f004d00650074006f0064006f005000610067006f005d0020003d00200064002e005b00490064005f004d00650074006f0064006f005000610067006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_543;
DECLARE @trigger_544 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006d006f00640065006c006f0073005f006d0061007100750069006e0061005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006d006f00640065006c006f0073005f006d0061007100750069006e0061005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006d006f00640065006c006f0073005f006d0061007100750069006e0061005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006d006f00640065006c006f0073005f006d0061007100750069006e0061005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d0020003d00200069002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d0020003d00200064002e005b00490064005f004d006f00640065006c006f004d0061007100750069006e0061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_544;
DECLARE @trigger_545 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006d006f006e0065006400610073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006d006f006e0065006400610073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006d006f006e0065006400610073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f004d006f006e006500640061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f004d006f006e006500640061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006d006f006e0065006400610073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f004d006f006e006500640061005d0020003d00200069002e005b00490064005f004d006f006e006500640061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f004d006f006e006500640061005d0020003d00200064002e005b00490064005f004d006f006e006500640061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_545;
DECLARE @trigger_546 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006d006f007400690076006f0073005f00720065006300680061007a006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006d006f007400690076006f0073005f00720065006300680061007a006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006d006f007400690076006f0073005f00720065006300680061007a006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f004d006f007400690076006f00520065006300680061007a006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f004d006f007400690076006f00520065006300680061007a006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006d006f007400690076006f0073005f00720065006300680061007a006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f004d006f007400690076006f00520065006300680061007a006f005d0020003d00200069002e005b00490044005f004d006f007400690076006f00520065006300680061007a006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f004d006f007400690076006f00520065006300680061007a006f005d0020003d00200064002e005b00490044005f004d006f007400690076006f00520065006300680061007a006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_546;
DECLARE @trigger_547 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006d0075006e00690063006900700069006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006d0075006e00690063006900700069006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006d0075006e00690063006900700069006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f006d0075006e00690063006900700069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f006d0075006e00690063006900700069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006d0075006e00690063006900700069006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f006d0075006e00690063006900700069006f005d0020003d00200069002e005b00490064005f006d0075006e00690063006900700069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f006d0075006e00690063006900700069006f005d0020003d00200064002e005b00490064005f006d0075006e00690063006900700069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_547;
DECLARE @trigger_548 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006f007200640065006e006500730073006500720076006900630069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006f007200640065006e006500730073006500720076006900630069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006f007200640065006e006500730073006500720076006900630069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064004f007200640065006e0053006500720076006900630069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064004f007200640065006e0053006500720076006900630069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006f007200640065006e006500730073006500720076006900630069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064004f007200640065006e0053006500720076006900630069006f005d0020003d00200069002e005b00490064004f007200640065006e0053006500720076006900630069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064004f007200640065006e0053006500720076006900630069006f005d0020003d00200064002e005b00490064004f007200640065006e0053006500720076006900630069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_548;
DECLARE @trigger_549 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f006f007200640065006e00650073005f0063006f006d007000720061005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b006f007200640065006e00650073005f0063006f006d007000720061005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f006f007200640065006e00650073005f0063006f006d007000720061005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f004f007200640065006e005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f004f007200640065006e005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b006f007200640065006e00650073005f0063006f006d007000720061005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f004f007200640065006e005d0020003d00200069002e005b00490044005f004f007200640065006e005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f004f007200640065006e005d0020003d00200064002e005b00490044005f004f007200640065006e005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_549;
DECLARE @trigger_550 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007000610067006f0073005f0063006c00690065006e00740065005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007000610067006f0073005f0063006c00690065006e00740065005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007000610067006f0073005f0063006c00690065006e00740065005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005000610067006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005000610067006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007000610067006f0073005f0063006c00690065006e00740065005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005000610067006f005d0020003d00200069002e005b00490064005000610067006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005000610067006f005d0020003d00200064002e005b00490064005000610067006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_550;
DECLARE @trigger_551 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007000610067006f0073005f00700072006f0076006500650064006f0072005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007000610067006f0073005f00700072006f0076006500650064006f0072005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007000610067006f0073005f00700072006f0076006500650064006f0072005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f005000610067006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f005000610067006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007000610067006f0073005f00700072006f0076006500650064006f0072005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f005000610067006f005d0020003d00200069002e005b00490044005f005000610067006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f005000610067006f005d0020003d00200064002e005b00490044005f005000610067006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_551;
DECLARE @trigger_552 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007000610069007300650073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007000610069007300650073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007000610069007300650073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f0050006100690073005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f0050006100690073005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007000610069007300650073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f0050006100690073005d0020003d00200069002e005b00490044005f0050006100690073005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f0050006100690073005d0020003d00200064002e005b00490044005f0050006100690073005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_552;
DECLARE @trigger_553 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00700061007100750065007400650072006900610073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00700061007100750065007400650072006900610073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00700061007100750065007400650072006900610073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640050006100710075006500740065007200690061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640050006100710075006500740065007200690061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00700061007100750065007400650072006900610073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640050006100710075006500740065007200690061005d0020003d00200069002e005b004900640050006100710075006500740065007200690061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640050006100710075006500740065007200690061005d0020003d00200064002e005b004900640050006100710075006500740065007200690061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_553;
DECLARE @trigger_554 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00700065006400690064006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00700065006400690064006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00700065006400690064006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f00700065006400690064006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f00700065006400690064006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00700065006400690064006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f00700065006400690064006f005d0020003d00200069002e005b00690064005f00700065006400690064006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f00700065006400690064006f005d0020003d00200064002e005b00690064005f00700065006400690064006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_554;
DECLARE @trigger_555 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00700072006f0064007500630074006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00700072006f0064007500630074006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00700072006f0064007500630074006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f00700072006f0064007500630074006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f00700072006f0064007500630074006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00700072006f0064007500630074006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f00700072006f0064007500630074006f005d0020003d00200069002e005b00690064005f00700072006f0064007500630074006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f00700072006f0064007500630074006f005d0020003d00200064002e005b00690064005f00700072006f0064007500630074006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_555;
DECLARE @trigger_556 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00700072006f0076006500650064006f007200650073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00700072006f0076006500650064006f007200650073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00700072006f0076006500650064006f007200650073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f00500072006f0076006500650064006f0072005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f00500072006f0076006500650064006f0072005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00700072006f0076006500650064006f007200650073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f00500072006f0076006500650064006f0072005d0020003d00200069002e005b00490044005f00500072006f0076006500650064006f0072005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f00500072006f0076006500650064006f0072005d0020003d00200064002e005b00490044005f00500072006f0076006500650064006f0072005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_556;
DECLARE @trigger_557 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f00700075006500730074006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b00700075006500730074006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f00700075006500730074006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b0049006400500075006500730074006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b0049006400500075006500730074006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b00700075006500730074006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b0049006400500075006500730074006f005d0020003d00200069002e005b0049006400500075006500730074006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b0049006400500075006500730074006f005d0020003d00200064002e005b0049006400500075006500730074006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_557;
DECLARE @trigger_558 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0072006500630065007000630069006f006e00650073005f006d0065007200630061006e006300690061005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0072006500630065007000630069006f006e00650073005f006d0065007200630061006e006300690061005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0072006500630065007000630069006f006e00650073005f006d0065007200630061006e006300690061005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490044005f0052006500630065007000630069006f006e005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490044005f0052006500630065007000630069006f006e005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0072006500630065007000630069006f006e00650073005f006d0065007200630061006e006300690061005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490044005f0052006500630065007000630069006f006e005d0020003d00200069002e005b00490044005f0052006500630065007000630069006f006e005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490044005f0052006500630065007000630069006f006e005d0020003d00200064002e005b00490044005f0052006500630065007000630069006f006e005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_558;
DECLARE @trigger_559 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0072006500660061006300630069006f006e00650073007500730061006400610073005f0073006500720076006900630069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0072006500660061006300630069006f006e00650073007500730061006400610073005f0073006500720076006900630069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0072006500660061006300630069006f006e00650073007500730061006400610073005f0073006500720076006900630069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b0049006400550073006f0052006500660061006300630069006f006e005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b0049006400550073006f0052006500660061006300630069006f006e005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0072006500660061006300630069006f006e00650073007500730061006400610073005f0073006500720076006900630069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b0049006400550073006f0052006500660061006300630069006f006e005d0020003d00200069002e005b0049006400550073006f0052006500660061006300630069006f006e005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b0049006400550073006f0052006500660061006300630069006f006e005d0020003d00200064002e005b0049006400550073006f0052006500660061006300630069006f006e005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_559;
DECLARE @trigger_560 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f0072006f006c00650073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b0072006f006c00650073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f0072006f006c00650073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f0072006f006c005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f0072006f006c005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b0072006f006c00650073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f0072006f006c005d0020003d00200069002e005b00690064005f0072006f006c005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f0072006f006c005d0020003d00200064002e005b00690064005f0072006f006c005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_560;
DECLARE @trigger_561 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007400650063006e00690063006f00730061007300690067006e00610064006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007400650063006e00690063006f00730061007300690067006e00610064006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007400650063006e00690063006f00730061007300690067006e00610064006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b004900640041007300690067006e006100630069006f006e005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b004900640041007300690067006e006100630069006f006e005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007400650063006e00690063006f00730061007300690067006e00610064006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b004900640041007300690067006e006100630069006f006e005d0020003d00200069002e005b004900640041007300690067006e006100630069006f006e005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b004900640041007300690067006e006100630069006f006e005d0020003d00200064002e005b004900640041007300690067006e006100630069006f006e005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_561;
DECLARE @trigger_562 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007400690070006f00730073006500720076006900630069006f005f007400650063006e00690063006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007400690070006f00730073006500720076006900630069006f005f007400650063006e00690063006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007400690070006f00730073006500720076006900630069006f005f007400650063006e00690063006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005400690070006f0053006500720076006900630069006f0073005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005400690070006f0053006500720076006900630069006f0073005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007400690070006f00730073006500720076006900630069006f005f007400650063006e00690063006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005400690070006f0053006500720076006900630069006f0073005d0020003d00200069002e005b00490064005400690070006f0053006500720076006900630069006f0073005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005400690070006f0053006500720076006900630069006f0073005d0020003d00200064002e005b00490064005400690070006f0053006500720076006900630069006f0073005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_562;
DECLARE @trigger_563 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007400690070006f0073005f00630061006d00620069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007400690070006f0073005f00630061006d00620069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007400690070006f0073005f00630061006d00620069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f005400690070006f00430061006d00620069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f005400690070006f00430061006d00620069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007400690070006f0073005f00630061006d00620069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f005400690070006f00430061006d00620069006f005d0020003d00200069002e005b00490064005f005400690070006f00430061006d00620069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f005400690070006f00430061006d00620069006f005d0020003d00200064002e005b00490064005f005400690070006f00430061006d00620069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_563;
DECLARE @trigger_564 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007400690070006f0073005f0063006c00690065006e00740065005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007400690070006f0073005f0063006c00690065006e00740065005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007400690070006f0073005f0063006c00690065006e00740065005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005400690070006f0043006c00690065006e00740065005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005400690070006f0043006c00690065006e00740065005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007400690070006f0073005f0063006c00690065006e00740065005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005400690070006f0043006c00690065006e00740065005d0020003d00200069002e005b00690064005400690070006f0043006c00690065006e00740065005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005400690070006f0043006c00690065006e00740065005d0020003d00200064002e005b00690064005400690070006f0043006c00690065006e00740065005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_564;
DECLARE @trigger_565 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007400690070006f0073005f006d0061007100750069006e00610073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007400690070006f0073005f006d0061007100750069006e00610073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007400690070006f0073005f006d0061007100750069006e00610073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f005400690070006f004d0061007100750069006e0061005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f005400690070006f004d0061007100750069006e0061005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007400690070006f0073005f006d0061007100750069006e00610073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f005400690070006f004d0061007100750069006e0061005d0020003d00200069002e005b00490064005f005400690070006f004d0061007100750069006e0061005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f005400690070006f004d0061007100750069006e0061005d0020003d00200064002e005b00490064005f005400690070006f004d0061007100750069006e0061005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_565;
DECLARE @trigger_566 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007400690070006f0073005f006d006f00760069006d00690065006e0074006f005f0069006e00760065006e0074006100720069006f005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007400690070006f0073005f006d006f00760069006d00690065006e0074006f005f0069006e00760065006e0074006100720069006f005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007400690070006f0073005f006d006f00760069006d00690065006e0074006f005f0069006e00760065006e0074006100720069006f005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005f005400690070006f004d006f00760069006d00690065006e0074006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005f005400690070006f004d006f00760069006d00690065006e0074006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007400690070006f0073005f006d006f00760069006d00690065006e0074006f005f0069006e00760065006e0074006100720069006f005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005f005400690070006f004d006f00760069006d00690065006e0074006f005d0020003d00200069002e005b00490064005f005400690070006f004d006f00760069006d00690065006e0074006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005f005400690070006f004d006f00760069006d00690065006e0074006f005d0020003d00200064002e005b00490064005f005400690070006f004d006f00760069006d00690065006e0074006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_566;
DECLARE @trigger_567 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007400750072006e006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007400750072006e006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007400750072006e006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00490064005400750072006e006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00490064005400750072006e006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007400750072006e006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00490064005400750072006e006f005d0020003d00200069002e005b00490064005400750072006e006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00490064005400750072006e006f005d0020003d00200064002e005b00490064005400750072006e006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_567;
DECLARE @trigger_568 nvarchar(max) = CONVERT(nvarchar(max), 0x4300520045004100540045002000540052004900470047004500520020005b00640062006f005d002e005b007400720067005f007500730075006100720069006f0073005f00610075006400690074005f00620075005d0020004f004e0020005b00640062006f005d002e005b007500730075006100720069006f0073005d0020004100460054004500520020005500500044004100540045002000410053000a0042004500470049004e000a00200020002000200049004600200052004f00570043004f0055004e0054005f004200490047002800290020003d00200030002000520045005400550052004e003b000a00200020002000200053004500540020004e004f0043004f0055004e00540020004f004e003b000a00200020002000200049004600200054005200490047004700450052005f004e004500530054004c004500560045004c0028004f0042004a004500430054005f004900440028004e0027005b00640062006f005d002e005b007400720067005f007500730075006100720069006f0073005f00610075006400690074005f00620075005d00270029002c00200027004100460054004500520027002c002000270044004d004c002700290020003e00200031002000520045005400550052004e003b000a00200020002000200049004600200045005800490053005400530020002800530045004c0045004300540020005b00690064005f007500730075006100720069006f005d002000460052004f004d00200069006e0073006500720074006500640020004500580043004500500054002000530045004c0045004300540020005b00690064005f007500730075006100720069006f005d002000460052004f004d002000640065006c00650074006500640029000a00200020002000200020002000200020005400480052004f0057002000350031003000300033002c00200027004e006f002000730065002000700075006500640065002000630061006d00620069006100720020006c006100200063006c00610076006500200064006500200075006e00200072006500670069007300740072006f00200061007500640069007400610064006f002e0027002c00200031003b000a00200020002000200055005000440041005400450020007400200053004500540020005b00630072006500610064006f005f0070006f0072005d0020003d00200064002e005b00630072006500610064006f005f0070006f0072005d002c0020005b00660065006300680061005f006300720065006100630069006f006e005d0020003d00200064002e005b00660065006300680061005f006300720065006100630069006f006e005d002c0020005b00660065006300680061005f006d006f00640069006600690063006100630069006f006e005d0020003d0020005300590053004400410054004500540049004d004500280029000a002000200020002000460052004f004d0020005b00640062006f005d002e005b007500730075006100720069006f0073005d00200041005300200074000a0020002000200020004a004f0049004e00200069006e007300650072007400650064002000410053002000690020004f004e00200074002e005b00690064005f007500730075006100720069006f005d0020003d00200069002e005b00690064005f007500730075006100720069006f005d000a0020002000200020004a004f0049004e002000640065006c0065007400650064002000410053002000640020004f004e00200069002e005b00690064005f007500730075006100720069006f005d0020003d00200064002e005b00690064005f007500730075006100720069006f005d003b000a0045004e0044003b00); EXEC sys.sp_executesql @trigger_568;
COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

