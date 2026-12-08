# -*- coding: utf-8 -*-
"""
llenar_bd.py  -  Llena con datos de prueba las 50 tablas de `refacciones_textilnet` (MySQL / XAMPP)

CÓMO USARLO
  1. Enciende MySQL en el panel de XAMPP.
  2. Guarda este archivo en la carpeta de tu proyecto.
  3. Primera vez, con MODO_PRUEBA = True:   py llenar_bd.py
     (ejecuta todo y muestra cuántas filas se crearían, pero DESHACE los cambios)
  4. Si no hay errores, cambia MODO_PRUEBA a False y vuelve a correrlo para guardar de verdad.

ANTES DE CORRERLO (requisitos)
  - `productos` debe tener los productos que agregues tú (lo ideal: 10 o más).
  - `usuarios` debe tener al menos 1 cliente registrado (ID_Rol = 2).
  Este script NO crea usuarios ni productos: usa los que existan para relacionar el resto
  (pedidos, detalles, inventario, compras, servicios...). Si falta alguno, se detiene
  ANTES de tocar nada y te dice qué falta.

SEGURIDAD
  - Todo corre en UNA sola transacción: si algo falla, no queda nada a medias.
  - Si una tabla ya tiene datos, se omite (puedes correrlo dos veces sin duplicar).
  - En pedidos / detalle_pedidos NO pisa lo existente: agrega filas con ids nuevos.
"""
import random
from datetime import datetime, timedelta

import mysql.connector
from faker import Faker

# ═════════════════════════════ CONFIGURACIÓN ═════════════════════════════
CONEXION = dict(host="localhost", port=3306, user="root", password="",
                database="refacciones_textilnet", charset="utf8mb4")

MODO_PRUEBA = False       # True = prueba (deshace todo) | False = guarda los datos
SEMILLA = 42              # misma semilla = mismos datos siempre. Pon None para datos distintos cada vez
ROL_CLIENTE = 2          # usuarios.ID_Rol: 1 = administrador, 2 = cliente

# Cuántos registros crear en las tablas principales (las demás se derivan de estas)
CANT = {
    "modelos_maquina": 15, "colonias": 30,
    "empleados": 20, "clientes": 20, "proveedores": 12, "ordenes_compra": 25,
    "pedidos": 30, "ordenes_servicio": 25, "historial": 60,
}

# ═════════════════════════════ PREPARACIÓN ═════════════════════════════
if SEMILLA is not None:
    random.seed(SEMILLA)
    Faker.seed(SEMILLA)
fake = Faker("es_MX")
HOY = datetime.now().replace(microsecond=0)
C = {}   # catálogos ya cargados:  C["tabla"] = {nombre: id}


def hace(dias_max, dias_min=0):
    """Fecha y hora aleatoria entre hace `dias_max` y hace `dias_min` días."""
    return HOY - timedelta(days=random.randint(dias_min, dias_max),
                           hours=random.randint(0, 23), minutes=random.randint(0, 59))


def pesos(opciones, pesos_):
    return random.choices(opciones, weights=pesos_)[0]


def tope(fecha):
    """Evita fechas futuras."""
    return min(fecha, HOY)


def eg(nombre):
    """Id de un estatus de `estatus_generales` por su nombre."""
    d = C["estatus_generales"]
    return d.get(nombre) or random.choice(list(d.values()))


def empresa(prefijos, sufijos):
    return f"{random.choice(prefijos)} {fake.last_name()} {random.choice(sufijos)}"


class BD:
    def __init__(self, conn):
        self.conn = conn
        self.cur = conn.cursor()

    def existentes(self, tabla):
        self.cur.execute(f"SELECT COUNT(*) FROM `{tabla}`")
        return self.cur.fetchone()[0]

    def siguiente_id(self, tabla, pk):
        self.cur.execute(f"SELECT COALESCE(MAX(`{pk}`), 0) + 1 FROM `{tabla}`")
        return self.cur.fetchone()[0]

    def ids(self, tabla, pk):
        self.cur.execute(f"SELECT `{pk}` FROM `{tabla}`")
        return [r[0] for r in self.cur.fetchall()]

    def faltan(self, tabla, clave):
        n = max(0, CANT[clave] - self.existentes(tabla))
        if n == 0:
            print(f"  {tabla:<34} ya tiene datos, se omite")
        return n

    def insertar(self, tabla, columnas, filas):
        if not filas:
            return
        cols = ", ".join(f"`{c}`" for c in columnas)
        marcas = ", ".join(["%s"] * len(columnas))
        self.cur.executemany(f"INSERT INTO `{tabla}` ({cols}) VALUES ({marcas})", filas)
        print(f"  {tabla:<34} +{len(filas)} filas")

    def catalogo(self, tabla, pk, columnas, filas):
        """Inserta una lista fija (ids consecutivos) si la tabla está vacía.
        Devuelve {valor de la primera columna: id} para usarlo como llave foránea."""
        if self.existentes(tabla) == 0:
            n = self.siguiente_id(tabla, pk)
            filas = [f if isinstance(f, tuple) else (f,) for f in filas]
            self.insertar(tabla, [pk] + columnas, [(n + i,) + f for i, f in enumerate(filas)])
        else:
            print(f"  {tabla:<34} ya tiene datos, se omite")
        self.cur.execute(f"SELECT `{columnas[0]}`, `{pk}` FROM `{tabla}`")
        return dict(self.cur.fetchall())


