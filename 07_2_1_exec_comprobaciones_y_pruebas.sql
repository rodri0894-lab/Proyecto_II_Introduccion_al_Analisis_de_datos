/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 07_2_1: COMPROBACIONES Y PRUEBAS
  - Comprobaciones A1 a A5, pruebas P1 a P8, guía de P9 y evidencia de índices.
  - Seleccionar y ejecutar cada bloque por separado. P9 requiere dos sesiones de SSMS.
  - P4 y P9 dejan pedidos de prueba cancelados.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   COMPROBACIONES DE LAS EXTRACCIONES
   Seleccionar y ejecutar cada bloque por separado.
   ==================================================================== */


/* ====================================================================
   COMPROBACIÓN A1: CLAVE Y CONCILIACIÓN
   La clave de pedido y línea no se repite. El ingreso neto anual coincide 
   con las ventas de R4.
   ==================================================================== */
DROP TABLE IF EXISTS #A1;
CREATE TABLE #A1 (id_pedido INT, numero_linea INT, fecha DATE, id_cliente INT, sku VARCHAR(20),
                  categoria VARCHAR(50), marca VARCHAR(50), cantidad INT,
                  precio_unitario DECIMAL(12,2), descuento DECIMAL(12,2), ingreso_neto DECIMAL(14,2));
DROP TABLE IF EXISTS #R4;
CREATE TABLE #R4 (Mes INT, Ventas DECIMAL(14,2), Pedidos INT, Ticket DECIMAL(12,2));

INSERT INTO #A1 EXEC SP_A1_DETALLE_VENTAS '2026-01-01', '2026-12-31';
INSERT INTO #R4 EXEC SP_R4_EVOLUCION_MENSUAL 2026;

