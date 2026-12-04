-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 27, 2026 at 10:32 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `refacciones_textilnet`
--

-- --------------------------------------------------------

--
-- Table structure for table `almacenes`
--

CREATE TABLE `almacenes` (
  `Id_Almacen` int(11) NOT NULL,
  `Nombre_Almacen` varchar(100) DEFAULT NULL,
  `Id_Municipio` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `almacenes`
--

INSERT INTO `almacenes` (`Id_Almacen`, `Nombre_Almacen`, `Id_Municipio`) VALUES
(1, 'Almacén Central', 26),
(2, 'Almacén Norte', 24),
(3, 'Almacén Sur', 15),
(4, 'Almacén de Refacciones Pesadas', 9),
(5, 'Almacén Sucursal Bajío', 33);

-- --------------------------------------------------------

--
-- Table structure for table `bitacora_acceso`
--

CREATE TABLE `bitacora_acceso` (
  `id_bitacora` int(11) NOT NULL,
  `id_usuario` int(11) DEFAULT NULL,
  `correo_intento` varchar(150) NOT NULL,
  `exito` tinyint(1) NOT NULL DEFAULT 0,
  `ip_origen` varchar(45) NOT NULL,
  `fecha_evento` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `bitacora_acceso`
--

INSERT INTO `bitacora_acceso` (`id_bitacora`, `id_usuario`, `correo_intento`, `exito`, `ip_origen`, `fecha_evento`) VALUES
(1, 1, 'MAAURI666@gmail.com', 0, '::1', '2026-11-23 15:30:48'),
(2, 7, 'admin@textilnet.com', 0, '::1', '2026-11-23 15:31:57'),
(3, 7, 'admin@textilnet.com', 0, '::1', '2026-11-23 15:32:22'),
(4, 7, 'admin@textilnet.com', 0, '::1', '2026-11-23 15:32:26'),
(5, 7, 'admin@textilnet.com', 0, '::1', '2026-11-23 15:32:37'),
(6, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-23 15:36:01'),
(7, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-23 15:36:01'),
(8, 7, 'admin@textilnet.com', 1, '::1', '2026-11-23 15:36:55'),
(9, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-23 15:53:29'),
(10, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-24 12:56:58'),
(11, 8, 'soporte@textilnet.com', 1, '::1', '2026-11-24 20:58:00'),
(12, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-26 09:46:29'),
(13, 7, 'admin@textilnet.com', 1, '::1', '2026-11-26 10:10:20'),
(14, 7, 'admin@textilnet.com', 1, '::1', '2026-11-26 10:15:55'),
(15, 7, 'admin@textilnet.com', 1, '::1', '2026-11-26 12:09:19'),
(16, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-26 14:25:48'),
(17, 7, 'admin@textilnet.com', 1, '::1', '2026-11-26 14:27:30'),
(18, 10, 'katy123genial@gmail.com', 1, '::1', '2026-11-26 14:29:02'),
(19, 7, 'admin@textilnet.com', 1, '::1', '2026-11-26 15:22:16'),
(20, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-26 16:43:25'),
(21, 7, 'admin@textilnet.com', 1, '::1', '2026-11-26 16:52:38'),
(22, NULL, 'ahtg@gmail.com', 0, '192.168.1.207', '2026-11-26 18:23:18'),
(23, 11, 'juanP@gmail.com', 1, '192.168.1.207', '2026-11-26 18:24:50'),
(24, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-27 13:31:19'),
(25, 7, 'admin@textilnet.com', 1, '::1', '2026-11-27 13:33:50'),
(26, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-27 14:28:37'),
(27, 1, 'MAAURI666@gmail.com', 1, '::1', '2026-11-27 15:37:35');

-- --------------------------------------------------------

--
-- Table structure for table `clientes`
--

CREATE TABLE `clientes` (
  `idCliente` int(11) NOT NULL,
  `RazonSocial_o_Nombre` varchar(150) DEFAULT NULL,
  `RFC` varchar(20) DEFAULT NULL,
  `IdTipoCliente` int(11) DEFAULT NULL,
  `IdEstatus` int(11) DEFAULT NULL,
  `Limite_Credito` decimal(12,2) DEFAULT NULL,
  `creado_por` varchar(100) NOT NULL DEFAULT 'Sistema',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `modificado_por` varchar(100) DEFAULT NULL,
  `fecha_modificacion` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `clientes`
--

INSERT INTO `clientes` (`idCliente`, `RazonSocial_o_Nombre`, `RFC`, `IdTipoCliente`, `IdEstatus`, `Limite_Credito`, `creado_por`, `fecha_creacion`, `modificado_por`, `fecha_modificacion`) VALUES
(1, 'Bordados Mercado S.A. de C.V.', 'NZV170506421', 5, 1, 0.00, 'Sistema', '2026-11-23 14:52:10', 'christian alonso segovia ambriz', '2026-11-24 13:06:32'),
(2, 'Hilados Guzmán S.A. de C.V.', 'FZW4703058U7', 5, 3, 100000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(3, 'Tejidos Cardenas S. de R.L. de C.V.', 'BPH621205A7A', 3, 1, 0.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(4, 'Tejidos Feliciano S.A.P.I. de C.V.', 'OLJ211231OPC', 1, 1, 500000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(5, 'Maquilas Gil S.A. de C.V.', 'AVG410315J72', 3, 1, 500000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(6, 'Bordados Ozuna S.A. de C.V.', 'ICY550716WL0', 4, 1, 0.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(7, 'Industrias Textiles Leiva S. de R.L. de C.V.', 'UQM580827T9R', 2, 1, 500000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(8, 'Tejidos Terán S.A.P.I. de C.V.', 'ADI551207YUT', 4, 1, 250000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(9, 'Tejidos Domínguez S. de R.L. de C.V.', 'IBD891118F5H', 4, 1, 100000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(10, 'Industrias Textiles Ybarra S. de R.L. de C.V.', 'LXZ7001031VK', 2, 1, 50000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(11, 'Tejidos Martínez S. de R.L. de C.V.', 'TQD700404HHZ', 1, 1, 25000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(12, 'Confecciones Olmos S.A. de C.V.', 'GIB890503QVZ', 2, 1, 500000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(13, 'Manufacturas Pulido S. de R.L. de C.V.', 'QZR11020415I', 2, 1, 25000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(14, 'Tejidos Estrada S.A.P.I. de C.V.', 'NCV600607NUZ', 5, 1, 500000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(15, 'Bordados Menéndez S. de R.L. de C.V.', 'KVD950904THJ', 3, 1, 500000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(16, 'Maquilas Macías S. de R.L. de C.V.', 'JVN7911197YB', 2, 1, 100000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(17, 'Tejidos Mena S.A.P.I. de C.V.', 'WJR650818XI6', 2, 1, 50000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(18, 'Hilados Cavazos S. de R.L. de C.V.', 'NVM3612210Y8', 3, 1, 0.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(19, 'Tejidos Delgado S.A.P.I. de C.V.', 'SJM9408208V6', 1, 1, 100000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(20, 'Manufacturas Ulibarri S. de R.L. de C.V.', 'AJJ240501LB3', 3, 3, 100000.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(21, 'Ketzy madai castellanos linares', NULL, 5, 1, 0.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(22, 'Katia lizbeth', NULL, 5, 1, 0.00, 'Sistema', '2026-11-23 14:52:10', 'Katia lizbeth', '2026-11-26 14:30:48'),
(23, 'Juan Perez', NULL, 5, 1, 0.00, 'Juan Perez', '2026-11-26 18:24:12', NULL, NULL);

--
-- Triggers `clientes`
--
DELIMITER $$
CREATE TRIGGER `trg_clientes_audit_bu` BEFORE UPDATE ON `clientes` FOR EACH ROW BEGIN
    SET NEW.creado_por = OLD.creado_por;
    SET NEW.fecha_creacion = OLD.fecha_creacion;
    SET NEW.fecha_modificacion = CURRENT_TIMESTAMP;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `colonias`
--

CREATE TABLE `colonias` (
  `Id_Colonia` int(11) NOT NULL,
  `Id_Municipio` int(11) DEFAULT NULL,
  `Nombre_Colonia` varchar(100) DEFAULT NULL,
  `Codigo_Postal` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `colonias`
--

INSERT INTO `colonias` (`Id_Colonia`, `Id_Municipio`, `Nombre_Colonia`, `Codigo_Postal`) VALUES
(1, 30, 'Zona Industrial Norte', '04332'),
(2, 8, 'Jardines del Norte', '81960'),
(3, 6, 'Zona Industrial Norte', '13389'),
(4, 19, 'Santa Elena', '83863'),
(5, 24, 'Guadalupe', '94026-5423'),
(6, 13, 'Las Flores', '11615-5940'),
(7, 3, 'Mirasol', '81618-4959'),
(8, 19, 'Las Flores', '10341'),
(9, 15, 'Los Pinos', '16475'),
(10, 25, 'Lomas del Sol', '55341'),
(11, 30, 'Nuevo Amanecer', '83276'),
(12, 11, 'Nuevo Amanecer', '83503-0564'),
(13, 23, 'La Fuente', '39537'),
(14, 18, 'Las Flores', '72423-8849'),
(15, 11, 'Zona Industrial Norte', '96532-8710'),
(16, 16, 'Del Valle', '22691'),
(17, 30, 'Jardines del Norte', '69784-8018'),
(18, 18, 'Zona Industrial Norte', '51462-7048'),
(19, 15, 'Valle Verde', '81489'),
(20, 4, 'Mirasol', '25288'),
(21, 3, 'Valle Verde', '95701'),
(22, 26, 'Lomas del Sol', '43039-1171'),
(23, 5, 'La Fuente', '27824'),
(24, 21, 'La Fuente', '38346-5787'),
(25, 32, 'Jardines del Norte', '33150'),
(26, 30, 'San Miguel', '93010'),
(27, 17, 'San Miguel', '10518'),
(28, 16, 'Zona Industrial Norte', '47382'),
(29, 17, 'Guadalupe', '37631-1656'),
(30, 28, 'Guadalupe', '70106-5133');

-- --------------------------------------------------------

--
-- Table structure for table `compatibilidad_pieza_modelo`
--

CREATE TABLE `compatibilidad_pieza_modelo` (
  `Id_Pieza` int(11) NOT NULL,
  `Id_ModeloMaquina` int(11) NOT NULL,
  `Notas_Compatibilidad` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `compatibilidad_pieza_modelo`
--

INSERT INTO `compatibilidad_pieza_modelo` (`Id_Pieza`, `Id_ModeloMaquina`, `Notas_Compatibilidad`) VALUES
(1, 4, 'Compatible directo'),
(1, 5, 'Verificar número de serie'),
(2, 6, 'Compatible directo'),
(2, 8, 'Instalación sin modificaciones'),
(3, 1, 'Compatible directo'),
(3, 6, 'Requiere adaptador'),
(4, 9, 'Verificar número de serie'),
(4, 15, 'Instalación sin modificaciones'),
(5, 1, 'Verificar número de serie'),
(5, 4, 'Verificar número de serie'),
(5, 6, 'Compatible desde 2015'),
(6, 9, 'Requiere adaptador'),
(6, 13, 'Verificar número de serie'),
(6, 14, 'Instalación sin modificaciones'),
(7, 6, 'Compatible desde 2015'),
(8, 5, 'Requiere adaptador'),
(8, 7, 'Compatible directo'),
(9, 11, 'Instalación sin modificaciones'),
(9, 13, 'Compatible directo'),
(9, 18, NULL),
(10, 2, NULL),
(10, 11, NULL),
(10, 17, NULL),
(12, 9, 'Verificar número de serie'),
(13, 13, 'Compatible desde 2015'),
(13, 14, 'Verificar número de serie'),
(14, 10, 'Compatible directo'),
(14, 15, 'Compatible directo'),
(15, 7, 'Verificar número de serie'),
(15, 11, 'Requiere adaptador'),
(16, 4, 'Compatible desde 2015'),
(16, 8, 'Compatible desde 2015'),
(18, 5, 'Instalación sin modificaciones'),
(18, 6, 'Instalación sin modificaciones'),
(19, 6, 'Requiere adaptador'),
(19, 11, 'Verificar número de serie'),
(19, 13, 'Requiere adaptador'),
(20, 4, 'Verificar número de serie'),
(20, 11, 'Compatible directo'),
(21, 16, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `condiciones_pago`
--

CREATE TABLE `condiciones_pago` (
  `ID_Condicion` int(11) NOT NULL,
  `Descripcion` varchar(50) DEFAULT NULL,
  `Dias_Credito` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `condiciones_pago`
--

INSERT INTO `condiciones_pago` (`ID_Condicion`, `Descripcion`, `Dias_Credito`) VALUES
(1, 'Contado', 0),
(2, 'Crédito 15 días', 15),
(3, 'Crédito 30 días', 30),
(4, 'Crédito 45 días', 45),
(5, 'Crédito 60 días', 60);

-- --------------------------------------------------------

--
-- Table structure for table `cuentas_por_pagar`
--

CREATE TABLE `cuentas_por_pagar` (
  `ID_CuentaPagar` int(11) NOT NULL,
  `ID_Proveedor` int(11) DEFAULT NULL,
  `ID_Orden` int(11) DEFAULT NULL,
  `Monto_Total` decimal(12,2) DEFAULT NULL,
  `Saldo_Pendiente` decimal(12,2) DEFAULT NULL,
  `Fecha_Vencimiento` date DEFAULT NULL,
  `ID_Estatus` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `cuentas_por_pagar`
--

INSERT INTO `cuentas_por_pagar` (`ID_CuentaPagar`, `ID_Proveedor`, `ID_Orden`, `Monto_Total`, `Saldo_Pendiente`, `Fecha_Vencimiento`, `ID_Estatus`) VALUES
(1, 5, 1, 11787.69, 0.00, '2026-07-07', 5),
(2, 2, 2, 30258.86, 0.00, '2026-11-16', 5),
(3, 4, 3, 56347.62, 36029.56, '2026-08-31', 6),
(4, 10, 4, 18654.66, 0.00, '2026-05-12', 5),
(5, 4, 6, 54012.02, 0.00, '2026-04-23', 5),
(6, 1, 7, 29684.76, 29684.76, '2026-10-21', 6),
(7, 2, 8, 7878.26, 0.00, '2026-12-04', 5),
(8, 11, 9, 25299.45, 0.00, '2026-08-11', 5),
(9, 5, 10, 93431.99, 93431.99, '2026-11-02', 6),
(10, 9, 11, 26468.62, 26468.62, '2026-12-24', 4),
(11, 12, 12, 9750.70, 0.00, '2026-07-17', 5),
(12, 5, 13, 20942.92, 0.00, '2026-09-20', 5),
(13, 1, 14, 7577.32, 0.00, '2026-12-04', 5),
(14, 1, 15, 30677.57, 30677.57, '2026-10-27', 6),
(15, 7, 16, 33271.48, 33271.48, '2026-10-07', 6),
(16, 8, 17, 10827.53, 6430.89, '2026-11-26', 4),
(17, 12, 18, 18045.17, 18045.17, '2026-07-06', 6),
(18, 3, 19, 16191.26, 0.00, '2026-06-06', 5),
(19, 9, 20, 23813.02, 0.00, '2026-06-20', 5),
(20, 6, 21, 7243.23, 0.00, '2026-11-29', 5),
(21, 11, 22, 63280.67, 0.00, '2026-10-08', 5),
(22, 1, 23, 30058.86, 0.00, '2026-11-18', 5),
(23, 7, 25, 37424.55, 21072.15, '2026-11-02', 6);

-- --------------------------------------------------------

--
-- Table structure for table `departamentos`
--

CREATE TABLE `departamentos` (
  `IdDepartamento` int(11) NOT NULL,
  `Nombre_Departamento` varchar(100) DEFAULT NULL,
  `PresupuestoMensual` decimal(12,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `departamentos`
--

INSERT INTO `departamentos` (`IdDepartamento`, `Nombre_Departamento`, `PresupuestoMensual`) VALUES
(1, 'Ventas', 170673.90),
(2, 'Compras', 35502.37),
(3, 'Almacén', 90506.45),
(4, 'Servicio Técnico', 79106.36),
(5, 'Administración', 192023.67),
(6, 'Logística', 178873.89),
(7, 'Contabilidad', 226279.50);

-- --------------------------------------------------------

--
-- Table structure for table `detalle_orden_compra`
--

CREATE TABLE `detalle_orden_compra` (
  `ID_Orden` int(11) NOT NULL,
  `ID_Pieza` int(11) NOT NULL,
  `Cantidad_Solicitada` int(11) DEFAULT NULL,
  `Precio_Unitario` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `detalle_orden_compra`
--

INSERT INTO `detalle_orden_compra` (`ID_Orden`, `ID_Pieza`, `Cantidad_Solicitada`, `Precio_Unitario`) VALUES
(1, 8, 19, 220.27),
(1, 10, 32, 237.58),
(2, 5, 47, 10.49),
(2, 16, 19, 465.04),
(2, 19, 21, 996.67),
(3, 1, 41, 75.86),
(3, 9, 8, 131.42),
(3, 13, 54, 58.16),
(3, 20, 52, 943.18),
(4, 6, 52, 99.02),
(4, 9, 56, 97.82),
(4, 10, 19, 228.75),
(4, 16, 9, 409.05),
(5, 3, 7, 30.68),
(5, 8, 31, 173.17),
(5, 15, 24, 39.15),
(5, 20, 49, 875.14),
(6, 5, 22, 10.61),
(6, 14, 36, 55.61),
(6, 18, 46, 574.18),
(6, 19, 28, 905.87),
(7, 7, 60, 72.38),
(7, 18, 42, 603.38),
(8, 1, 13, 72.81),
(8, 2, 54, 57.01),
(8, 6, 38, 74.62),
(8, 9, 9, 113.07),
(9, 4, 9, 16.86),
(9, 13, 9, 61.21),
(9, 14, 25, 55.46),
(9, 15, 40, 35.67),
(9, 16, 44, 495.08),
(10, 3, 11, 28.71),
(10, 14, 47, 45.86),
(10, 18, 40, 689.73),
(10, 19, 40, 846.93),
(10, 20, 28, 1053.37),
(11, 17, 35, 302.42),
(11, 19, 18, 882.44),
(12, 1, 26, 63.14),
(12, 6, 16, 99.00),
(12, 9, 41, 120.72),
(12, 10, 9, 175.06),
(13, 4, 36, 19.77),
(13, 7, 32, 68.75),
(13, 12, 24, 33.12),
(13, 17, 48, 359.09),
(14, 1, 41, 64.46),
(14, 3, 12, 25.40),
(14, 11, 25, 34.99),
(14, 14, 44, 52.54),
(14, 15, 45, 32.07),
(15, 17, 17, 387.46),
(15, 20, 27, 892.25),
(16, 5, 27, 12.86),
(16, 11, 45, 36.92),
(16, 15, 24, 32.61),
(16, 19, 9, 1000.18),
(16, 20, 22, 976.30),
(17, 2, 33, 60.61),
(17, 8, 44, 176.32),
(17, 15, 28, 38.19),
(18, 3, 49, 29.53),
(18, 5, 57, 11.06),
(18, 10, 52, 238.99),
(18, 11, 47, 38.70),
(18, 13, 38, 45.30),
(19, 5, 56, 14.74),
(19, 13, 49, 58.68),
(19, 20, 15, 832.70),
(20, 7, 54, 76.81),
(20, 12, 38, 38.63),
(20, 15, 15, 36.96),
(20, 16, 34, 518.91),
(21, 1, 37, 63.71),
(21, 2, 28, 53.95),
(21, 13, 25, 61.83),
(21, 14, 29, 63.09),
(22, 3, 20, 28.46),
(22, 4, 23, 19.06),
(22, 15, 45, 33.26),
(22, 16, 44, 446.10),
(22, 20, 43, 956.93),
(23, 6, 34, 72.14),
(23, 15, 56, 28.60),
(23, 16, 50, 520.09),
(24, 6, 10, 94.40),
(24, 11, 38, 36.38),
(24, 13, 28, 61.71),
(24, 16, 10, 459.70),
(24, 17, 57, 296.96),
(25, 6, 44, 103.14),
(25, 12, 55, 46.43),
(25, 14, 60, 61.45),
(25, 15, 22, 34.78),
(25, 20, 33, 784.26);

-- --------------------------------------------------------

--
-- Table structure for table `detalle_pedidos`
--

CREATE TABLE `detalle_pedidos` (
  `id_detalle` int(11) NOT NULL,
  `id_pedido` int(11) NOT NULL,
  `id_producto` int(11) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `precio_unitario` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL
) ;

--
-- Dumping data for table `detalle_pedidos`
--

INSERT INTO `detalle_pedidos` (`id_detalle`, `id_pedido`, `id_producto`, `cantidad`, `precio_unitario`, `subtotal`) VALUES
(1, 1, 11, 1, 59.00, 59.00),
(2, 1, 9, 2, 169.00, 338.00),
(3, 1, 8, 4, 299.00, 1196.00),
(4, 1, 4, 5, 29.00, 145.00),
(5, 2, 3, 5, 39.00, 195.00),
(6, 2, 11, 5, 59.00, 295.00),
(7, 2, 12, 3, 59.00, 177.00),
(8, 2, 20, 3, 1399.00, 4197.00),
(9, 3, 20, 1, 1399.00, 1399.00),
(10, 3, 3, 3, 39.00, 117.00),
(11, 4, 5, 5, 19.00, 95.00),
(12, 4, 14, 1, 79.00, 79.00),
(13, 5, 17, 2, 499.00, 998.00),
(14, 6, 20, 3, 1399.00, 4197.00),
(15, 6, 1, 4, 99.00, 396.00),
(16, 6, 16, 2, 699.00, 1398.00),
(17, 6, 10, 4, 299.00, 1196.00),
(18, 7, 11, 2, 59.00, 118.00),
(19, 7, 12, 3, 59.00, 177.00),
(20, 7, 13, 5, 79.00, 395.00),
(21, 8, 11, 3, 59.00, 177.00),
(22, 8, 19, 2, 1499.00, 2998.00),
(23, 9, 16, 4, 699.00, 2796.00),
(24, 9, 1, 5, 99.00, 495.00),
(25, 9, 3, 4, 39.00, 156.00),
(26, 10, 13, 4, 79.00, 316.00),
(27, 10, 12, 1, 59.00, 59.00),
(28, 10, 2, 5, 89.00, 445.00),
(29, 11, 4, 3, 29.00, 87.00),
(30, 11, 13, 3, 79.00, 237.00),
(31, 12, 11, 2, 59.00, 118.00),
(32, 12, 20, 4, 1399.00, 5596.00),
(33, 13, 20, 4, 1399.00, 5596.00),
(34, 14, 2, 1, 89.00, 89.00),
(35, 14, 19, 2, 1499.00, 2998.00),
(36, 15, 17, 4, 499.00, 1996.00),
(37, 15, 13, 5, 79.00, 395.00),
(38, 15, 11, 3, 59.00, 177.00),
(39, 15, 6, 5, 129.00, 645.00),
(40, 16, 11, 3, 59.00, 177.00),
(41, 16, 16, 1, 699.00, 699.00),
(42, 16, 12, 5, 59.00, 295.00),
(43, 16, 9, 5, 169.00, 845.00),
(44, 17, 16, 5, 699.00, 3495.00),
(45, 17, 7, 3, 119.00, 357.00),
(46, 17, 19, 5, 1499.00, 7495.00),
(47, 18, 1, 2, 99.00, 198.00),
(48, 18, 18, 4, 999.00, 3996.00),
(49, 19, 11, 1, 59.00, 59.00),
(50, 19, 10, 5, 299.00, 1495.00),
(51, 19, 2, 2, 89.00, 178.00),
(52, 20, 11, 3, 59.00, 177.00),
(53, 21, 9, 3, 169.00, 507.00),
(54, 21, 6, 5, 129.00, 645.00),
(55, 21, 1, 2, 99.00, 198.00),
(56, 21, 11, 2, 59.00, 118.00),
(57, 22, 9, 4, 169.00, 676.00),
(58, 23, 9, 3, 169.00, 507.00),
(59, 24, 10, 3, 299.00, 897.00),
(60, 25, 8, 5, 299.00, 1495.00),
(61, 25, 3, 4, 39.00, 156.00),
(62, 26, 19, 2, 1499.00, 2998.00),
(63, 26, 18, 2, 999.00, 1998.00),
(64, 27, 3, 4, 39.00, 156.00),
(65, 27, 17, 2, 499.00, 998.00),
(66, 27, 15, 5, 49.00, 245.00),
(67, 27, 2, 4, 89.00, 356.00),
(68, 28, 18, 1, 999.00, 999.00),
(69, 29, 13, 3, 79.00, 237.00),
(70, 29, 3, 1, 39.00, 39.00),
(71, 29, 18, 2, 999.00, 1998.00),
(72, 29, 5, 5, 19.00, 95.00),
(73, 30, 9, 1, 169.00, 169.00),
(74, 30, 7, 1, 119.00, 119.00),
(75, 31, 3, 1, 39.00, 39.00),
(76, 31, 19, 1, 1499.00, 1499.00),
(77, 32, 17, 1, 499.00, 499.00),
(78, 33, 2, 1, 89.00, 89.00),
(79, 34, 1, 1, 99.00, 99.00);

-- --------------------------------------------------------

--
-- Table structure for table `detalle_recepcion`
--

CREATE TABLE `detalle_recepcion` (
  `ID_Recepcion` int(11) NOT NULL,
  `ID_Pieza` int(11) NOT NULL,
  `Cantidad_Recibida` int(11) DEFAULT NULL,
  `Cantidad_Rechazada` int(11) DEFAULT NULL,
  `ID_MotivoRechazo` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `detalle_recepcion`
--

INSERT INTO `detalle_recepcion` (`ID_Recepcion`, `ID_Pieza`, `Cantidad_Recibida`, `Cantidad_Rechazada`, `ID_MotivoRechazo`) VALUES
(1, 8, 19, 0, NULL),
(1, 10, 32, 0, NULL),
(2, 5, 47, 0, NULL),
(2, 16, 19, 0, NULL),
(2, 19, 18, 3, 3),
(3, 1, 41, 0, NULL),
(3, 9, 8, 0, NULL),
(3, 13, 54, 0, NULL),
(3, 20, 52, 0, NULL),
(4, 6, 52, 0, NULL),
(4, 9, 56, 0, NULL),
(4, 10, 19, 0, NULL),
(4, 16, 9, 0, NULL),
(5, 5, 22, 0, NULL),
(5, 14, 36, 0, NULL),
(5, 18, 46, 0, NULL),
(5, 19, 27, 1, 4),
(6, 7, 60, 0, NULL),
(6, 18, 39, 3, 5),
(7, 4, 8, 1, 5),
(7, 13, 9, 0, NULL),
(7, 14, 25, 0, NULL),
(7, 15, 40, 0, NULL),
(7, 16, 44, 0, NULL),
(8, 17, 35, 0, NULL),
(8, 19, 18, 0, NULL),
(9, 1, 26, 0, NULL),
(9, 6, 16, 0, NULL),
(9, 9, 41, 0, NULL),
(9, 10, 9, 0, NULL),
(10, 4, 36, 0, NULL),
(10, 7, 32, 0, NULL),
(10, 12, 24, 0, NULL),
(10, 17, 48, 0, NULL),
(11, 17, 17, 0, NULL),
(11, 20, 27, 0, NULL),
(12, 5, 27, 0, NULL),
(12, 11, 45, 0, NULL),
(12, 15, 24, 0, NULL),
(12, 19, 9, 0, NULL),
(12, 20, 22, 0, NULL),
(13, 2, 33, 0, NULL),
(13, 8, 44, 0, NULL),
(13, 15, 28, 0, NULL),
(14, 3, 49, 0, NULL),
(14, 5, 57, 0, NULL),
(14, 10, 52, 0, NULL),
(14, 11, 47, 0, NULL),
(14, 13, 35, 3, 1),
(15, 7, 54, 0, NULL),
(15, 12, 38, 0, NULL),
(15, 15, 12, 3, 3),
(15, 16, 34, 0, NULL),
(16, 1, 37, 0, NULL),
(16, 2, 28, 0, NULL),
(16, 13, 25, 0, NULL),
(16, 14, 29, 0, NULL),
(17, 3, 20, 0, NULL),
(17, 4, 23, 0, NULL),
(17, 15, 45, 0, NULL),
(17, 16, 37, 7, 3),
(17, 20, 43, 0, NULL),
(18, 6, 34, 0, NULL),
(18, 15, 56, 0, NULL),
(18, 16, 50, 0, NULL),
(19, 6, 44, 0, NULL),
(19, 12, 55, 0, NULL),
(19, 14, 60, 0, NULL),
(19, 15, 22, 0, NULL),
(19, 20, 28, 5, 2);

-- --------------------------------------------------------

--
-- Table structure for table `direcciones_envio`
--

CREATE TABLE `direcciones_envio` (
  `IdDirecciones_Envio` int(11) NOT NULL,
  `IdCliente` int(11) DEFAULT NULL,
  `IdColonia` int(11) DEFAULT NULL,
  `CalleNumero` varchar(150) DEFAULT NULL,
  `Referencias` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `direcciones_envio`
--

INSERT INTO `direcciones_envio` (`IdDirecciones_Envio`, `IdCliente`, `IdColonia`, `CalleNumero`, `Referencias`) VALUES
(1, 1, 20, 'Avenida Michoacán de Ocampo 433 Edif. 200 , Depto. 379', 'Nave industrial, acceso por puerta 2'),
(2, 2, 1, 'Periférico Mozambique 831 727', 'Nave industrial, acceso por puerta 2'),
(3, 3, 30, 'Calle Federación de Rusia 231 Interior 665', 'Esquina con Av. Industrial'),
(4, 4, 30, 'Diagonal Tabasco 893 Edif. 734 , Depto. 670', 'Nave industrial, acceso por puerta 2'),
(5, 4, 28, 'Diagonal Guanajuato 298 Interior 069', 'Esquina con Av. Industrial'),
(6, 5, 27, 'Cerrada Coahuila de Zaragoza 003 Edif. 309 , Depto. 232', 'Portón negro, junto a la tienda'),
(7, 6, 22, 'Boulevard Baja California 966 Interior 319', 'Entre calle Hidalgo y Juárez'),
(8, 6, 30, 'Circunvalación Zapata 905 865', 'Frente a la plaza principal'),
(9, 7, 2, 'Retorno Yucatán 694 Interior 531', 'Frente a la plaza principal'),
(10, 7, 2, 'Cerrada Norte Vargas 650 Edif. 752 , Depto. 735', 'Nave industrial, acceso por puerta 2'),
(11, 8, 10, 'Pasaje Sur Cabán 363 Interior 495', 'Nave industrial, acceso por puerta 2'),
(12, 9, 10, 'Boulevard Guerrero 374 989', 'Portón negro, junto a la tienda'),
(13, 10, 15, 'Andador Uribe 271 Interior 094', 'Portón negro, junto a la tienda'),
(14, 11, 25, 'Pasaje Norte Luevano 649 Edif. 909 , Depto. 133', 'Frente a la plaza principal'),
(15, 11, 27, 'Callejón Grijalva 812 067', 'Entre calle Hidalgo y Juárez'),
(16, 12, 6, 'Boulevard Sur Córdova 210 Interior 249', 'Frente a la plaza principal'),
(17, 13, 24, 'Retorno Morelos 139 904', 'A un costado de la gasolinera'),
(18, 13, 11, 'Peatonal Papua Nueva Guinea 742 Edif. 967 , Depto. 175', 'Nave industrial, acceso por puerta 2'),
(19, 14, 9, 'Calzada Sisneros 977 Interior 034', 'A un costado de la gasolinera'),
(20, 15, 14, 'Avenida Sur Carrera 127 Interior 484', 'Esquina con Av. Industrial'),
(21, 16, 22, 'Ampliación Nuevo León 499 Edif. 727 , Depto. 875', 'Portón negro, junto a la tienda'),
(22, 16, 24, 'Pasaje Norte Esparza 396 Edif. 360 , Depto. 576', 'Portón negro, junto a la tienda'),
(23, 17, 11, 'Calle Parra 217 Edif. 459 , Depto. 615', 'Nave industrial, acceso por puerta 2'),
(24, 17, 8, 'Viaducto Zacatecas 091 Edif. 343 , Depto. 161', 'Entre calle Hidalgo y Juárez'),
(25, 18, 21, 'Pasaje Singapur 740 Interior 748', 'Frente a la plaza principal'),
(26, 19, 6, 'Prolongación Norte Velasco 406 Interior 409', 'Frente a la plaza principal'),
(27, 20, 20, 'Callejón Morelos 451 Interior 712', 'Esquina con Av. Industrial'),
(28, 20, 16, 'Privada Norte Bustamante 048 Interior 175', 'Esquina con Av. Industrial'),
(29, 1, 20, 'Almapola', 'Casa blanca porton cafe'),
(30, 22, 23, 'Las Torres #5773', 'Casa marron de dos pisos');

-- --------------------------------------------------------

--
-- Table structure for table `direcciones_facturacion`
--

CREATE TABLE `direcciones_facturacion` (
  `IdDireccion_Facturacion` int(11) NOT NULL,
  `IdCliente` int(11) DEFAULT NULL,
  `IdColonia` int(11) DEFAULT NULL,
  `CalleNumero` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `direcciones_facturacion`
--

INSERT INTO `direcciones_facturacion` (`IdDireccion_Facturacion`, `IdCliente`, `IdColonia`, `CalleNumero`) VALUES
(1, 1, 20, 'Prolongación Norte Rivero 738 Interior 721'),
(2, 2, 21, 'Eje vial Sur Olivo 632 Interior 016'),
(3, 3, 20, 'Retorno Norte Ulibarri 277 Interior 434'),
(4, 3, 15, 'Circuito Mauritania 434 558'),
(5, 4, 1, 'Andador Sur Peres 909 Interior 670'),
(6, 5, 9, 'Viaducto Porras 720 465'),
(7, 5, 17, 'Continuación Norte Ojeda 641 Interior 708'),
(8, 6, 21, 'Prolongación Gamez 452 Interior 991'),
(9, 7, 6, 'Ampliación Tabasco 165 Interior 726'),
(10, 8, 7, 'Circuito Nayarit 083 Edif. 136 , Depto. 783'),
(11, 9, 21, 'Eje vial Querétaro 744 Interior 431'),
(12, 10, 29, 'Calzada Lucio 524 082'),
(13, 11, 13, 'Pasaje Norte Enríquez 471 167'),
(14, 11, 8, 'Calle Córdova 413 Edif. 186 , Depto. 999'),
(15, 12, 13, 'Andador México 471 Interior 349'),
(16, 13, 2, 'Boulevard Norte Maestas 648 Edif. 877 , Depto. 190'),
(17, 14, 29, 'Continuación Chiapas 567 468'),
(18, 14, 23, 'Avenida Norte Hernádez 168 Interior 087'),
(19, 15, 6, 'Pasaje Zacatecas 093 248'),
(20, 16, 21, 'Peatonal Sur Reyes 263 Edif. 982 , Depto. 146'),
(21, 17, 15, 'Peatonal Armenia 895 171'),
(22, 18, 5, 'Callejón Norte Anaya 504 556'),
(23, 18, 11, 'Periférico Malasia 222 Edif. 196 , Depto. 937'),
(24, 19, 13, 'Pasaje Montaño 464 Edif. 743 , Depto. 671'),
(25, 20, 27, 'Circunvalación Sur Zepeda 339 Interior 421'),
(26, 20, 13, 'Pasaje Baja California Sur 521 Edif. 456 , Depto. 232'),
(27, 1, 23, 'Manuel de la Fuente#1004');

-- --------------------------------------------------------

--
-- Table structure for table `empleados`
--

CREATE TABLE `empleados` (
  `IdEmpleado` int(11) NOT NULL,
  `Nombres` varchar(100) DEFAULT NULL,
  `App` varchar(100) DEFAULT NULL,
  `Apm` varchar(100) DEFAULT NULL,
  `RFC` varchar(20) DEFAULT NULL,
  `CURP` varchar(20) DEFAULT NULL,
  `NSS` varchar(20) DEFAULT NULL,
  `IdPuesto` int(11) DEFAULT NULL,
  `IdTurno` int(11) DEFAULT NULL,
  `IdEstatus` int(11) DEFAULT NULL,
  `Fecha_Ingreso` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `empleados`
--

INSERT INTO `empleados` (`IdEmpleado`, `Nombres`, `App`, `Apm`, `RFC`, `CURP`, `NSS`, `IdPuesto`, `IdTurno`, `IdEstatus`, `Fecha_Ingreso`) VALUES
(1, 'Juan', 'Terán', 'Rangel', 'YADE291210AR4', 'MOTO680412MASFWY02', '24593540933', 11, 3, 1, '2026-04-20'),
(2, 'Eduardo', 'Quintero', 'Urbina', 'JOFO2403100GW', 'YEQD170930MNEYJE07', '84016915294', 10, 3, 1, '2026-09-29'),
(3, 'Nicolás', 'de la Crúz', 'Palomo', 'YUAT761216KV1', 'DIZJ760517HCCKXC01', '28075126988', 11, 1, 1, '2022-02-01'),
(4, 'Abelardo', 'Orellana', 'Jaimes', 'YUYE1707298UZ', 'FIQT170919MJCWJWA6', '59543691063', 14, 3, 1, '2024-06-29'),
(5, 'Inés', 'Correa', 'Espinal', 'LOQO5103317FE', 'CIAS400628HMCBDW01', '08947488840', 12, 1, 1, '2019-05-20'),
(6, 'Zeferino', 'Báez', 'Arteaga', 'KAQH900515HVD', 'REXS751003MMNTRG09', '65206709324', 16, 1, 1, '2023-03-08'),
(7, 'Emiliano', 'Escamilla', 'Barrientos', 'NOOX911106363', 'MIZD200211HHGJWO05', '87513019650', 10, 2, 1, '2026-06-09'),
(8, 'Mercedes', 'Gurule', 'Véliz', 'HAOZ911011Z63', 'UUAC160409HGTRTP02', '80531095638', 8, 2, 1, '2023-09-03'),
(9, 'Liliana', 'Mata', 'Ibarra', 'FOAM380830GTI', 'NUVW020105MDGJMGA6', '92304043521', 16, 1, 1, '2022-03-25'),
(10, 'Guillermo', 'Macías', 'Reyna', 'XIBB531123UWX', 'FAQC130311HCSYDVA6', '10580192259', 11, 2, 1, '2019-09-18'),
(11, 'Diego', 'Terrazas', 'Gallardo', 'SEST79091825Q', 'VUSQ461216MMSJNH04', '17084440035', 17, 3, 1, '2022-01-03'),
(12, 'Rufino', 'Cotto', 'Quezada', 'JOKY24050240T', 'TUDC841017HNELGL03', '91783886673', 12, 1, 1, '2018-12-06'),
(13, 'Virginia', 'Urrutia', 'Luna', 'FORW010224JX0', 'VUJV241217HCMLFD00', '18143317545', 10, 2, 1, '2025-03-06'),
(14, 'María Luisa', 'Cortés', 'Jurado', 'WIGV490318GWV', 'IACU930307MNTCBK07', '27439133367', 11, 2, 1, '2024-09-16'),
(15, 'Sandra', 'Jaime', 'Santiago', 'XORW770509RZ0', 'DAWE450115HSPXWE02', '07811169403', 8, 4, 1, '2025-12-01'),
(16, 'Rodolfo', 'Armendáriz', 'Acosta', 'ZALG560405F6M', 'YUNT151024HMNHHNA8', '17338126489', 9, 1, 1, '2025-03-02'),
(17, 'Esparta', 'Ureña', 'Ponce', 'ZOZV870315FHA', 'ZAMB120306MMCJSL02', '15880924434', 16, 3, 1, '2023-07-04'),
(18, 'Arturo', 'Negrón', 'Verduzco', 'HAVG860123PLH', 'CILU310107MQOBFI04', '56051650515', 15, 2, 1, '2021-12-18'),
(19, 'Aurelio', 'Muñiz', 'Gaitán', 'BATN030910MKR', 'TUDM441028HMSCRA07', '86451391741', 18, 2, 1, '2026-05-20'),
(20, 'Cristina', 'Correa', 'Granado', 'VITK3212247JW', 'JOKM190923MCMJRVA1', '23035229394', 2, 4, 1, '2025-02-16');

-- --------------------------------------------------------

--
-- Table structure for table `equiposcliente`
--

CREATE TABLE `equiposcliente` (
  `IdEquipo` int(11) NOT NULL,
  `IdCliente` int(11) DEFAULT NULL,
  `IdMarcaMaquina` int(11) DEFAULT NULL,
  `IdModeloMaquina` int(11) DEFAULT NULL,
  `NumeroSerie` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `equiposcliente`
--

INSERT INTO `equiposcliente` (`IdEquipo`, `IdCliente`, `IdMarcaMaquina`, `IdModeloMaquina`, `NumeroSerie`) VALUES
(1, 1, 5, 7, 'SN-4965-GROE'),
(2, 1, 9, 2, 'SN-0985-NOPE'),
(3, 2, 10, 9, 'SN-7461-ICCT'),
(4, 3, 5, 7, 'SN-7113-IIYD'),
(5, 4, 9, 6, 'SN-5869-VUJA'),
(6, 4, 8, 4, 'SN-1796-RCSX'),
(7, 5, 9, 2, 'SN-3773-XGRX'),
(8, 5, 7, 11, 'SN-8506-RMHD'),
(9, 6, 1, 8, 'SN-1390-DYVP'),
(10, 6, 8, 4, 'SN-2931-WJNL'),
(11, 6, 2, 12, 'SN-3352-YMAR'),
(12, 7, 4, 14, 'SN-2284-ZLHQ'),
(13, 7, 5, 7, 'SN-0205-YYPL'),
(14, 8, 9, 13, 'SN-5024-DIVA'),
(15, 9, 10, 9, 'SN-8117-CXXG'),
(16, 9, 8, 5, 'SN-9178-ONCU'),
(17, 10, 9, 2, 'SN-8470-DEZB'),
(18, 11, 8, 4, 'SN-1771-FUMJ'),
(19, 11, 7, 11, 'SN-1249-OLJT'),
(20, 11, 1, 8, 'SN-5698-SDGM'),
(21, 12, 8, 5, 'SN-6118-UNBC'),
(22, 13, 8, 15, 'SN-3657-ZAUG'),
(23, 13, 9, 13, 'SN-5654-XJRE'),
(24, 14, 9, 2, 'SN-1111-BGVV'),
(25, 14, 8, 4, 'SN-5280-LJJV'),
(26, 15, 4, 3, 'SN-1656-UDSM'),
(27, 16, 8, 5, 'SN-4519-GNJQ'),
(28, 16, 3, 1, 'SN-7315-JXHW'),
(29, 17, 8, 4, 'SN-4936-JXNN'),
(30, 17, 10, 10, 'SN-8094-BLRS'),
(31, 18, 8, 4, 'SN-4550-LJKQ'),
(32, 18, 2, 12, 'SN-6120-FVHN'),
(33, 18, 1, 8, 'SN-6675-KXTU'),
(34, 19, 8, 15, 'SN-5991-DJKW'),
(35, 19, 9, 13, 'SN-9014-CQBF'),
(36, 19, 4, 3, 'SN-9764-NWGH'),
(37, 20, 3, 1, 'SN-5614-RRLF'),
(38, 20, 4, 14, 'SN-8403-ZMDA'),
(39, 20, 8, 5, 'SN-3432-WQSU');

-- --------------------------------------------------------

--
-- Table structure for table `estados`
--

CREATE TABLE `estados` (
  `Id_estado` int(11) NOT NULL,
  `id_pais` int(11) DEFAULT NULL,
  `Nombre_Estado` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estados`
--

INSERT INTO `estados` (`Id_estado`, `id_pais`, `Nombre_Estado`) VALUES
(1, 1, 'Coahuila'),
(2, 1, 'Nuevo León'),
(3, 1, 'Jalisco'),
(4, 1, 'Puebla'),
(5, 1, 'Tlaxcala'),
(6, 1, 'Guanajuato'),
(7, 1, 'Estado de México'),
(8, 1, 'Ciudad de México'),
(9, 1, 'Querétaro'),
(10, 2, 'Texas');

-- --------------------------------------------------------

--
-- Table structure for table `estatus_entidad`
--

CREATE TABLE `estatus_entidad` (
  `id_estatus_entidad` int(11) NOT NULL,
  `descripcion` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estatus_entidad`
--

INSERT INTO `estatus_entidad` (`id_estatus_entidad`, `descripcion`) VALUES
(1, 'Activo'),
(2, 'Inactivo'),
(3, 'Suspendido');

-- --------------------------------------------------------

--
-- Table structure for table `estatus_financiero`
--

CREATE TABLE `estatus_financiero` (
  `id_estatus_financiero` int(11) NOT NULL,
  `descripcion` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estatus_financiero`
--

INSERT INTO `estatus_financiero` (`id_estatus_financiero`, `descripcion`) VALUES
(4, 'Pendiente'),
(5, 'Pagada'),
(6, 'Vencida'),
(7, 'Cancelada');

-- --------------------------------------------------------

--
-- Table structure for table `estatus_orden_compra`
--

CREATE TABLE `estatus_orden_compra` (
  `id_estatus_oc` int(11) NOT NULL,
  `descripcion` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estatus_orden_compra`
--

INSERT INTO `estatus_orden_compra` (`id_estatus_oc`, `descripcion`) VALUES
(4, 'Pendiente'),
(7, 'Cancelada'),
(8, 'Recibida');

-- --------------------------------------------------------

--
-- Table structure for table `estatus_pedidos`
--

CREATE TABLE `estatus_pedidos` (
  `id_estatus_pedido` int(11) NOT NULL,
  `descripcion` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estatus_pedidos`
--

INSERT INTO `estatus_pedidos` (`id_estatus_pedido`, `descripcion`) VALUES
(1, 'Pendiente'),
(2, 'Pagado'),
(3, 'Enviado'),
(4, 'Entregado'),
(5, 'Cancelado');

-- --------------------------------------------------------

--
-- Table structure for table `estatusenvio`
--

CREATE TABLE `estatusenvio` (
  `IdEstatusEnvio` int(11) NOT NULL,
  `Descripcion` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estatusenvio`
--

INSERT INTO `estatusenvio` (`IdEstatusEnvio`, `Descripcion`) VALUES
(1, 'Preparando'),
(2, 'En tránsito'),
(3, 'En reparto'),
(4, 'Entregado'),
(5, 'Devuelto'),
(6, 'Retrasado');

-- --------------------------------------------------------

--
-- Table structure for table `estatusservicio`
--

CREATE TABLE `estatusservicio` (
  `IdEstatusServicio` int(11) NOT NULL,
  `Descripcion` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `estatusservicio`
--

INSERT INTO `estatusservicio` (`IdEstatusServicio`, `Descripcion`) VALUES
(1, 'Recibido'),
(2, 'En diagnóstico'),
(3, 'En reparación'),
(4, 'Esperando refacción'),
(5, 'Terminado'),
(6, 'Entregado'),
(7, 'Cancelado');

-- --------------------------------------------------------

--
-- Table structure for table `facturas`
--

CREATE TABLE `facturas` (
  `IdFactura` int(11) NOT NULL,
  `IdPedido` int(11) DEFAULT NULL,
  `idCliente` int(11) NOT NULL,
  `idImpuesto` int(11) DEFAULT NULL,
  `Fecha_Facturacion` datetime DEFAULT NULL,
  `IdDireccion_Facturacion` int(11) DEFAULT NULL,
  `SubTotal` decimal(12,2) DEFAULT NULL,
  `IdEstatus` int(11) DEFAULT NULL,
  `creado_por` varchar(100) NOT NULL DEFAULT 'Sistema',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `modificado_por` varchar(100) DEFAULT NULL,
  `fecha_modificacion` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `facturas`
--

INSERT INTO `facturas` (`IdFactura`, `IdPedido`, `idCliente`, `idImpuesto`, `Fecha_Facturacion`, `IdDireccion_Facturacion`, `SubTotal`, `IdEstatus`, `creado_por`, `fecha_creacion`, `modificado_por`, `fecha_modificacion`) VALUES
(1, 1, 2, 1, '2026-10-02 22:43:09', 2, 1738.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(2, 2, 1, 1, '2026-10-06 02:40:09', 1, 4864.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(3, 3, 2, 1, '2026-01-25 05:22:09', 2, 1516.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(4, 4, 1, 1, '2026-02-21 05:43:09', 1, 174.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(5, 5, 1, 1, '2026-02-03 08:43:09', 1, 998.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(6, 6, 2, 2, '2026-01-23 08:10:09', 2, 7187.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(7, 7, 1, 1, '2026-03-21 10:30:09', 1, 690.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(8, 9, 1, 1, '2026-03-02 00:22:09', 1, 3447.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(9, 10, 1, 1, '2026-04-07 11:55:09', 1, 820.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(10, 11, 2, 1, '2026-06-21 21:08:09', 2, 324.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(11, 12, 2, 1, '2026-02-21 02:42:09', 2, 5714.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(12, 13, 2, 1, '2026-09-17 03:14:09', 2, 5596.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(13, 14, 1, 1, '2026-01-01 04:42:09', 1, 3087.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(14, 15, 2, 1, '2026-09-04 00:38:09', 2, 3213.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(15, 16, 2, 1, '2026-06-19 18:38:09', 2, 2016.00, 6, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(16, 17, 2, 1, '2026-10-03 04:52:09', 2, 11347.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(17, 19, 1, 1, '2026-03-12 20:39:09', 1, 1732.00, 6, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(18, 20, 2, 1, '2026-06-19 15:51:09', 2, 177.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(19, 21, 2, 1, '2026-08-08 13:30:09', 2, 1468.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(20, 23, 1, 1, '2026-03-28 08:30:09', 1, 507.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(21, 24, 1, 1, '2026-02-27 18:02:09', 1, 897.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(22, 27, 2, 1, '2026-02-18 02:44:09', 2, 1755.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(23, 28, 1, 2, '2026-10-08 15:24:09', 1, 999.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(24, 29, 2, 1, '2026-04-11 04:54:09', 2, 2369.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(25, 30, 2, 1, '2026-05-01 09:36:09', 2, 288.00, 5, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(26, 31, 1, 1, '2026-11-24 13:26:10', 27, 1538.00, 5, 'christian alonso segovia ambriz', '2026-11-24 13:26:10', NULL, NULL),
(27, 32, 1, 1, '2026-11-26 10:08:10', 27, 499.00, 5, 'christian alonso segovia ambriz', '2026-11-26 10:08:10', NULL, NULL);

--
-- Triggers `facturas`
--
DELIMITER $$
CREATE TRIGGER `trg_facturas_audit_bu` BEFORE UPDATE ON `facturas` FOR EACH ROW BEGIN
    SET NEW.creado_por = OLD.creado_por;
    SET NEW.fecha_creacion = OLD.fecha_creacion;
    SET NEW.fecha_modificacion = CURRENT_TIMESTAMP;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `guias_envio`
--

CREATE TABLE `guias_envio` (
  `Id_Guia` int(11) NOT NULL,
  `IdPedido` int(11) DEFAULT NULL,
  `idCliente` int(11) NOT NULL,
  `IdDirecciones_Envio` int(11) DEFAULT NULL,
  `IdPaqueteria` int(11) DEFAULT NULL,
  `Numero_Rastreo` varchar(100) DEFAULT NULL,
  `Costo_Envio` decimal(10,2) DEFAULT NULL,
  `Fecha_Envio` date DEFAULT NULL,
  `FechaEntrega_Estimada` date DEFAULT NULL,
  `IdEstatusEnvio` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `guias_envio`
--

INSERT INTO `guias_envio` (`Id_Guia`, `IdPedido`, `idCliente`, `IdDirecciones_Envio`, `IdPaqueteria`, `Numero_Rastreo`, `Costo_Envio`, `Fecha_Envio`, `FechaEntrega_Estimada`, `IdEstatusEnvio`) VALUES
(1, 1, 2, 2, 4, '1883552312', 286.15, '2026-10-05', '2026-10-08', 6),
(2, 2, 1, 1, 4, '4329212779', 141.82, '2026-10-07', '2026-10-13', 4),
(3, 3, 2, 2, 6, '9799552717', 181.56, '2026-01-25', '2026-01-30', 4),
(4, 4, 1, 1, 1, '7449058147', 328.00, '2026-02-23', '2026-03-02', 4),
(5, 5, 1, 1, 1, '7005411998', 187.41, '2026-02-03', '2026-02-10', 4),
(6, 7, 1, 1, 1, '6798079359', 360.88, '2026-03-20', '2026-03-25', 4),
(7, 9, 1, 1, 5, '7820715182', 126.79, '2026-03-05', '2026-03-07', 3),
(8, 11, 2, 2, 2, '0377889255', 712.28, '2026-06-21', '2026-06-26', 4),
(9, 12, 2, 2, 1, '4665905151', 425.74, '2026-02-23', '2026-03-02', 4),
(10, 14, 1, 1, 6, '8644925192', 723.74, '2026-01-02', '2026-01-09', 4),
(11, 15, 2, 2, 2, '5462914865', 901.43, '2026-09-05', '2026-09-09', 4),
(12, 16, 2, 2, 3, '2816850542', 154.92, '2026-06-18', '2026-06-25', 4),
(13, 17, 2, 2, 2, '3573322141', 163.57, '2026-10-04', '2026-10-09', 6),
(14, 19, 1, 1, 4, '8880592962', 274.64, '2026-03-15', '2026-03-22', 4),
(15, 27, 2, 2, 1, '2292706537', 739.02, '2026-02-21', '2026-02-27', 4),
(16, 29, 2, 2, 6, '9473834735', 571.89, '2026-04-14', '2026-04-20', 6),
(17, 30, 2, 2, 6, '9774688623', 156.72, '2026-05-02', '2026-05-07', 2),
(18, 31, 1, 29, 1, NULL, 0.00, NULL, NULL, 1),
(19, 32, 1, 29, 4, NULL, 150.00, NULL, NULL, 1),
(20, 33, 22, 30, 1, NULL, 150.00, NULL, NULL, 1),
(21, 34, 1, 1, 1, NULL, 150.00, NULL, NULL, 1);

-- --------------------------------------------------------

--
-- Table structure for table `historial_movimientos_inventario`
--

CREATE TABLE `historial_movimientos_inventario` (
  `Id_Movimiento` int(11) NOT NULL,
  `Id_Pieza` int(11) DEFAULT NULL,
  `Id_TipoMovimiento` int(11) DEFAULT NULL,
  `Cantidad` int(11) DEFAULT NULL,
  `Fecha_Movimiento` datetime DEFAULT NULL,
  `Observaciones` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `historial_movimientos_inventario`
--

INSERT INTO `historial_movimientos_inventario` (`Id_Movimiento`, `Id_Pieza`, `Id_TipoMovimiento`, `Cantidad`, `Fecha_Movimiento`, `Observaciones`) VALUES
(1, 2, 6, 5, '2026-02-14 16:28:09', 'Material obsoleto'),
(2, 20, 2, 37, '2026-04-10 05:17:09', 'Pedido de cliente'),
(3, 6, 4, 2, '2026-10-08 16:35:09', 'Ajuste tras conteo cíclico'),
(4, 5, 1, 26, '2026-02-25 07:11:09', 'Reposición de stock'),
(5, 20, 4, 6, '2026-02-09 23:12:09', 'Ajuste tras conteo cíclico'),
(6, 6, 3, 20, '2026-10-01 23:53:09', 'Refacción usada en reparación'),
(7, 15, 2, 21, '2026-04-24 22:11:09', 'Pedido de cliente'),
(8, 19, 3, 47, '2026-07-12 15:36:09', 'Refacción usada en reparación'),
(9, 7, 4, 30, '2026-10-14 07:09:09', 'Ajuste tras conteo cíclico'),
(10, 4, 1, 46, '2026-09-01 18:51:09', 'Recepción de orden de compra'),
(11, 17, 4, 34, '2026-02-19 17:35:09', 'Ajuste tras conteo cíclico'),
(12, 8, 3, 48, '2026-06-26 16:55:09', 'Refacción usada en reparación'),
(13, 18, 1, 28, '2026-06-25 00:47:09', 'Reposición de stock'),
(14, 13, 6, 41, '2026-10-03 01:22:09', 'Material obsoleto'),
(15, 14, 1, 37, '2026-08-18 05:41:09', 'Reposición de stock'),
(16, 13, 1, 44, '2026-09-13 09:04:09', 'Recepción de orden de compra'),
(17, 4, 1, 16, '2026-10-19 01:28:09', 'Reposición de stock'),
(18, 3, 2, 3, '2026-01-31 18:04:09', 'Venta en mostrador'),
(19, 18, 2, 16, '2026-04-11 17:31:09', 'Venta en mostrador'),
(20, 13, 1, 24, '2026-09-11 00:08:09', 'Recepción de orden de compra'),
(21, 9, 2, 34, '2026-10-19 04:47:09', 'Venta en mostrador'),
(22, 16, 3, 21, '2026-09-27 23:22:09', 'Refacción usada en reparación'),
(23, 1, 3, 19, '2026-01-27 07:04:09', 'Refacción usada en reparación'),
(24, 17, 4, 38, '2026-03-04 10:05:09', 'Ajuste tras conteo cíclico'),
(25, 4, 2, 27, '2026-10-30 09:17:09', 'Venta en mostrador'),
(26, 4, 6, 22, '2026-11-10 19:27:09', 'Material obsoleto'),
(27, 1, 1, 34, '2026-07-13 03:20:09', 'Recepción de orden de compra'),
(28, 10, 2, 6, '2026-10-20 08:54:09', 'Venta en mostrador'),
(29, 17, 6, 30, '2026-09-28 22:45:09', 'Pieza dañada en almacén'),
(30, 20, 6, 5, '2026-01-25 15:24:09', 'Pieza dañada en almacén'),
(31, 16, 2, 17, '2026-06-03 04:07:09', 'Venta en mostrador'),
(32, 11, 3, 18, '2026-07-15 14:39:09', 'Refacción usada en reparación'),
(33, 7, 5, 10, '2026-09-18 11:23:09', 'Pieza no compatible'),
(34, 19, 3, 8, '2026-02-10 05:02:09', 'Refacción usada en reparación'),
(35, 16, 4, 30, '2026-06-29 13:46:09', 'Ajuste tras conteo cíclico'),
(36, 16, 6, 46, '2026-10-22 09:58:09', 'Material obsoleto'),
(37, 6, 2, 46, '2026-07-07 05:26:09', 'Pedido de cliente'),
(38, 16, 6, 17, '2026-08-14 16:26:09', 'Material obsoleto'),
(39, 15, 5, 16, '2026-09-24 02:45:09', 'Devolución por garantía'),
(40, 4, 1, 4, '2026-07-21 12:39:09', 'Reposición de stock'),
(41, 6, 3, 38, '2026-07-02 14:50:09', 'Refacción usada en reparación'),
(42, 11, 2, 9, '2026-09-25 06:44:09', 'Pedido de cliente'),
(43, 5, 4, 11, '2026-01-22 02:59:09', 'Corrección de existencias'),
(44, 4, 4, 25, '2026-04-07 11:29:09', 'Ajuste tras conteo cíclico'),
(45, 10, 2, 18, '2026-03-28 12:49:09', 'Pedido de cliente'),
(46, 16, 6, 32, '2026-04-14 23:21:09', 'Pieza dañada en almacén'),
(47, 10, 1, 25, '2026-09-02 03:39:09', 'Recepción de orden de compra'),
(48, 15, 6, 2, '2026-04-29 18:29:09', 'Material obsoleto'),
(49, 14, 5, 23, '2026-01-26 00:31:09', 'Pieza no compatible'),
(50, 3, 3, 2, '2026-05-31 21:37:09', 'Refacción usada en reparación'),
(51, 5, 3, 31, '2026-02-13 05:02:09', 'Refacción usada en reparación'),
(52, 7, 2, 16, '2026-07-11 08:17:09', 'Pedido de cliente'),
(53, 13, 2, 25, '2026-05-14 11:40:09', 'Pedido de cliente'),
(54, 18, 5, 48, '2026-05-11 22:50:09', 'Pieza no compatible'),
(55, 13, 5, 10, '2026-01-27 09:58:09', 'Pieza no compatible'),
(56, 16, 5, 12, '2026-03-05 15:46:09', 'Devolución por garantía'),
(57, 2, 2, 15, '2026-11-01 00:21:09', 'Pedido de cliente'),
(58, 2, 3, 13, '2026-09-06 06:06:09', 'Refacción usada en reparación'),
(59, 5, 3, 2, '2026-08-27 22:06:09', 'Refacción usada en reparación'),
(60, 12, 1, 24, '2026-10-05 05:06:09', 'Reposición de stock'),
(61, 3, 2, 1, '2026-11-24 13:26:10', 'Pedido 31, almacén 1'),
(62, 19, 2, 1, '2026-11-24 13:26:10', 'Pedido 31, almacén 1'),
(63, 17, 2, 1, '2026-11-26 10:08:10', 'Pedido 32, almacén 1'),
(64, 13, 1, 100, '2026-11-26 10:11:39', 'Entrada en almacén 1'),
(65, 2, 2, 1, '2026-11-26 15:21:51', 'Pedido 33, almacén 1'),
(66, 1, 2, 1, '2026-11-27 13:32:57', 'Pedido 34, almacén 2');

-- --------------------------------------------------------

--
-- Table structure for table `impuestos`
--

CREATE TABLE `impuestos` (
  `IdImpuesto` int(11) NOT NULL,
  `Nombre_Impuesto` varchar(50) DEFAULT NULL,
  `Porcentaje` decimal(5,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `impuestos`
--

INSERT INTO `impuestos` (`IdImpuesto`, `Nombre_Impuesto`, `Porcentaje`) VALUES
(1, 'IVA 16%', 16.00),
(2, 'IVA 8% (frontera)', 8.00),
(3, 'IVA tasa 0%', 0.00),
(4, 'Retención ISR', 10.00),
(5, 'Retención IVA', 10.67);

-- --------------------------------------------------------

--
-- Table structure for table `inventario_fisico`
--

CREATE TABLE `inventario_fisico` (
  `Id_Inventario` int(11) NOT NULL,
  `Id_Pieza` int(11) DEFAULT NULL,
  `Id_Almacen` int(11) DEFAULT NULL,
  `Cantidad_Actual` int(11) DEFAULT NULL,
  `Stock_Minimo` int(11) DEFAULT NULL,
  `Stock_Maximo` int(11) DEFAULT NULL,
  `creado_por` varchar(100) NOT NULL DEFAULT 'Sistema',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `modificado_por` varchar(100) DEFAULT NULL,
  `fecha_modificacion` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ;

--
-- Dumping data for table `inventario_fisico`
--

INSERT INTO `inventario_fisico` (`Id_Inventario`, `Id_Pieza`, `Id_Almacen`, `Cantidad_Actual`, `Stock_Minimo`, `Stock_Maximo`, `creado_por`, `fecha_creacion`, `modificado_por`, `fecha_modificacion`) VALUES
(1, 13, 1, 175, 17, 68, 'Sistema', '2026-11-23 14:52:10', 'Admin Principal', '2026-11-26 10:11:39'),
(2, 7, 1, 45, 16, 112, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(3, 15, 1, 104, 10, 60, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(4, 3, 1, 85, 7, 35, 'Sistema', '2026-11-23 14:52:10', 'christian alonso segovia ambriz', '2026-11-24 13:26:10'),
(5, 17, 1, 14, 15, 75, 'Sistema', '2026-11-23 14:52:10', 'christian alonso segovia ambriz', '2026-11-26 10:08:10'),
(6, 12, 1, 14, 14, 70, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(7, 2, 1, 87, 16, 80, 'Sistema', '2026-11-23 14:52:10', 'Katia lizbeth', '2026-11-26 15:21:51'),
(8, 9, 1, 53, 17, 136, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(9, 5, 1, 73, 9, 63, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(10, 8, 1, 23, 18, 126, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(11, 20, 1, 71, 10, 50, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(12, 10, 1, 36, 20, 100, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(13, 11, 1, 40, 10, 70, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(14, 18, 1, 110, 6, 36, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(15, 19, 1, 61, 5, 25, 'Sistema', '2026-11-23 14:52:10', 'christian alonso segovia ambriz', '2026-11-24 13:26:10'),
(16, 1, 2, 36, 12, 48, 'Sistema', '2026-11-23 14:52:10', 'christian alonso segovia ambriz', '2026-11-27 13:32:57'),
(17, 20, 2, 28, 13, 104, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(18, 15, 2, 21, 14, 98, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(19, 12, 2, 70, 20, 160, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(20, 14, 2, 73, 8, 32, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(21, 2, 2, 99, 13, 104, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(22, 18, 2, 69, 16, 64, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(23, 9, 2, 69, 19, 95, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(24, 11, 2, 13, 18, 90, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(25, 13, 2, 111, 14, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(26, 19, 2, 33, 19, 114, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(27, 6, 2, 56, 7, 28, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(28, 5, 2, 26, 12, 96, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(29, 8, 2, 110, 16, 128, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(30, 4, 2, 21, 18, 144, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(31, 8, 3, 17, 8, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(32, 1, 3, 35, 6, 30, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(33, 13, 3, 31, 9, 45, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(34, 5, 3, 106, 15, 75, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(35, 17, 3, 62, 17, 85, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(36, 10, 3, 80, 13, 91, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(37, 2, 3, 57, 17, 68, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(38, 16, 3, 51, 7, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(39, 11, 3, 88, 13, 78, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(40, 6, 3, 62, 19, 114, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(41, 3, 3, 111, 5, 20, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(42, 19, 3, 81, 19, 114, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(43, 14, 3, 101, 7, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(44, 9, 3, 27, 17, 119, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(45, 18, 3, 63, 11, 66, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(46, 18, 4, 58, 19, 76, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(47, 16, 4, 25, 18, 90, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(48, 2, 4, 20, 14, 84, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(49, 8, 4, 83, 7, 42, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(50, 14, 4, 10, 13, 78, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(51, 20, 4, 6, 10, 70, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(52, 3, 4, 92, 14, 70, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(53, 15, 4, 83, 18, 72, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(54, 4, 4, 0, 8, 40, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(55, 17, 4, 9, 20, 100, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(56, 5, 4, 66, 12, 84, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(57, 9, 4, 1, 5, 30, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(58, 11, 4, 110, 8, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(59, 10, 4, 61, 9, 36, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(60, 13, 4, 49, 12, 48, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(61, 7, 5, 56, 10, 60, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(62, 2, 5, 80, 11, 55, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(63, 18, 5, 78, 18, 126, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(64, 17, 5, 11, 11, 44, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(65, 16, 5, 96, 9, 36, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(66, 6, 5, 44, 17, 119, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(67, 1, 5, 101, 15, 75, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(68, 20, 5, 35, 12, 48, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(69, 11, 5, 70, 12, 96, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(70, 15, 5, 99, 14, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(71, 12, 5, 26, 14, 112, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(72, 5, 5, 95, 11, 77, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(73, 4, 5, 82, 14, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(74, 8, 5, 63, 12, 84, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(75, 3, 5, 30, 8, 56, 'Sistema', '2026-11-23 14:52:10', NULL, NULL);

--
-- Triggers `inventario_fisico`
--
DELIMITER $$
CREATE TRIGGER `trg_inventario_audit_bu` BEFORE UPDATE ON `inventario_fisico` FOR EACH ROW BEGIN
    SET NEW.creado_por = OLD.creado_por;
    SET NEW.fecha_creacion = OLD.fecha_creacion;
    SET NEW.fecha_modificacion = CURRENT_TIMESTAMP;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `marcas_maquinas`
--

CREATE TABLE `marcas_maquinas` (
  `Id_MarcaMaquina` int(11) NOT NULL,
  `Nombre_Marca` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `marcas_maquinas`
--

INSERT INTO `marcas_maquinas` (`Id_MarcaMaquina`, `Nombre_Marca`) VALUES
(1, 'Picanol'),
(2, 'Itema'),
(3, 'Dornier'),
(4, 'Tsudakoma'),
(5, 'Toyota'),
(6, 'Karl Mayer'),
(7, 'Santoni'),
(8, 'Mayer & Cie'),
(9, 'Jakob Müller'),
(10, 'Juki'),
(11, 'TOWA'),
(12, 'Casa Diaz');

-- --------------------------------------------------------

--
-- Table structure for table `metodos_pago`
--

CREATE TABLE `metodos_pago` (
  `Id_MetodoPago` int(11) NOT NULL,
  `Descripcion` varchar(500) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `metodos_pago`
--

INSERT INTO `metodos_pago` (`Id_MetodoPago`, `Descripcion`) VALUES
(1, 'Efectivo'),
(2, 'Transferencia SPEI'),
(3, 'Tarjeta de crédito'),
(4, 'Tarjeta de débito'),
(5, 'Cheque'),
(6, 'Depósito bancario');

-- --------------------------------------------------------

--
-- Table structure for table `modelos_maquina`
--

CREATE TABLE `modelos_maquina` (
  `Id_ModeloMaquina` int(11) NOT NULL,
  `Id_MarcaMaquina` int(11) DEFAULT NULL,
  `Id_TipoMaquina` int(11) DEFAULT NULL,
  `Nombre_Modelo` varchar(100) DEFAULT NULL,
  `anio_Lanzamiento` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `modelos_maquina`
--

INSERT INTO `modelos_maquina` (`Id_ModeloMaquina`, `Id_MarcaMaquina`, `Id_TipoMaquina`, `Nombre_Modelo`, `anio_Lanzamiento`) VALUES
(1, 3, 5, 'DO-9424', 2017),
(2, 9, 5, 'JA-106', 2014),
(3, 4, 6, 'TS-7143', 2019),
(4, 8, 4, 'MA-7344', 2021),
(5, 8, 2, 'MA-2880', 2014),
(6, 9, 2, 'JA-5591', 2012),
(7, 5, 4, 'TO-3780', 2009),
(8, 1, 4, 'PI-857', 2020),
(9, 10, 8, 'JU-1293', 2018),
(10, 10, 7, 'JU-3285', 2020),
(11, 7, 3, 'SA-4097', 2005),
(12, 2, 4, 'IT-7065', 2010),
(13, 9, 1, 'JA-7711', 2022),
(14, 4, 8, 'TS-2088', 2009),
(15, 8, 9, 'MA-8802', 2024),
(16, 11, NULL, '601 T', NULL),
(17, 12, NULL, 'CD-4L', NULL),
(18, 12, NULL, 'CD-20L', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `monedas`
--

CREATE TABLE `monedas` (
  `Id_Moneda` int(11) NOT NULL,
  `Nombre_Moneda` varchar(50) DEFAULT NULL,
  `Simbolo` varchar(5) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `monedas`
--

INSERT INTO `monedas` (`Id_Moneda`, `Nombre_Moneda`, `Simbolo`) VALUES
(1, 'Peso mexicano', '$'),
(2, 'Dólar estadounidense', 'US$'),
(3, 'Euro', '€');

-- --------------------------------------------------------

--
-- Table structure for table `motivos_rechazo`
--

CREATE TABLE `motivos_rechazo` (
  `ID_MotivoRechazo` int(11) NOT NULL,
  `Descripcion` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `motivos_rechazo`
--

INSERT INTO `motivos_rechazo` (`ID_MotivoRechazo`, `Descripcion`) VALUES
(1, 'Pieza dañada'),
(2, 'Cantidad incorrecta'),
(3, 'Pieza equivocada'),
(4, 'Empaque dañado'),
(5, 'Fuera de especificación');

-- --------------------------------------------------------

--
-- Table structure for table `municipios`
--

CREATE TABLE `municipios` (
  `Id_municipio` int(11) NOT NULL,
  `id_Estado` int(11) DEFAULT NULL,
  `Nombre_municipio` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `municipios`
--

INSERT INTO `municipios` (`Id_municipio`, `id_Estado`, `Nombre_municipio`) VALUES
(1, 1, 'Monclova'),
(2, 1, 'Saltillo'),
(3, 1, 'Torreón'),
(4, 1, 'Frontera'),
(5, 1, 'Castaños'),
(6, 1, 'Ramos Arizpe'),
(7, 2, 'Monterrey'),
(8, 2, 'San Nicolás de los Garza'),
(9, 2, 'Guadalupe'),
(10, 2, 'Apodaca'),
(11, 2, 'San Pedro Garza García'),
(12, 3, 'Guadalajara'),
(13, 3, 'Zapopan'),
(14, 3, 'Tlaquepaque'),
(15, 4, 'Puebla'),
(16, 4, 'Tehuacán'),
(17, 4, 'San Martín Texmelucan'),
(18, 5, 'Tlaxcala'),
(19, 5, 'Apizaco'),
(20, 5, 'Chiautempan'),
(21, 6, 'León'),
(22, 6, 'Celaya'),
(23, 6, 'Irapuato'),
(24, 7, 'Toluca'),
(25, 7, 'Naucalpan de Juárez'),
(26, 7, 'Tlalnepantla de Baz'),
(27, 8, 'Iztapalapa'),
(28, 8, 'Benito Juárez'),
(29, 8, 'Azcapotzalco'),
(30, 9, 'Querétaro'),
(31, 9, 'San Juan del Río'),
(32, 10, 'Laredo'),
(33, 10, 'San Antonio');

-- --------------------------------------------------------

--
-- Table structure for table `ordenes_compra`
--

CREATE TABLE `ordenes_compra` (
  `ID_Orden` int(11) NOT NULL,
  `ID_Proveedor` int(11) DEFAULT NULL,
  `Fecha_Emision` date DEFAULT NULL,
  `ID_Moneda` int(11) DEFAULT NULL,
  `ID_Estatus` int(11) DEFAULT NULL,
  `Total_Orden` decimal(12,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ordenes_compra`
--

INSERT INTO `ordenes_compra` (`ID_Orden`, `ID_Proveedor`, `Fecha_Emision`, `ID_Moneda`, `ID_Estatus`, `Total_Orden`) VALUES
(1, 5, '2026-05-08', 2, 8, 11787.69),
(2, 2, '2026-10-17', 2, 8, 30258.86),
(3, 4, '2026-08-01', 3, 8, 56347.62),
(4, 10, '2026-03-28', 2, 8, 18654.66),
(5, 4, '2026-07-10', 1, 7, 49404.49),
(6, 4, '2026-03-24', 1, 8, 54012.02),
(7, 1, '2026-09-06', 2, 8, 29684.76),
(8, 2, '2026-11-04', 1, 4, 7878.26),
(9, 11, '2026-07-12', 1, 8, 25299.45),
(10, 5, '2026-09-03', 1, 4, 93431.99),
(11, 9, '2026-10-25', 1, 8, 26468.62),
(12, 12, '2026-06-02', 1, 8, 9750.70),
(13, 5, '2026-07-22', 1, 8, 20942.92),
(14, 1, '2026-10-20', 1, 4, 7577.32),
(15, 1, '2026-09-12', 3, 8, 30677.57),
(16, 7, '2026-09-22', 1, 8, 33271.48),
(17, 8, '2026-10-12', 1, 8, 10827.53),
(18, 12, '2026-05-22', 1, 8, 18045.17),
(19, 3, '2026-05-22', 2, 4, 16191.26),
(20, 9, '2026-04-21', 2, 8, 23813.02),
(21, 6, '2026-10-15', 2, 8, 7243.23),
(22, 11, '2026-09-08', 1, 8, 63280.67),
(23, 1, '2026-10-04', 1, 8, 30058.86),
(24, 7, '2026-04-17', 1, 7, 25578.04),
(25, 7, '2026-10-18', 1, 8, 37424.55);

-- --------------------------------------------------------

--
-- Table structure for table `ordenesservicio`
--

CREATE TABLE `ordenesservicio` (
  `IdOrdenServicio` int(11) NOT NULL,
  `IdEquipo` int(11) DEFAULT NULL,
  `IdTipoServicios` int(11) DEFAULT NULL,
  `Fecha_Recepcion` datetime DEFAULT NULL,
  `FechaEntrega_Estimada` datetime DEFAULT NULL,
  `IdEstatusServicio` int(11) DEFAULT NULL,
  `FallaReportada` varchar(255) DEFAULT NULL,
  `Costo_Mano_Obra` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ordenesservicio`
--

INSERT INTO `ordenesservicio` (`IdOrdenServicio`, `IdEquipo`, `IdTipoServicios`, `Fecha_Recepcion`, `FechaEntrega_Estimada`, `IdEstatusServicio`, `FallaReportada`, `Costo_Mano_Obra`) VALUES
(1, 4, 2, '2026-09-12 23:38:09', '2026-09-30 23:38:09', 6, 'Fuga de aire en el sistema neumático', 1790.09),
(2, 12, 6, '2026-06-21 21:55:09', '2026-07-06 21:55:09', 6, 'Sensor de paro no responde', 3398.07),
(3, 4, 5, '2026-08-26 18:42:09', '2026-09-10 18:42:09', 6, 'Sobrecalentamiento del motor', 3777.31),
(4, 18, 4, '2026-06-26 16:58:09', '2026-06-29 16:58:09', 2, 'Ruido anormal en el motor', 1507.20),
(5, 8, 6, '2026-08-26 16:38:09', '2026-09-12 16:38:09', 6, 'Fallo de sincronía en el cabezal', 4628.10),
(6, 31, 3, '2026-07-15 13:00:09', '2026-07-23 13:00:09', 7, 'Desajuste en la tensión del tejido', 2274.47),
(7, 38, 6, '2026-11-07 08:16:09', '2026-11-22 08:16:09', 6, 'Fuga de aire en el sistema neumático', 1287.33),
(8, 9, 6, '2026-09-28 17:01:09', '2026-10-17 17:01:09', 3, 'Salto de puntada', 1481.89),
(9, 31, 6, '2026-07-18 05:48:09', '2026-08-04 05:48:09', 5, 'No enciende / falla eléctrica', 390.67),
(10, 18, 4, '2026-06-06 00:35:09', '2026-06-10 00:35:09', 6, 'Desajuste en la tensión del tejido', 6249.68),
(11, 1, 6, '2026-08-06 23:21:09', '2026-08-13 23:21:09', 1, 'Ruido anormal en el motor', 3424.13),
(12, 37, 4, '2026-09-14 09:54:09', '2026-09-24 09:54:09', 6, 'No enciende / falla eléctrica', 6033.58),
(13, 16, 5, '2026-08-02 14:32:09', '2026-08-16 14:32:09', 2, 'Sensor de paro no responde', 2390.14),
(14, 5, 3, '2026-10-29 13:24:09', '2026-11-12 13:24:09', 3, 'Desajuste en la tensión del tejido', 532.20),
(15, 18, 2, '2026-08-28 09:06:09', '2026-09-11 09:06:09', 1, 'Rotura constante de hilo', 4898.88),
(16, 7, 2, '2026-08-25 02:28:09', '2026-08-29 02:28:09', 6, 'Rotura constante de hilo', 3000.52),
(17, 36, 2, '2026-08-29 03:27:09', '2026-09-18 03:27:09', 6, 'Sensor de paro no responde', 1392.93),
(18, 16, 6, '2026-07-11 14:28:09', '2026-07-28 14:28:09', 3, 'Vibración excesiva', 4142.51),
(19, 39, 6, '2026-05-28 21:43:09', '2026-06-05 21:43:09', 3, 'Salto de puntada', 2282.23),
(20, 36, 1, '2026-09-20 22:17:09', '2026-10-06 22:17:09', 2, 'Fallo de sincronía en el cabezal', 3046.50),
(21, 25, 1, '2026-09-07 19:42:09', '2026-09-23 19:42:09', 6, 'Vibración excesiva', 3297.29),
(22, 26, 3, '2026-09-29 20:12:09', '2026-10-14 20:12:09', 1, 'Ruido anormal en el motor', 414.87),
(23, 33, 2, '2026-08-03 02:02:09', '2026-08-16 02:02:09', 5, 'No enciende / falla eléctrica', 3319.04),
(24, 29, 3, '2026-07-13 13:23:09', '2026-07-17 13:23:09', 6, 'Fuga de aire en el sistema neumático', 624.80),
(25, 12, 2, '2026-07-25 02:37:09', '2026-08-09 02:37:09', 6, 'Sobrecalentamiento del motor', 529.53);

-- --------------------------------------------------------

--
-- Table structure for table `pagos_cliente`
--

CREATE TABLE `pagos_cliente` (
  `IdPago` int(11) NOT NULL,
  `IdFactura` int(11) DEFAULT NULL,
  `FechaPago` datetime DEFAULT NULL,
  `Monto_Pagado` decimal(12,2) DEFAULT NULL,
  `Id_MetodoPago` int(11) DEFAULT NULL,
  `Comprobante` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pagos_cliente`
--

INSERT INTO `pagos_cliente` (`IdPago`, `IdFactura`, `FechaPago`, `Monto_Pagado`, `Id_MetodoPago`, `Comprobante`) VALUES
(1, 1, '2026-10-08 22:43:09', 2016.08, 5, 'COMP-00001.pdf'),
(2, 2, '2026-10-12 02:40:09', 5642.24, 2, 'COMP-00002.pdf'),
(3, 3, '2026-01-27 05:22:09', 1758.56, 2, 'COMP-00003.pdf'),
(4, 4, '2026-02-28 05:43:09', 201.84, 3, 'COMP-00004.pdf'),
(5, 5, '2026-02-13 08:43:09', 1157.68, 5, 'COMP-00005.pdf'),
(6, 6, '2026-02-05 08:10:09', 7761.96, 4, 'COMP-00006.pdf'),
(7, 7, '2026-03-28 10:30:09', 800.40, 2, 'COMP-00007.pdf'),
(8, 8, '2026-03-17 00:22:09', 3998.52, 5, 'COMP-00008.pdf'),
(9, 9, '2026-04-21 11:55:09', 951.20, 5, 'COMP-00009.pdf'),
(10, 10, '2026-06-22 21:08:09', 375.84, 1, 'COMP-00010.pdf'),
(11, 11, '2026-03-11 02:42:09', 6628.24, 3, 'COMP-00011.pdf'),
(12, 12, '2026-10-03 03:14:09', 6491.36, 6, 'COMP-00012.pdf'),
(13, 13, '2026-01-07 04:42:09', 3580.92, 4, 'COMP-00013.pdf'),
(14, 14, '2026-09-12 00:38:09', 3727.08, 5, 'COMP-00014.pdf'),
(15, 16, '2026-10-10 04:52:09', 13162.52, 1, 'COMP-00016.pdf'),
(16, 18, '2026-07-03 15:51:09', 205.32, 3, 'COMP-00018.pdf'),
(17, 19, '2026-08-11 13:30:09', 1702.88, 2, 'COMP-00019.pdf'),
(18, 20, '2026-04-09 08:30:09', 588.12, 6, 'COMP-00020.pdf'),
(19, 21, '2026-03-18 18:02:09', 1040.52, 3, 'COMP-00021.pdf'),
(20, 22, '2026-02-18 02:44:09', 2035.80, 4, 'COMP-00022.pdf'),
(21, 23, '2026-10-12 15:24:09', 1078.92, 6, 'COMP-00023.pdf'),
(22, 24, '2026-04-11 04:54:09', 2748.04, 3, 'COMP-00024.pdf'),
(23, 25, '2026-05-02 09:36:09', 334.08, 4, 'COMP-00025.pdf'),
(24, 26, '2026-11-24 13:26:10', 1784.08, 1, 'SIM-PED-31'),
(25, 27, '2026-11-26 10:08:10', 728.84, 2, 'SIM-PED-32'),
(26, NULL, '2026-11-26 15:21:51', 253.24, 3, 'SIM-PED-33'),
(27, NULL, '2026-11-27 13:32:57', 264.84, 3, 'SIM-PED-34');

-- --------------------------------------------------------

--
-- Table structure for table `pagos_proveedor`
--

CREATE TABLE `pagos_proveedor` (
  `ID_Pago` int(11) NOT NULL,
  `ID_CuentaPagar` int(11) DEFAULT NULL,
  `Fecha_Pago` datetime DEFAULT NULL,
  `Monto_Pagado` decimal(12,2) DEFAULT NULL,
  `ID_MetodoPago` int(11) DEFAULT NULL,
  `Referencia_Pago` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pagos_proveedor`
--

INSERT INTO `pagos_proveedor` (`ID_Pago`, `ID_CuentaPagar`, `Fecha_Pago`, `Monto_Pagado`, `ID_MetodoPago`, `Referencia_Pago`) VALUES
(1, 1, '2026-06-11 00:56:09', 4222.68, 4, 'REF-693418'),
(2, 1, '2026-06-21 00:56:09', 7565.01, 2, 'REF-278240'),
(3, 2, '2026-11-12 16:51:09', 30258.86, 4, 'REF-211834'),
(4, 3, '2026-08-25 22:29:09', 8493.85, 4, 'REF-284171'),
(5, 3, '2026-08-08 22:29:09', 11824.21, 2, 'REF-924718'),
(6, 4, '2026-04-21 05:18:09', 18654.66, 1, 'REF-807617'),
(7, 5, '2026-03-25 23:43:09', 54012.02, 1, 'REF-925013'),
(8, 7, '2026-11-12 16:51:09', 7878.26, 6, 'REF-646781'),
(9, 8, '2026-07-23 20:50:09', 25299.45, 4, 'REF-427704'),
(10, 11, '2026-07-12 19:10:09', 3539.15, 1, 'REF-806707'),
(11, 11, '2026-06-08 19:10:09', 6211.55, 3, 'REF-564637'),
(12, 12, '2026-08-06 01:13:09', 10744.41, 5, 'REF-685864'),
(13, 12, '2026-09-14 01:13:09', 10198.51, 6, 'REF-945362'),
(14, 13, '2026-11-12 16:51:09', 3593.70, 5, 'REF-182467'),
(15, 13, '2026-11-12 16:51:09', 3983.62, 3, 'REF-882033'),
(16, 16, '2026-10-22 06:06:09', 4396.64, 3, 'REF-185461'),
(17, 18, '2026-05-30 05:55:09', 16191.26, 5, 'REF-398768'),
(18, 19, '2026-05-24 02:37:09', 23813.02, 2, 'REF-971415'),
(19, 20, '2026-11-12 16:51:09', 4592.10, 6, 'REF-738457'),
(20, 20, '2026-11-12 16:51:09', 2651.13, 4, 'REF-216587'),
(21, 21, '2026-09-30 07:44:09', 25087.65, 6, 'REF-208699'),
(22, 21, '2026-10-03 07:44:09', 38193.02, 5, 'REF-870899'),
(23, 22, '2026-11-12 16:51:09', 30058.86, 3, 'REF-386488'),
(24, 23, '2026-10-24 06:09:09', 16352.40, 3, 'REF-565504');

-- --------------------------------------------------------

--
-- Table structure for table `paises`
--

CREATE TABLE `paises` (
  `ID_Pais` int(11) NOT NULL,
  `Nombre_Pais` varchar(100) DEFAULT NULL,
  `Codigo_ISO` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `paises`
--

INSERT INTO `paises` (`ID_Pais`, `Nombre_Pais`, `Codigo_ISO`) VALUES
(1, 'México', 'MX'),
(2, 'Estados Unidos', 'US'),
(3, 'Alemania', 'DE'),
(4, 'Italia', 'IT'),
(5, 'China', 'CN'),
(6, 'Japón', 'JP'),
(7, 'España', 'ES');

-- --------------------------------------------------------

--
-- Table structure for table `paqueterias`
--

CREATE TABLE `paqueterias` (
  `IdPaqueteria` int(11) NOT NULL,
  `Nombre_Empresa` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `paqueterias`
--

INSERT INTO `paqueterias` (`IdPaqueteria`, `Nombre_Empresa`) VALUES
(1, 'Estafeta'),
(2, 'DHL Express'),
(3, 'FedEx'),
(4, 'Paquetexpress'),
(5, 'Redpack'),
(6, 'Tres Guerras');

-- --------------------------------------------------------

--
-- Table structure for table `pedidos`
--

CREATE TABLE `pedidos` (
  `id_pedido` int(11) NOT NULL,
  `id_usuario` int(11) NOT NULL,
  `idCliente` int(11) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `fecha` datetime DEFAULT current_timestamp(),
  `id_estatus_pedido` int(11) NOT NULL DEFAULT 1,
  `cantidad` int(11) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `creado_por` varchar(100) NOT NULL DEFAULT 'Sistema',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `modificado_por` varchar(100) DEFAULT NULL,
  `fecha_modificacion` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pedidos`
--

INSERT INTO `pedidos` (`id_pedido`, `id_usuario`, `idCliente`, `total`, `fecha`, `id_estatus_pedido`, `cantidad`, `subtotal`, `creado_por`, `fecha_creacion`, `modificado_por`, `fecha_modificacion`) VALUES
(1, 4, 2, 2016.08, '2026-10-02 22:43:09', 3, 12, 1738.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(2, 1, 1, 5642.24, '2026-10-05 02:40:09', 4, 16, 4864.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(3, 4, 2, 1758.56, '2026-01-22 05:22:09', 4, 4, 1516.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(4, 1, 1, 201.84, '2026-02-20 05:43:09', 4, 6, 174.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(5, 1, 1, 1157.68, '2026-02-02 08:43:09', 4, 2, 998.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(6, 4, 2, 8336.92, '2026-01-20 08:10:09', 2, 13, 7187.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(7, 1, 1, 800.40, '2026-03-19 10:30:09', 4, 10, 690.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(8, 1, 1, 3683.00, '2025-12-31 03:36:09', 5, 5, 3175.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(9, 1, 1, 3998.52, '2026-03-01 00:22:09', 3, 13, 3447.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(10, 1, 1, 951.20, '2026-04-05 11:55:09', 2, 10, 820.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(11, 4, 2, 375.84, '2026-06-20 21:08:09', 4, 6, 324.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(12, 4, 2, 6628.24, '2026-02-19 02:42:09', 4, 6, 5714.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(13, 4, 2, 6491.36, '2026-09-16 03:14:09', 2, 4, 5596.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(14, 1, 1, 3580.92, '2025-12-29 04:42:09', 4, 3, 3087.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(15, 4, 2, 3727.08, '2026-09-02 00:38:09', 4, 17, 3213.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(16, 4, 2, 2338.56, '2026-06-16 18:38:09', 4, 14, 2016.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(17, 4, 2, 13162.52, '2026-10-02 04:52:09', 3, 13, 11347.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(18, 4, 2, 4865.04, '2026-05-25 18:21:09', 1, 6, 4194.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(19, 1, 1, 2009.12, '2026-03-11 20:39:09', 4, 8, 1732.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(20, 4, 2, 205.32, '2026-06-16 15:51:09', 2, 3, 177.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(21, 4, 2, 1702.88, '2026-08-05 13:30:09', 2, 12, 1468.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(22, 1, 1, 784.16, '2026-09-01 01:31:09', 5, 4, 676.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(23, 1, 1, 588.12, '2026-03-28 08:30:09', 2, 3, 507.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(24, 1, 1, 1040.52, '2026-02-26 18:02:09', 2, 3, 897.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(25, 4, 2, 1915.16, '2026-04-12 18:16:09', 5, 9, 1651.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(26, 4, 2, 5795.36, '2026-10-02 22:44:09', 1, 4, 4996.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(27, 4, 2, 2035.80, '2026-02-18 02:44:09', 4, 15, 1755.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(28, 1, 1, 1158.84, '2026-10-05 15:24:09', 2, 1, 999.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(29, 4, 2, 2748.04, '2026-04-10 04:54:09', 3, 11, 2369.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(30, 4, 2, 334.08, '2026-05-01 09:36:09', 3, 2, 288.00, 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(31, 1, 1, 1784.08, '2026-11-24 13:26:10', 2, 2, 1538.00, 'christian alonso segovia ambriz', '2026-11-24 13:26:10', NULL, NULL),
(32, 1, 1, 728.84, '2026-11-26 10:08:10', 2, 1, 499.00, 'christian alonso segovia ambriz', '2026-11-26 10:08:10', NULL, NULL),
(33, 10, 22, 253.24, '2026-11-26 15:21:51', 2, 1, 89.00, 'Katia lizbeth', '2026-11-26 15:21:51', NULL, NULL),
(34, 1, 1, 264.84, '2026-11-27 13:32:57', 2, 1, 99.00, 'christian alonso segovia ambriz', '2026-11-27 13:32:57', NULL, NULL);

--
-- Triggers `pedidos`
--
DELIMITER $$
CREATE TRIGGER `trg_pedidos_audit_bu` BEFORE UPDATE ON `pedidos` FOR EACH ROW BEGIN
    SET NEW.creado_por = OLD.creado_por;
    SET NEW.fecha_creacion = OLD.fecha_creacion;
    SET NEW.fecha_modificacion = CURRENT_TIMESTAMP;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `productos`
--

CREATE TABLE `productos` (
  `id_producto` int(11) NOT NULL,
  `sku` varchar(50) DEFAULT NULL,
  `nombre` varchar(150) NOT NULL,
  `precio` decimal(10,2) NOT NULL,
  `categoria` varchar(50) NOT NULL,
  `descripcion` text NOT NULL,
  `imagen` varchar(100) NOT NULL,
  `creado_por` varchar(100) NOT NULL DEFAULT 'Sistema',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `modificado_por` varchar(100) DEFAULT NULL,
  `fecha_modificacion` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `productos`
--

INSERT INTO `productos` (`id_producto`, `sku`, `nombre`, `precio`, `categoria`, `descripcion`, `imagen`, `creado_por`, `fecha_creacion`, `modificado_por`, `fecha_modificacion`) VALUES
(1, 'AP30E', 'Dosificador de silicon líquido para hilo (Marca: LUNA INDUSTRIAL)', 99.00, 'Refacciones máquinas de coser industriales', 'Dosificador de silicon líquido para hilo, con base imantada para colocar en cualquier modelo y marca de máquinas de coser industriales, rectas, over y collarete. (no incluye silicon)', 'dosificador.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(2, 'UMD-EA1506', 'Gauge de costura y regla calibre (Marca: LUNA INDUSTRIAL)', 89.00, 'Refacciones máquinas de coser industriales', 'Kit de gauge de costura y calibre /regla de costura. UMD: medida de 1/16\" A 1\" (metal). EA-1506: regla/calibre de 10 cm (metal).', 'regla_gauge.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(3, 'AP11E', 'Aparato tensor de elástico (Marca: LUNA INDUSTRIAL)', 39.00, 'Refacciones máquinas de coser industriales', 'Accesorio para tensar elástico, se coloca en la tabla para orientar la posición y tensarlo con 2 tornillos. Para máquina recta, over o collarete.', 'tensor.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(4, '2T-TOWA', 'Carretes De Metal Para Máquina Recta (Marca: TOWA)', 29.00, 'Refacciones máquinas de coser industriales', 'Paquete de 10 carretes metálicos original (Towa Japonesa) para bobinas de máquinas de coser rectas industriales Brother.', 'carretes.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(5, '329-H', 'Cangrejo Para Máquina De Coser Recta Industrial', 19.00, 'Refacciones máquinas de coser industriales', 'Cangrejo de acero reforzado de alta resistencia para costura recta.', 'cangrejo-hirose.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(6, '71400002', 'Aceitera Accesorios (Marca: TAJIMA)', 129.00, 'Aceites y lubricantes', 'Aceitera accesorios original Tajima.', 'aceitera.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(7, '75010102', 'Aceite Tajima 1 Litro', 119.00, 'Aceites y lubricantes', 'Aceite especial para bordadoras Tajima. Presentación de 1 litro.', 'aceite_tajima.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(8, 'ALB-3014', 'Aceite Zoom Spout Lubricante (Marca: ALBACHEM)', 299.00, 'Aceites y lubricantes', 'Aceite mineral transparente. No mancha ni deja residuos. Boquilla telescópica patentada que penetra en partes mecánicas.', 'aceite_zoom.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(9, 'CD-20L', 'Aceite Para Máquinas Casa Díaz 20 Litros', 169.00, 'Aceites y lubricantes', 'Aceite base parafínica de alta calidad para mejor estabilidad ante altas temperaturas por trabajo continuo. Transparente y brillante.', 'aceite_cd20.jpg', 'Sistema', '2026-11-23 14:52:10', 'Admin Principal', '2026-11-26 14:13:31'),
(10, 'CD-4L', 'Aceite Para Máquinas Casa Díaz 4 Litros', 299.00, 'Aceites y lubricantes', 'Aceite base parafínica de alta calidad. Presentación de 1 Galón (4 Litros). Transparente y brillante.', 'aceite_cd4.jpg', 'Sistema', '2026-11-23 14:52:10', 'Admin Principal', '2026-11-26 14:17:07'),
(11, 'TUK-100520', 'Cinta Masking Tape Rojo 10 Pack 6mmx50m', 59.00, 'Cintas Adhesivas', 'Cinta de papel crepado con adhesivo de hule-resina de alta adhesión. Color Rojo. 1 paquete con 10 unidades.', 'masking_rojo.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(12, 'TUK-101102', 'Cinta Masking Tape 18 Pack 12mmx50m', 59.00, 'Cintas Adhesivas', 'Cinta de uso general papelero y ferretero de alta adhesión y fuerza de retención. 18 unidades.', 'masking_12mm.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(13, 'TUK-231235', 'Cinta De Empaque Transparente 6 Pack 72mmx150m', 79.00, 'Cintas Adhesivas', 'Cinta de empaque de polipropileno muy resistente a la tensión. Para cerrado de cajas de cartón. 6 unidades.', 'cinta_empaque.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(14, 'TUK-101035', 'Cinta Masking Tape 48mmx50m', 79.00, 'Cintas Adhesivas', 'Cinta masking tape de uso general 48mm x 50m. Alta fuerza de retención.', 'masking_48mm.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(15, 'TUK-101166', 'Cinta Masking Tape 10 Pack 6mmx50m', 49.00, 'Cintas Adhesivas', 'Cinta masking tape uso general 6mm x 50m. 1 paquete con 10 unidades.', 'masking_6mm.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(16, 'K-DS-1', 'Guía Láser Forma De Cruz (Marca: KEQIDS)', 699.00, 'Lámparas LED y punteros láser', 'Láser de alineación en forma de cruz. Para luz monofásica o trifásica. Incrementa la calidad en la costura o bordado.', 'laser_cruz.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(17, 'K-DS-1-PT', 'Guía Láser Forma De Punto (Marca: KEQIDS)', 499.00, 'Lámparas LED y punteros láser', 'Láser de alineación en forma de punto. Su precisión incrementa la calidad en los procesos textiles.', 'laser_punto.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(18, 'K-DS-1-LN', 'Guía Láser Forma De Línea (Marca: KEQIDS)', 999.00, 'Lámparas LED y punteros láser', 'Láser de alineación en forma de línea. Ideal para alinear cortes y costuras rectas.', 'laser_linea.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(19, 'K-DS-10DC', 'Lámpara de Led c/brazo móvil (Marca: KEQIDS)', 1499.00, 'Lámparas LED y punteros láser', 'Ahorra hasta un 90% de consumo. Más de 60,000 horas, no emite calor. Base magnética.', 'lampara_led1.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(20, 'K-DS-10-OH', 'Lámpara de Led c/brazo móvil Modelo OH', 1399.00, 'Lámparas LED y punteros láser', 'Alta durabilidad, base magnética, encendido instantáneo a su máxima potencia.', 'lampara_led2.jpg', 'Sistema', '2026-11-23 14:52:10', NULL, NULL),
(21, 'BCI-601', 'Bobina Para Máquinas De Coser Recta Industrial', 79.00, 'Refacciones máquinas de coser industriales', 'Bobina Towa original, para máquinas de coser rectas industriales.', 'producto-8078a043d0faa95f4919712ee735fd38.jpg', 'Admin Principal', '2026-11-26 13:35:19', 'Admin Principal', '2026-11-26 13:55:52');

--
-- Triggers `productos`
--
DELIMITER $$
CREATE TRIGGER `trg_productos_audit_bu` BEFORE UPDATE ON `productos` FOR EACH ROW BEGIN
    SET NEW.creado_por = OLD.creado_por;
    SET NEW.fecha_creacion = OLD.fecha_creacion;
    SET NEW.fecha_modificacion = CURRENT_TIMESTAMP;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `proveedores`
--

CREATE TABLE `proveedores` (
  `ID_Proveedor` int(11) NOT NULL,
  `Razon_Social` varchar(150) DEFAULT NULL,
  `RFC` varchar(20) DEFAULT NULL,
  `ID_Condicion` int(11) DEFAULT NULL,
  `ID_Estatus` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `proveedores`
--

INSERT INTO `proveedores` (`ID_Proveedor`, `Razon_Social`, `RFC`, `ID_Condicion`, `ID_Estatus`) VALUES
(1, 'Refacciones Casares S. de R.L. de C.V.', 'PXN1112015E7', 4, 2),
(2, 'Comercializadora del Río S.A. de C.V.', 'MRW280611VIW', 3, 1),
(3, 'Distribuidora Godínez S. de R.L. de C.V.', 'RVZ781213FTZ', 2, 1),
(4, 'Maquinaria y Repuestos Moreno S.A. de C.V.', 'MXB2009024HQ', 3, 2),
(5, 'Maquinaria y Repuestos Pulido S. de R.L. de C.V.', 'OCK1305310IJ', 5, 1),
(6, 'Comercializadora Velásquez S. de R.L. de C.V.', 'SMW6904159SY', 4, 1),
(7, 'Maquinaria y Repuestos Perales S. de R.L. de C.V.', 'DMA500407TKC', 2, 1),
(8, 'Suministros Industriales Meléndez S. de R.L. de C.V.', 'ZTO3404032KU', 4, 1),
(9, 'Comercializadora Nájera S.A. de C.V.', 'NDH221109V28', 5, 2),
(10, 'Importadora Pulido S.A. de C.V.', 'MQC910103S6X', 4, 1),
(11, 'Suministros Industriales Ortiz S. de R.L. de C.V.', 'XKH53020294U', 3, 1),
(12, 'Comercializadora Merino S. de R.L. de C.V.', 'FCQ1611255LY', 4, 2);

-- --------------------------------------------------------

--
-- Table structure for table `puestos`
--

CREATE TABLE `puestos` (
  `IdPuesto` int(11) NOT NULL,
  `IdDepartamento` int(11) DEFAULT NULL,
  `NombrePuesto` varchar(100) DEFAULT NULL,
  `SalarioBase` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `puestos`
--

INSERT INTO `puestos` (`IdPuesto`, `IdDepartamento`, `NombrePuesto`, `SalarioBase`) VALUES
(1, 1, 'Gerente de ventas', 28000.00),
(2, 1, 'Ejecutivo de ventas', 14000.00),
(3, 1, 'Asesor de refacciones', 11000.00),
(4, 2, 'Jefe de compras', 25000.00),
(5, 2, 'Comprador', 15000.00),
(6, 3, 'Jefe de almacén', 18000.00),
(7, 3, 'Almacenista', 10000.00),
(8, 3, 'Montacarguista', 11000.00),
(9, 4, 'Supervisor de servicio', 24000.00),
(10, 4, 'Técnico mecánico', 16000.00),
(11, 4, 'Técnico electricista', 16500.00),
(12, 4, 'Técnico de telares', 17000.00),
(13, 5, 'Director general', 60000.00),
(14, 5, 'Asistente administrativo', 9500.00),
(15, 6, 'Coordinador de logística', 17000.00),
(16, 6, 'Chofer repartidor', 10500.00),
(17, 7, 'Contador general', 26000.00),
(18, 7, 'Auxiliar contable', 11500.00);

-- --------------------------------------------------------

--
-- Table structure for table `recepciones_mercancia`
--

CREATE TABLE `recepciones_mercancia` (
  `ID_Recepcion` int(11) NOT NULL,
  `ID_Orden` int(11) DEFAULT NULL,
  `Fecha_Recepcion` datetime DEFAULT NULL,
  `ID_Almacen` int(11) DEFAULT NULL,
  `Numero_Remision_Proveedor` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `recepciones_mercancia`
--

INSERT INTO `recepciones_mercancia` (`ID_Recepcion`, `ID_Orden`, `Fecha_Recepcion`, `ID_Almacen`, `Numero_Remision_Proveedor`) VALUES
(1, 1, '2026-06-02 00:56:09', 1, 'REM-68153'),
(2, 2, '2026-10-29 20:56:09', 5, 'REM-30706'),
(3, 3, '2026-08-13 22:29:09', 2, 'REM-89569'),
(4, 4, '2026-04-12 05:18:09', 5, 'REM-57942'),
(5, 6, '2026-04-03 23:43:09', 3, 'REM-23022'),
(6, 7, '2026-09-28 12:01:09', 1, 'REM-46342'),
(7, 9, '2026-08-03 20:50:09', 5, 'REM-48652'),
(8, 11, '2026-11-12 16:51:09', 3, 'REM-25058'),
(9, 12, '2026-06-05 19:10:09', 1, 'REM-79531'),
(10, 13, '2026-08-13 01:13:09', 1, 'REM-11007'),
(11, 15, '2026-10-05 06:02:09', 2, 'REM-40968'),
(12, 16, '2026-10-06 20:20:09', 3, 'REM-20057'),
(13, 17, '2026-10-25 06:06:09', 5, 'REM-16863'),
(14, 18, '2026-06-05 11:53:09', 3, 'REM-33627'),
(15, 20, '2026-04-28 02:37:09', 3, 'REM-16839'),
(16, 21, '2026-11-07 08:59:09', 3, 'REM-29142'),
(17, 22, '2026-09-16 07:44:09', 1, 'REM-78614'),
(18, 23, '2026-10-13 15:29:09', 1, 'REM-51365'),
(19, 25, '2026-11-10 06:09:09', 4, 'REM-57619');

-- --------------------------------------------------------

--
-- Table structure for table `refaccionesusadas_servicio`
--

CREATE TABLE `refaccionesusadas_servicio` (
  `IdUsoRefaccion` int(11) NOT NULL,
  `IdOrdenServicio` int(11) DEFAULT NULL,
  `IdPieza` int(11) DEFAULT NULL,
  `Cantidad` int(11) DEFAULT NULL,
  `subtotal` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `refaccionesusadas_servicio`
--

INSERT INTO `refaccionesusadas_servicio` (`IdUsoRefaccion`, `IdOrdenServicio`, `IdPieza`, `Cantidad`, `subtotal`) VALUES
(1, 1, 19, 2, 2998.00),
(2, 1, 11, 3, 177.00),
(3, 1, 20, 2, 2798.00),
(4, 2, 13, 3, 237.00),
(5, 2, 17, 4, 1996.00),
(6, 3, 13, 2, 158.00),
(7, 5, 7, 3, 357.00),
(8, 5, 13, 3, 237.00),
(9, 5, 8, 4, 1196.00),
(10, 7, 8, 2, 598.00),
(11, 7, 13, 4, 316.00),
(12, 8, 2, 1, 89.00),
(13, 8, 17, 1, 499.00),
(14, 8, 20, 1, 1399.00),
(15, 9, 14, 3, 237.00),
(16, 9, 1, 3, 297.00),
(17, 9, 19, 1, 1499.00),
(18, 10, 19, 2, 2998.00),
(19, 10, 8, 3, 897.00),
(20, 12, 9, 2, 338.00),
(21, 12, 18, 3, 2997.00),
(22, 12, 2, 1, 89.00),
(23, 14, 15, 2, 98.00),
(24, 14, 16, 3, 2097.00),
(25, 16, 18, 1, 999.00),
(26, 16, 17, 1, 499.00),
(27, 16, 14, 1, 79.00),
(28, 17, 6, 3, 387.00),
(29, 17, 5, 3, 57.00),
(30, 18, 4, 3, 87.00),
(31, 18, 5, 1, 19.00),
(32, 19, 11, 4, 236.00),
(33, 19, 10, 2, 598.00),
(34, 21, 18, 4, 3996.00),
(35, 21, 17, 1, 499.00),
(36, 23, 14, 1, 79.00),
(37, 23, 3, 2, 78.00),
(38, 24, 4, 1, 29.00),
(39, 24, 1, 2, 198.00),
(40, 24, 11, 2, 118.00),
(41, 25, 7, 4, 476.00),
(42, 25, 15, 1, 49.00),
(43, 25, 14, 2, 158.00);

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id_rol` int(11) NOT NULL,
  `rol` varchar(50) DEFAULT NULL,
  `Descripcion` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id_rol`, `rol`, `Descripcion`) VALUES
(1, 'Admin', 'Acceso total: agrega, edita y elimina productos y usuarios'),
(2, 'Cliente', 'Inicia sesión y compra refacciones en la tienda en línea');

-- --------------------------------------------------------

--
-- Table structure for table `tecnicosasignados`
--

CREATE TABLE `tecnicosasignados` (
  `IdAsignacion` int(11) NOT NULL,
  `IdOrdenServicio` int(11) DEFAULT NULL,
  `IdEmpleado` int(11) DEFAULT NULL,
  `FechaAsignacion` datetime DEFAULT NULL,
  `HorasTrabajadas` decimal(5,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tecnicosasignados`
--

INSERT INTO `tecnicosasignados` (`IdAsignacion`, `IdOrdenServicio`, `IdEmpleado`, `FechaAsignacion`, `HorasTrabajadas`) VALUES
(1, 1, 14, '2026-09-13 04:38:09', 12.72),
(2, 2, 13, '2026-06-23 09:55:09', 15.68),
(3, 2, 3, '2026-06-22 13:55:09', 19.47),
(4, 3, 1, '2026-08-28 00:42:09', 26.22),
(5, 3, 10, '2026-08-27 01:42:09', 34.04),
(6, 4, 5, '2026-06-27 15:58:09', 9.15),
(7, 5, 12, '2026-08-27 17:38:09', 13.03),
(8, 5, 10, '2026-08-28 01:38:09', 21.00),
(9, 6, 1, '2026-07-16 00:00:09', 0.00),
(10, 7, 3, '2026-11-09 03:16:09', 38.69),
(11, 7, 5, '2026-11-08 15:16:09', 29.84),
(12, 8, 13, '2026-09-29 04:01:09', 3.65),
(13, 8, 1, '2026-09-30 03:01:09', 1.36),
(14, 9, 13, '2026-07-19 16:48:09', 36.80),
(15, 9, 7, '2026-07-18 19:48:09', 6.81),
(16, 10, 2, '2026-06-07 02:35:09', 4.65),
(17, 11, 10, '2026-08-08 10:21:09', 0.00),
(18, 11, 7, '2026-08-07 03:21:09', 0.00),
(19, 12, 13, '2026-09-16 08:54:09', 30.34),
(20, 13, 7, '2026-08-03 14:32:09', 20.53),
(21, 14, 14, '2026-10-31 09:24:09', 27.51),
(22, 14, 13, '2026-10-31 06:24:09', 15.82),
(23, 15, 10, '2026-08-28 16:06:09', 0.00),
(24, 15, 7, '2026-08-28 11:06:09', 0.00),
(25, 16, 12, '2026-08-26 00:28:09', 24.28),
(26, 16, 7, '2026-08-25 04:28:09', 34.69),
(27, 17, 5, '2026-08-30 08:27:09', 3.47),
(28, 17, 13, '2026-08-30 00:27:09', 11.76),
(29, 18, 10, '2026-07-12 13:28:09', 32.36),
(30, 18, 14, '2026-07-12 19:28:09', 18.17),
(31, 19, 14, '2026-05-30 00:43:09', 32.84),
(32, 19, 3, '2026-05-30 11:43:09', 15.24),
(33, 20, 7, '2026-09-21 08:17:09', 27.25),
(34, 20, 14, '2026-09-21 15:17:09', 25.70),
(35, 21, 12, '2026-09-08 12:42:09', 5.27),
(36, 21, 7, '2026-09-08 19:42:09', 26.65),
(37, 22, 1, '2026-10-01 02:12:09', 0.00),
(38, 22, 12, '2026-09-30 21:12:09', 0.00),
(39, 23, 3, '2026-08-03 17:02:09', 18.76),
(40, 23, 10, '2026-08-04 02:02:09', 21.32),
(41, 24, 12, '2026-07-15 02:23:09', 7.25),
(42, 25, 3, '2026-07-25 08:37:09', 30.34);

-- --------------------------------------------------------

--
-- Table structure for table `tipos_cambio`
--

CREATE TABLE `tipos_cambio` (
  `Id_TipoCambio` int(11) NOT NULL,
  `Id_Moneda` int(11) DEFAULT NULL,
  `Valor_Cambio` decimal(10,4) DEFAULT NULL,
  `Fecha_Cambio` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tipos_cambio`
--

INSERT INTO `tipos_cambio` (`Id_TipoCambio`, `Id_Moneda`, `Valor_Cambio`, `Fecha_Cambio`) VALUES
(1, 1, 1.0000, '2026-11-12'),
(2, 1, 1.0000, '2026-11-05'),
(3, 1, 1.0000, '2026-10-29'),
(4, 1, 1.0000, '2026-10-22'),
(5, 1, 1.0000, '2026-10-15'),
(6, 1, 1.0000, '2026-10-08'),
(7, 1, 1.0000, '2026-10-01'),
(8, 1, 1.0000, '2026-09-24'),
(9, 2, 19.1348, '2026-11-12'),
(10, 2, 18.1613, '2026-11-05'),
(11, 2, 19.2678, '2026-10-29'),
(12, 2, 19.9283, '2026-10-22'),
(13, 2, 17.5195, '2026-10-15'),
(14, 2, 19.9175, '2026-10-08'),
(15, 2, 19.5944, '2026-10-01'),
(16, 2, 18.5208, '2026-09-24'),
(17, 3, 20.0442, '2026-11-12'),
(18, 3, 22.8502, '2026-11-05'),
(19, 3, 20.6781, '2026-10-29'),
(20, 3, 19.8246, '2026-10-22'),
(21, 3, 19.8385, '2026-10-15'),
(22, 3, 22.4662, '2026-10-08'),
(23, 3, 21.6130, '2026-10-01'),
(24, 3, 22.3249, '2026-09-24');

-- --------------------------------------------------------

--
-- Table structure for table `tipos_cliente`
--

CREATE TABLE `tipos_cliente` (
  `idTipoCliente` int(11) NOT NULL,
  `Descripcion` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tipos_cliente`
--

INSERT INTO `tipos_cliente` (`idTipoCliente`, `Descripcion`) VALUES
(1, 'Maquilador'),
(2, 'Taller de confección'),
(3, 'Fábrica textil'),
(4, 'Distribuidor'),
(5, 'Particular');

-- --------------------------------------------------------

--
-- Table structure for table `tipos_maquinas`
--

CREATE TABLE `tipos_maquinas` (
  `Id_TipoMaquina` int(11) NOT NULL,
  `Descripcion` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tipos_maquinas`
--

INSERT INTO `tipos_maquinas` (`Id_TipoMaquina`, `Descripcion`) VALUES
(1, 'Telar de pinzas'),
(2, 'Telar de aire'),
(3, 'Telar de proyectil'),
(4, 'Tejedora circular'),
(5, 'Urdidora'),
(6, 'Máquina de coser industrial'),
(7, 'Overlock'),
(8, 'Bordadora'),
(9, 'Tricotosa');

-- --------------------------------------------------------

--
-- Table structure for table `tipos_movimiento_inventario`
--

CREATE TABLE `tipos_movimiento_inventario` (
  `Id_TipoMovimiento` int(11) NOT NULL,
  `Descripcion` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tipos_movimiento_inventario`
--

INSERT INTO `tipos_movimiento_inventario` (`Id_TipoMovimiento`, `Descripcion`) VALUES
(1, 'Entrada por compra'),
(2, 'Salida por venta'),
(3, 'Salida por servicio técnico'),
(4, 'Ajuste de inventario'),
(5, 'Devolución de cliente'),
(6, 'Merma');

-- --------------------------------------------------------

--
-- Table structure for table `tiposservicio_tecnico`
--

CREATE TABLE `tiposservicio_tecnico` (
  `IdTipoServicios` int(11) NOT NULL,
  `Descripcion` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `tiposservicio_tecnico`
--

INSERT INTO `tiposservicio_tecnico` (`IdTipoServicios`, `Descripcion`) VALUES
(1, 'Mantenimiento preventivo'),
(2, 'Reparación correctiva'),
(3, 'Instalación y puesta en marcha'),
(4, 'Calibración'),
(5, 'Diagnóstico'),
(6, 'Capacitación de operadores');

-- --------------------------------------------------------

--
-- Table structure for table `turnos`
--

CREATE TABLE `turnos` (
  `IdTurno` int(11) NOT NULL,
  `Descripcion` varchar(50) DEFAULT NULL,
  `Hora_Entrada` time DEFAULT NULL,
  `Hora_Salida` time DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `turnos`
--

INSERT INTO `turnos` (`IdTurno`, `Descripcion`, `Hora_Entrada`, `Hora_Salida`) VALUES
(1, 'Matutino', '07:00:00', '15:00:00'),
(2, 'Vespertino', '15:00:00', '23:00:00'),
(3, 'Mixto', '09:00:00', '18:00:00'),
(4, 'Nocturno', '23:00:00', '07:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `usuarios`
--

CREATE TABLE `usuarios` (
  `id_usuario` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `correo` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `id_rol` int(11) NOT NULL DEFAULT 2,
  `idCliente` int(11) DEFAULT NULL,
  `creado_por` varchar(100) NOT NULL DEFAULT 'Sistema',
  `fecha_creacion` datetime NOT NULL DEFAULT current_timestamp(),
  `modificado_por` varchar(100) DEFAULT NULL,
  `fecha_modificacion` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `usuarios`
--

INSERT INTO `usuarios` (`id_usuario`, `nombre`, `correo`, `password`, `id_rol`, `idCliente`, `creado_por`, `fecha_creacion`, `modificado_por`, `fecha_modificacion`) VALUES
(1, 'christian alonso segovia ambriz', 'MAAURI666@gmail.com', '$2y$10$1/wgcG5LrdzTXy7zUd4fJuLFXvptHdaE9XNfb9esN20Lb3Zw2bhbW', 2, 1, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(4, 'Hector Saucedo Chaves ', 'Hector54@gmail.com', '$2y$10$Qow1wwJcbFL37MbwKxDTf.3O0iYyzjGWj91KbMDYcTKDmFX7Srs3G', 2, 2, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(5, 'Jose arnulfo', 'arnulf67@gmail.com', '$2y$10$ivNl0PApC.S7BYev7ZsWqe2G4/OHbBORe9MSlIYGQHyutMgW.ahjm', 2, 3, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(6, 'juan perez', 'juan87per@gmail.com', '$2y$10$.zFfBKeHi1.LygNjTYjYeOL6/8FCGwqK5oScSnGwR2NN1O8fLM9OS', 2, 3, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(7, 'Admin Principal', 'admin@textilnet.com', '$2y$10$f4dqtHTPpJTknCQ4psG2AOYYB9d0WkC4lFwW45CuPOudni0MW0gdy', 1, NULL, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(8, 'Admin2', 'soporte@textilnet.com', '$2y$10$fc0XZ.9La7NGzvXYlOyTFeY6UIL432IT.iQ66wU1axZ9IEC7akwRK', 1, NULL, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(9, 'Ketzy madai castellanos linares', 'KetzyMadai24@gmail.com', '$2y$10$aYieJTTm5p/PInMBSbqREOOOLncOBOr0cETeIy9Kvze.7lEefOsXa', 2, 21, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(10, 'Katia lizbeth', 'katy123genial@gmail.com', '$2y$10$S./M3QBrMTUy9DwwmMY28.WBaCOoOGTKyAxJkRspRoHSr7aFctpn.', 2, 22, 'Sistema', '2026-11-23 14:52:10', NULL, '2026-11-23 15:33:37'),
(11, 'Juan Perez', 'juanP@gmail.com', '$2y$10$zIAXAWb2H2PxY93UVNQM7eQE9EPDyrUq8akZ59arDpTB0BwGaVxja', 2, 23, 'Juan Perez', '2026-11-26 18:24:12', NULL, NULL);

--
-- Triggers `usuarios`
--
DELIMITER $$
CREATE TRIGGER `trg_usuarios_audit_bu` BEFORE UPDATE ON `usuarios` FOR EACH ROW BEGIN
    SET NEW.creado_por = OLD.creado_por;
    SET NEW.fecha_creacion = OLD.fecha_creacion;
    SET NEW.fecha_modificacion = CURRENT_TIMESTAMP;
END
$$
DELIMITER ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `almacenes`
--
ALTER TABLE `almacenes`
  ADD PRIMARY KEY (`Id_Almacen`),
  ADD KEY `Id_Municipio` (`Id_Municipio`);

--
-- Indexes for table `bitacora_acceso`
--
ALTER TABLE `bitacora_acceso`
  ADD PRIMARY KEY (`id_bitacora`),
  ADD KEY `fk_bitacora_usuario` (`id_usuario`);

--
-- Indexes for table `clientes`
--
ALTER TABLE `clientes`
  ADD PRIMARY KEY (`idCliente`),
  ADD UNIQUE KEY `uk_clientes_rfc` (`RFC`),
  ADD KEY `IdTipoCliente` (`IdTipoCliente`),
  ADD KEY `fk_clientes_estatus` (`IdEstatus`);

--
-- Indexes for table `colonias`
--
ALTER TABLE `colonias`
  ADD PRIMARY KEY (`Id_Colonia`),
  ADD KEY `Id_Municipio` (`Id_Municipio`);

--
-- Indexes for table `compatibilidad_pieza_modelo`
--
ALTER TABLE `compatibilidad_pieza_modelo`
  ADD PRIMARY KEY (`Id_Pieza`,`Id_ModeloMaquina`),
  ADD KEY `Id_ModeloMaquina` (`Id_ModeloMaquina`);

--
-- Indexes for table `condiciones_pago`
--
ALTER TABLE `condiciones_pago`
  ADD PRIMARY KEY (`ID_Condicion`);

--
-- Indexes for table `cuentas_por_pagar`
--
ALTER TABLE `cuentas_por_pagar`
  ADD PRIMARY KEY (`ID_CuentaPagar`),
  ADD KEY `ID_Proveedor` (`ID_Proveedor`),
  ADD KEY `ID_Orden` (`ID_Orden`),
  ADD KEY `fk_cxp_estatus` (`ID_Estatus`);

--
-- Indexes for table `departamentos`
--
ALTER TABLE `departamentos`
  ADD PRIMARY KEY (`IdDepartamento`);

--
-- Indexes for table `detalle_orden_compra`
--
ALTER TABLE `detalle_orden_compra`
  ADD PRIMARY KEY (`ID_Orden`,`ID_Pieza`),
  ADD KEY `ID_Pieza` (`ID_Pieza`);

--
-- Indexes for table `detalle_pedidos`
--
ALTER TABLE `detalle_pedidos`
  ADD PRIMARY KEY (`id_detalle`),
  ADD KEY `id_pedido` (`id_pedido`),
  ADD KEY `id_producto` (`id_producto`);

--
-- Indexes for table `detalle_recepcion`
--
ALTER TABLE `detalle_recepcion`
  ADD PRIMARY KEY (`ID_Recepcion`,`ID_Pieza`),
  ADD KEY `ID_Pieza` (`ID_Pieza`),
  ADD KEY `ID_MotivoRechazo` (`ID_MotivoRechazo`);

--
-- Indexes for table `direcciones_envio`
--
ALTER TABLE `direcciones_envio`
  ADD PRIMARY KEY (`IdDirecciones_Envio`),
  ADD UNIQUE KEY `uk_direnv_cliente` (`IdDirecciones_Envio`,`IdCliente`),
  ADD KEY `IdCliente` (`IdCliente`),
  ADD KEY `IdColonia` (`IdColonia`);

--
-- Indexes for table `direcciones_facturacion`
--
ALTER TABLE `direcciones_facturacion`
  ADD PRIMARY KEY (`IdDireccion_Facturacion`),
  ADD UNIQUE KEY `uk_dirfac_cliente` (`IdDireccion_Facturacion`,`IdCliente`),
  ADD KEY `IdCliente` (`IdCliente`),
  ADD KEY `IdColonia` (`IdColonia`);

--
-- Indexes for table `empleados`
--
ALTER TABLE `empleados`
  ADD PRIMARY KEY (`IdEmpleado`),
  ADD KEY `IdPuesto` (`IdPuesto`),
  ADD KEY `IdTurno` (`IdTurno`),
  ADD KEY `fk_empleados_estatus` (`IdEstatus`);

--
-- Indexes for table `equiposcliente`
--
ALTER TABLE `equiposcliente`
  ADD PRIMARY KEY (`IdEquipo`),
  ADD KEY `IdCliente` (`IdCliente`),
  ADD KEY `IdMarcaMaquina` (`IdMarcaMaquina`),
  ADD KEY `IdModeloMaquina` (`IdModeloMaquina`);

--
-- Indexes for table `estados`
--
ALTER TABLE `estados`
  ADD PRIMARY KEY (`Id_estado`),
  ADD KEY `id_pais` (`id_pais`);

--
-- Indexes for table `estatus_entidad`
--
ALTER TABLE `estatus_entidad`
  ADD PRIMARY KEY (`id_estatus_entidad`);

--
-- Indexes for table `estatus_financiero`
--
ALTER TABLE `estatus_financiero`
  ADD PRIMARY KEY (`id_estatus_financiero`);

--
-- Indexes for table `estatus_orden_compra`
--
ALTER TABLE `estatus_orden_compra`
  ADD PRIMARY KEY (`id_estatus_oc`);

--
-- Indexes for table `estatus_pedidos`
--
ALTER TABLE `estatus_pedidos`
  ADD PRIMARY KEY (`id_estatus_pedido`);

--
-- Indexes for table `estatusenvio`
--
ALTER TABLE `estatusenvio`
  ADD PRIMARY KEY (`IdEstatusEnvio`);

--
-- Indexes for table `estatusservicio`
--
ALTER TABLE `estatusservicio`
  ADD PRIMARY KEY (`IdEstatusServicio`);

--
-- Indexes for table `facturas`
--
ALTER TABLE `facturas`
  ADD PRIMARY KEY (`IdFactura`),
  ADD UNIQUE KEY `uk_factura_pedido` (`IdPedido`),
  ADD KEY `idImpuesto` (`idImpuesto`),
  ADD KEY `fk_factura_pedido_cliente` (`IdPedido`,`idCliente`),
  ADD KEY `fk_factura_dir_cliente` (`IdDireccion_Facturacion`,`idCliente`),
  ADD KEY `fk_facturas_estatus` (`IdEstatus`);

--
-- Indexes for table `guias_envio`
--
ALTER TABLE `guias_envio`
  ADD PRIMARY KEY (`Id_Guia`),
  ADD KEY `IdPaqueteria` (`IdPaqueteria`),
  ADD KEY `IdEstatusEnvio` (`IdEstatusEnvio`),
  ADD KEY `fk_guia_pedido_cliente` (`IdPedido`,`idCliente`),
  ADD KEY `fk_guia_dir_cliente` (`IdDirecciones_Envio`,`idCliente`);

--
-- Indexes for table `historial_movimientos_inventario`
--
ALTER TABLE `historial_movimientos_inventario`
  ADD PRIMARY KEY (`Id_Movimiento`),
  ADD KEY `Id_Pieza` (`Id_Pieza`),
  ADD KEY `Id_TipoMovimiento` (`Id_TipoMovimiento`);

--
-- Indexes for table `impuestos`
--
ALTER TABLE `impuestos`
  ADD PRIMARY KEY (`IdImpuesto`);

--
-- Indexes for table `inventario_fisico`
--
ALTER TABLE `inventario_fisico`
  ADD PRIMARY KEY (`Id_Inventario`),
  ADD UNIQUE KEY `uk_pieza_almacen` (`Id_Pieza`,`Id_Almacen`),
  ADD KEY `Id_Almacen` (`Id_Almacen`);

--
-- Indexes for table `marcas_maquinas`
--
ALTER TABLE `marcas_maquinas`
  ADD PRIMARY KEY (`Id_MarcaMaquina`);

--
-- Indexes for table `metodos_pago`
--
ALTER TABLE `metodos_pago`
  ADD PRIMARY KEY (`Id_MetodoPago`);

--
-- Indexes for table `modelos_maquina`
--
ALTER TABLE `modelos_maquina`
  ADD PRIMARY KEY (`Id_ModeloMaquina`),
  ADD KEY `Id_MarcaMaquina` (`Id_MarcaMaquina`),
  ADD KEY `Id_TipoMaquina` (`Id_TipoMaquina`);

--
-- Indexes for table `monedas`
--
ALTER TABLE `monedas`
  ADD PRIMARY KEY (`Id_Moneda`);

--
-- Indexes for table `motivos_rechazo`
--
ALTER TABLE `motivos_rechazo`
  ADD PRIMARY KEY (`ID_MotivoRechazo`);

--
-- Indexes for table `municipios`
--
ALTER TABLE `municipios`
  ADD PRIMARY KEY (`Id_municipio`),
  ADD KEY `id_Estado` (`id_Estado`);

--
-- Indexes for table `ordenes_compra`
--
ALTER TABLE `ordenes_compra`
  ADD PRIMARY KEY (`ID_Orden`),
  ADD KEY `ID_Proveedor` (`ID_Proveedor`),
  ADD KEY `ID_Moneda` (`ID_Moneda`),
  ADD KEY `fk_oc_estatus` (`ID_Estatus`);

--
-- Indexes for table `ordenesservicio`
--
ALTER TABLE `ordenesservicio`
  ADD PRIMARY KEY (`IdOrdenServicio`),
  ADD KEY `IdEquipo` (`IdEquipo`),
  ADD KEY `IdTipoServicios` (`IdTipoServicios`),
  ADD KEY `IdEstatusServicio` (`IdEstatusServicio`);

--
-- Indexes for table `pagos_cliente`
--
ALTER TABLE `pagos_cliente`
  ADD PRIMARY KEY (`IdPago`),
  ADD KEY `IdFactura` (`IdFactura`),
  ADD KEY `Id_MetodoPago` (`Id_MetodoPago`);

--
-- Indexes for table `pagos_proveedor`
--
ALTER TABLE `pagos_proveedor`
  ADD PRIMARY KEY (`ID_Pago`),
  ADD KEY `ID_CuentaPagar` (`ID_CuentaPagar`),
  ADD KEY `ID_MetodoPago` (`ID_MetodoPago`);

--
-- Indexes for table `paises`
--
ALTER TABLE `paises`
  ADD PRIMARY KEY (`ID_Pais`);

--
-- Indexes for table `paqueterias`
--
ALTER TABLE `paqueterias`
  ADD PRIMARY KEY (`IdPaqueteria`);

--
-- Indexes for table `pedidos`
--
ALTER TABLE `pedidos`
  ADD PRIMARY KEY (`id_pedido`),
  ADD UNIQUE KEY `uk_pedido_cliente` (`id_pedido`,`idCliente`),
  ADD KEY `pedidos_ibfk_2` (`idCliente`),
  ADD KEY `fk_pedidos_estatus` (`id_estatus_pedido`),
  ADD KEY `fk_pedidos_usuario_cliente` (`id_usuario`,`idCliente`);

--
-- Indexes for table `productos`
--
ALTER TABLE `productos`
  ADD PRIMARY KEY (`id_producto`),
  ADD UNIQUE KEY `sku` (`sku`);

--
-- Indexes for table `proveedores`
--
ALTER TABLE `proveedores`
  ADD PRIMARY KEY (`ID_Proveedor`),
  ADD KEY `ID_Condicion` (`ID_Condicion`),
  ADD KEY `fk_proveedores_estatus` (`ID_Estatus`);

--
-- Indexes for table `puestos`
--
ALTER TABLE `puestos`
  ADD PRIMARY KEY (`IdPuesto`),
  ADD KEY `IdDepartamento` (`IdDepartamento`);

--
-- Indexes for table `recepciones_mercancia`
--
ALTER TABLE `recepciones_mercancia`
  ADD PRIMARY KEY (`ID_Recepcion`),
  ADD KEY `ID_Orden` (`ID_Orden`),
  ADD KEY `ID_Almacen` (`ID_Almacen`);

--
-- Indexes for table `refaccionesusadas_servicio`
--
ALTER TABLE `refaccionesusadas_servicio`
  ADD PRIMARY KEY (`IdUsoRefaccion`),
  ADD KEY `IdOrdenServicio` (`IdOrdenServicio`),
  ADD KEY `IdPieza` (`IdPieza`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id_rol`);

--
-- Indexes for table `tecnicosasignados`
--
ALTER TABLE `tecnicosasignados`
  ADD PRIMARY KEY (`IdAsignacion`),
  ADD KEY `IdOrdenServicio` (`IdOrdenServicio`),
  ADD KEY `IdEmpleado` (`IdEmpleado`);

--
-- Indexes for table `tipos_cambio`
--
ALTER TABLE `tipos_cambio`
  ADD PRIMARY KEY (`Id_TipoCambio`),
  ADD UNIQUE KEY `uk_moneda_fecha` (`Id_Moneda`,`Fecha_Cambio`);

--
-- Indexes for table `tipos_cliente`
--
ALTER TABLE `tipos_cliente`
  ADD PRIMARY KEY (`idTipoCliente`);

--
-- Indexes for table `tipos_maquinas`
--
ALTER TABLE `tipos_maquinas`
  ADD PRIMARY KEY (`Id_TipoMaquina`);

--
-- Indexes for table `tipos_movimiento_inventario`
--
ALTER TABLE `tipos_movimiento_inventario`
  ADD PRIMARY KEY (`Id_TipoMovimiento`);

--
-- Indexes for table `tiposservicio_tecnico`
--
ALTER TABLE `tiposservicio_tecnico`
  ADD PRIMARY KEY (`IdTipoServicios`);

--
-- Indexes for table `turnos`
--
ALTER TABLE `turnos`
  ADD PRIMARY KEY (`IdTurno`);

--
-- Indexes for table `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `correo` (`correo`),
  ADD UNIQUE KEY `uk_usuario_cliente` (`id_usuario`,`idCliente`),
  ADD KEY `usuarios_ibfk_1` (`id_rol`),
  ADD KEY `fk_usuarios_cliente` (`idCliente`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bitacora_acceso`
--
ALTER TABLE `bitacora_acceso`
  MODIFY `id_bitacora` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `clientes`
--
ALTER TABLE `clientes`
  MODIFY `idCliente` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `cuentas_por_pagar`
--
ALTER TABLE `cuentas_por_pagar`
  MODIFY `ID_CuentaPagar` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `detalle_pedidos`
--
ALTER TABLE `detalle_pedidos`
  MODIFY `id_detalle` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `direcciones_envio`
--
ALTER TABLE `direcciones_envio`
  MODIFY `IdDirecciones_Envio` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `direcciones_facturacion`
--
ALTER TABLE `direcciones_facturacion`
  MODIFY `IdDireccion_Facturacion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `empleados`
--
ALTER TABLE `empleados`
  MODIFY `IdEmpleado` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `equiposcliente`
--
ALTER TABLE `equiposcliente`
  MODIFY `IdEquipo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- AUTO_INCREMENT for table `estatus_entidad`
--
ALTER TABLE `estatus_entidad`
  MODIFY `id_estatus_entidad` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `estatus_financiero`
--
ALTER TABLE `estatus_financiero`
  MODIFY `id_estatus_financiero` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `estatus_orden_compra`
--
ALTER TABLE `estatus_orden_compra`
  MODIFY `id_estatus_oc` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `estatus_pedidos`
--
ALTER TABLE `estatus_pedidos`
  MODIFY `id_estatus_pedido` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `facturas`
--
ALTER TABLE `facturas`
  MODIFY `IdFactura` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `guias_envio`
--
ALTER TABLE `guias_envio`
  MODIFY `Id_Guia` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT for table `ordenes_compra`
--
ALTER TABLE `ordenes_compra`
  MODIFY `ID_Orden` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `ordenesservicio`
--
ALTER TABLE `ordenesservicio`
  MODIFY `IdOrdenServicio` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `pagos_cliente`
--
ALTER TABLE `pagos_cliente`
  MODIFY `IdPago` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `pagos_proveedor`
--
ALTER TABLE `pagos_proveedor`
  MODIFY `ID_Pago` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- AUTO_INCREMENT for table `pedidos`
--
ALTER TABLE `pedidos`
  MODIFY `id_pedido` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `productos`
--
ALTER TABLE `productos`
  MODIFY `id_producto` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT for table `proveedores`
--
ALTER TABLE `proveedores`
  MODIFY `ID_Proveedor` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `recepciones_mercancia`
--
ALTER TABLE `recepciones_mercancia`
  MODIFY `ID_Recepcion` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `almacenes`
--
ALTER TABLE `almacenes`
  ADD CONSTRAINT `almacenes_ibfk_1` FOREIGN KEY (`Id_Municipio`) REFERENCES `municipios` (`Id_municipio`);

--
-- Constraints for table `bitacora_acceso`
--
ALTER TABLE `bitacora_acceso`
  ADD CONSTRAINT `fk_bitacora_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL;

--
-- Constraints for table `clientes`
--
ALTER TABLE `clientes`
  ADD CONSTRAINT `clientes_ibfk_1` FOREIGN KEY (`IdTipoCliente`) REFERENCES `tipos_cliente` (`idTipoCliente`),
  ADD CONSTRAINT `fk_clientes_estatus` FOREIGN KEY (`IdEstatus`) REFERENCES `estatus_entidad` (`id_estatus_entidad`);

--
-- Constraints for table `colonias`
--
ALTER TABLE `colonias`
  ADD CONSTRAINT `colonias_ibfk_1` FOREIGN KEY (`Id_Municipio`) REFERENCES `municipios` (`Id_municipio`);

--
-- Constraints for table `compatibilidad_pieza_modelo`
--
ALTER TABLE `compatibilidad_pieza_modelo`
  ADD CONSTRAINT `compatibilidad_pieza_modelo_ibfk_1` FOREIGN KEY (`Id_Pieza`) REFERENCES `productos` (`id_producto`),
  ADD CONSTRAINT `compatibilidad_pieza_modelo_ibfk_2` FOREIGN KEY (`Id_ModeloMaquina`) REFERENCES `modelos_maquina` (`Id_ModeloMaquina`);

--
-- Constraints for table `cuentas_por_pagar`
--
ALTER TABLE `cuentas_por_pagar`
  ADD CONSTRAINT `cuentas_por_pagar_ibfk_1` FOREIGN KEY (`ID_Proveedor`) REFERENCES `proveedores` (`ID_Proveedor`),
  ADD CONSTRAINT `cuentas_por_pagar_ibfk_2` FOREIGN KEY (`ID_Orden`) REFERENCES `ordenes_compra` (`ID_Orden`),
  ADD CONSTRAINT `fk_cxp_estatus` FOREIGN KEY (`ID_Estatus`) REFERENCES `estatus_financiero` (`id_estatus_financiero`);

--
-- Constraints for table `detalle_orden_compra`
--
ALTER TABLE `detalle_orden_compra`
  ADD CONSTRAINT `detalle_orden_compra_ibfk_1` FOREIGN KEY (`ID_Orden`) REFERENCES `ordenes_compra` (`ID_Orden`),
  ADD CONSTRAINT `detalle_orden_compra_ibfk_2` FOREIGN KEY (`ID_Pieza`) REFERENCES `productos` (`id_producto`);

--
-- Constraints for table `detalle_pedidos`
--
ALTER TABLE `detalle_pedidos`
  ADD CONSTRAINT `detalle_pedidos_ibfk_1` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id_pedido`),
  ADD CONSTRAINT `detalle_pedidos_ibfk_2` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`);

--
-- Constraints for table `detalle_recepcion`
--
ALTER TABLE `detalle_recepcion`
  ADD CONSTRAINT `detalle_recepcion_ibfk_1` FOREIGN KEY (`ID_Recepcion`) REFERENCES `recepciones_mercancia` (`ID_Recepcion`),
  ADD CONSTRAINT `detalle_recepcion_ibfk_2` FOREIGN KEY (`ID_Pieza`) REFERENCES `productos` (`id_producto`),
  ADD CONSTRAINT `detalle_recepcion_ibfk_3` FOREIGN KEY (`ID_MotivoRechazo`) REFERENCES `motivos_rechazo` (`ID_MotivoRechazo`);

--
-- Constraints for table `direcciones_envio`
--
ALTER TABLE `direcciones_envio`
  ADD CONSTRAINT `direcciones_envio_ibfk_1` FOREIGN KEY (`IdCliente`) REFERENCES `clientes` (`idCliente`),
  ADD CONSTRAINT `direcciones_envio_ibfk_2` FOREIGN KEY (`IdColonia`) REFERENCES `colonias` (`Id_Colonia`);

--
-- Constraints for table `direcciones_facturacion`
--
ALTER TABLE `direcciones_facturacion`
  ADD CONSTRAINT `direcciones_facturacion_ibfk_1` FOREIGN KEY (`IdCliente`) REFERENCES `clientes` (`idCliente`),
  ADD CONSTRAINT `direcciones_facturacion_ibfk_2` FOREIGN KEY (`IdColonia`) REFERENCES `colonias` (`Id_Colonia`);

--
-- Constraints for table `empleados`
--
ALTER TABLE `empleados`
  ADD CONSTRAINT `empleados_ibfk_1` FOREIGN KEY (`IdPuesto`) REFERENCES `puestos` (`IdPuesto`),
  ADD CONSTRAINT `empleados_ibfk_2` FOREIGN KEY (`IdTurno`) REFERENCES `turnos` (`IdTurno`),
  ADD CONSTRAINT `fk_empleados_estatus` FOREIGN KEY (`IdEstatus`) REFERENCES `estatus_entidad` (`id_estatus_entidad`);

--
-- Constraints for table `equiposcliente`
--
ALTER TABLE `equiposcliente`
  ADD CONSTRAINT `equiposcliente_ibfk_1` FOREIGN KEY (`IdCliente`) REFERENCES `clientes` (`idCliente`),
  ADD CONSTRAINT `equiposcliente_ibfk_2` FOREIGN KEY (`IdMarcaMaquina`) REFERENCES `marcas_maquinas` (`Id_MarcaMaquina`),
  ADD CONSTRAINT `equiposcliente_ibfk_3` FOREIGN KEY (`IdModeloMaquina`) REFERENCES `modelos_maquina` (`Id_ModeloMaquina`);

--
-- Constraints for table `estados`
--
ALTER TABLE `estados`
  ADD CONSTRAINT `estados_ibfk_1` FOREIGN KEY (`id_pais`) REFERENCES `paises` (`ID_Pais`);

--
-- Constraints for table `facturas`
--
ALTER TABLE `facturas`
  ADD CONSTRAINT `facturas_ibfk_2` FOREIGN KEY (`idImpuesto`) REFERENCES `impuestos` (`IdImpuesto`),
  ADD CONSTRAINT `fk_factura_dir_cliente` FOREIGN KEY (`IdDireccion_Facturacion`,`idCliente`) REFERENCES `direcciones_facturacion` (`IdDireccion_Facturacion`, `IdCliente`),
  ADD CONSTRAINT `fk_factura_pedido_cliente` FOREIGN KEY (`IdPedido`,`idCliente`) REFERENCES `pedidos` (`id_pedido`, `idCliente`),
  ADD CONSTRAINT `fk_facturas_estatus` FOREIGN KEY (`IdEstatus`) REFERENCES `estatus_financiero` (`id_estatus_financiero`);

--
-- Constraints for table `guias_envio`
--
ALTER TABLE `guias_envio`
  ADD CONSTRAINT `fk_guia_dir_cliente` FOREIGN KEY (`IdDirecciones_Envio`,`idCliente`) REFERENCES `direcciones_envio` (`IdDirecciones_Envio`, `IdCliente`),
  ADD CONSTRAINT `fk_guia_pedido_cliente` FOREIGN KEY (`IdPedido`,`idCliente`) REFERENCES `pedidos` (`id_pedido`, `idCliente`),
  ADD CONSTRAINT `guias_envio_ibfk_2` FOREIGN KEY (`IdPaqueteria`) REFERENCES `paqueterias` (`IdPaqueteria`),
  ADD CONSTRAINT `guias_envio_ibfk_3` FOREIGN KEY (`IdEstatusEnvio`) REFERENCES `estatusenvio` (`IdEstatusEnvio`);

--
-- Constraints for table `historial_movimientos_inventario`
--
ALTER TABLE `historial_movimientos_inventario`
  ADD CONSTRAINT `historial_movimientos_inventario_ibfk_1` FOREIGN KEY (`Id_Pieza`) REFERENCES `productos` (`id_producto`),
  ADD CONSTRAINT `historial_movimientos_inventario_ibfk_2` FOREIGN KEY (`Id_TipoMovimiento`) REFERENCES `tipos_movimiento_inventario` (`Id_TipoMovimiento`);

--
-- Constraints for table `inventario_fisico`
--
ALTER TABLE `inventario_fisico`
  ADD CONSTRAINT `inventario_fisico_ibfk_1` FOREIGN KEY (`Id_Pieza`) REFERENCES `productos` (`id_producto`),
  ADD CONSTRAINT `inventario_fisico_ibfk_2` FOREIGN KEY (`Id_Almacen`) REFERENCES `almacenes` (`Id_Almacen`);

--
-- Constraints for table `modelos_maquina`
--
ALTER TABLE `modelos_maquina`
  ADD CONSTRAINT `modelos_maquina_ibfk_1` FOREIGN KEY (`Id_MarcaMaquina`) REFERENCES `marcas_maquinas` (`Id_MarcaMaquina`),
  ADD CONSTRAINT `modelos_maquina_ibfk_2` FOREIGN KEY (`Id_TipoMaquina`) REFERENCES `tipos_maquinas` (`Id_TipoMaquina`);

--
-- Constraints for table `municipios`
--
ALTER TABLE `municipios`
  ADD CONSTRAINT `municipios_ibfk_1` FOREIGN KEY (`id_Estado`) REFERENCES `estados` (`Id_estado`);

--
-- Constraints for table `ordenes_compra`
--
ALTER TABLE `ordenes_compra`
  ADD CONSTRAINT `fk_oc_estatus` FOREIGN KEY (`ID_Estatus`) REFERENCES `estatus_orden_compra` (`id_estatus_oc`),
  ADD CONSTRAINT `ordenes_compra_ibfk_1` FOREIGN KEY (`ID_Proveedor`) REFERENCES `proveedores` (`ID_Proveedor`),
  ADD CONSTRAINT `ordenes_compra_ibfk_2` FOREIGN KEY (`ID_Moneda`) REFERENCES `monedas` (`Id_Moneda`);

--
-- Constraints for table `ordenesservicio`
--
ALTER TABLE `ordenesservicio`
  ADD CONSTRAINT `ordenesservicio_ibfk_1` FOREIGN KEY (`IdEquipo`) REFERENCES `equiposcliente` (`IdEquipo`),
  ADD CONSTRAINT `ordenesservicio_ibfk_2` FOREIGN KEY (`IdTipoServicios`) REFERENCES `tiposservicio_tecnico` (`IdTipoServicios`),
  ADD CONSTRAINT `ordenesservicio_ibfk_3` FOREIGN KEY (`IdEstatusServicio`) REFERENCES `estatusservicio` (`IdEstatusServicio`);

--
-- Constraints for table `pagos_cliente`
--
ALTER TABLE `pagos_cliente`
  ADD CONSTRAINT `pagos_cliente_ibfk_1` FOREIGN KEY (`IdFactura`) REFERENCES `facturas` (`IdFactura`),
  ADD CONSTRAINT `pagos_cliente_ibfk_2` FOREIGN KEY (`Id_MetodoPago`) REFERENCES `metodos_pago` (`Id_MetodoPago`);

--
-- Constraints for table `pagos_proveedor`
--
ALTER TABLE `pagos_proveedor`
  ADD CONSTRAINT `pagos_proveedor_ibfk_1` FOREIGN KEY (`ID_CuentaPagar`) REFERENCES `cuentas_por_pagar` (`ID_CuentaPagar`),
  ADD CONSTRAINT `pagos_proveedor_ibfk_2` FOREIGN KEY (`ID_MetodoPago`) REFERENCES `metodos_pago` (`Id_MetodoPago`);

--
-- Constraints for table `pedidos`
--
ALTER TABLE `pedidos`
  ADD CONSTRAINT `fk_pedidos_estatus` FOREIGN KEY (`id_estatus_pedido`) REFERENCES `estatus_pedidos` (`id_estatus_pedido`),
  ADD CONSTRAINT `fk_pedidos_usuario_cliente` FOREIGN KEY (`id_usuario`,`idCliente`) REFERENCES `usuarios` (`id_usuario`, `idCliente`),
  ADD CONSTRAINT `pedidos_ibfk_2` FOREIGN KEY (`idCliente`) REFERENCES `clientes` (`idCliente`);

--
-- Constraints for table `proveedores`
--
ALTER TABLE `proveedores`
  ADD CONSTRAINT `fk_proveedores_estatus` FOREIGN KEY (`ID_Estatus`) REFERENCES `estatus_entidad` (`id_estatus_entidad`),
  ADD CONSTRAINT `proveedores_ibfk_1` FOREIGN KEY (`ID_Condicion`) REFERENCES `condiciones_pago` (`ID_Condicion`);

--
-- Constraints for table `puestos`
--
ALTER TABLE `puestos`
  ADD CONSTRAINT `puestos_ibfk_1` FOREIGN KEY (`IdDepartamento`) REFERENCES `departamentos` (`IdDepartamento`);

--
-- Constraints for table `recepciones_mercancia`
--
ALTER TABLE `recepciones_mercancia`
  ADD CONSTRAINT `recepciones_mercancia_ibfk_1` FOREIGN KEY (`ID_Orden`) REFERENCES `ordenes_compra` (`ID_Orden`),
  ADD CONSTRAINT `recepciones_mercancia_ibfk_2` FOREIGN KEY (`ID_Almacen`) REFERENCES `almacenes` (`Id_Almacen`);

--
-- Constraints for table `refaccionesusadas_servicio`
--
ALTER TABLE `refaccionesusadas_servicio`
  ADD CONSTRAINT `refaccionesusadas_servicio_ibfk_1` FOREIGN KEY (`IdOrdenServicio`) REFERENCES `ordenesservicio` (`IdOrdenServicio`),
  ADD CONSTRAINT `refaccionesusadas_servicio_ibfk_2` FOREIGN KEY (`IdPieza`) REFERENCES `productos` (`id_producto`);

--
-- Constraints for table `tecnicosasignados`
--
ALTER TABLE `tecnicosasignados`
  ADD CONSTRAINT `tecnicosasignados_ibfk_1` FOREIGN KEY (`IdOrdenServicio`) REFERENCES `ordenesservicio` (`IdOrdenServicio`),
  ADD CONSTRAINT `tecnicosasignados_ibfk_2` FOREIGN KEY (`IdEmpleado`) REFERENCES `empleados` (`IdEmpleado`);

--
-- Constraints for table `tipos_cambio`
--
ALTER TABLE `tipos_cambio`
  ADD CONSTRAINT `tipos_cambio_ibfk_1` FOREIGN KEY (`Id_Moneda`) REFERENCES `monedas` (`Id_Moneda`);

--
-- Constraints for table `usuarios`
--
ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_usuarios_cliente` FOREIGN KEY (`idCliente`) REFERENCES `clientes` (`idCliente`),
  ADD CONSTRAINT `usuarios_ibfk_1` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`);
SET FOREIGN_KEY_CHECKS=1;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
