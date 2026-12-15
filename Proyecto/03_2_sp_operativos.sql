/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 03_2: SP OPERATIVOS DE COMPRA Y SEGUIMIENTO
  - Gestiona promociones, reseñas, carritos, compras, cambios de estado y cancelaciones.
  - Consulta el detalle de un pedido y el historial de pedidos por cliente.

  REGLAS DEL NEGOCIO
  - Se aplica el mayor descuento vigente entre las promociones del producto y de su categoría.
  - El envío cuesta ₡2 500 y es gratuito si el subtotal después del descuento alcanza ₡100 000.
  - La compra registra el pago simulado y crea el pedido en estado Confirmado.
  - El seguimiento sigue la secuencia Pendiente, Confirmado, En preparación, Enviado y Entregado.
  - La cancelación se permite antes del envío y reintegra el stock una sola vez.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   A. PROMOCIONES
   Cada promoción se asocia a un producto, a una categoría o a ambos.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_PROMOCION_INSERTAR
    @Nombre               VARCHAR(80),
    @IdProducto           INT = NULL,
    @IdCategoria          INT = NULL,
    @PorcentajeDescuento  DECIMAL(5,2),
    @FechaInicio          DATE,
    @FechaFin             DATE,
    @IdPromocion          INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50104, 'El nombre de la promocion es obligatorio.', 1;

    -- Validación 1: debe aplicar a algo
    IF @IdProducto IS NULL AND @IdCategoria IS NULL
        THROW 50101, 'La promocion debe aplicar a un producto o a una categoria.', 1;

    -- Validación 2: porcentaje razonable (evita cobros negativos)
    IF @PorcentajeDescuento IS NULL
       OR @PorcentajeDescuento <= 0 OR @PorcentajeDescuento > 90
        THROW 50102, 'El descuento debe ser mayor que 0 y como maximo 90%.', 1;

    -- Validación 3: fechas en orden
    IF @FechaInicio IS NULL OR @FechaFin IS NULL
       OR @FechaFin < @FechaInicio
        THROW 50103, 'Las fechas son obligatorias y la fecha final no puede ser anterior a la inicial.', 1;

    INSERT INTO PROMOCION (Nombre, IdProducto, IdCategoria, PorcentajeDescuento, FechaInicio, FechaFin)
    VALUES (@Nombre, @IdProducto, @IdCategoria, @PorcentajeDescuento, @FechaInicio, @FechaFin);

    SET @IdPromocion = SCOPE_IDENTITY();
END
GO


/* ====================================================================
   B. RESEÑAS
   La calificación va de 1 a 5. Cada cliente puede reseñar una vez cada producto.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_RESENA_INSERTAR
    @IdCliente     INT,
    @IdProducto    INT,
    @Calificacion  TINYINT,
    @Comentario    VARCHAR(300) = NULL,
    @Fecha         DATETIME = NULL,               -- NULL = ahora (para cargar históricos)
    @IdResena      INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Calificacion IS NULL OR @Calificacion NOT BETWEEN 1 AND 5
        THROW 50111, 'La calificacion debe estar entre 1 y 5.', 1;

    IF NOT EXISTS (SELECT 1 FROM CLIENTE WHERE IdCliente = @IdCliente AND Activo = 1)
        THROW 50112, 'El cliente no existe o esta inactivo.', 1;

    IF NOT EXISTS (SELECT 1 FROM PRODUCTO WHERE IdProducto = @IdProducto)
        THROW 50113, 'El producto no existe.', 1;

    -- Un cliente puede reseñar una vez cada producto.
    IF EXISTS (SELECT 1 FROM RESENA WHERE IdCliente = @IdCliente AND IdProducto = @IdProducto)
        THROW 50114, 'El cliente ya reseño este producto. Solo se permite una reseña por producto.', 1;

    INSERT INTO RESENA (IdCliente, IdProducto, Calificacion, Comentario, Fecha)
    VALUES (@IdCliente, @IdProducto, @Calificacion, @Comentario, ISNULL(@Fecha, GETDATE()));

    SET @IdResena = SCOPE_IDENTITY();
END
GO


/* ====================================================================
   C. CARRITO
   Un producto aparece una sola vez por carrito. Al agregarlo nuevamente se suma la cantidad.
   ==================================================================== */

