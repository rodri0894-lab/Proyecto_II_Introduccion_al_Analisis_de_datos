/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 03_1: SP OPERATIVOS DE CATÁLOGO E INVENTARIO
  - Implementa el CRUD de marcas, categorías, productos y clientes, con baja lógica.
  - Registra direcciones y métodos de pago.
  - Registra movimientos de inventario y consulta productos bajo el mínimo.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   MARCAS: CRUD
   ==================================================================== */

-- CREAR: devuelve el Id creado (OUTPUT)
CREATE OR ALTER PROCEDURE SP_MARCA_INSERTAR
    @Nombre  VARCHAR(50),
    @IdMarca INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50001, 'El nombre de la marca es obligatorio.', 1;

    IF EXISTS (SELECT 1 FROM MARCA WHERE Nombre = @Nombre)
        THROW 50002, 'Ya existe una marca con ese nombre.', 1;

    INSERT INTO MARCA (Nombre) VALUES (@Nombre);
    SET @IdMarca = SCOPE_IDENTITY();
END
GO

-- Filtros opcionales. NULL deja el filtro sin aplicar.
CREATE OR ALTER PROCEDURE SP_MARCA_LISTAR
    @Nombre VARCHAR(50) = NULL,
    @Activo BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdMarca, Nombre, Activo
    FROM MARCA
    WHERE (@Nombre IS NULL OR Nombre LIKE '%' + @Nombre + '%')
      AND (@Activo IS NULL OR Activo = @Activo)
    ORDER BY Nombre;
END
GO

CREATE OR ALTER PROCEDURE SP_MARCA_ACTUALIZAR
    @IdMarca INT,
    @Nombre  VARCHAR(50),
    @FilasActualizadas INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50001, 'El nombre de la marca es obligatorio.', 1;

    IF EXISTS (SELECT 1 FROM MARCA WHERE Nombre = @Nombre AND IdMarca <> @IdMarca)
        THROW 50002, 'Ya existe otra marca con ese nombre.', 1;

    UPDATE MARCA SET Nombre = @Nombre WHERE IdMarca = @IdMarca;
    SET @FilasActualizadas = @@ROWCOUNT;              -- 1 si se actualizó la fila, 0 si no se encontró.
END
GO

-- Baja lógica para conservar el historial.
CREATE OR ALTER PROCEDURE SP_MARCA_DESACTIVAR
    @IdMarca INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE MARCA SET Activo = 0 WHERE IdMarca = @IdMarca;

    IF @@ROWCOUNT = 0
        THROW 50003, 'La marca no existe.', 1;
END
GO


/* ====================================================================
   CATEGORÍAS: CRUD
   ==================================================================== */

CREATE OR ALTER PROCEDURE SP_CATEGORIA_INSERTAR
    @Nombre      VARCHAR(50),
    @IdCategoria INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50011, 'El nombre de la categoria es obligatorio.', 1;

    IF EXISTS (SELECT 1 FROM CATEGORIA WHERE Nombre = @Nombre)
        THROW 50012, 'Ya existe una categoria con ese nombre.', 1;

    INSERT INTO CATEGORIA (Nombre) VALUES (@Nombre);
    SET @IdCategoria = SCOPE_IDENTITY();
END
GO

CREATE OR ALTER PROCEDURE SP_CATEGORIA_LISTAR
    @Nombre VARCHAR(50) = NULL,
    @Activo BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdCategoria, Nombre, Activo
    FROM CATEGORIA
    WHERE (@Nombre IS NULL OR Nombre LIKE '%' + @Nombre + '%')
      AND (@Activo IS NULL OR Activo = @Activo)
    ORDER BY Nombre;
END
GO

CREATE OR ALTER PROCEDURE SP_CATEGORIA_ACTUALIZAR
    @IdCategoria INT,
    @Nombre      VARCHAR(50),
    @FilasActualizadas INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50011, 'El nombre de la categoria es obligatorio.', 1;

    IF EXISTS (SELECT 1 FROM CATEGORIA WHERE Nombre = @Nombre AND IdCategoria <> @IdCategoria)
        THROW 50012, 'Ya existe otra categoria con ese nombre.', 1;

    UPDATE CATEGORIA SET Nombre = @Nombre WHERE IdCategoria = @IdCategoria;
    SET @FilasActualizadas = @@ROWCOUNT;
END
GO

CREATE OR ALTER PROCEDURE SP_CATEGORIA_DESACTIVAR
    @IdCategoria INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE CATEGORIA SET Activo = 0 WHERE IdCategoria = @IdCategoria;

    IF @@ROWCOUNT = 0
        THROW 50013, 'La categoria no existe.', 1;
