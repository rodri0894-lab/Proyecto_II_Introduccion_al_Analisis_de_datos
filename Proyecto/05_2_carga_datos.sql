/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 05_2: CARGA DE PEDIDOS, PROMOCIONES Y RESEÑAS
  - Carga mediante SP cinco promociones, treinta pedidos y veinte reseñas ficticias.
  - Genera dos pedidos para cada cliente del 1 al 15, con entre una y ocho líneas. Los clientes del 16 al 20 quedan sin compras y abril queda sin ventas.
  - Incluye pedidos entregados, enviados, confirmados y cancelados. La promoción de webcam tiene una fecha de fin calculada al cargar los datos.

  EJECUCIÓN
  - Ejecutar una sola vez después de 05_1_carga_datos.sql.
*/

USE TIENDA_TECNOLOGIA
GO

DECLARE @Id      INT,        -- Identificador de la promoción o reseña.
        @Carrito INT,        -- Identificador del carrito.
        @Pedido  INT;        -- Id del pedido recién comprado


/* ====================================================================
   1. PROMOCIONES (5)
   ==================================================================== */
-- La oferta de webcam empieza despues de los pedidos de muestra.
-- Si se reconstruye en otra fecha, su fin deja al menos 30 días de vigencia.
DECLARE @FinOfertaWebcam DATE = DATEADD(DAY, 30, CAST(GETDATE() AS DATE));

EXEC SP_PROMOCION_INSERTAR 'Regreso a clases',     NULL, 1,  10, '2026-02-01', '2026-02-28', @Id OUTPUT;
EXEC SP_PROMOCION_INSERTAR 'Dia de la Madre',      NULL, 7,  15, '2026-08-01', '2026-08-31', @Id OUTPUT;
EXEC SP_PROMOCION_INSERTAR 'Black Friday',         NULL, 2,  20, '2026-11-20', '2026-11-30', @Id OUTPUT;
EXEC SP_PROMOCION_INSERTAR 'Navidad Accesorios',   NULL, 10, 12, '2026-12-01', '2026-12-31', @Id OUTPUT;
EXEC SP_PROMOCION_INSERTAR 'Webcam en oferta',     46, NULL, 20, '2026-12-01', @FinOfertaWebcam, @Id OUTPUT;


/* ====================================================================
   2. PEDIDOS (30)
   En los datos de muestra, el identificador de la dirección coincide con el del cliente.
   ==================================================================== */

-- Pedido 1. Cliente 1, 2026-01-08.
EXEC SP_CARRITO_CREAR 1, '2026-01-08 11:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 30, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 29, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 5, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 1, 4, 'Sistema web', '2026-01-08 11:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-01-09 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-01-10 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-01-12 11:15';

-- Pedido 2. Cliente 2, 2026-01-16.
EXEC SP_CARRITO_CREAR 2, '2026-01-16 12:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 4, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 2, 1, 'Sistema web', '2026-01-16 12:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-01-17 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-01-18 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-01-20 12:15';

-- Pedido 3. Cliente 3, 2026-01-24.
EXEC SP_CARRITO_CREAR 3, '2026-01-24 13:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 16, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 43, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 3, 1, 'Sistema web', '2026-01-24 13:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-01-25 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-01-26 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-01-28 13:15';

-- Pedido 4. Cliente 4, 2026-02-08.
EXEC SP_CARRITO_CREAR 4, '2026-02-08 14:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 39, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 40, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 28, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 4, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 16, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 3, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 38, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 9, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 4, 1, 'Sistema web', '2026-02-08 14:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-02-09 14:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-02-10 14:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-02-12 14:15';

-- Pedido 5. Cliente 5, 2026-02-16.
EXEC SP_CARRITO_CREAR 5, '2026-02-16 15:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 39, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 22, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 5, 2, 'Sistema web', '2026-02-16 15:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CANCELAR @Pedido, 'Servicio al cliente', 'Pago duplicado', '2026-02-17 15:15';   -- Pedido cancelado.

-- Pedido 6. Cliente 6, 2026-02-24.
EXEC SP_CARRITO_CREAR 6, '2026-02-24 16:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 7, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 41, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 39, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 44, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 6, 1, 'Sistema web', '2026-02-24 16:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-02-25 16:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-02-26 16:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-02-28 16:15';