-- C1. Crear un carrito vacio para un cliente
CREATE OR ALTER PROCEDURE SP_CARRITO_CREAR
    @IdCliente  INT,
    @Fecha      DATETIME = NULL,
    @IdCarrito  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM CLIENTE WHERE IdCliente = @IdCliente AND Activo = 1)
        THROW 50121, 'El cliente no existe o esta inactivo.', 1;

    INSERT INTO CARRITO (IdCliente, FechaCreacion)
    VALUES (@IdCliente, ISNULL(@Fecha, GETDATE()));

    SET @IdCarrito = SCOPE_IDENTITY();
END
GO

-- C2. Agregar un producto (si ya esta, suma la cantidad)
CREATE OR ALTER PROCEDURE SP_CARRITO_AGREGAR
    @IdCarrito   INT,
    @IdProducto  INT,
    @Cantidad    INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Cantidad IS NULL OR @Cantidad <= 0
        THROW 50122, 'La cantidad debe ser mayor que cero.', 1;

    IF NOT EXISTS (SELECT 1 FROM CARRITO WHERE IdCarrito = @IdCarrito AND Estado = 'ABIERTO')
        THROW 50123, 'El carrito no existe o ya no esta abierto.', 1;

    IF NOT EXISTS (SELECT 1 FROM PRODUCTO WHERE IdProducto = @IdProducto AND Activo = 1)
        THROW 50124, 'El producto no existe o esta inactivo.', 1;

    -- ¿Ya esta en el carrito? -> sumar. Si no -> insertar.
    IF EXISTS (SELECT 1 FROM CARRITO_LINEA WHERE IdCarrito = @IdCarrito AND IdProducto = @IdProducto)
        UPDATE CARRITO_LINEA
        SET Cantidad = Cantidad + @Cantidad
        WHERE IdCarrito = @IdCarrito AND IdProducto = @IdProducto;
    ELSE
        INSERT INTO CARRITO_LINEA (IdCarrito, IdProducto, Cantidad)
        VALUES (@IdCarrito, @IdProducto, @Cantidad);
END
GO

-- C3. Modificar la cantidad de un producto del carrito
CREATE OR ALTER PROCEDURE SP_CARRITO_MODIFICAR
    @IdCarrito   INT,
    @IdProducto  INT,
    @Cantidad    INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Cantidad IS NULL OR @Cantidad <= 0
        THROW 50125, 'La cantidad debe ser mayor que cero. Para quitarlo use SP_CARRITO_RETIRAR.', 1;

    UPDATE CL
    SET Cantidad = @Cantidad
    FROM CARRITO_LINEA CL
        INNER JOIN CARRITO C ON C.IdCarrito = CL.IdCarrito
    WHERE CL.IdCarrito = @IdCarrito
      AND CL.IdProducto = @IdProducto
      AND C.Estado = 'ABIERTO';

    IF @@ROWCOUNT = 0                                           -- 0 filas = no estaba
        THROW 50126, 'Ese producto no esta en un carrito abierto.', 1;
END
GO

-- C4. Retirar un producto del carrito
CREATE OR ALTER PROCEDURE SP_CARRITO_RETIRAR
    @IdCarrito   INT,
    @IdProducto  INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM CARRITO WHERE IdCarrito = @IdCarrito AND Estado = 'ABIERTO')
        THROW 50123, 'El carrito no existe o ya no esta abierto.', 1;

    DELETE FROM CARRITO_LINEA
    WHERE IdCarrito = @IdCarrito AND IdProducto = @IdProducto;

    IF @@ROWCOUNT = 0
        THROW 50126, 'Ese producto no esta en el carrito.', 1;