END
GO


/* ====================================================================
   PRODUCTOS: CRUD Y CATÁLOGO
   La existencia inicial es cero y cambia mediante movimientos de inventario.
   ==================================================================== */

CREATE OR ALTER PROCEDURE SP_PRODUCTO_INSERTAR
    @SKU          VARCHAR(20),
    @Nombre       VARCHAR(120),
    @Descripcion  VARCHAR(300) = NULL,
    @IdMarca      INT,
    @IdCategoria  INT,
    @Precio       DECIMAL(12,2),
    @Costo        DECIMAL(12,2),
    @StockMinimo  INT = 5,
    @IdProducto   INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @SKU IS NULL OR LTRIM(RTRIM(@SKU)) = ''
        THROW 50026, 'El SKU del producto es obligatorio.', 1;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50027, 'El nombre del producto es obligatorio.', 1;

    IF EXISTS (SELECT 1 FROM PRODUCTO WHERE SKU = @SKU)
        THROW 50021, 'Ya existe un producto con ese SKU.', 1;

    IF NOT EXISTS (SELECT 1 FROM MARCA WHERE IdMarca = @IdMarca AND Activo = 1)
        THROW 50022, 'La marca no existe o esta inactiva.', 1;

    IF NOT EXISTS (SELECT 1 FROM CATEGORIA WHERE IdCategoria = @IdCategoria AND Activo = 1)
        THROW 50023, 'La categoria no existe o esta inactiva.', 1;

    IF @Precio <= 0 OR @Costo < 0
        THROW 50024, 'El precio debe ser mayor que cero y el costo no puede ser negativo.', 1;

    INSERT INTO PRODUCTO (SKU, Nombre, Descripcion, IdMarca, IdCategoria,
                          Precio, Costo, StockMinimo)
    VALUES (@SKU, @Nombre, @Descripcion, @IdMarca, @IdCategoria,
            @Precio, @Costo, @StockMinimo);

    SET @IdProducto = SCOPE_IDENTITY();
END
GO

-- LEER: catálogo con busqueda por nombre y filtros (marca, categoría, precio, estado)
CREATE OR ALTER PROCEDURE SP_PRODUCTO_LISTAR
    @Nombre       VARCHAR(120) = NULL,
    @IdMarca      INT = NULL,
    @IdCategoria  INT = NULL,
    @PrecioMin    DECIMAL(12,2) = NULL,
    @PrecioMax    DECIMAL(12,2) = NULL,
    @Activo       BIT = 1
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdProducto, SKU, Nombre, Marca, Categoria, Precio,
           PorcentajeDescuento, PrecioOferta, Existencia, Disponibilidad,
           CalificacionPromedio, CantidadResenas, Activo
    FROM VW_CATALOGO_PRODUCTO
    WHERE (@Nombre IS NULL OR Nombre LIKE '%' + @Nombre + '%')
      AND (@IdMarca IS NULL OR IdMarca = @IdMarca)
      AND (@IdCategoria IS NULL OR IdCategoria = @IdCategoria)
      AND (@PrecioMin IS NULL OR Precio >= @PrecioMin)
      AND (@PrecioMax IS NULL OR Precio <= @PrecioMax)
      AND (@Activo IS NULL OR Activo = @Activo)
    ORDER BY Nombre;
END
GO

-- LEER UNO: detalle de un producto por Id
CREATE OR ALTER PROCEDURE SP_PRODUCTO_DETALLE
    @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM PRODUCTO WHERE IdProducto = @IdProducto)
        THROW 50025, 'El producto no existe.', 1;

    SELECT *
    FROM VW_CATALOGO_PRODUCTO
    WHERE IdProducto = @IdProducto;
END
GO

-- Las líneas de pedidos conservan el precio histórico.
-- La existencia cambia mediante movimientos de inventario.
CREATE OR ALTER PROCEDURE SP_PRODUCTO_ACTUALIZAR
    @IdProducto   INT,
    @Nombre       VARCHAR(120),
    @Descripcion  VARCHAR(300) = NULL,
    @IdMarca      INT,
    @IdCategoria  INT,
    @Precio       DECIMAL(12,2),
    @Costo        DECIMAL(12,2),
    @StockMinimo  INT,
    @FilasActualizadas INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50027, 'El nombre del producto es obligatorio.', 1;

    IF NOT EXISTS (SELECT 1 FROM MARCA WHERE IdMarca = @IdMarca AND Activo = 1)
        THROW 50022, 'La marca no existe o esta inactiva.', 1;

    IF NOT EXISTS (SELECT 1 FROM CATEGORIA WHERE IdCategoria = @IdCategoria AND Activo = 1)
        THROW 50023, 'La categoria no existe o esta inactiva.', 1;

    IF @Precio <= 0 OR @Costo < 0
        THROW 50024, 'El precio debe ser mayor que cero y el costo no puede ser negativo.', 1;

    UPDATE PRODUCTO
    SET Nombre = @Nombre, Descripcion = @Descripcion,
        IdMarca = @IdMarca, IdCategoria = @IdCategoria,
        Precio = @Precio, Costo = @Costo, StockMinimo = @StockMinimo
    WHERE IdProducto = @IdProducto;

    SET @FilasActualizadas = @@ROWCOUNT;
