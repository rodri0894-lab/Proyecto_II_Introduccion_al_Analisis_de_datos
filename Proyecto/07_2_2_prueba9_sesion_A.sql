/* ====================================================================
   07_2_2_prueba9_sesion_A.sql — VENTANA A DE SSMS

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
   PASO 1. COMPRAR LA ÚLTIMA UNIDAD Y DEJAR ABIERTA LA TRANSACCIÓN
 ==================================================================== */
USE TIENDA_TECNOLOGIA;
IF @@TRANCOUNT <> 0 THROW 51001, 'Cierre la transaccion anterior antes de iniciar P9.', 1;
IF NOT EXISTS (SELECT 1 FROM PRODUCTO WHERE IdProducto = 15 AND Existencia = 1)
    THROW 51002, 'P9 requiere una unidad del producto 15.', 1;

DROP TABLE IF EXISTS #P9;
SELECT CONVERT(VARCHAR(36), NEWID()) AS IdPrueba,
        CAST(NULL AS INT) AS IdPedidoA,
        (SELECT COUNT(*) FROM PEDIDO) AS PedidosAntes,
        (SELECT COUNT(*) FROM PEDIDO_LINEA) AS LineasAntes,
        (SELECT COUNT(*) FROM PAGO) AS PagosAntes,
        (SELECT COUNT(*) FROM ENVIO) AS EnviosAntes,
        (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO) AS MovimientosAntes,
        (SELECT COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL) AS HistorialAntes
INTO #P9;

DECLARE @Carrito INT, @Pedido INT, @Responsable VARCHAR(80);
SELECT @Responsable = CONCAT('P9 A ', IdPrueba) FROM #P9;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC SP_CARRITO_CREAR 5, NULL, @Carrito OUTPUT;
    EXEC SP_CARRITO_AGREGAR @Carrito, 15, 1;
    EXEC SP_PEDIDO_COMPRAR @Carrito, 5, 1, @Responsable, NULL, @Pedido OUTPUT;
    UPDATE #P9 SET IdPedidoA = @Pedido;
    SELECT IdPrueba, IdPedidoA FROM #P9;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

/* ====================================================================
   PASO 3. CONFIRMAR LA COMPRA MIENTRAS B ESTÁ ESPERANDO
 ==================================================================== */
COMMIT TRANSACTION;
GO

/* ====================================================================
   PASO 4. COMPROBAR LA COMPRA DESPUÉS DE QUE TERMINE B
 ==================================================================== */
SELECT T.IdPedidoA, P.Existencia AS StockFinal,
        D.Pedidos, D.Lineas, D.Pagos, D.Envios, D.Movimientos, D.Historial,
        CASE WHEN P.Existencia = 0
                AND D.Pedidos = 1 AND D.Lineas = 1 AND D.Pagos = 1
                AND D.Envios = 1 AND D.Movimientos = 1 AND D.Historial = 1
                AND EXISTS (
                    SELECT 1 FROM PEDIDO_LINEA L
                    WHERE L.IdPedido = T.IdPedidoA AND L.IdProducto = 15 AND L.Cantidad = 1
                )
            THEN 'OK' ELSE 'ERROR' END AS Resultado
FROM #P9 T
    CROSS JOIN PRODUCTO P
    CROSS APPLY (SELECT
        (SELECT COUNT(*) FROM PEDIDO) - T.PedidosAntes AS Pedidos,
        (SELECT COUNT(*) FROM PEDIDO_LINEA) - T.LineasAntes AS Lineas,
        (SELECT COUNT(*) FROM PAGO) - T.PagosAntes AS Pagos,
        (SELECT COUNT(*) FROM ENVIO) - T.EnviosAntes AS Envios,
        (SELECT COUNT(*) FROM MOVIMIENTO_INVENTARIO) - T.MovimientosAntes AS Movimientos,
        (SELECT COUNT(*) FROM PEDIDO_ESTADO_HISTORIAL) - T.HistorialAntes AS Historial
    ) D
WHERE P.IdProducto = 15;
GO

/* ====================================================================
   PASO 5. CANCELAR EL PEDIDO Y COMPROBAR QUE SE REPUSO LA UNIDAD
 ==================================================================== */
DECLARE @PedidoA INT;
SELECT @PedidoA = IdPedidoA FROM #P9;
IF EXISTS (SELECT 1 FROM PEDIDO WHERE IdPedido = @PedidoA AND Estado = 'Confirmado')
    EXEC SP_PEDIDO_CANCELAR @PedidoA, 'Limpieza P9', 'Pedido de prueba de concurrencia';
SELECT Existencia AS StockRestaurado FROM PRODUCTO WHERE IdProducto = 15;
DROP TABLE #P9;
GO
