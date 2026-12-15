/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 04: TRIGGERS
  - TR_PRODUCTO_AUDITORIA registra los cambios de precio o costo de todos los productos afectados por una instrucción. Guarda el valor anterior, el nuevo, la fecha y el usuario.
  - TR_PRODUCTO_EVITAR_BORRADO convierte el borrado directo de productos en baja lógica para preservar el historial de ventas, movimientos y reseñas.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   TRIGGER 1: AUDITORÍA DE PRODUCTOS
   Registra una fila de auditoría por cada campo modificado (precio o costo) de cada producto afectado.
   ==================================================================== */
CREATE OR ALTER TRIGGER TR_PRODUCTO_AUDITORIA
ON PRODUCTO
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AUDITORIA_PRODUCTO (IdProducto, Campo, ValorAnterior, ValorNuevo)
    -- Cambios de precio.
    SELECT I.IdProducto, 'Precio',
           CAST(D.Precio AS VARCHAR(100)),
           CAST(I.Precio AS VARCHAR(100))
    FROM inserted I
        INNER JOIN deleted D ON D.IdProducto = I.IdProducto
    WHERE I.Precio <> D.Precio

    UNION ALL

    -- Cambios de costo.
    SELECT I.IdProducto, 'Costo',
           CAST(D.Costo AS VARCHAR(100)),
           CAST(I.Costo AS VARCHAR(100))
    FROM inserted I
        INNER JOIN deleted D ON D.IdProducto = I.IdProducto
    WHERE I.Costo <> D.Costo;
END
GO


/* ====================================================================
   TRIGGER 2: BAJA LÓGICA DE PRODUCTOS
   Convierte DELETE en una actualización de Activo a 0 para preservar el historial.
   ==================================================================== */
CREATE OR ALTER TRIGGER TR_PRODUCTO_EVITAR_BORRADO
ON PRODUCTO
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE PRODUCTO
    SET Activo = 0
    WHERE IdProducto IN (SELECT IdProducto FROM deleted);
END
GO
