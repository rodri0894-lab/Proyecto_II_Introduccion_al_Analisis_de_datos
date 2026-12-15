/* ====================================================================
   07_2_3_prueba9_sesion_B.sql — VENTANA B DE SSMS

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
   PASO 2. INTENTAR COMPRAR LA MISMA UNIDAD DESDE B
 ==================================================================== */
USE TIENDA_TECNOLOGIA;
DECLARE @IdPrueba VARCHAR(36) = '<IdPrueba de la ventana A>';
IF TRY_CONVERT(UNIQUEIDENTIFIER, @IdPrueba) IS NULL
    THROW 51004, 'Pegue el IdPrueba devuelto por la ventana A en el paso 1.', 1;
DECLARE @Responsable VARCHAR(80) = CONCAT('P9 B ', @IdPrueba);
DECLARE @Carrito INT, @Pedido INT, @Error INT, @Mensaje NVARCHAR(4000);
IF @@TRANCOUNT <> 0 THROW 51003, 'Cierre la transaccion anterior antes de iniciar P9.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC SP_CARRITO_CREAR 6, NULL, @Carrito OUTPUT;
    EXEC SP_CARRITO_AGREGAR @Carrito, 15, 1;
    EXEC SP_PEDIDO_COMPRAR @Carrito, 6, 1, @Responsable, NULL, @Pedido OUTPUT;
END TRY
BEGIN CATCH
    SELECT @Error = ERROR_NUMBER(), @Mensaje = ERROR_MESSAGE();
END CATCH;

IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
SELECT @Error AS ErrorObtenido, @Mensaje AS Mensaje,
        CASE WHEN @Error = 50206 THEN 'OK' ELSE 'ERROR' END AS Resultado;
GO