END
GO

-- C5. Ver el carrito: líneas + subtotal, descuento vigente, envío y total
CREATE OR ALTER PROCEDURE SP_CARRITO_VER
    @IdCarrito INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Subtotal  DECIMAL(12,2),
            @Descuento DECIMAL(12,2),
            @Envio     DECIMAL(12,2);

    IF NOT EXISTS (SELECT 1 FROM CARRITO WHERE IdCarrito = @IdCarrito)
        THROW 50127, 'El carrito no existe.', 1;

    -- Resultado 1: las líneas
    SELECT CL.IdProducto, V.SKU, V.Nombre, CL.Cantidad, V.Precio,
           V.PorcentajeDescuento,
           CAST(CL.Cantidad * V.Precio * V.PorcentajeDescuento / 100.0 AS DECIMAL(12,2)) "Descuento",
           CL.Cantidad * V.Precio
           - CAST(CL.Cantidad * V.Precio * V.PorcentajeDescuento / 100.0
                  AS DECIMAL(12,2)) "Total linea",
           V.Existencia, V.Disponibilidad
    FROM CARRITO_LINEA CL
        INNER JOIN VW_CATALOGO_PRODUCTO V ON V.IdProducto = CL.IdProducto
    WHERE CL.IdCarrito = @IdCarrito;

    -- Totales del carrito.
    SELECT @Subtotal  = ISNULL(SUM(CL.Cantidad * V.Precio), 0),
           @Descuento = ISNULL(SUM(CAST(CL.Cantidad * V.Precio * V.PorcentajeDescuento / 100.0
                                        AS DECIMAL(12,2))), 0)
    FROM CARRITO_LINEA CL
        INNER JOIN VW_CATALOGO_PRODUCTO V ON V.IdProducto = CL.IdProducto
    WHERE CL.IdCarrito = @IdCarrito;

    -- Regla de envío
    SET @Envio = CASE WHEN @Subtotal = 0 THEN 0
                      WHEN @Subtotal - @Descuento >= 100000 THEN 0    -- envío gratis
                      ELSE 2500 END;

    -- Resultado 2: el resumen
    SELECT @Subtotal "Subtotal", @Descuento "Descuento", @Envio "Envio",
           @Subtotal - @Descuento + @Envio "Total a pagar";
END
GO