-- Pedido 7. Cliente 7, 2026-03-08.
EXEC SP_CARRITO_CREAR 7, '2026-03-08 17:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 41, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 7, 2, 'Sistema web', '2026-03-08 17:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-03-09 17:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-03-10 17:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-03-12 17:15';

-- Pedido 8. Cliente 8, 2026-03-16.
EXEC SP_CARRITO_CREAR 8, '2026-03-16 10:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 34, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 48, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 37, 2;
EXEC SP_PEDIDO_COMPRAR @Carrito, 8, 4, 'Sistema web', '2026-03-16 10:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-03-17 10:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-03-18 10:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-03-20 10:15';

-- Pedido 9. Cliente 9, 2026-03-24.
EXEC SP_CARRITO_CREAR 9, '2026-03-24 11:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 26, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 22, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 17, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 12, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 49, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 9, 3, 'Sistema web', '2026-03-24 11:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-03-25 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-03-26 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-03-28 11:15';

-- Pedido 10. Cliente 10, 2026-05-08.
EXEC SP_CARRITO_CREAR 10, '2026-05-08 12:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 36, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 34, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 10, 4, 'Sistema web', '2026-05-08 12:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-05-09 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-05-10 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-05-12 12:15';

-- Pedido 11. Cliente 11, 2026-05-16.
EXEC SP_CARRITO_CREAR 11, '2026-05-16 13:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 21, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 43, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 5, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 8, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 35, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 29, 2;
EXEC SP_PEDIDO_COMPRAR @Carrito, 11, 4, 'Sistema web', '2026-05-16 13:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-05-17 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-05-18 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-05-20 13:15';

-- Pedido 12. Cliente 12, 2026-05-24.
EXEC SP_CARRITO_CREAR 12, '2026-05-24 14:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 3, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 12, 1, 'Sistema web', '2026-05-24 14:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-05-25 14:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-05-26 14:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-05-28 14:15';

-- Pedido 13. Cliente 13, 2026-06-08.
EXEC SP_CARRITO_CREAR 13, '2026-06-08 15:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 38, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 41, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 23, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 13, 3, 'Sistema web', '2026-06-08 15:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-06-09 15:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-06-10 15:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-06-12 15:15';

-- Pedido 14. Cliente 14, 2026-06-16.
EXEC SP_CARRITO_CREAR 14, '2026-06-16 16:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 44, 3;
EXEC SP_CARRITO_AGREGAR @Carrito, 34, 2;
EXEC SP_PEDIDO_COMPRAR @Carrito, 14, 1, 'Sistema web', '2026-06-16 16:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-06-17 16:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-06-18 16:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-06-20 16:15';

-- Pedido 15. Cliente 15, 2026-06-24.
EXEC SP_CARRITO_CREAR 15, '2026-06-24 17:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 6, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 19, 3;
EXEC SP_CARRITO_AGREGAR @Carrito, 33, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 50, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 15, 3, 'Sistema web', '2026-06-24 17:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-06-25 17:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-06-26 17:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-06-28 17:15';

-- Pedido 16. Cliente 4, 2026-07-08.
EXEC SP_CARRITO_CREAR 4, '2026-07-08 10:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 48, 3;
EXEC SP_CARRITO_AGREGAR @Carrito, 43, 2;
EXEC SP_PEDIDO_COMPRAR @Carrito, 4, 3, 'Sistema web', '2026-07-08 10:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-07-09 10:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-07-10 10:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-07-12 10:15';

-- Pedido 17. Cliente 13, 2026-07-16.
EXEC SP_CARRITO_CREAR 13, '2026-07-16 11:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 28, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 49, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 26, 2;
EXEC SP_PEDIDO_COMPRAR @Carrito, 13, 2, 'Sistema web', '2026-07-16 11:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-07-17 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-07-18 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-07-20 11:15';

-- Pedido 18. Cliente 15, 2026-07-24.
EXEC SP_CARRITO_CREAR 15, '2026-07-24 12:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 46, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 15, 4, 'Sistema web', '2026-07-24 12:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-07-25 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-07-26 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-07-28 12:15';