SELECT 'A1' "Extraccion",
       CASE WHEN COUNT(*) = (SELECT COUNT(*) FROM (SELECT DISTINCT id_pedido, numero_linea FROM #A1) K)
            THEN 'OK: clave unica' ELSE 'ERROR: clave repetida' END "Clave",
       SUM(ingreso_neto) "Suma A1",
       (SELECT SUM(Ventas) FROM #R4) "Suma R4",
       CASE WHEN SUM(ingreso_neto) = (SELECT SUM(Ventas) FROM #R4)
            THEN 'OK: coincide con R4' ELSE 'ERROR: no coincide' END "Conciliacion"
FROM #A1;

DROP TABLE #A1;
DROP TABLE #R4;
GO


/* ====================================================================
   COMPROBACIÓN A2: FILAS ESPERADAS
   Se esperan 120 filas, una por combinación de mes y categoría activa.
   Abril debe tener cero unidades y cero ingresos en todas las categorías.
   ==================================================================== */
DROP TABLE IF EXISTS #A2;
CREATE TABLE #A2 (inicio_mes DATE, id_categoria INT, unidades INT, ingreso_neto DECIMAL(14,2));

INSERT INTO #A2 EXEC SP_A2_SERIE_MENSUAL_CATEGORIA 2026;

WITH Esperadas AS (
    SELECT DATEFROMPARTS(2026, M.mes, 1) AS inicio_mes, C.IdCategoria AS id_categoria
    FROM CATEGORIA C
    CROSS JOIN (VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10), (11), (12)) M(mes)
    WHERE C.Activo = 1
), Obtenidas AS (
    SELECT inicio_mes, id_categoria, COUNT(*) AS repeticiones
    FROM #A2
    GROUP BY inicio_mes, id_categoria
), Resumen AS (
    SELECT (SELECT COUNT(*) FROM #A2) AS filas,
           (SELECT COUNT(*)
            FROM Esperadas E
            FULL JOIN Obtenidas O
              ON O.inicio_mes = E.inicio_mes AND O.id_categoria = E.id_categoria
            WHERE E.id_categoria IS NULL OR O.repeticiones IS NULL OR O.repeticiones <> 1
           ) AS combinaciones_invalidas,
           (SELECT COUNT(*)
            FROM #A2
            WHERE inicio_mes = '2026-04-01'
              AND (unidades IS NULL OR ingreso_neto IS NULL OR unidades <> 0 OR ingreso_neto <> 0)
           ) AS filas_abril_invalidas
)
SELECT 'A2' AS Extraccion,
       120 AS FilasEsperadas,
       filas AS FilasObtenidas,
       combinaciones_invalidas AS CombinacionesInvalidas,
       filas_abril_invalidas AS FilasAbrilInvalidas,
       CASE WHEN filas = 120 AND combinaciones_invalidas = 0 AND filas_abril_invalidas = 0
            THEN 'OK' ELSE 'ERROR' END AS Resultado
FROM Resumen;

DROP TABLE #A2;
GO


/* ====================================================================
   COMPROBACIÓN A3: FECHA DE CORTE
   Comparar el perfil antes y después de una compra posterior al 30 de junio de 2026. 
   El resultado debe coincidir. La compra de prueba se revierte.
   ==================================================================== */
BEGIN TRY
    BEGIN TRANSACTION;

    DROP TABLE IF EXISTS #Antes;
    DROP TABLE IF EXISTS #Despues;
    CREATE TABLE #Antes   (id_cliente INT, dias INT, pedidos INT, monto DECIMAL(14,2));
    CREATE TABLE #Despues (id_cliente INT, dias INT, pedidos INT, monto DECIMAL(14,2));

    INSERT INTO #Antes EXEC SP_A3_PERFIL_CLIENTES '2026-06-30';

    -- Compra de prueba del cliente 1, posterior al corte.
    DECLARE @Carrito INT, @Pedido INT;
    EXEC SP_CARRITO_CREAR 1, '2026-07-01T12:00:00', @Carrito OUTPUT;
    EXEC SP_CARRITO_AGREGAR @Carrito, 26, 1;
    EXEC SP_PEDIDO_COMPRAR @Carrito, 1, 1, 'Prueba A3', '2026-07-01T12:00:00', @Pedido OUTPUT;

    INSERT INTO #Despues EXEC SP_A3_PERFIL_CLIENTES '2026-06-30';

    WITH SoloAntes AS (
        SELECT id_cliente, dias, pedidos, monto FROM #Antes
        EXCEPT
        SELECT id_cliente, dias, pedidos, monto FROM #Despues
    ), SoloDespues AS (
        SELECT id_cliente, dias, pedidos, monto FROM #Despues
        EXCEPT
        SELECT id_cliente, dias, pedidos, monto FROM #Antes
    ), Resumen AS (
        SELECT (SELECT COUNT(*) FROM #Antes) AS filas_antes,
               (SELECT COUNT(*) FROM #Despues) AS filas_despues,
               (SELECT COUNT(*) FROM SoloAntes) AS solo_antes,
               (SELECT COUNT(*) FROM SoloDespues) AS solo_despues
    )
    SELECT 'A3' AS Extraccion,
           filas_antes AS FilasAntes,
           filas_despues AS FilasDespues,
           solo_antes AS FilasSoloAntes,
           solo_despues AS FilasSoloDespues,
           CASE WHEN filas_antes = filas_despues AND solo_antes = 0 AND solo_despues = 0
                THEN 'OK: la compra posterior no cambio el perfil'
                ELSE 'ERROR' END AS Resultado
    FROM Resumen;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO


/* ====================================================================
   COMPROBACIÓN A3: CANCELACIÓN POSTERIOR AL CORTE
   El pedido se conserva al 30 de junio y se excluye al 2 de julio.
   La compra y la cancelación de prueba se revierten.
   ==================================================================== */
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @Carrito INT, @Pedido INT;
    DECLARE @BaseJulio TABLE (id_cliente INT, dias INT, pedidos INT, monto DECIMAL(14,2));
    DECLARE @AntesCancelacion TABLE (id_cliente INT, dias INT, pedidos INT, monto DECIMAL(14,2));
    DECLARE @Junio TABLE (id_cliente INT, dias INT, pedidos INT, monto DECIMAL(14,2));
    DECLARE @Julio TABLE (id_cliente INT, dias INT, pedidos INT, monto DECIMAL(14,2));

    INSERT INTO @BaseJulio EXEC SP_A3_PERFIL_CLIENTES '2026-07-02';

    EXEC SP_CARRITO_CREAR 1, '2026-06-28T12:00:00', @Carrito OUTPUT;
    EXEC SP_CARRITO_AGREGAR @Carrito, 26, 1;
    EXEC SP_PEDIDO_COMPRAR @Carrito, 1, 1, 'Prueba A3 cancelacion', '2026-06-28T12:00:00', @Pedido OUTPUT;

    INSERT INTO @AntesCancelacion EXEC SP_A3_PERFIL_CLIENTES '2026-07-02';

    EXEC SP_PEDIDO_CANCELAR @Pedido, 'Prueba A3', 'Cancelacion posterior al corte', '2026-07-02T12:00:00';

    INSERT INTO @Junio EXEC SP_A3_PERFIL_CLIENTES '2026-06-30';
    INSERT INTO @Julio EXEC SP_A3_PERFIL_CLIENTES '2026-07-02';

    SELECT 'A3: cancelacion posterior al corte' Prueba,
           J.pedidos [Pedidos al 30 de junio],
           L.pedidos [Pedidos al 2 de julio],
           CASE WHEN A.pedidos = B.pedidos + 1
                     AND A.monto > B.monto
                     AND J.pedidos = A.pedidos
                     AND J.monto = A.monto
                     AND J.dias = 2
                     AND L.pedidos = B.pedidos
                     AND L.monto = B.monto
                     AND ISNULL(L.dias, -1) = ISNULL(B.dias, -1)
                THEN 'OK' ELSE 'ERROR' END Resultado
    FROM @BaseJulio B
        INNER JOIN @AntesCancelacion A ON A.id_cliente = B.id_cliente
        INNER JOIN @Junio J ON J.id_cliente = B.id_cliente
        INNER JOIN @Julio L ON L.id_cliente = B.id_cliente
    WHERE B.id_cliente = 1;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO


/* ====================================================================
   COMPROBACIÓN A4: PARES POR PEDIDO
   La suma de pedidos de los pares debe coincidir con la suma de n * (n - 1) / 2 
   por pedido, donde n es el número de SKU distintos.
   ==================================================================== */
DROP TABLE IF EXISTS #A4;
CREATE TABLE #A4 (sku_a VARCHAR(20), sku_b VARCHAR(20), pedidos INT);

INSERT INTO #A4 EXEC SP_A4_CANASTA_PRODUCTOS;

SELECT 'A4' "Extraccion",
       (SELECT SUM(pedidos) FROM #A4) "Pares obtenidos",
       (SELECT SUM(N * (N - 1) / 2)
        FROM (SELECT IdPedido, COUNT(DISTINCT SKU) N
              FROM VW_LINEAS_VENDIDAS
              GROUP BY IdPedido) X) "Pares esperados",
       CASE WHEN (SELECT SUM(pedidos) FROM #A4)
               = (SELECT SUM(N * (N - 1) / 2)
                  FROM (SELECT IdPedido, COUNT(DISTINCT SKU) N
                        FROM VW_LINEAS_VENDIDAS
                        GROUP BY IdPedido) X)
            THEN 'OK' ELSE 'ERROR' END "Resultado";

-- Caso concreto: el pedido 8 tiene tres SKU distintos y unidades múltiples.
;WITH ProductosPedido AS (
    SELECT SKU, SUM(Cantidad) AS Unidades
    FROM VW_LINEAS_VENDIDAS
    WHERE IdPedido = 8
    GROUP BY SKU
), ParesPedido AS (
    SELECT A.SKU AS SKU_A, B.SKU AS SKU_B
    FROM ProductosPedido A
        INNER JOIN ProductosPedido B ON A.SKU < B.SKU
)
SELECT 8 AS IdPedido,
       (SELECT COUNT(*) FROM ProductosPedido) AS SKU_Distintos,
       (SELECT SUM(Unidades) FROM ProductosPedido) AS Unidades,
       COUNT(*) AS ParesObtenidos,
       CASE WHEN COUNT(*) = 3
                 AND (SELECT COUNT(*) FROM ProductosPedido) = 3
                 AND (SELECT MAX(Unidades) FROM ProductosPedido) > 1
                 AND COUNT(T.sku_a) = 3
            THEN 'OK' ELSE 'ERROR' END AS Resultado
FROM ParesPedido P
    LEFT JOIN #A4 T ON T.sku_a = P.SKU_A AND T.sku_b = P.SKU_B;

DROP TABLE #A4;
GO


/* ====================================================================
   COMPROBACIÓN A5: CONTROLES DE CALIDAD
   La base de muestra debe devolver cero incidencias. Las tablas temporales
   permiten comprobar la detección de defectos.
   ==================================================================== */
-- (a) Base real
EXEC SP_A5_CALIDAD_DATOS;

-- (b) Datos aislados de prueba: una copia SIN restricciones
DROP TABLE IF EXISTS #PRODUCTO_PRUEBA;
CREATE TABLE #PRODUCTO_PRUEBA (SKU VARCHAR(20), IdCategoria INT, Existencia INT);

INSERT INTO #PRODUCTO_PRUEBA (SKU, IdCategoria, Existencia)
VALUES ('LAP-HP-001', 1,  5),
       ('LAP-HP-001', 1,  3),        -- defecto: SKU duplicado
       ('CEL-XX-999', NULL, 2),      -- defecto: categoría ausente
       ('MON-XX-999', 4, -4);        -- defecto: stock negativo

-- Los mismos controles aplicados a la tabla de prueba: deben detectar los defectos
SELECT 'SKU duplicado' "Control",
       (SELECT COUNT(*) FROM #PRODUCTO_PRUEBA) "Evaluados",
       COUNT(*) "Con incidencia"                                 -- esperado: 2
FROM #PRODUCTO_PRUEBA P
WHERE (SELECT COUNT(*) FROM #PRODUCTO_PRUEBA P2 WHERE P2.SKU = P.SKU) > 1
UNION ALL
SELECT 'Categoria ausente', COUNT(*),
       SUM(CASE WHEN IdCategoria IS NULL THEN 1 ELSE 0 END)      -- esperado: 1
FROM #PRODUCTO_PRUEBA
UNION ALL
SELECT 'Stock negativo', COUNT(*),
       SUM(CASE WHEN Existencia < 0 THEN 1 ELSE 0 END)           -- esperado: 1
FROM #PRODUCTO_PRUEBA;

DROP TABLE #PRODUCTO_PRUEBA;

-- Conciliación con un céntimo de diferencia y con pedidos sin líneas.
DROP TABLE IF EXISTS #PEDIDO_PRUEBA;
DROP TABLE IF EXISTS #LINEA_PRUEBA;
CREATE TABLE #PEDIDO_PRUEBA (IdPedido INT PRIMARY KEY, Total DECIMAL(12,2), CostoEnvio DECIMAL(12,2));
CREATE TABLE #LINEA_PRUEBA (IdPedido INT, Cantidad INT, PrecioUnitario DECIMAL(12,2), DescuentoLinea DECIMAL(12,2));

INSERT INTO #PEDIDO_PRUEBA (IdPedido, Total, CostoEnvio)
VALUES (1, 110.01, 10.00),
       (2, 11.00, 10.00),
       (3, 110.02, 10.00),
       (4, 10.00, 10.00);

INSERT INTO #LINEA_PRUEBA (IdPedido, Cantidad, PrecioUnitario, DescuentoLinea)
VALUES (1, 1, 100.02, 0.00),
       (3, 1, 100.02, 0.00);

SELECT P.IdPedido, P.Total, R.TotalCalculado,
       CASE WHEN P.Total <> R.TotalCalculado THEN 1 ELSE 0 END [Con incidencia],
       CASE WHEN (P.Total <> R.TotalCalculado AND P.IdPedido IN (1, 2))
                 OR (P.Total = R.TotalCalculado AND P.IdPedido IN (3, 4))
            THEN 'OK' ELSE 'ERROR' END Resultado
FROM #PEDIDO_PRUEBA P
    CROSS APPLY (
        SELECT COALESCE(
            (SELECT CAST(SUM(L.Cantidad * L.PrecioUnitario - L.DescuentoLinea) AS DECIMAL(28,2))
             FROM #LINEA_PRUEBA L
             WHERE L.IdPedido = P.IdPedido), 0.00) + P.CostoEnvio TotalCalculado
    ) R
ORDER BY P.IdPedido;

DROP TABLE #LINEA_PRUEBA;
DROP TABLE #PEDIDO_PRUEBA;
GO


/* ====================================================================
   PRUEBAS DE ACEPTACIÓN P1 A P9
   P1 a P8: seleccionar y ejecutar cada bloque por separado con F5.
   P9: seguir la guía de este script para ejecutar los bloques en dos ventanas de SSMS.
   ==================================================================== */

/* ====================================================================
   P1. COMPRA VÁLIDA
   Estado inicial: cliente 2 activo y producto 26 con stock.
   Acción: comprar dos unidades del producto 26.
   Resultado esperado: un pedido Confirmado con una línea, un pago aprobado, un movimiento de salida y dos unidades menos de stock. La prueba se revierte.
   ==================================================================== */
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @StockAntes INT, @StockDespues INT, @Carrito INT, @Pedido INT;

    SELECT @StockAntes = Existencia FROM PRODUCTO WHERE IdProducto = 26;     -- Estado inicial.

    EXEC SP_CARRITO_CREAR 2, NULL, @Carrito OUTPUT;                           -- Acción.
    EXEC SP_CARRITO_AGREGAR @Carrito, 26, 2;
    EXEC SP_PEDIDO_COMPRAR @Carrito, 2, 1, 'Prueba P1', NULL, @Pedido OUTPUT;

    SELECT @StockDespues = Existencia FROM PRODUCTO WHERE IdProducto = 26;

    SELECT 'P1 Compra valida' "Prueba",                                     -- Resultado obtenido.
           @Pedido "Pedido creado",
           (SELECT Estado FROM PEDIDO WHERE IdPedido = @Pedido) "Estado",
           (SELECT COUNT(*) FROM PEDIDO_LINEA WHERE IdPedido = @Pedido) "Lineas",
           (SELECT Estado FROM PAGO WHERE IdPedido = @Pedido) "Pago",
           (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO WHERE IdPedido = @Pedido) "Movimientos",
           @StockAntes "Stock antes", @StockDespues "Stock despues",
           CASE WHEN @StockAntes - @StockDespues = 2
                     AND EXISTS (SELECT 1 FROM PEDIDO WHERE IdPedido = @Pedido AND Estado = 'Confirmado')
                     AND (SELECT COUNT(*) FROM PEDIDO_LINEA WHERE IdPedido = @Pedido) = 1
                     AND EXISTS (SELECT 1 FROM PEDIDO_LINEA
                                 WHERE IdPedido = @Pedido AND IdProducto = 26 AND Cantidad = 2)
                     AND EXISTS (SELECT 1 FROM PAGO WHERE IdPedido = @Pedido AND Estado = 'APROBADO')
                     AND EXISTS (SELECT 1 FROM ENVIO WHERE IdPedido = @Pedido)
                     AND (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO WHERE IdPedido = @Pedido) = 1
                     AND EXISTS (SELECT 1 FROM MOVIMIENTO_INVENTARIO
                                 WHERE IdPedido = @Pedido AND IdProducto = 26 AND Tipo = 'SALIDA' AND Cantidad = -2)
                THEN 'OK' ELSE 'ERROR' END "Resultado";

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO


/* ====================================================================
   P2. COMPRA SIN STOCK
   Estado inicial: producto 20 agotado.
   Acción: intentar comprar una unidad.
   Resultado esperado: error 50206, saldos iguales y ningún registro parcial.
   ==================================================================== */
DECLARE @Carrito INT, @Pedido INT, @Error INT, @Mensaje NVARCHAR(4000),
        @Stock20 INT, @Stock26 INT, @Pedidos INT, @Lineas INT,
        @Pagos INT, @Envios INT, @Movimientos INT, @Historial INT;

SELECT @Stock20 = Existencia FROM PRODUCTO WHERE IdProducto = 20;
SELECT @Stock26 = Existencia FROM PRODUCTO WHERE IdProducto = 26;
SELECT @Pedidos = (SELECT COUNT(*) FROM PEDIDO),
       @Lineas = (SELECT COUNT(*) FROM PEDIDO_LINEA),
       @Pagos = (SELECT COUNT(*) FROM PAGO),
       @Envios = (SELECT COUNT(*) FROM ENVIO),
       @Movimientos = (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO),
       @Historial = (SELECT COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL);

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC SP_CARRITO_CREAR 3, NULL, @Carrito OUTPUT;
    EXEC SP_CARRITO_AGREGAR @Carrito, 20, 1;
    EXEC SP_PEDIDO_COMPRAR @Carrito, 3, 1, 'Prueba P2', NULL, @Pedido OUTPUT;
END TRY
BEGIN CATCH
    SELECT @Error = ERROR_NUMBER(), @Mensaje = ERROR_MESSAGE();
END CATCH;

-- Fotografiar el estado antes de cualquier reversión externa de una compra inesperada.
SELECT 'P2' AS Prueba, @Error AS ErrorObtenido, @Mensaje AS Mensaje,
       @Stock20 AS Stock20Antes, S.Stock20 AS Stock20Despues,
       @Stock26 AS Stock26Antes, S.Stock26 AS Stock26Despues,
       D.Pedidos, D.Lineas, D.Pagos, D.Envios, D.Movimientos, D.Historial,
       CASE WHEN @Error = 50206 AND @Stock20 = 0
                 AND S.Stock20 = @Stock20 AND S.Stock26 = @Stock26
                 AND D.Pedidos = 0 AND D.Lineas = 0 AND D.Pagos = 0
                 AND D.Envios = 0 AND D.Movimientos = 0 AND D.Historial = 0
            THEN 'OK' ELSE 'ERROR' END AS Resultado
FROM (SELECT (SELECT Existencia FROM PRODUCTO WHERE IdProducto = 20) AS Stock20,
             (SELECT Existencia FROM PRODUCTO WHERE IdProducto = 26) AS Stock26) S
CROSS APPLY (SELECT (SELECT COUNT(*) FROM PEDIDO) - @Pedidos AS Pedidos,
                    (SELECT COUNT(*) FROM PEDIDO_LINEA) - @Lineas AS Lineas,
                    (SELECT COUNT(*) FROM PAGO) - @Pagos AS Pagos,
                    (SELECT COUNT(*) FROM ENVIO) - @Envios AS Envios,
                    (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO) - @Movimientos AS Movimientos,
                    (SELECT COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL) - @Historial AS Historial) D;

IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
GO


/* ====================================================================
   P3. PEDIDO DE DOS PRODUCTOS CON UNO AGOTADO
   Estado inicial: producto 26 con stock y producto 20 agotado.
   Acción: intentar comprar ambos productos en el mismo carrito.
   Resultado esperado: error 50206, saldos iguales y ningún registro parcial.
   ==================================================================== */
DECLARE @Carrito INT, @Pedido INT, @Error INT, @Mensaje NVARCHAR(4000),
        @Stock20 INT, @Stock26 INT, @Pedidos INT, @Lineas INT,
        @Pagos INT, @Envios INT, @Movimientos INT, @Historial INT;

SELECT @Stock20 = Existencia FROM PRODUCTO WHERE IdProducto = 20;
SELECT @Stock26 = Existencia FROM PRODUCTO WHERE IdProducto = 26;
SELECT @Pedidos = (SELECT COUNT(*) FROM PEDIDO),
       @Lineas = (SELECT COUNT(*) FROM PEDIDO_LINEA),
       @Pagos = (SELECT COUNT(*) FROM PAGO),
       @Envios = (SELECT COUNT(*) FROM ENVIO),
       @Movimientos = (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO),
       @Historial = (SELECT COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL);

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC SP_CARRITO_CREAR 4, NULL, @Carrito OUTPUT;
    EXEC SP_CARRITO_AGREGAR @Carrito, 26, 1;
    EXEC SP_CARRITO_AGREGAR @Carrito, 20, 1;
    EXEC SP_PEDIDO_COMPRAR @Carrito, 4, 1, 'Prueba P3', NULL, @Pedido OUTPUT;
END TRY
BEGIN CATCH
    SELECT @Error = ERROR_NUMBER(), @Mensaje = ERROR_MESSAGE();
END CATCH;

-- Fotografiar el estado antes de cualquier reversión externa de una compra inesperada.
SELECT 'P3' AS Prueba, @Error AS ErrorObtenido, @Mensaje AS Mensaje,
       @Stock20 AS Stock20Antes, S.Stock20 AS Stock20Despues,
       @Stock26 AS Stock26Antes, S.Stock26 AS Stock26Despues,
       D.Pedidos, D.Lineas, D.Pagos, D.Envios, D.Movimientos, D.Historial,
       CASE WHEN @Error = 50206 AND @Stock20 = 0 AND @Stock26 > 0
                 AND S.Stock20 = @Stock20 AND S.Stock26 = @Stock26
                 AND D.Pedidos = 0 AND D.Lineas = 0 AND D.Pagos = 0
                 AND D.Envios = 0 AND D.Movimientos = 0 AND D.Historial = 0
            THEN 'OK' ELSE 'ERROR' END AS Resultado
FROM (SELECT (SELECT Existencia FROM PRODUCTO WHERE IdProducto = 20) AS Stock20,
             (SELECT Existencia FROM PRODUCTO WHERE IdProducto = 26) AS Stock26) S
CROSS APPLY (SELECT (SELECT COUNT(*) FROM PEDIDO) - @Pedidos AS Pedidos,
                    (SELECT COUNT(*) FROM PEDIDO_LINEA) - @Lineas AS Lineas,
                    (SELECT COUNT(*) FROM PAGO) - @Pagos AS Pagos,
                    (SELECT COUNT(*) FROM ENVIO) - @Envios AS Envios,
                    (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO) - @Movimientos AS Movimientos,
                    (SELECT COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL) - @Historial AS Historial) D;

IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
GO


/* ====================================================================
   P4. CANCELACIÓN Y SEGUNDO INTENTO
   Estado inicial: pedido de prueba con tres unidades del producto 26.
   Acción: cancelar el pedido dos veces.
   Resultado esperado: la primera cancelación reintegra tres unidades. La segunda devuelve el error 50312 y el stock se mantiene. Queda un pedido cancelado.
   ==================================================================== */
DECLARE @Carrito INT, @Pedido INT, @StockInicial INT, @StockTrasCompra INT,
        @StockTrasCancelar INT, @Error INT, @Mensaje NVARCHAR(4000);

SELECT @StockInicial = Existencia FROM PRODUCTO WHERE IdProducto = 26;      -- Estado inicial.

EXEC SP_CARRITO_CREAR 1, NULL, @Carrito OUTPUT;
EXEC SP_CARRITO_AGREGAR @Carrito, 26, 3;
EXEC SP_PEDIDO_COMPRAR @Carrito, 1, 1, 'Prueba P4', NULL, @Pedido OUTPUT;
SELECT @StockTrasCompra = Existencia FROM PRODUCTO WHERE IdProducto = 26;

EXEC SP_PEDIDO_CANCELAR @Pedido, 'Prueba P4', 'Prueba de cancelacion';      -- Acción 1.
SELECT @StockTrasCancelar = Existencia FROM PRODUCTO WHERE IdProducto = 26;

BEGIN TRY
    EXEC SP_PEDIDO_CANCELAR @Pedido, 'Prueba P4', 'Segundo intento';        -- Acción 2.
    SET @Mensaje = 'Se cancelo DOS veces (no deberia)';
END TRY
BEGIN CATCH
    SELECT @Error = ERROR_NUMBER(), @Mensaje = ERROR_MESSAGE();
END CATCH

SELECT 'P4 Cancelacion' "Prueba", @Pedido "Pedido",                         -- Resultado obtenido.
       (SELECT Estado FROM PEDIDO WHERE IdPedido = @Pedido) "Estado",
       @StockInicial "Stock inicial", @StockTrasCompra "Tras comprar (-3)",
       @StockTrasCancelar "Tras cancelar (+3)",
       (SELECT Existencia FROM PRODUCTO WHERE IdProducto = 26) "Tras 2do intento",
       @Error "Error 2do intento", @Mensaje "Mensaje 2do intento",
       CASE WHEN @Error = 50312 AND @StockTrasCompra = @StockInicial - 3
             AND EXISTS (SELECT 1 FROM PEDIDO WHERE IdPedido = @Pedido
                         AND Estado = 'Cancelado' AND StockReintegrado = 1)
             AND EXISTS (SELECT 1 FROM PAGO WHERE IdPedido = @Pedido AND Estado = 'REEMBOLSADO')
             AND (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO
                  WHERE IdPedido = @Pedido AND IdProducto = 26 AND Tipo = 'ENTRADA') = 1
             AND EXISTS (SELECT 1 FROM MOVIMIENTO_INVENTARIO
                         WHERE IdPedido = @Pedido AND IdProducto = 26 AND Tipo = 'ENTRADA' AND Cantidad = 3)
             AND @StockTrasCancelar = @StockInicial
             AND (SELECT Existencia FROM PRODUCTO WHERE IdProducto = 26) = @StockInicial
            THEN 'OK: stock devuelto una sola vez' ELSE 'ERROR' END "Resultado";
GO


/* ====================================================================
   P5. TRANSICIÓN INVÁLIDA
   Estado inicial: pedido 30 en estado Confirmado.
   Acción: intentar pasarlo directamente a Entregado.
   Resultado esperado: error 50303 y el pedido permanece Confirmado.
   ==================================================================== */
DECLARE @EstadoAntes VARCHAR(20), @HistorialAntes INT, @Error INT, @Mensaje NVARCHAR(4000);

SELECT @HistorialAntes = COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL WHERE IdPedido = 30;
SELECT @EstadoAntes = Estado FROM PEDIDO WHERE IdPedido = 30;               -- Estado inicial.

BEGIN TRY
    EXEC SP_PEDIDO_CAMBIAR_ESTADO 30, 'Entregado', 'Prueba P5';             -- Acción.
    SET @Mensaje = 'Cambio de estado SE HIZO (no deberia)';
END TRY
BEGIN CATCH
    SELECT @Error = ERROR_NUMBER(), @Mensaje = ERROR_MESSAGE();
END CATCH

SELECT 'P5 Transicion invalida' "Prueba", @Error "Error obtenido", @Mensaje "Mensaje obtenido",      -- Resultado obtenido.
       @EstadoAntes "Estado antes", (SELECT Estado FROM PEDIDO WHERE IdPedido = 30) "Estado despues",
       CASE WHEN @Error = 50303 AND @EstadoAntes = 'Confirmado'
             AND (SELECT Estado FROM PEDIDO WHERE IdPedido = 30) = @EstadoAntes
             AND (SELECT COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL WHERE IdPedido = 30) = @HistorialAntes
            THEN 'OK: rechazada' ELSE 'ERROR' END "Resultado";
GO


/* ====================================================================
   P6. CAMBIO DE PRECIO E HISTORIAL
   Estado inicial: producto 1 con ventas registradas.
   Acción: subir el precio del catálogo un 10 %.
   Resultado esperado: el precio guardado en las líneas y el ingreso histórico se mantienen. La prueba se revierte.
   ==================================================================== */
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @PrecioLineasAntes DECIMAL(14,2), @IngresoAntes DECIMAL(14,2),
            @PrecioNuevo DECIMAL(12,2), @Filas INT,
            @Nombre VARCHAR(120), @Marca INT, @Cat INT, @Costo DECIMAL(12,2), @Min INT;

    -- Estado inicial.
    DECLARE @LineasAntes TABLE (
        IdPedido INT, NumeroLinea INT, PrecioUnitario DECIMAL(12,2),
        PRIMARY KEY (IdPedido, NumeroLinea)
    );
    INSERT INTO @LineasAntes (IdPedido, NumeroLinea, PrecioUnitario)
    SELECT IdPedido, NumeroLinea, PrecioUnitario FROM PEDIDO_LINEA WHERE IdProducto = 1;
    SELECT @PrecioLineasAntes = SUM(PrecioUnitario) FROM @LineasAntes;
    SELECT @IngresoAntes = SUM(IngresoNeto) FROM VW_LINEAS_VENDIDAS WHERE IdProducto = 1;
    SELECT @Nombre = Nombre, @Marca = IdMarca, @Cat = IdCategoria, @Costo = Costo,
           @Min = StockMinimo, @PrecioNuevo = Precio * 1.10
    FROM PRODUCTO WHERE IdProducto = 1;

    -- Acción.
    EXEC SP_PRODUCTO_ACTUALIZAR 1, @Nombre, NULL, @Marca, @Cat, @PrecioNuevo, @Costo, @Min,
                                @FilasActualizadas = @Filas OUTPUT;

    -- Resultado obtenido.
    SELECT 'P6 Cambio de precio' "Prueba",
           (SELECT Precio FROM PRODUCTO WHERE IdProducto = 1) "Precio catalogo nuevo",
           @PrecioLineasAntes "Precios en lineas antes",
           (SELECT SUM(PrecioUnitario) FROM PEDIDO_LINEA WHERE IdProducto = 1) "Precios en lineas despues",
           @IngresoAntes "Ingreso historico antes",
           (SELECT SUM(IngresoNeto) FROM VW_LINEAS_VENDIDAS WHERE IdProducto = 1) "Ingreso historico despues",
           CASE WHEN @Filas = 1
                     AND (SELECT Precio FROM PRODUCTO WHERE IdProducto = 1) = @PrecioNuevo
                     AND EXISTS (SELECT 1 FROM @LineasAntes)
                     AND NOT EXISTS (
                         SELECT IdPedido, NumeroLinea, PrecioUnitario FROM @LineasAntes
                         EXCEPT
                         SELECT IdPedido, NumeroLinea, PrecioUnitario FROM PEDIDO_LINEA WHERE IdProducto = 1
                     )
                     AND NOT EXISTS (
                         SELECT IdPedido, NumeroLinea, PrecioUnitario FROM PEDIDO_LINEA WHERE IdProducto = 1
                         EXCEPT
                         SELECT IdPedido, NumeroLinea, PrecioUnitario FROM @LineasAntes
                     )
                     AND (SELECT SUM(IngresoNeto) FROM VW_LINEAS_VENDIDAS WHERE IdProducto = 1) = @IngresoAntes
            THEN 'OK: el historial no cambio' ELSE 'ERROR' END "Resultado";

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO


/* ====================================================================
   P7. DUPLICADOS RECHAZADOS
   Acción: repetir una reseña del mismo cliente y producto e intentar crear un producto con un SKU existente.
   Resultado esperado: errores 50114 y 50021, respectivamente. Los conteos se mantienen.
   ==================================================================== */
DECLARE @Cliente INT, @Producto INT, @Id INT,
        @ResenasAntes INT, @ProductosAntes INT,
        @ErrorA INT, @ErrorB INT, @MensajeA NVARCHAR(4000), @MensajeB NVARCHAR(4000);

SELECT TOP 1 @Cliente = IdCliente, @Producto = IdProducto FROM RESENA ORDER BY IdResena;  -- Estado inicial.
SELECT @ResenasAntes = COUNT(*) FROM RESENA;
SELECT @ProductosAntes = COUNT(*) FROM PRODUCTO;

BEGIN TRY                                                                   -- Acción A.
    EXEC SP_RESENA_INSERTAR @Cliente, @Producto, 5, 'Reseña repetida', NULL, @Id OUTPUT;
    SET @MensajeA = 'Se inserto el duplicado (no deberia)';
END TRY
BEGIN CATCH
    SELECT @ErrorA = ERROR_NUMBER(), @MensajeA = ERROR_MESSAGE();
END CATCH

BEGIN TRY                                                                   -- Acción B.
    EXEC SP_PRODUCTO_INSERTAR 'LAP-HP-001', 'Copia', NULL, 1, 1, 1000, 500, 1, @Id OUTPUT;
    SET @MensajeB = 'Se inserto el SKU duplicado (no deberia)';
END TRY
BEGIN CATCH
    SELECT @ErrorB = ERROR_NUMBER(), @MensajeB = ERROR_MESSAGE();
END CATCH

SELECT 'P7 Duplicados' "Prueba",                                            -- Resultado obtenido.
       @ErrorA "Error reseña", @ErrorB "Error SKU",
       @MensajeA "Reseña duplicada", @MensajeB "SKU duplicado",
       CASE WHEN @ErrorA = 50114 AND @ErrorB = 50021
             AND (SELECT COUNT(*) FROM RESENA) = @ResenasAntes
             AND (SELECT COUNT(*) FROM PRODUCTO) = @ProductosAntes
            THEN 'OK: ambos rechazados' ELSE 'ERROR' END "Resultado";
GO


/* ====================================================================
   P8. AUDITORÍA DE VARIAS FILAS
   Acción: cambiar el costo de los cinco teclados de la categoría 5 en un solo UPDATE.
   Resultado esperado: cinco filas de auditoría con el valor anterior y el nuevo. La prueba se revierte.
   ==================================================================== */
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @AuditoriaAntes INT, @Cambiados INT;
    DECLARE @CostosAntes TABLE (IdProducto INT PRIMARY KEY, Costo DECIMAL(12,2));

    INSERT INTO @CostosAntes (IdProducto, Costo)
    SELECT IdProducto, Costo FROM PRODUCTO WHERE IdCategoria = 5;
    SELECT @AuditoriaAntes = ISNULL(MAX(IdAuditoria), 0) FROM AUDITORIA_PRODUCTO;              -- Estado inicial.

    UPDATE PRODUCTO SET Costo = Costo + 100 WHERE IdCategoria = 5;          -- Acción.
    SET @Cambiados = @@ROWCOUNT;

    SELECT 'P8 Trigger varias filas' "Prueba",                              -- Resultado obtenido.
           @Cambiados "Productos cambiados",
           (SELECT COUNT(*) FROM AUDITORIA_PRODUCTO WHERE IdAuditoria > @AuditoriaAntes) "Filas de auditoria nuevas",
           CASE WHEN @Cambiados = 5
                     AND (SELECT COUNT(*) FROM AUDITORIA_PRODUCTO WHERE IdAuditoria > @AuditoriaAntes) = @Cambiados
                     AND NOT EXISTS (
                         SELECT 1 FROM @CostosAntes C
                         WHERE NOT EXISTS (
                             SELECT 1 FROM AUDITORIA_PRODUCTO A
                             WHERE A.IdAuditoria > @AuditoriaAntes AND A.IdProducto = C.IdProducto
                               AND A.Campo = 'Costo'
                               AND TRY_CONVERT(DECIMAL(12,2), A.ValorAnterior) = C.Costo
                               AND TRY_CONVERT(DECIMAL(12,2), A.ValorNuevo) = C.Costo + 100
                               AND A.Fecha IS NOT NULL AND A.Usuario IS NOT NULL
                         )
                     )
                THEN 'OK: una fila por producto' ELSE 'ERROR' END "Resultado";

    SELECT IdProducto, Campo, ValorAnterior, ValorNuevo, Fecha, Usuario
    FROM AUDITORIA_PRODUCTO
    WHERE IdAuditoria > @AuditoriaAntes
    ORDER BY IdAuditoria DESC;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO


/* ====================================================================
   P9. DOS COMPRAS SIMULTÁNEAS DE LA ÚLTIMA UNIDAD
   Abrir 07_2_2_prueba9_sesion_A.sql en la ventana A y 07_2_3_prueba9_sesion_B.sql en la ventana B.
   Usar la misma base de muestra en ambas ventanas, sin otras operaciones concurrentes.
   Ejecutar un bloque a la vez. Mantener abierta la misma ventana A porque contiene #P9.

   1. A: ejecutar el paso 1. Anotar IdPrueba e IdPedidoA. La transacción queda abierta.
   2. B: pegar el IdPrueba obtenido en A y ejecutar el paso 2. B debe quedar esperando.
   3. A: mientras B espera, ejecutar solo el paso 3 para confirmar la compra.
   4. B: comprobar el error 50206 y el resultado OK. Después ejecutar el paso 4 en A.
      A debe mostrar StockFinal = 0, un registro nuevo por cada conteo y Resultado = OK.
      Guardar las capturas de ambas ventanas antes de continuar.
   5. A: ejecutar el paso 5. Capturar StockRestaurado = 1. El pedido de A queda cancelado.

   Si B termina antes del paso 3, revisar su resultado. Si A aún tiene la transacción
   abierta, ejecutar ROLLBACK TRANSACTION en A antes de volver a iniciar la prueba.
   ==================================================================== */


/* ====================================================================
   ÍNDICES: EVIDENCIA DE LECTURAS LÓGICAS
   Ejecutar las consultas con STATISTICS IO y consultar las lecturas lógicas en la pestaña Mensajes. Para incluir el plan real, presionar Ctrl+M antes de ejecutar.
   Con pocos datos, SQL Server puede preferir recorrer la tabla.
   ==================================================================== */
SET STATISTICS IO ON;

-- IX_PEDIDO_IdCliente. Pedidos de un cliente.
SELECT IdPedido, Fecha, Total FROM PEDIDO WHERE IdCliente = 4;

-- IX_PEDIDO_Fecha_Estado. Pedidos por fecha y estado.
SELECT IdPedido, Fecha, Estado FROM PEDIDO
WHERE Fecha >= '2026-11-01' AND Fecha < '2026-12-01' AND Estado = 'Entregado';

-- IX_PEDIDO_LINEA_IdProducto. Líneas de un producto.
SELECT IdPedido, NumeroLinea, Cantidad FROM PEDIDO_LINEA WHERE IdProducto = 26;

-- IX_PRODUCTO_IdCategoria. Productos de una categoría.
SELECT IdProducto, SKU, IdCategoria FROM PRODUCTO WHERE IdCategoria = 6;

SET STATISTICS IO OFF;
GO