/* ====================================================================
   D. COMPRA
   Valida el carrito y registra el pedido, el pago simulado, el envío y los movimientos en una sola transacción. Conserva el precio, costo y descuento de cada línea.
   Si una compra concurrente agota un producto, la restricción de existencias impide el stock negativo y se revierte la compra completa.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_PEDIDO_COMPRAR
    @IdCarrito     INT,
    @IdDireccion   INT,
    @IdMetodoPago  INT,
    @Responsable   VARCHAR(80) = 'Sistema web',
    @Fecha         DATETIME = NULL,               -- NULL = ahora (para cargar históricos)
    @IdPedido      INT OUTPUT                     -- devuelve el número de pedido creado
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdCliente  INT,
            @CantidadLineas INT,
            @Dia        DATE,
            @Subtotal   DECIMAL(12,2),
            @Descuento  DECIMAL(12,2),
            @Envio      DECIMAL(12,2),
            @Total      DECIMAL(12,2),
            @SkuSinStock VARCHAR(20),
            @Mensaje    NVARCHAR(400);

    SET @Fecha = ISNULL(@Fecha, GETDATE());
    SET @Dia   = CAST(@Fecha AS DATE);            -- para ver que promo estaba vigente ese día

    IF @Responsable IS NULL OR LTRIM(RTRIM(@Responsable)) = ''
        THROW 50207, 'El responsable es obligatorio.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Validaciones dentro de la transacción.

        -- V1. Bloquear el carrito y comprobar que existe y esta abierto
        SELECT @IdCliente = IdCliente
        FROM CARRITO WITH (UPDLOCK, HOLDLOCK)
        WHERE IdCarrito = @IdCarrito AND Estado = 'ABIERTO';

        IF @IdCliente IS NULL
            THROW 50201, 'El carrito no existe o ya fue comprado.', 1;

        -- V2. Comprobar y proteger todas las líneas durante la compra
        SELECT @CantidadLineas = COUNT(*)
        FROM CARRITO_LINEA WITH (UPDLOCK, HOLDLOCK)
        WHERE IdCarrito = @IdCarrito;

        IF @CantidadLineas = 0
            THROW 50202, 'El carrito esta vacio.', 1;

        -- V3. La dirección es del cliente y esta activa
        IF NOT EXISTS (SELECT 1 FROM DIRECCION
                       WHERE IdDireccion = @IdDireccion AND IdCliente = @IdCliente AND Activa = 1)
            THROW 50203, 'La direccion no existe, no es del cliente o esta inactiva.', 1;

        -- V4. El medio de pago existe y esta activo
        IF NOT EXISTS (SELECT 1 FROM METODO_PAGO WHERE IdMetodoPago = @IdMetodoPago AND Activo = 1)
            THROW 50204, 'El medio de pago no existe o esta inactivo.', 1;

        -- V5. Todos los productos estan activos
        IF EXISTS (SELECT 1
                   FROM CARRITO_LINEA CL
                       INNER JOIN PRODUCTO P ON P.IdProducto = CL.IdProducto
                   WHERE CL.IdCarrito = @IdCarrito AND P.Activo = 0)
            THROW 50205, 'El carrito tiene un producto inactivo.', 1;

        -- V6. Hay stock para TODAS las líneas (mensaje claro con el SKU)
        SELECT TOP 1 @SkuSinStock = P.SKU
        FROM CARRITO_LINEA CL
            INNER JOIN PRODUCTO P ON P.IdProducto = CL.IdProducto
        WHERE CL.IdCarrito = @IdCarrito
          AND P.Existencia < CL.Cantidad;

        IF @SkuSinStock IS NOT NULL
        BEGIN
            SET @Mensaje = 'No hay stock suficiente del producto ' + @SkuSinStock
                         + '. No se realizo la compra.';
            THROW 50206, @Mensaje, 1;
        END

        -- Registro de la compra dentro de la transacción.

            -- 1. Descontar stock de TODAS las líneas (UPDATE con JOIN)
            -- La restricción de existencias impide el stock negativo.
            UPDATE P
            SET Existencia = P.Existencia - CL.Cantidad
            FROM PRODUCTO P
                INNER JOIN CARRITO_LINEA CL ON CL.IdProducto = P.IdProducto
            WHERE CL.IdCarrito = @IdCarrito;

            -- 2. Encabezado del pedido (los totales se calculan en el paso 4)
            INSERT INTO PEDIDO (IdCliente, IdDireccion, IdMetodoPago, Fecha, Estado)
            VALUES (@IdCliente, @IdDireccion, @IdMetodoPago, @Fecha, 'Confirmado');

            SET @IdPedido = SCOPE_IDENTITY();

            -- 3. Líneas con precio, costo y descuento DEL DÍA (históricos)
            -- D contiene el mayor descuento vigente en la fecha del pedido.
            INSERT INTO PEDIDO_LINEA (IdPedido, NumeroLinea, IdProducto, Cantidad,
                                      PrecioUnitario, CostoUnitario, DescuentoLinea)
            SELECT @IdPedido,
                   ROW_NUMBER() OVER (ORDER BY CL.IdProducto),
                   CL.IdProducto,
                   CL.Cantidad,
                   P.Precio,
                   P.Costo,
                   CAST(CL.Cantidad * P.Precio * ISNULL(D.Porcentaje, 0) / 100.0 AS DECIMAL(12,2))
            FROM CARRITO_LINEA CL
                INNER JOIN PRODUCTO P ON P.IdProducto = CL.IdProducto
                LEFT JOIN (SELECT P2.IdProducto, MAX(PR.PorcentajeDescuento) Porcentaje
                           FROM PRODUCTO P2
                               INNER JOIN PROMOCION PR ON PR.IdProducto = P2.IdProducto
                                                       OR PR.IdCategoria = P2.IdCategoria
                           WHERE PR.Activo = 1
                             AND @Dia BETWEEN PR.FechaInicio AND PR.FechaFin
                           GROUP BY P2.IdProducto) D ON D.IdProducto = P.IdProducto
            WHERE CL.IdCarrito = @IdCarrito;

            -- 4. Totales del pedido (desde las líneas recién creadas)
            SELECT @Subtotal  = SUM(Cantidad * PrecioUnitario),
                   @Descuento = SUM(DescuentoLinea)
            FROM PEDIDO_LINEA
            WHERE IdPedido = @IdPedido;

            SET @Envio = CASE WHEN @Subtotal - @Descuento >= 100000 THEN 0 ELSE 2500 END;
            SET @Total = @Subtotal - @Descuento + @Envio;

            UPDATE PEDIDO
            SET Subtotal = @Subtotal, Descuento = @Descuento,
                CostoEnvio = @Envio, Total = @Total
            WHERE IdPedido = @IdPedido;

            -- 5. Pago simulado (aprobado)
            INSERT INTO PAGO (IdPedido, IdMetodoPago, Monto, Fecha, Estado, Referencia)
            VALUES (@IdPedido, @IdMetodoPago, @Total, @Fecha, 'APROBADO',
                    'SIM-' + CAST(@IdPedido AS VARCHAR(10)));

            -- 6. Envío (aun sin fechas: se llenan al cambiar a Enviado / Entregado)
            INSERT INTO ENVIO (IdPedido, IdDireccion, Costo, Transportista)
            VALUES (@IdPedido, @IdDireccion, @Envio, 'Correos de Costa Rica');

            -- 7. Movimientos de inventario: una SALIDA por línea (cantidad negativa)
            INSERT INTO MOVIMIENTO_INVENTARIO (IdProducto, Tipo, Cantidad, Motivo, Responsable, IdPedido, Fecha)
            SELECT IdProducto, 'SALIDA', -Cantidad,
                   'Venta pedido ' + CAST(@IdPedido AS VARCHAR(10)), @Responsable, @IdPedido, @Fecha
            FROM PEDIDO_LINEA
            WHERE IdPedido = @IdPedido;

            -- 8. Historial: el pedido nace Confirmado
            INSERT INTO PEDIDO_ESTADO_HISTORIAL (IdPedido, EstadoAnterior, EstadoNuevo, Fecha, Responsable)
            VALUES (@IdPedido, NULL, 'Confirmado', @Fecha, @Responsable);

            -- 9. El carrito ya se compro
            UPDATE CARRITO SET Estado = 'CONVERTIDO' WHERE IdCarrito = @IdCarrito;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        SET @IdPedido = NULL;
        THROW;
    END CATCH
END
GO


/* ====================================================================
   E. SEGUIMIENTO DEL PEDIDO
   ==================================================================== */

