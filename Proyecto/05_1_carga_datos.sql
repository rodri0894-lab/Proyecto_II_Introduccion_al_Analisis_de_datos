/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 05_1: CARGA DE DATOS DE CATÁLOGO E INVENTARIO
  - Carga mediante SP marcas, categorías, productos, clientes, direcciones y métodos de pago ficticios.
  - Registra la existencia inicial mediante movimientos de inventario. Los montos están en colones.

  EJECUCIÓN
  - Ejecutar una sola vez con las tablas de datos de muestra vacías y antes de 05_2_carga_datos.sql.
*/

USE TIENDA_TECNOLOGIA
GO

DECLARE @Id INT;


/* ====================================================================
   1. MARCAS (10)
   ==================================================================== */
EXEC SP_MARCA_INSERTAR 'HP', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Dell', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Lenovo', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Samsung', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Apple', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Logitech', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'LG', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Asus', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Acer', @Id OUTPUT;
EXEC SP_MARCA_INSERTAR 'Xiaomi', @Id OUTPUT;


/* ====================================================================
   2. CATEGORÍAS (10)
   ==================================================================== */
EXEC SP_CATEGORIA_INSERTAR 'Laptops', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Celulares', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Tablets', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Monitores', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Teclados', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Mouse', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Audifonos', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Impresoras', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Almacenamiento', @Id OUTPUT;
EXEC SP_CATEGORIA_INSERTAR 'Accesorios', @Id OUTPUT;


/* ====================================================================
   3. MÉTODOS DE PAGO (4)
   ==================================================================== */
EXEC SP_METODO_PAGO_INSERTAR 'Tarjeta de credito', @Id OUTPUT;
EXEC SP_METODO_PAGO_INSERTAR 'Tarjeta de debito', @Id OUTPUT;
EXEC SP_METODO_PAGO_INSERTAR 'SINPE Movil', @Id OUTPUT;
EXEC SP_METODO_PAGO_INSERTAR 'Transferencia', @Id OUTPUT;


/* ====================================================================
   4. PRODUCTOS (50) Y STOCK INICIAL
   Los identificadores de marca y categoría siguen el orden de carga de las secciones 1 y 2.
   La existencia inicial se registra como un movimiento. Algunos productos quedan bajo el mínimo para R6.
   ==================================================================== */
EXEC SP_PRODUCTO_INSERTAR 'LAP-HP-001', 'HP Pavilion 15', NULL, 1, 1, 450000, 330000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 10, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'LAP-DEL-001', 'Dell Inspiron 14', NULL, 2, 1, 520000, 380000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 8, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'LAP-LEN-001', 'Lenovo IdeaPad 3', NULL, 3, 1, 400000, 290000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 12, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'LAP-APP-001', 'Apple MacBook Air M3', NULL, 5, 1, 850000, 640000, 2, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 5, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'LAP-ASU-001', 'Asus Vivobook 15', NULL, 8, 1, 380000, 275000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 9, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'LAP-ACE-001', 'Acer Aspire 5', NULL, 9, 1, 360000, 260000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 2, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'CEL-SAM-001', 'Samsung Galaxy A55', NULL, 4, 2, 260000, 185000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 15, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'CEL-SAM-002', 'Samsung Galaxy S24', NULL, 4, 2, 520000, 390000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 6, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'CEL-APP-001', 'Apple iPhone 15', NULL, 5, 2, 650000, 500000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 7, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'CEL-XIA-001', 'Xiaomi Redmi Note 13', NULL, 10, 2, 150000, 100000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 20, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'CEL-XIA-002', 'Xiaomi 14T', NULL, 10, 2, 330000, 235000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 4, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TAB-APP-001', 'Apple iPad 10', NULL, 5, 3, 280000, 205000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 6, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TAB-SAM-001', 'Samsung Galaxy Tab S9 FE', NULL, 4, 3, 250000, 180000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 5, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TAB-LEN-001', 'Lenovo Tab M11', NULL, 3, 3, 140000, 95000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 8, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TAB-XIA-001', 'Xiaomi Pad 6', NULL, 10, 3, 190000, 135000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 1, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MON-LG-001', 'LG UltraGear 27', NULL, 7, 4, 180000, 125000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 7, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MON-SAM-001', 'Samsung Odyssey G5 27', NULL, 4, 4, 210000, 150000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 6, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MON-DEL-001', 'Dell P2422H 24', NULL, 2, 4, 120000, 85000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 10, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MON-HP-001', 'HP M24f', NULL, 1, 4, 95000, 65000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 8, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MON-ASU-001', 'Asus TUF VG249', NULL, 8, 4, 135000, 95000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 3, 'Stock inicial', 'Bodega central', '2026-01-05';
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'SALIDA', 3, 'Producto danado en bodega', 'Bodega central', '2026-01-10';   -- Producto agotado para las pruebas.