-- Pedido 19. Cliente 8, 2026-08-08.
EXEC SP_CARRITO_CREAR 8, '2026-08-08 13:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 4, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 16, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 22, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 10, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 18, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 8, 4, 'Sistema web', '2026-08-08 13:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-08-09 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-08-10 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-08-12 13:15';

-- Pedido 20. Cliente 12, 2026-08-16.
EXEC SP_CARRITO_CREAR 12, '2026-08-16 14:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 35, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 7, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 12, 4, 'Sistema web', '2026-08-16 14:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-08-17 14:15';
EXEC SP_PEDIDO_CANCELAR @Pedido, 'Servicio al cliente', 'El cliente se arrepintio', '2026-08-18 14:15';   -- Pedido cancelado.

-- Pedido 21. Cliente 5, 2026-08-24.
EXEC SP_CARRITO_CREAR 5, '2026-08-24 15:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 29, 3;
EXEC SP_CARRITO_AGREGAR @Carrito, 42, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 21, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 10, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 31, 3;
EXEC SP_CARRITO_AGREGAR @Carrito, 49, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 48, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 5, 2, 'Sistema web', '2026-08-24 15:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-08-25 15:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-08-26 15:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-08-28 15:15';

-- Pedido 22. Cliente 14, 2026-09-08.
EXEC SP_CARRITO_CREAR 14, '2026-09-08 16:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 7, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 13, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 11, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 14, 2, 'Sistema web', '2026-09-08 16:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-09-09 16:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-09-10 16:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-09-12 16:15';

-- Pedido 23. Cliente 10, 2026-09-16.
EXEC SP_CARRITO_CREAR 10, '2026-09-16 17:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 49, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 17, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 10, 4, 'Sistema web', '2026-09-16 17:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-09-17 17:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-09-18 17:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-09-20 17:15';

-- Pedido 24. Cliente 9, 2026-09-24.
EXEC SP_CARRITO_CREAR 9, '2026-09-24 10:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 44, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 9, 3, 'Sistema web', '2026-09-24 10:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-09-25 10:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-09-26 10:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-09-28 10:15';

-- Pedido 25. Cliente 2, 2026-10-08.
EXEC SP_CARRITO_CREAR 2, '2026-10-08 11:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 22, 3;
EXEC SP_CARRITO_AGREGAR @Carrito, 1, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 11, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 30, 2;
EXEC SP_PEDIDO_COMPRAR @Carrito, 2, 3, 'Sistema web', '2026-10-08 11:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-10-09 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-10-10 11:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-10-12 11:15';

-- Pedido 26. Cliente 1, 2026-10-16.
EXEC SP_CARRITO_CREAR 1, '2026-10-16 12:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 10, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 36, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 1, 1, 'Sistema web', '2026-10-16 12:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-10-17 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-10-18 12:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-10-20 12:15';

-- Pedido 27. Cliente 11, 2026-10-24.
EXEC SP_CARRITO_CREAR 11, '2026-10-24 13:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 33, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 50, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 42, 2;
EXEC SP_PEDIDO_COMPRAR @Carrito, 11, 4, 'Sistema web', '2026-10-24 13:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-10-25 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-10-26 13:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Entregado', 'Correos de Costa Rica', '2026-10-28 13:15';

-- Pedido 28. Cliente 7, 2026-11-08.
EXEC SP_CARRITO_CREAR 7, '2026-11-08 14:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 8, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 34, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 47, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 29, 2;
EXEC SP_CARRITO_AGREGAR @Carrito, 4, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 14, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 7, 2, 'Sistema web', '2026-11-08 14:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'En preparacion', 'Bodega central', '2026-11-09 14:15';
EXEC SP_PEDIDO_CAMBIAR_ESTADO @Pedido, 'Enviado', 'Bodega central', '2026-11-10 14:15';

-- Pedido 29. Cliente 3, 2026-11-16.
EXEC SP_CARRITO_CREAR 3, '2026-11-16 15:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 10, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 26, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 3, 1, 'Sistema web', '2026-11-16 15:15', @Pedido OUTPUT;
EXEC SP_PEDIDO_CANCELAR @Pedido, 'Servicio al cliente', 'Pago duplicado', '2026-11-17 15:15';   -- Pedido cancelado.