-- E1. Cambiar estado (avanzar en el flujo)
-- Registra la fecha y el responsable en el historial.
-- La cancelación se gestiona mediante SP_PEDIDO_CANCELAR.
CREATE OR ALTER PROCEDURE SP_PEDIDO_CAMBIAR_ESTADO
    @IdPedido     INT,
    @EstadoNuevo  VARCHAR(20),
    @Responsable  VARCHAR(80),
    @Fecha        DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EstadoActual VARCHAR(20),
            @Mensaje      NVARCHAR(400);

    SET @Fecha = ISNULL(@Fecha, GETDATE());

    IF @Responsable IS NULL OR LTRIM(RTRIM(@Responsable)) = ''
        THROW 50304, 'El responsable es obligatorio.', 1;

    IF @EstadoNuevo IS NULL OR LTRIM(RTRIM(@EstadoNuevo)) = ''
        THROW 50305, 'El nuevo estado es obligatorio.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @EstadoActual = Estado
        FROM PEDIDO WITH (UPDLOCK, HOLDLOCK)
        WHERE IdPedido = @IdPedido;

        IF @EstadoActual IS NULL
            THROW 50301, 'El pedido no existe.', 1;

        IF @EstadoNuevo = 'Cancelado'
            THROW 50302, 'Para cancelar use SP_PEDIDO_CANCELAR (devuelve el stock).', 1;

        IF NOT (   (@EstadoActual = 'Pendiente'      AND @EstadoNuevo = 'Confirmado')
                OR (@EstadoActual = 'Confirmado'     AND @EstadoNuevo = 'En preparacion')
                OR (@EstadoActual = 'En preparacion' AND @EstadoNuevo = 'Enviado')
                OR (@EstadoActual = 'Enviado'        AND @EstadoNuevo = 'Entregado'))
        BEGIN
            SET @Mensaje = 'Transicion invalida: de ' + @EstadoActual + ' a ' + @EstadoNuevo + '.';
            THROW 50303, @Mensaje, 1;
        END


            UPDATE PEDIDO SET Estado = @EstadoNuevo WHERE IdPedido = @IdPedido;

            INSERT INTO PEDIDO_ESTADO_HISTORIAL (IdPedido, EstadoAnterior, EstadoNuevo, Fecha, Responsable)
            VALUES (@IdPedido, @EstadoActual, @EstadoNuevo, @Fecha, @Responsable);

            -- Fechas del envío
            IF @EstadoNuevo = 'Enviado'
                UPDATE ENVIO SET FechaEnvio = @Fecha WHERE IdPedido = @IdPedido;

            IF @EstadoNuevo = 'Entregado'
                UPDATE ENVIO SET FechaEntrega = @Fecha WHERE IdPedido = @IdPedido;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- E2. Cancelar un pedido y DEVOLVER el stock UNA sola vez