EXEC SP_PRODUCTO_INSERTAR 'TEC-LOG-001', 'Logitech K380', NULL, 6, 5, 28000, 17000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 30, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TEC-LOG-002', 'Logitech MX Keys', NULL, 6, 5, 75000, 50000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 12, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TEC-HP-001', 'HP 230 Inalambrico', NULL, 1, 5, 18000, 11000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 25, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TEC-DEL-001', 'Dell KB216', NULL, 2, 5, 12000, 7000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 4, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'TEC-ASU-001', 'Asus ROG Strix Scope', NULL, 8, 5, 85000, 58000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 6, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MOU-LOG-001', 'Logitech M185', NULL, 6, 6, 9000, 5000, 15, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 40, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MOU-LOG-002', 'Logitech MX Master 3S', NULL, 6, 6, 62000, 42000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 10, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MOU-HP-001', 'HP X200', NULL, 1, 6, 8000, 4500, 15, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 35, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MOU-DEL-001', 'Dell MS116', NULL, 2, 6, 6000, 3500, 15, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 30, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'MOU-ACE-001', 'Acer Nitro Gaming', NULL, 9, 6, 15000, 9000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 18, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'AUD-SAM-001', 'Samsung Galaxy Buds FE', NULL, 4, 7, 55000, 36000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 14, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'AUD-APP-001', 'Apple AirPods Pro 2', NULL, 5, 7, 145000, 105000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 8, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'AUD-XIA-001', 'Xiaomi Redmi Buds 5', NULL, 10, 7, 25000, 15000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 22, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'AUD-LOG-001', 'Logitech H390', NULL, 6, 7, 22000, 14000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 15, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'AUD-LG-001', 'LG Tone Free T60', NULL, 7, 7, 70000, 48000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 3, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'IMP-HP-001', 'HP DeskJet 2775', NULL, 1, 8, 45000, 30000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 12, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'IMP-HP-002', 'HP LaserJet M111w', NULL, 1, 8, 95000, 66000, 3, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 6, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'IMP-DEL-001', 'Dell C1760nw', NULL, 2, 8, 160000, 115000, 2, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 3, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'IMP-LEN-001', 'Lenovo LJ2405', NULL, 3, 8, 85000, 60000, 2, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 4, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'IMP-SAM-001', 'Samsung Xpress M2020W', NULL, 4, 8, 70000, 48000, 2, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 2, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ALM-SAM-001', 'Samsung SSD 980 1TB', NULL, 4, 9, 55000, 37000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 20, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ALM-SAM-002', 'Samsung T7 Portable 1TB', NULL, 4, 9, 75000, 52000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 10, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ALM-ACE-001', 'Acer SA100 SSD 480GB', NULL, 9, 9, 28000, 18000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 15, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ALM-HP-001', 'HP x796w USB 64GB', NULL, 1, 9, 9000, 5000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 30, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ALM-DEL-001', 'Dell SSD 512GB', NULL, 2, 9, 45000, 30000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 8, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ACC-LOG-001', 'Logitech C920 Webcam', NULL, 6, 10, 55000, 38000, 5, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 9, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ACC-APP-001', 'Apple Cargador USB-C 20W', NULL, 5, 10, 22000, 14000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 25, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ACC-SAM-001', 'Samsung Cargador 25W', NULL, 4, 10, 15000, 9000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 30, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ACC-XIA-001', 'Xiaomi Power Bank 20000mAh', NULL, 10, 10, 25000, 16000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 20, 'Stock inicial', 'Bodega central', '2026-01-05';

EXEC SP_PRODUCTO_INSERTAR 'ACC-LG-001', 'LG Soporte Monitor Ergo', NULL, 7, 10, 20000, 12000, 10, @Id OUTPUT;
EXEC SP_INVENTARIO_REGISTRAR_MOVIMIENTO @Id, 'ENTRADA', 12, 'Stock inicial', 'Bodega central', '2026-01-05';


/* ====================================================================
   5. CLIENTES (20) Y DIRECCIONES (20)
   Las fechas de registro permiten probar los filtros de R8 y A3.
   ==================================================================== */