# ═════════════════════════════ DATOS BASE ═════════════════════════════
ESTADOS = {   # estado: (país, [municipios])
    "Coahuila": ("México", ["Monclova", "Saltillo", "Torreón", "Frontera", "Castaños", "Ramos Arizpe"]),
    "Nuevo León": ("México", ["Monterrey", "San Nicolás de los Garza", "Guadalupe", "Apodaca", "San Pedro Garza García"]),
    "Jalisco": ("México", ["Guadalajara", "Zapopan", "Tlaquepaque"]),
    "Puebla": ("México", ["Puebla", "Tehuacán", "San Martín Texmelucan"]),
    "Tlaxcala": ("México", ["Tlaxcala", "Apizaco", "Chiautempan"]),
    "Guanajuato": ("México", ["León", "Celaya", "Irapuato"]),
    "Estado de México": ("México", ["Toluca", "Naucalpan de Juárez", "Tlalnepantla de Baz"]),
    "Ciudad de México": ("México", ["Iztapalapa", "Benito Juárez", "Azcapotzalco"]),
    "Querétaro": ("México", ["Querétaro", "San Juan del Río"]),
    "Texas": ("Estados Unidos", ["Laredo", "San Antonio"]),
}

NOMBRES_COLONIA = ["Centro", "Industrial", "Las Flores", "Los Pinos", "San Miguel", "Del Valle", "La Fuente",
                   "Mirasol", "Lomas del Sol", "Villa Real", "Valle Verde", "Nuevo Amanecer", "Jardines del Norte",
                   "Reforma", "Revolución", "Hidalgo", "Morelos", "Zona Industrial Norte", "Guadalupe", "Santa Elena"]

PUESTOS = {   # departamento: [(puesto, salario base mensual)]
    "Ventas": [("Gerente de ventas", 28000), ("Ejecutivo de ventas", 14000), ("Asesor de refacciones", 11000)],
    "Compras": [("Jefe de compras", 25000), ("Comprador", 15000)],
    "Almacén": [("Jefe de almacén", 18000), ("Almacenista", 10000), ("Montacarguista", 11000)],
    "Servicio Técnico": [("Supervisor de servicio", 24000), ("Técnico mecánico", 16000),
                         ("Técnico electricista", 16500), ("Técnico de telares", 17000)],
    "Administración": [("Director general", 60000), ("Asistente administrativo", 9500)],
    "Logística": [("Coordinador de logística", 17000), ("Chofer repartidor", 10500)],
    "Contabilidad": [("Contador general", 26000), ("Auxiliar contable", 11500)],
}

NOTAS_COMPAT = ["Compatible directo", "Requiere adaptador", "Compatible desde 2015",
                "Verificar número de serie", "Instalación sin modificaciones"]

DIRECCION_REF = ["Entre calle Hidalgo y Juárez", "Frente a la plaza principal", "Portón negro, junto a la tienda",
                 "Esquina con Av. Industrial", "Nave industrial, acceso por puerta 2", "A un costado de la gasolinera"]

FALLAS = ["No enciende / falla eléctrica", "Ruido anormal en el motor", "Rotura constante de hilo",
          "Fallo de sincronía en el cabezal", "Fuga de aire en el sistema neumático",
          "Desajuste en la tensión del tejido", "Sobrecalentamiento del motor", "Salto de puntada",
          "Sensor de paro no responde", "Vibración excesiva"]

OBS_MOVIMIENTO = {
    "Entrada por compra": ["Recepción de orden de compra", "Reposición de stock"],
    "Salida por venta": ["Pedido de cliente", "Venta en mostrador"],
    "Salida por servicio técnico": ["Refacción usada en reparación", "Mantenimiento en planta del cliente"],
    "Ajuste de inventario": ["Ajuste tras conteo cíclico", "Corrección de existencias"],
    "Devolución de cliente": ["Devolución por garantía", "Pieza no compatible"],
    "Merma": ["Pieza dañada en almacén", "Material obsoleto"],
}