-- Solo antes del envío: Pendiente, Confirmado o En preparación.
-- StockReintegrado impide que se devuelva el inventario dos veces.
CREATE OR ALTER PROCEDURE SP_PEDIDO_CANCELAR
    @IdPedido     INT,
    @Responsable  VARCHAR(80),
    @Motivo       VARCHAR(150) = 'Cancelado por el cliente',
    @Fecha        DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EstadoActual VARCHAR(20),
            @Mensaje      NVARCHAR(400);

    SET @Fecha = ISNULL(@Fecha, GETDATE());

    IF @Responsable IS NULL OR LTRIM(RTRIM(@Responsable)) = ''
        THROW 50315, 'El responsable es obligatorio.', 1;

    IF @Motivo IS NULL OR LTRIM(RTRIM(@Motivo)) = ''
        THROW 50316, 'El motivo de cancelacion es obligatorio.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @EstadoActual = Estado
        FROM PEDIDO WITH (UPDLOCK, HOLDLOCK)
        WHERE IdPedido = @IdPedido;

        IF @EstadoActual IS NULL
            THROW 50311, 'El pedido no existe.', 1;

        IF @EstadoActual = 'Cancelado'
            THROW 50312, 'El pedido ya estaba cancelado. El stock ya fue devuelto.', 1;

        IF @EstadoActual NOT IN ('Pendiente', 'Confirmado', 'En preparacion')
        BEGIN
            SET @Mensaje = 'No se puede cancelar: el pedido ya esta ' + @EstadoActual + '.';
            THROW 50313, @Mensaje, 1;
        END


            -- 1. Marcar el pedido como cancelado y reintegrado.
            UPDATE PEDIDO
            SET Estado = 'Cancelado', StockReintegrado = 1
            WHERE IdPedido = @IdPedido
              AND StockReintegrado = 0;

            IF @@ROWCOUNT = 0
                THROW 50314, 'El stock de este pedido ya fue devuelto.', 1;

            -- 2. Devolver el stock de todas las líneas (UPDATE con JOIN)
            UPDATE P
            SET Existencia = P.Existencia + L.Cantidad
            FROM PRODUCTO P
                INNER JOIN PEDIDO_LINEA L ON L.IdProducto = P.IdProducto
            WHERE L.IdPedido = @IdPedido;

            -- 3. Movimientos de inventario: ENTRADA por cada línea
            INSERT INTO MOVIMIENTO_INVENTARIO (IdProducto, Tipo, Cantidad, Motivo, Responsable, IdPedido, Fecha)
            SELECT IdProducto, 'ENTRADA', Cantidad,
                   @Motivo,
                   @Responsable, @IdPedido, @Fecha
            FROM PEDIDO_LINEA
            WHERE IdPedido = @IdPedido;

            -- 4. El pago se reembolsa
            UPDATE PAGO SET Estado = 'REEMBOLSADO' WHERE IdPedido = @IdPedido;

            -- 5. Historial
            INSERT INTO PEDIDO_ESTADO_HISTORIAL (IdPedido, EstadoAnterior, EstadoNuevo, Fecha, Responsable)
            VALUES (@IdPedido, @EstadoActual, 'Cancelado', @Fecha, @Responsable);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- E3. Historial de pedidos de un cliente (con cada cambio de estado)