END
GO

-- Baja lógica para conservar el historial.
CREATE OR ALTER PROCEDURE SP_PRODUCTO_DESACTIVAR
    @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE PRODUCTO SET Activo = 0 WHERE IdProducto = @IdProducto;

    IF @@ROWCOUNT = 0
        THROW 50025, 'El producto no existe.', 1;
END
GO


/* ====================================================================
   CLIENTES: CRUD
   ==================================================================== */

CREATE OR ALTER PROCEDURE SP_CLIENTE_INSERTAR
    @Nombre        VARCHAR(80),
    @Apellido      VARCHAR(80),
    @Correo        VARCHAR(120),
    @Telefono      VARCHAR(20) = NULL,
    @FechaRegistro DATE = NULL,                       -- NULL = hoy (para cargar históricos)
    @IdCliente     INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
       OR @Apellido IS NULL OR LTRIM(RTRIM(@Apellido)) = ''
        THROW 50034, 'El nombre y el apellido son obligatorios.', 1;

    IF @Correo IS NULL OR @Correo NOT LIKE '%_@_%._%'
        THROW 50031, 'El correo no tiene un formato valido.', 1;

    IF EXISTS (SELECT 1 FROM CLIENTE WHERE Correo = @Correo)
        THROW 50032, 'Ya existe un cliente con ese correo.', 1;

    INSERT INTO CLIENTE (Nombre, Apellido, Correo, Telefono, FechaRegistro)
    VALUES (@Nombre, @Apellido, @Correo, @Telefono,
            ISNULL(@FechaRegistro, CAST(GETDATE() AS DATE)));

    SET @IdCliente = SCOPE_IDENTITY();
END
GO

CREATE OR ALTER PROCEDURE SP_CLIENTE_LISTAR
    @Texto  VARCHAR(120) = NULL,                      -- busca en nombre, apellido o correo
    @Activo BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdCliente, Nombre, Apellido, Correo, Telefono, FechaRegistro, Activo
    FROM CLIENTE
    WHERE (@Texto IS NULL OR Nombre LIKE '%' + @Texto + '%'
                          OR Apellido LIKE '%' + @Texto + '%'
                          OR Correo LIKE '%' + @Texto + '%')
      AND (@Activo IS NULL OR Activo = @Activo)
    ORDER BY Apellido, Nombre;
END
GO

CREATE OR ALTER PROCEDURE SP_CLIENTE_ACTUALIZAR
    @IdCliente INT,
    @Nombre    VARCHAR(80),
    @Apellido  VARCHAR(80),
    @Correo    VARCHAR(120),
    @Telefono  VARCHAR(20) = NULL,
    @FilasActualizadas INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
       OR @Apellido IS NULL OR LTRIM(RTRIM(@Apellido)) = ''
        THROW 50034, 'El nombre y el apellido son obligatorios.', 1;

    IF @Correo IS NULL OR @Correo NOT LIKE '%_@_%._%'
        THROW 50031, 'El correo no tiene un formato valido.', 1;

    IF EXISTS (SELECT 1 FROM CLIENTE WHERE Correo = @Correo AND IdCliente <> @IdCliente)
        THROW 50032, 'Ya existe otro cliente con ese correo.', 1;

    UPDATE CLIENTE
    SET Nombre = @Nombre, Apellido = @Apellido, Correo = @Correo, Telefono = @Telefono
    WHERE IdCliente = @IdCliente;

    SET @FilasActualizadas = @@ROWCOUNT;
END
GO

CREATE OR ALTER PROCEDURE SP_CLIENTE_DESACTIVAR
    @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE CLIENTE SET Activo = 0 WHERE IdCliente = @IdCliente;

    IF @@ROWCOUNT = 0
        THROW 50033, 'El cliente no existe.', 1;
END
GO


/* ====================================================================
   DIRECCIONES Y MÉTODOS DE PAGO
   ==================================================================== */