EXEC SP_CLIENTE_INSERTAR 'Ana', 'Mora', 'ana.mora@correo.com', '8811-1001', '2025-12-01', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'San Jose', 'Escazu', 'Del Banco Nacional 200 m norte', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Luis', 'Vargas', 'luis.vargas@correo.com', '8811-1002', '2025-12-03', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Heredia', 'Barva', 'Frente a la iglesia', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Maria', 'Solis', 'maria.solis@correo.com', '8811-1003', '2025-12-05', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Alajuela', 'Grecia', 'Barrio San Roque casa 12', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Carlos', 'Rojas', 'carlos.rojas@correo.com', '8811-1004', '2025-12-08', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Cartago', 'Paraiso', 'Urbanizacion Las Flores 4B', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Sofia', 'Jimenez', 'sofia.jimenez@correo.com', '8811-1005', '2025-12-10', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'San Jose', 'Curridabat', 'Condominio Altamira 21', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Diego', 'Castro', 'diego.castro@correo.com', '8811-1006', '2025-12-12', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Heredia', 'Santo Domingo', 'Del parque 100 m este', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Valeria', 'Araya', 'valeria.araya@correo.com', '8811-1007', '2025-12-15', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Puntarenas', 'Esparza', 'Barrio Mojon casa 8', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Jose', 'Herrera', 'jose.herrera@correo.com', '8811-1008', '2025-12-18', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Guanacaste', 'Liberia', 'Barrio Los Angeles 300 m sur', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Camila', 'Chaves', 'camila.chaves@correo.com', '8811-1009', '2025-12-20', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Limon', 'Guapiles', 'Frente a la escuela central', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Andres', 'Quesada', 'andres.quesada@correo.com', '8811-1010', '2026-01-02', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'San Jose', 'Moravia', 'Residencial Los Colegios 15', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Paula', 'Ramirez', 'paula.ramirez@correo.com', '8811-1011', '2026-01-05', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Alajuela', 'San Ramon', 'Del hospital 50 m oeste', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Fernando', 'Mendez', 'fernando.mendez@correo.com', '8811-1012', '2026-01-08', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Cartago', 'Tres Rios', 'Condominio Montelimar 7', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Natalia', 'Brenes', 'natalia.brenes@correo.com', '8811-1013', '2026-01-12', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Heredia', 'San Pablo', 'Calle 5 casa 20', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Ricardo', 'Alvarado', 'ricardo.alvarado@correo.com', '8811-1014', '2026-01-15', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'San Jose', 'Desamparados', 'Barrio San Antonio 10', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Daniela', 'Salazar', 'daniela.salazar@correo.com', '8811-1015', '2026-01-20', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Alajuela', 'Atenas', 'Del mercado 100 m norte', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Mauricio', 'Campos', 'mauricio.campos@correo.com', '8811-1016', '2026-02-01', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Puntarenas', 'Puntarenas', 'El Roble casa 33', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Gabriela', 'Vega', 'gabriela.vega@correo.com', '8811-1017', '2026-02-10', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Guanacaste', 'Nicoya', 'Barrio La Cananga 4', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Esteban', 'Pacheco', 'esteban.pacheco@correo.com', '8811-1018', '2026-03-01', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Limon', 'Limon', 'Barrio Roosevelt 12', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Laura', 'Cordero', 'laura.cordero@correo.com', '8811-1019', '2026-04-15', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'San Jose', 'Tibas', 'Urbanizacion Cuatro Reinas 9', @Id OUTPUT;
EXEC SP_CLIENTE_INSERTAR 'Roberto', 'Fallas', 'roberto.fallas@correo.com', '8811-1020', '2026-06-01', @Id OUTPUT;
EXEC SP_DIRECCION_INSERTAR @Id, 'Cartago', 'Oreamuno', 'San Rafael casa 2', @Id OUTPUT;
GO


/* ====================================================================
   VERIFICACIÓN DE LA CARGA
   ==================================================================== */

-- Conteos esperados: 10 marcas, 10 categorías, 4 métodos de pago, 50 productos, 20 clientes y 20 direcciones.
SELECT (SELECT COUNT(*) FROM MARCA)       "Marcas",
       (SELECT COUNT(*) FROM CATEGORIA)   "Categorias",
       (SELECT COUNT(*) FROM METODO_PAGO) "Metodos pago",
       (SELECT COUNT(*) FROM PRODUCTO)    "Productos",
       (SELECT COUNT(*) FROM CLIENTE)     "Clientes",
       (SELECT COUNT(*) FROM DIRECCION)   "Direcciones",
       (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO) "Movimientos";

-- La existencia debe coincidir con los movimientos. Resultado esperado: cero filas.
SELECT P.IdProducto, P.SKU, P.Existencia, SUM(M.Cantidad) "Suma movimientos"
FROM PRODUCTO P
    INNER JOIN MOVIMIENTO_INVENTARIO M ON M.IdProducto = P.IdProducto
GROUP BY P.IdProducto, P.SKU, P.Existencia
HAVING P.Existencia <> SUM(M.Cantidad);

-- Catálogo con disponibilidad (usa la vista)
EXEC SP_PRODUCTO_LISTAR;

-- Productos bajo el mínimo (para R6)
EXEC SP_INVENTARIO_STOCK_BAJO;