-- Pedido 30. Cliente 6, 2026-11-24.
EXEC SP_CARRITO_CREAR 6, '2026-11-24 16:15', @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 9, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 1, 1;
EXEC SP_CARRITO_AGREGAR @Carrito, 44, 1;
EXEC SP_PEDIDO_COMPRAR @Carrito, 6, 1, 'Sistema web', '2026-11-24 16:15', @Pedido OUTPUT;


/* ====================================================================
   3. RESEÑAS (20)
   Los clientes reseñan productos de pedidos entregados.
   ==================================================================== */
EXEC SP_RESENA_INSERTAR 15, 19, 5, 'Excelente, lo recomiendo', '2026-07-01', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 12, 3, 4, 'Muy bueno', '2026-05-31', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 7, 41, 5, 'Excelente, lo recomiendo', '2026-03-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 6, 44, 4, 'Muy bueno', '2026-03-03', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 1, 5, 1, 'No me gusto', '2026-01-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 4, 28, 4, 'Muy bueno', '2026-02-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 8, 22, 5, 'Excelente, lo recomiendo', '2026-08-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 13, 41, 2, 'Esperaba mas', '2026-06-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 14, 44, 5, 'Excelente, lo recomiendo', '2026-06-23', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 4, 48, 4, 'Muy bueno', '2026-07-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 11, 50, 3, 'Cumple, nada especial', '2026-10-31', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 1, 10, 5, 'Excelente, lo recomiendo', '2026-10-23', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 11, 5, 5, 'Excelente, lo recomiendo', '2026-05-23', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 3, 16, 3, 'Cumple, nada especial', '2026-01-31', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 15, 33, 5, 'Excelente, lo recomiendo', '2026-07-01', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 10, 34, 2, 'Esperaba mas', '2026-05-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 1, 30, 4, 'Muy bueno', '2026-01-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 4, 3, 4, 'Muy bueno', '2026-02-15', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 10, 17, 5, 'Excelente, lo recomiendo', '2026-09-23', @Id OUTPUT;
EXEC SP_RESENA_INSERTAR 13, 23, 2, 'Esperaba mas', '2026-06-15', @Id OUTPUT;
GO


/* ====================================================================
   VERIFICACIÓN DE LA CARGA
   ==================================================================== */

-- Conteos: 5 promociones, 30 pedidos, 20 reseñas
SELECT (SELECT COUNT(*) FROM PROMOCION)  "Promociones",
       (SELECT COUNT(*) FROM PEDIDO)     "Pedidos",
       (SELECT COUNT(*) FROM PEDIDO_LINEA) "Lineas",
       (SELECT COUNT(*) FROM RESENA)     "Reseñas",
       (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO) "Movimientos";

-- Resultado esperado: 3 cancelados, 1 confirmado, 25 entregados y 1 enviado.
SELECT Estado, COUNT(*) "Pedidos"
FROM PEDIDO
GROUP BY Estado;

-- Conteo de pedidos por mes. Abril no tiene pedidos.
SELECT MONTH(Fecha) "Mes", COUNT(*) "Pedidos"
FROM PEDIDO
GROUP BY MONTH(Fecha)
ORDER BY "Mes";

-- Conciliación del inventario. Resultado esperado: cero filas.
SELECT P.IdProducto, P.SKU, P.Existencia, SUM(M.Cantidad) "Suma movimientos"
FROM PRODUCTO P
    INNER JOIN MOVIMIENTO_INVENTARIO M ON M.IdProducto = P.IdProducto
GROUP BY P.IdProducto, P.SKU, P.Existencia
HAVING P.Existencia <> SUM(M.Cantidad);

-- Conciliación del total de cada pedido. Resultado esperado: cero filas.
SELECT PE.IdPedido, PE.Total,
       SUM(L.Cantidad * L.PrecioUnitario - L.DescuentoLinea) + PE.CostoEnvio "Calculado"
FROM PEDIDO PE
    INNER JOIN PEDIDO_LINEA L ON L.IdPedido = PE.IdPedido
GROUP BY PE.IdPedido, PE.Total, PE.CostoEnvio
HAVING PE.Total <> SUM(L.Cantidad * L.PrecioUnitario - L.DescuentoLinea) + PE.CostoEnvio;