# ═════════════════════════════ BLOQUES ═════════════════════════════
def bloque_catalogos(bd):
    print("\n[1] Catálogos")
    c = bd.catalogo
    C["paises"] = c("paises", "ID_Pais", ["Nombre_Pais", "Codigo_ISO"],
                    [("México", "MX"), ("Estados Unidos", "US"), ("Alemania", "DE"), ("Italia", "IT"),
                     ("China", "CN"), ("Japón", "JP"), ("España", "ES")])
    C["tipos_cliente"] = c("tipos_cliente", "ID_TipoCliente", ["Descripcion"],
                           ["Maquilador", "Taller de confección", "Fábrica textil", "Distribuidor", "Particular"])
    C["estatus_generales"] = c("estatus_generales", "Id_Estatus", ["Descripcion"],
                               ["Activo", "Inactivo", "Suspendido", "Pendiente", "Pagada", "Vencida", "Cancelada", "Recibida"])
    C["condiciones_pago"] = c("condiciones_pago", "ID_Condicion", ["Descripcion", "Dias_Credito"],
                              [("Contado", 0), ("Crédito 15 días", 15), ("Crédito 30 días", 30),
                               ("Crédito 45 días", 45), ("Crédito 60 días", 60)])
    C["departamentos"] = c("departamentos", "ID_Departamento", ["Nombre_Departamento", "PresupuestoMensual"],
                           [(d, round(random.uniform(30000, 250000), 2)) for d in PUESTOS])
    C["turnos"] = c("turnos", "ID_Turno", ["Descripcion", "Hora_Entrada", "Hora_Salida"],
                    [("Matutino", "07:00:00", "15:00:00"), ("Vespertino", "15:00:00", "23:00:00"),
                     ("Mixto", "09:00:00", "18:00:00"), ("Nocturno", "23:00:00", "07:00:00")])
    C["impuestos"] = c("impuestos", "ID_Impuesto", ["Nombre_Impuesto", "Porcentaje"],
                       [("IVA 16%", 16.00), ("IVA 8% (frontera)", 8.00), ("IVA tasa 0%", 0.00),
                        ("Retención ISR", 10.00), ("Retención IVA", 10.67)])
    C["marcas_maquinas"] = c("marcas_maquinas", "ID_MarcaMaquina", ["Nombre_Marca"],
                             ["Picanol", "Itema", "Dornier", "Tsudakoma", "Toyota", "Karl Mayer",
                              "Santoni", "Mayer & Cie", "Jakob Müller", "Juki"])
    C["tipos_maquinas"] = c("tipos_maquinas", "ID_TipoMaquina", ["Descripcion"],
                            ["Telar de pinzas", "Telar de aire", "Telar de proyectil", "Tejedora circular",
                             "Urdidora", "Máquina de coser industrial", "Overlock", "Bordadora", "Tricotosa"])
    C["metodos_pago"] = c("metodos_pago", "ID_MetodoPago", ["Descripcion"],
                          ["Efectivo", "Transferencia SPEI", "Tarjeta de crédito", "Tarjeta de débito",
                           "Cheque", "Depósito bancario"])
    C["monedas"] = c("monedas", "ID_Moneda", ["Nombre_Moneda", "Simbolo"],
                     [("Peso mexicano", "$"), ("Dólar estadounidense", "US$"), ("Euro", "€")])
    C["motivos_rechazo"] = c("motivos_rechazo", "ID_MotivoRechazo", ["Descripcion"],
                             ["Pieza dañada", "Cantidad incorrecta", "Pieza equivocada",
                              "Empaque dañado", "Fuera de especificación"])
    C["paqueterias"] = c("paqueterias", "ID_Paqueteria", ["Nombre_Empresa"],
                         ["Estafeta", "DHL Express", "FedEx", "Paquetexpress", "Redpack", "Tres Guerras"])
    C["estatus_envio"] = c("estatus_envio", "ID_EstatusEnvio", ["Descripcion"],
                          ["Preparando", "En tránsito", "En reparto", "Entregado", "Devuelto", "Retrasado"])
    C["estatus_servicio"] = c("estatus_servicio", "ID_EstatusServicio", ["Descripcion"],
                             ["Recibido", "En diagnóstico", "En reparación", "Esperando refacción",
                              "Terminado", "Entregado", "Cancelado"])
    C["tipos_movimiento"] = c("tipos_movimiento_inventario", "ID_TipoMovimiento", ["Descripcion"], list(OBS_MOVIMIENTO))
    C["tiposservicio"] = c("tipos_servicio_tecnico", "ID_TipoServicios", ["Descripcion"],
                           ["Mantenimiento preventivo", "Reparación correctiva", "Instalación y puesta en marcha",
                            "Calibración", "Diagnóstico", "Capacitación de operadores"])
    # Solo dos roles: 1 = Administrador, 2 = Cliente (los ids salen en ese orden)
    C["roles"] = c("roles", "IdRol", ["NombreRol", "Descripcion"],
                   [("Administrador", "Acceso total: agrega, edita y elimina productos y usuarios"),
                    ("Cliente", "Inicia sesión y compra refacciones en la tienda en línea")])

    # Tipos de cambio: 8 registros semanales por moneda
    if bd.existentes("tipos_cambio") == 0:
        rangos = {"Peso mexicano": (1, 1), "Dólar estadounidense": (17.5, 20.5), "Euro": (19.5, 23.0)}
        pk = bd.siguiente_id("tipos_cambio", "ID_TipoCambio")
        filas = []
        for nombre, id_m in C["monedas"].items():
            lo, hi = rangos.get(nombre, (1, 1))
            for semana in range(8):
                filas.append((pk + len(filas), id_m, round(random.uniform(lo, hi), 4),
                              (HOY - timedelta(weeks=semana)).date()))
        bd.insertar("tipos_cambio", ["ID_TipoCambio", "ID_Moneda", "Valor_Cambio", "Fecha_Cambio"], filas)
    else:
        print(f"  {'tipos_cambio':<34} ya tiene datos, se omite")