CREATE OR ALTER PROCEDURE SP_DIRECCION_INSERTAR
    @IdCliente   INT,
    @Provincia   VARCHAR(30),
    @Canton      VARCHAR(50),
    @Detalle     VARCHAR(200),
    @IdDireccion INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM CLIENTE WHERE IdCliente = @IdCliente AND Activo = 1)
        THROW 50041, 'El cliente no existe o esta inactivo.', 1;

    IF @Provincia IS NULL OR LTRIM(RTRIM(@Provincia)) = ''
       OR @Canton IS NULL OR LTRIM(RTRIM(@Canton)) = ''
       OR @Detalle IS NULL OR LTRIM(RTRIM(@Detalle)) = ''
        THROW 50043, 'La provincia, el canton y el detalle son obligatorios.', 1;

    INSERT INTO DIRECCION (IdCliente, Provincia, Canton, Detalle)
    VALUES (@IdCliente, @Provincia, @Canton, @Detalle);

    SET @IdDireccion = SCOPE_IDENTITY();
END
GO

CREATE OR ALTER PROCEDURE SP_METODO_PAGO_INSERTAR
    @Nombre       VARCHAR(40),
    @IdMetodoPago INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF @Nombre IS NULL OR LTRIM(RTRIM(@Nombre)) = ''
        THROW 50044, 'El nombre del metodo de pago es obligatorio.', 1;

    IF EXISTS (SELECT 1 FROM METODO_PAGO WHERE Nombre = @Nombre)
        THROW 50042, 'Ya existe ese metodo de pago.', 1;

    INSERT INTO METODO_PAGO (Nombre) VALUES (@Nombre);
    SET @IdMetodoPago = SCOPE_IDENTITY();
END
GO


/* ====================================================================
   INVENTARIO: MOVIMIENTOS Y STOCK BAJO
   Entrada y salida reciben una cantidad positiva. El ajuste recibe una cantidad con signo.
   La existencia y el movimiento se registran en la misma transacción.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_INVENTARIO_REGISTRAR_MOVIMIENTO
    @IdProducto  INT,
    @Tipo        VARCHAR(10),
    @Cantidad    INT,
    @Motivo      VARCHAR(150),
    @Responsable VARCHAR(80),
    @Fecha       DATETIME = NULL                      -- NULL = ahora (para cargar históricos)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Movimiento INT;

    BEGIN TRY
        -- Validaciones (fuera de la transacción)
        IF @Tipo NOT IN ('ENTRADA', 'SALIDA', 'AJUSTE')
            THROW 50051, 'El tipo debe ser ENTRADA, SALIDA o AJUSTE.', 1;

        IF @Cantidad = 0 OR (@Tipo IN ('ENTRADA', 'SALIDA') AND @Cantidad < 0)
            THROW 50052, 'Cantidad invalida: ENTRADA y SALIDA usan cantidad positiva; AJUSTE distinta de cero.', 1;

        IF NOT EXISTS (SELECT 1 FROM PRODUCTO WHERE IdProducto = @IdProducto)
            THROW 50053, 'El producto no existe.', 1;

        IF @Motivo IS NULL OR LTRIM(RTRIM(@Motivo)) = ''
           OR @Responsable IS NULL OR LTRIM(RTRIM(@Responsable)) = ''
            THROW 50054, 'El motivo y el responsable son obligatorios.', 1;

        -- Signo del movimiento
        SET @Movimiento = CASE WHEN @Tipo = 'SALIDA' THEN -@Cantidad ELSE @Cantidad END;

        BEGIN TRANSACTION;

            UPDATE PRODUCTO
            SET Existencia = Existencia + @Movimiento   -- si queda negativo: CHECK -> error
            WHERE IdProducto = @IdProducto;

            INSERT INTO MOVIMIENTO_INVENTARIO (IdProducto, Tipo, Cantidad, Motivo, Responsable, Fecha)
            VALUES (@IdProducto, @Tipo, @Movimiento, @Motivo, @Responsable,
                    ISNULL(@Fecha, GETDATE()));

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- Consulta de productos activos bajo el mínimo.
CREATE OR ALTER PROCEDURE SP_INVENTARIO_STOCK_BAJO
AS
BEGIN
    SET NOCOUNT ON;

    SELECT IdProducto, SKU, Nombre, Marca, Categoria, Existencia, StockMinimo,
           StockMinimo - Existencia "Faltante"
    FROM VW_CATALOGO_PRODUCTO
    WHERE Activo = 1
      AND Existencia < StockMinimo
    ORDER BY Faltante DESC;
END
GO


/* ====================================================================
   VERIFICACIÓN DE PROCEDIMIENTOS
   ==================================================================== */
SELECT ROUTINE_NAME "Procedimiento"
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;