CREATE OR ALTER PROCEDURE SP_PEDIDO_HISTORIAL_CLIENTE
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM CLIENTE WHERE IdCliente = @IdCliente)
        THROW 50321, 'El cliente no existe.', 1;

    SELECT PE.IdPedido, PE.Fecha "Fecha pedido", PE.Estado "Estado actual", PE.Total,
           H.EstadoAnterior, H.EstadoNuevo, H.Fecha "Fecha cambio", H.Responsable
    FROM PEDIDO PE
        INNER JOIN PEDIDO_ESTADO_HISTORIAL H ON H.IdPedido = PE.IdPedido
    WHERE PE.IdCliente = @IdCliente
    ORDER BY PE.IdPedido, H.Fecha, H.IdHistorial;
END
GO

-- E4. Detalle de un pedido (encabezado + líneas). Sirve para imprimir o PDF.
CREATE OR ALTER PROCEDURE SP_PEDIDO_DETALLE
    @IdPedido INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM PEDIDO WHERE IdPedido = @IdPedido)
        THROW 50331, 'El pedido no existe.', 1;

    -- Encabezado
    SELECT PE.IdPedido, PE.Fecha, PE.Estado,
           C.Nombre + ' ' + C.Apellido "Cliente",
           D.Provincia + ', ' + D.Canton + '. ' + D.Detalle "Direccion",
           MP.Nombre "Medio de pago",
           PE.Subtotal, PE.Descuento, PE.CostoEnvio, PE.Total
    FROM PEDIDO PE
        INNER JOIN CLIENTE C      ON C.IdCliente = PE.IdCliente
        INNER JOIN DIRECCION D    ON D.IdDireccion = PE.IdDireccion
        INNER JOIN METODO_PAGO MP ON MP.IdMetodoPago = PE.IdMetodoPago
    WHERE PE.IdPedido = @IdPedido;

    -- Líneas
    SELECT L.NumeroLinea, P.SKU, P.Nombre, L.Cantidad, L.PrecioUnitario, L.DescuentoLinea,
           L.Cantidad * L.PrecioUnitario - L.DescuentoLinea "Total linea"
    FROM PEDIDO_LINEA L
        INNER JOIN PRODUCTO P ON P.IdProducto = L.IdProducto
    WHERE L.IdPedido = @IdPedido
    ORDER BY L.NumeroLinea;
END
GO


/* ====================================================================
   VERIFICACIÓN DE PROCEDIMIENTOS
   ==================================================================== */
SELECT ROUTINE_NAME "Procedimiento"
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;