def bloque_geografia(bd):
    print("\n[2] Geografía y almacenes")
    C["estados"] = bd.catalogo("estados", "ID_Estado", ["Nombre_Estado", "ID_Pais"],
                               [(e, C["paises"].get(p)) for e, (p, _) in ESTADOS.items()])
    C["municipios"] = bd.catalogo("municipios", "ID_Municipio", ["Nombre_municipio", "ID_Estado"],
                                  [(m, C["estados"].get(e)) for e, (_, ms) in ESTADOS.items() for m in ms])
    municipios = list(C["municipios"].values())

    n = bd.faltan("colonias", "colonias")
    if n:
        pk = bd.siguiente_id("colonias", "ID_Colonia")
        filas = [(pk + i, random.choice(municipios), random.choice(NOMBRES_COLONIA), fake.postcode())
                 for i in range(n)]
        bd.insertar("colonias", ["ID_Colonia", "ID_Municipio", "Nombre_Colonia", "Codigo_Postal"], filas)

    C["almacenes"] = bd.catalogo("almacenes", "ID_Almacen", ["Nombre_Almacen", "ID_Municipio"],
                                 [(n_, random.choice(municipios)) for n_ in
                                  ["Almacén Central", "Almacén Norte", "Almacén Sur",
                                   "Almacén de Refacciones Pesadas", "Almacén Sucursal Bajío"]])


def bloque_personal(bd):
    print("\n[3] Puestos y empleados")
    C["puestos"] = bd.catalogo("puestos", "ID_Puesto", ["NombrePuesto", "ID_Departamento", "SalarioBase"],
                               [(p, C["departamentos"].get(d), s) for d, lst in PUESTOS.items() for p, s in lst])
    n = bd.faltan("empleados", "empleados")
    if n:
        pk = bd.siguiente_id("empleados", "ID_Empleado")
        puestos = list(C["puestos"].items())
        peso_puesto = [4 if "Técnico" in nombre else 1 for nombre, _ in puestos]   # más técnicos
        turnos = list(C["turnos"].values())
        filas = []
        for i in range(n):
            id_puesto = random.choices(puestos, weights=peso_puesto)[0][1]
            filas.append((pk + i, fake.first_name(), fake.last_name(), fake.last_name(), fake.rfc(),
                          fake.curp(), fake.ssn(), id_puesto, random.choice(turnos),
                          eg(pesos(["Activo", "Inactivo"], [90, 10])),
                          fake.date_between(start_date="-8y", end_date="-1m")))
        bd.insertar("empleados", ["ID_Empleado", "Nombres", "App", "Apm", "RFC", "CURP", "NSS", "ID_Puesto",
                                  "ID_Turno", "ID_EstatusEntidad", "Fecha_Ingreso"], filas)


def bloque_maquinaria(bd):
    print("\n[4] Modelos de máquina y compatibilidad (usa tus productos)")
    n = bd.faltan("modelos_maquina", "modelos_maquina")
    if n:
        pk = bd.siguiente_id("modelos_maquina", "ID_ModeloMaquina")
        marcas, tipos = list(C["marcas_maquinas"].items()), list(C["tipos_maquinas"].values())
        usados, filas = set(), []
        for i in range(n):
            marca, id_marca = random.choice(marcas)
            while True:
                nombre = f"{marca[:2].upper()}-{random.randint(100, 9999)}"
                if nombre not in usados:
                    usados.add(nombre)
                    break
            filas.append((pk + i, id_marca, random.choice(tipos), nombre, random.randint(2005, 2024)))
        bd.insertar("modelos_maquina", ["ID_ModeloMaquina", "ID_MarcaMaquina", "ID_TipoMaquina",
                                        "Nombre_Modelo", "anio_Lanzamiento"], filas)

    if bd.existentes("compatibilidad_pieza_modelo") == 0:
        modelos = bd.ids("modelos_maquina", "ID_ModeloMaquina")
        filas = []
        for p in bd.ids("productos", "ID_Producto"):
            if random.random() < 0.85:
                for m in random.sample(modelos, k=min(random.randint(1, 3), len(modelos))):
                    filas.append((p, m, random.choice(NOTAS_COMPAT)))
        bd.insertar("compatibilidad_pieza_modelo", ["ID_Pieza", "ID_ModeloMaquina", "Notas_Compatibilidad"], filas)
    else:
        print(f"  {'compatibilidad_pieza_modelo':<34} ya tiene datos, se omite")


