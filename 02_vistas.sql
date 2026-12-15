/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 02: VISTAS
  - VW_PROMOCION_VIGENTE determina el mayor descuento vigente por producto.
  - VW_CATALOGO_PRODUCTO usa la vista de promociones y reúne precios, disponibilidad y calificaciones.
  - VW_LINEAS_VENDIDAS reúne las líneas de pedidos válidos para reportes y extracciones.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   VISTA 1: VW_PROMOCION_VIGENTE
   Devuelve el mayor descuento vigente entre las promociones del producto y su categoría.
   ==================================================================== */
CREATE OR ALTER VIEW VW_PROMOCION_VIGENTE
AS
SELECT P.IdProducto,
       MAX(PR.PorcentajeDescuento) PorcentajeDescuento
FROM PRODUCTO P
    INNER JOIN PROMOCION PR ON PR.IdProducto = P.IdProducto
                            OR PR.IdCategoria = P.IdCategoria
WHERE PR.Activo = 1
  AND CAST(GETDATE() AS DATE) BETWEEN PR.FechaInicio AND PR.FechaFin
GROUP BY P.IdProducto
GO


/* ====================================================================
   VISTA 2: VW_CATALOGO_PRODUCTO
   Incluye disponibilidad, precio de oferta y calificación. Conserva los productos sin promociones ni reseñas.
   ==================================================================== */
CREATE OR ALTER VIEW VW_CATALOGO_PRODUCTO
AS
SELECT P.IdProducto, P.SKU, P.Nombre, P.Descripcion,
       P.IdMarca, M.Nombre Marca,
       P.IdCategoria, C.Nombre Categoria,
       P.Precio, P.Existencia, P.StockMinimo, P.Activo,
       CASE WHEN P.Existencia = 0              THEN 'AGOTADO'
            WHEN P.Existencia <= P.StockMinimo THEN 'POCAS UNIDADES'
            ELSE 'DISPONIBLE' END Disponibilidad,
       ISNULL(V.PorcentajeDescuento, 0) PorcentajeDescuento,
       CAST(P.Precio * (1 - ISNULL(V.PorcentajeDescuento, 0) / 100.0)
             AS DECIMAL(12,2)) PrecioOferta,
        R.CalificacionPromedio,                            -- NULL = sin reseñas
        ISNULL(R.CantidadResenas, 0) CantidadResenas
FROM PRODUCTO P
    INNER JOIN MARCA M     ON M.IdMarca = P.IdMarca
    INNER JOIN CATEGORIA C ON C.IdCategoria = P.IdCategoria
    LEFT JOIN VW_PROMOCION_VIGENTE V ON V.IdProducto = P.IdProducto
    LEFT JOIN (SELECT IdProducto,
                      ROUND(AVG(Calificacion * 1.0), 2) CalificacionPromedio,
                      COUNT(*) CantidadResenas
               FROM RESENA
               GROUP BY IdProducto) R ON R.IdProducto = P.IdProducto
GO


/* ====================================================================
   VISTA 3: VW_LINEAS_VENDIDAS
   Incluye líneas de pedidos confirmados o posteriores, excepto cancelados. El ingreso neto excluye el envío y el costo proviene de la línea histórica.
   La usan 06_1_sp_reportes.sql y 06_2_sp_extracciones.sql.
   ==================================================================== */
CREATE OR ALTER VIEW VW_LINEAS_VENDIDAS
AS
SELECT PE.IdPedido, L.NumeroLinea, PE.Fecha, PE.IdCliente, PE.Estado,
       L.IdProducto, PR.SKU, PR.IdMarca, PR.IdCategoria,
       L.Cantidad, L.PrecioUnitario, L.CostoUnitario, L.DescuentoLinea,
       L.Cantidad * L.PrecioUnitario - L.DescuentoLinea IngresoNeto,
       L.Cantidad * L.CostoUnitario CostoTotal
FROM PEDIDO PE
    INNER JOIN PEDIDO_LINEA L ON L.IdPedido = PE.IdPedido
    INNER JOIN PRODUCTO PR    ON PR.IdProducto = L.IdProducto
WHERE PE.Estado IN ('Confirmado', 'En preparacion', 'Enviado', 'Entregado')
GO


/* ====================================================================
   VERIFICACIÓN DE VISTAS
   Resultado esperado: tres vistas.
   ==================================================================== */
SELECT TABLE_NAME "Vista"
FROM INFORMATION_SCHEMA.VIEWS
ORDER BY TABLE_NAME;