def bloque_clientes(bd):
    print("\n[5] Clientes, direcciones y equipos")
    n = bd.faltan("clientes", "clientes")
    if not n:
        return
    pk = bd.siguiente_id("clientes", "ID_Cliente")
    tipos = list(C["tipos_cliente"].values())
    filas = []
    for i in range(n):
        filas.append((pk + i,
                      empresa(["Textiles", "Confecciones", "Hilados", "Maquilas", "Tejidos", "Bordados",
                               "Industrias Textiles", "Manufacturas"],
                              ["S.A. de C.V.", "S. de R.L. de C.V.", "S.A.P.I. de C.V."]),
                      fake.rfc(natural=False), random.choice(tipos),
                      eg(pesos(["Activo", "Suspendido", "Inactivo"], [85, 10, 5])),
                      random.choice([0, 25000, 50000, 100000, 250000, 500000])))
    bd.insertar("clientes", ["ID_Cliente", "RazonSocial_o_Nombre", "RFC", "ID_TipoCliente",
                             "ID_EstatusEntidad", "Limite_Credito"], filas)
    nuevos = list(range(pk, pk + n))
    colonias = bd.ids("colonias", "ID_Colonia")

    # Direcciones de facturación (1 por cliente, algunos con 2) y de envío (1 o 2)
    pf = bd.siguiente_id("direcciones_facturacion", "ID_Direccion_Facturacion")
    pe = bd.siguiente_id("direcciones_envio", "ID_Direcciones_Envio")
    fact, envio = [], []
    for cid in nuevos:
        for _ in range(pesos([1, 2], [75, 25])):
            fact.append((pf + len(fact), cid, random.choice(colonias), fake.street_address()))
        for _ in range(pesos([1, 2], [60, 40])):
            envio.append((pe + len(envio), cid, random.choice(colonias), fake.street_address(),
                          random.choice(DIRECCION_REF)))
    bd.insertar("direcciones_facturacion", ["ID_Direccion_Facturacion", "ID_Cliente", "ID_Colonia", "CalleNumero"], fact)
    bd.insertar("direcciones_envio", ["ID_Direcciones_Envio", "ID_Cliente", "ID_Colonia", "CalleNumero",
                                      "Referencias"], envio)

    # Equipos: la marca se toma del modelo para que sean coherentes
    bd.cur.execute("SELECT ID_ModeloMaquina, ID_MarcaMaquina FROM modelos_maquina")
    modelo_marca = dict(bd.cur.fetchall())
    modelos = list(modelo_marca)
    pq = bd.siguiente_id("equipos_cliente", "ID_Equipo")
    equipos = []
    for cid in nuevos:
        for _ in range(random.randint(1, 3)):
            m = random.choice(modelos)
            equipos.append((pq + len(equipos), cid, modelo_marca[m], m, fake.bothify("SN-####-????").upper()))
    bd.insertar("equipos_cliente", ["ID_Equipo", "ID_Cliente", "ID_MarcaMaquina", "ID_ModeloMaquina", "NumeroSerie"], equipos)


def bloque_compras(bd):
    print("\n[6] Proveedores y compras")
    n = bd.faltan("proveedores", "proveedores")
    if n:
        pk = bd.siguiente_id("proveedores", "ID_Proveedor")
        condiciones = list(C["condiciones_pago"].values())
        filas = [(pk + i,
                  empresa(["Refacciones", "Suministros Industriales", "Importadora", "Distribuidora",
                           "Maquinaria y Repuestos", "Comercializadora"], ["S.A. de C.V.", "S. de R.L. de C.V."]),
                  fake.rfc(natural=False), random.choice(condiciones),
                  eg(pesos(["Activo", "Inactivo"], [90, 10]))) for i in range(n)]
        bd.insertar("proveedores", ["ID_Proveedor", "Razon_Social", "RFC", "ID_Condicion", "ID_EstatusEntidad"], filas)

    n = bd.faltan("ordenes_compra", "ordenes_compra")
    if not n:
        return
    bd.cur.execute("SELECT p.ID_Proveedor, c.Dias_Credito FROM proveedores p "
                   "LEFT JOIN condiciones_pago c ON c.ID_Condicion = p.ID_Condicion")
    dias_credito = {p: (d or 0) for p, d in bd.cur.fetchall()}
    proveedores = list(dias_credito)
    monedas = list(C["monedas"].values())
    peso_moneda = [70] + [15] * (len(monedas) - 1)
    almacenes, metodos = list(C["almacenes"].values()), list(C["metodos_pago"].values())
    motivos = list(C["motivos_rechazo"].values())
    bd.cur.execute("SELECT ID_Producto, precio FROM productos")
    precios = {i: float(p) for i, p in bd.cur.fetchall()}

    id_oc = bd.siguiente_id("ordenes_compra", "ID_Orden")
    id_rec = bd.siguiente_id("recepciones_mercancia", "ID_Recepcion")
    id_cxp = bd.siguiente_id("cuentas_por_pagar", "ID_CuentaPagar")
    ID_Pago = bd.siguiente_id("pagos_proveedor", "ID_Pago")
    ordenes, detalles, recepciones, det_rec, cuentas, pagos = [], [], [], [], [], []

    for i in range(n):
        oid, prov = id_oc + i, random.choice(proveedores)
        emision = hace(240, 5)
        estatus = pesos(["Recibida", "Pendiente", "Cancelada"], [60, 25, 15])
        lineas = []
        for p in random.sample(list(precios), k=min(random.randint(2, 5), len(precios))):
            cant = random.randint(5, 60)
            lineas.append((p, cant, round(precios[p] * random.uniform(0.55, 0.8), 2)))
        total = round(sum(c * pu for _, c, pu in lineas), 2)
        ordenes.append((oid, prov, emision.date(), pesos(monedas, peso_moneda), eg(estatus), total))
        detalles += [(oid, p, c, pu) for p, c, pu in lineas]

        if estatus == "Recibida":
            rid = id_rec + len(recepciones)
            recepciones.append((rid, oid, tope(emision + timedelta(days=random.randint(3, 25))),
                                random.choice(almacenes), f"REM-{random.randint(10000, 99999)}"))
            for p, c, _ in lineas:
                rech = pesos([0, random.randint(1, max(1, c // 5))], [80, 20])
                det_rec.append((rid, p, c - rech, rech, random.choice(motivos) if rech else None))

        if estatus != "Cancelada" and random.random() < 0.9:
            cid, venc = id_cxp + len(cuentas), (emision + timedelta(days=dias_credito[prov])).date()
            r = random.random()
            saldo = 0.0 if r < 0.5 else (round(total * random.uniform(0.2, 0.8), 2) if r < 0.75 else total)
            estado_cxp = "Pagada" if saldo == 0 else ("Vencida" if venc < HOY.date() else "Pendiente")
            cuentas.append((cid, prov, oid, total, saldo, venc, eg(estado_cxp)))
            pagado = round(total - saldo, 2)
            if pagado > 0:
                partes = [pagado]
                if random.random() < 0.4:
                    p1 = round(pagado * random.uniform(0.3, 0.7), 2)
                    partes = [p1, round(pagado - p1, 2)]
                for monto in partes:
                    pagos.append((ID_Pago + len(pagos), cid,
                                  tope(emision + timedelta(days=random.randint(1, max(2, dias_credito[prov])))),
                                  monto, random.choice(metodos), f"REF-{random.randint(100000, 999999)}"))

    bd.insertar("ordenes_compra", ["ID_Orden", "ID_Proveedor", "Fecha_Emision", "ID_Moneda",
                                   "ID_EstatusOC", "Total_Orden"], ordenes)
    bd.insertar("detalle_orden_compra", ["ID_Orden", "ID_Pieza", "Cantidad_Solicitada", "Precio_Unitario"], detalles)
    bd.insertar("recepciones_mercancia", ["ID_Recepcion", "ID_Orden", "Fecha_Recepcion", "ID_Almacen",
                                          "Numero_Remision_Proveedor"], recepciones)
    bd.insertar("detalle_recepcion", ["ID_Recepcion", "ID_Pieza", "Cantidad_Recibida", "Cantidad_Rechazada",
                                      "ID_MotivoRechazo"], det_rec)
    bd.insertar("cuentas_por_pagar", ["ID_CuentaPagar", "ID_Proveedor", "ID_Orden", "Monto_Total",
                                      "Saldo_Pendiente", "Fecha_Vencimiento", "ID_EstatusFinanciero"], cuentas)
    bd.insertar("pagos_proveedor", ["ID_Pago", "ID_CuentaPagar", "Fecha_Pago", "Monto_Pagado",
                                    "ID_MetodoPago", "Referencia_Pago"], pagos)


def bloque_ventas(bd):
    print("\n[7] Pedidos, facturas, pagos y envíos (usa tus clientes registrados)")
    n = bd.faltan("pedidos", "pedidos")
    if not n:
        return
    bd.cur.execute("SELECT ID_Usuario FROM usuarios WHERE ID_Rol = %s", (ROL_CLIENTE,))
    usuarios = [r[0] for r in bd.cur.fetchall()]
    bd.cur.execute("SELECT ID_Producto, precio FROM productos")
    precios = {i: float(p) for i, p in bd.cur.fetchall()}
    bd.cur.execute("SELECT ID_Impuesto, Porcentaje FROM impuestos")
    pct_impuesto = {i: float(p) for i, p in bd.cur.fetchall()}
    iva16, iva8 = C["impuestos"].get("IVA 16%"), C["impuestos"].get("IVA 8% (frontera)")
    dir_fact = bd.ids("direcciones_facturacion", "ID_Direccion_Facturacion")
    metodos, paqueterias = list(C["metodos_pago"].values()), list(C["paqueterias"].values())

    id_ped = bd.siguiente_id("pedidos", "ID_Pedido")
    id_det = bd.siguiente_id("detalle_pedidos", "ID_Detalle")
    id_fac = bd.siguiente_id("facturas", "ID_Factura")
    ID_Pago = bd.siguiente_id("pagos_cliente", "ID_Pago")
    ID_Guia = bd.siguiente_id("guias_envio", "ID_Guia")
    pedidos, detalles, facturas, pagos, guias = [], [], [], [], []

    for i in range(n):
        pid, fecha = id_ped + i, hace(330, 1)
        estado = pesos(["pendiente", "pagado", "enviado", "entregado", "cancelado"], [15, 20, 20, 35, 10])
        cantidad, subtotal = 0, 0.0
        for p in random.sample(list(precios), k=min(random.randint(1, 4), len(precios))):
            c = random.randint(1, 5)
            linea = round(c * precios[p], 2)
            detalles.append((id_det + len(detalles), pid, p, c, linea))
            cantidad, subtotal = cantidad + c, subtotal + linea
        subtotal = round(subtotal, 2)
        pedidos.append((pid, random.choice(usuarios), round(subtotal * 1.16, 2), fecha, estado, cantidad, subtotal))

        if estado in ("pagado", "enviado", "entregado") and dir_fact:
            fid, f_fact = id_fac + len(facturas), tope(fecha + timedelta(days=random.randint(0, 3)))
            imp = iva8 if (iva8 and random.random() < 0.1) else iva16
            pagada = random.random() < 0.8
            estatus = "Pagada" if pagada else ("Vencida" if (HOY - f_fact).days > 45 else "Pendiente")
            facturas.append((fid, pid, imp, f_fact, random.choice(dir_fact), subtotal, eg(estatus)))
            if pagada:
                monto = round(subtotal * (1 + pct_impuesto.get(imp, 16) / 100), 2)
                pagos.append((ID_Pago + len(pagos), fid, tope(f_fact + timedelta(days=random.randint(0, 20))),
                              monto, random.choice(metodos), f"COMP-{fid:05d}.pdf"))

        if estado in ("enviado", "entregado"):
            envio = tope(fecha + timedelta(days=random.randint(1, 4))).date()
            estatus_envio = "Entregado" if estado == "entregado" else random.choice(["En tránsito", "En reparto", "Retrasado"])
            guias.append((ID_Guia + len(guias), pid, random.choice(paqueterias), fake.numerify("##########"),
                          round(random.uniform(120, 950), 2), envio, envio + timedelta(days=random.randint(2, 7)),
                          C["estatus_envio"].get(estatus_envio)))

    bd.insertar("pedidos", ["ID_Pedido", "ID_Usuario", "total", "fecha", "estado", "cantidad", "subtotal"], pedidos)
    bd.insertar("detalle_pedidos", ["ID_Detalle", "ID_Pedido", "ID_Producto", "cantidad", "subtotal"], detalles)
    bd.insertar("facturas", ["ID_Factura", "ID_Pedido", "ID_Impuesto", "Fecha_Facturacion", "ID_Direccion_Facturacion",
                             "SubTotal", "ID_EstatusFinanciero"], facturas)
    bd.insertar("pagos_cliente", ["ID_Pago", "ID_Factura", "FeachaPago", "Monto_Pagado", "ID_MetodoPago",
                                  "Comprobante"], pagos)
    bd.insertar("guias_envio", ["ID_Guia", "ID_Pedido", "ID_Paqueteria", "Numero_Rastreo", "Costo_Envio",
                                "Fecha_Envio", "FechaEntrega_Estimada", "ID_EstatusEnvio"], guias)


def bloque_servicio_tecnico(bd):
    print("\n[8] Servicio técnico")
    n = bd.faltan("ordenes_servicio", "ordenes_servicio")
    if not n:
        return
    equipos = bd.ids("equipos_cliente", "ID_Equipo")
    tipos = list(C["tiposservicio"].values())
    est_serv = C["estatus_servicio"]
    bd.cur.execute("SELECT e.ID_Empleado FROM empleados e JOIN puestos p ON p.ID_Puesto = e.ID_Puesto "
                   "WHERE p.NombrePuesto LIKE 'Técnico%'")
    tecnicos = [r[0] for r in bd.cur.fetchall()] or bd.ids("empleados", "ID_Empleado")
    bd.cur.execute("SELECT ID_Producto, precio FROM productos")
    precios = {i: float(p) for i, p in bd.cur.fetchall()}

    id_os = bd.siguiente_id("ordenes_servicio", "ID_OrdenServicio")
    id_uso = bd.siguiente_id("refacciones_usadas_servicio", "ID_UsoRefaccion")
    id_asig = bd.siguiente_id("tecnicos_asignados", "ID_Asignacion")
    ordenes, usos, asignaciones = [], [], []
    nombres = list(est_serv)

    for i in range(n):
        oid, recepcion = id_os + i, hace(200, 1)
        estatus = pesos(nombres, [10, 10, 20, 10, 20, 25, 5][:len(nombres)] + [5] * max(0, len(nombres) - 7))
        ordenes.append((oid, random.choice(equipos), random.choice(tipos), recepcion,
                        recepcion + timedelta(days=random.randint(2, 20)), est_serv[estatus],
                        random.choice(FALLAS), round(random.uniform(350, 6500), 2)))

        if estatus in ("En reparación", "Esperando refacción", "Terminado", "Entregado"):
            for p in random.sample(list(precios), k=min(random.randint(1, 3), len(precios))):
                c = random.randint(1, 4)
                usos.append((id_uso + len(usos), oid, p, c, round(c * precios[p], 2)))

        for t in random.sample(tecnicos, k=min(random.randint(1, 2), len(tecnicos))):
            horas = 0 if estatus in ("Recibido", "Cancelado") else round(random.uniform(1, 40), 2)
            asignaciones.append((id_asig + len(asignaciones), oid, t,
                                 tope(recepcion + timedelta(hours=random.randint(2, 48))), horas))

    bd.insertar("ordenes_servicio", ["ID_OrdenServicio", "ID_Equipo", "ID_TipoServicios", "Fecha_Recepcion",
                                    "FechaEntrega_Estimada", "ID_EstatusServicio", "FallaReportada",
                                    "Costo_Mano_Obra"], ordenes)
    bd.insertar("refacciones_usadas_servicio", ["ID_UsoRefaccion", "ID_OrdenServicio", "ID_Pieza", "Cantidad",
                                               "subtotal"], usos)
    bd.insertar("tecnicos_asignados", ["ID_Asignacion", "ID_OrdenServicio", "ID_Empleado", "FechaAsignacion",
                                      "HorasTrabajadas"], asignaciones)


def bloque_inventario(bd):
    print("\n[9] Inventario")
    productos = bd.ids("productos", "ID_Producto")
    if bd.existentes("inventario_fisico") == 0:
        pk = bd.siguiente_id("inventario_fisico", "ID_Inventario")
        filas = []
        for alm in C["almacenes"].values():
            for p in random.sample(productos, k=min(15, len(productos))):
                minimo = random.randint(5, 20)
                filas.append((pk + len(filas), p, alm, random.randint(0, 120), minimo, minimo * random.randint(4, 8)))
        bd.insertar("inventario_fisico", ["ID_Inventario", "ID_Pieza", "ID_Almacen", "Cantidad_Actual",
                                          "Stock_Minimo", "Stock_Maximo"], filas)
    else:
        print(f"  {'inventario_fisico':<34} ya tiene datos, se omite")

    n = bd.faltan("historial_movientos_inventario", "historial")
    if n:
        pk = bd.siguiente_id("historial_movientos_inventario", "ID_Movimiento")
        tipos = list(C["tipos_movimiento"].items())
        filas = []
        for i in range(n):
            nombre, id_tipo = random.choice(tipos)
            filas.append((pk + i, random.choice(productos), id_tipo, random.randint(1, 50), hace(300, 1),
                          random.choice(OBS_MOVIMIENTO.get(nombre, ["Movimiento registrado"]))))
        bd.insertar("historial_movientos_inventario", ["ID_Movimiento", "ID_Pieza", "ID_TipoMovimiento",
                                                       "Cantidad", "Fecha_Movimiento", "Observaciones"], filas)


def resumen(bd):
    print("\n" + "=" * 52 + "\nRESUMEN: filas por tabla\n" + "=" * 52)
    bd.cur.execute("SELECT TABLE_NAME FROM information_schema.TABLES "
                   "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_TYPE = 'BASE TABLE' ORDER BY TABLE_NAME")
    tablas = [r[0] for r in bd.cur.fetchall()]
    vacias = []
    for t in tablas:
        total = bd.existentes(t)
        print(f"  {t:<34} {total:>5}")
        if total == 0:
            vacias.append(t)
    print("=" * 52)
    if vacias:
        print(f"ATENCIÓN: {len(vacias)} tabla(s) sin datos: {', '.join(vacias)}")
    else:
        print(f"OK: las {len(tablas)} tablas tienen información.")


def verificar_requisitos(bd):
    """Este script usa tus productos y tus clientes registrados; si faltan, no hace nada."""
    bd.cur.execute("SELECT COUNT(*) FROM productos")
    productos = bd.cur.fetchone()[0]
    bd.cur.execute("SELECT COUNT(*) FROM usuarios WHERE ID_Rol = %s", (ROL_CLIENTE,))
    clientes_web = bd.cur.fetchone()[0]
    faltan = []
    if productos == 0:
        faltan.append("- La tabla `productos` está vacía: agrega primero tus productos desde tu panel de admin.")
    if clientes_web == 0:
        faltan.append(f"- No hay ningún usuario cliente (ID_Rol = {ROL_CLIENTE}) en `usuarios`: "
                      "registra al menos 1 cuenta desde tu página.")
    if faltan:
        print("\nNo se hizo ningún cambio. Antes de correr este script falta:\n" + "\n".join(faltan))
        return False
    if productos < 10:
        print(f"  AVISO: solo hay {productos} producto(s); con 10 o más los datos salen más variados.")
    return True


# ═════════════════════════════ PROGRAMA PRINCIPAL ═════════════════════════════
def main():
    conn = mysql.connector.connect(**CONEXION)
    bd = BD(conn)
    try:
        print(f"Conectado a MySQL: {CONEXION['database']}  |  MODO_PRUEBA = {MODO_PRUEBA}")
        if not verificar_requisitos(bd):
            return
        bloque_catalogos(bd)
        bloque_geografia(bd)
        bloque_personal(bd)
        bloque_maquinaria(bd)
        bloque_clientes(bd)
        bloque_compras(bd)
        bloque_ventas(bd)
        bloque_servicio_tecnico(bd)
        bloque_inventario(bd)
        resumen(bd)
        if MODO_PRUEBA:
            conn.rollback()
            print("\nMODO_PRUEBA activo: todo salió bien y NO se guardó nada. "
                  "Cambia MODO_PRUEBA a False para guardar.")
        else:
            conn.commit()
            print("\nListo: los datos se guardaron en la base de datos.")
    except Exception as e:
        conn.rollback()
        print(f"\nERROR: {e}\nSe deshicieron todos los cambios (la base quedó como estaba).")
        raise
    finally:
        conn.close()


if __name__ == "__main__":
    main()