/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 06_1: REPORTES COMERCIALES R1 A R10
  - Crea o actualiza los diez SP de reportes y crea la tabla auxiliar MESES si hace falta.
  - Los reportes de ventas usan VW_LINEAS_VENDIDAS para consultar ventas válidas e ingresos netos sin envío. R10 resume pedidos y puede incluir cancelados.

  - Los ejemplos de EXEC se encuentran en 07_1_exec_reportes_y_extracciones.sql.

  TÉCNICAS SOLICITADAS
  - HAVING en R1, NOT EXISTS en R8, ROW_NUMBER en R5 y LAG en R9.
  - Agrupación de varias tablas en R1, R5 y R7. Matriz mediante agregación condicional en R2.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   TABLA DE APOYO: MESES
   Contiene los doce meses para mostrar los períodos sin ventas en R3, R4, R9 y A2.
   ==================================================================== */
IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'MESES')
BEGIN
    CREATE TABLE MESES (
        Mes INT NOT NULL,
        CONSTRAINT PK_MESES PRIMARY KEY (Mes),
        CONSTRAINT CK_MESES_Rango CHECK (Mes BETWEEN 1 AND 12)
    );

    INSERT INTO MESES (Mes)
    VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12);
END
GO


/* ====================================================================
   R1. TOP 5 CLIENTES
   Ordena por ingreso neto. Los empates se resuelven por mayor número de pedidos y luego por menor IdCliente. El monto mínimo es opcional.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R1_TOP5_CLIENTES
    @MontoMinimo DECIMAL(12,2) = 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 5
           C.IdCliente, C.Nombre + ' ' + C.Apellido "Cliente",
           SUM(V.IngresoNeto)            "Monto comprado",
           COUNT(DISTINCT V.IdPedido)    "Pedidos",
           COUNT(DISTINCT V.IdProducto)  "Productos distintos"
    FROM VW_LINEAS_VENDIDAS V
        INNER JOIN CLIENTE C ON C.IdCliente = V.IdCliente
    GROUP BY C.IdCliente, C.Nombre, C.Apellido
    HAVING SUM(V.IngresoNeto) >= @MontoMinimo
    ORDER BY "Monto comprado" DESC, "Pedidos" DESC, C.IdCliente;
END
GO


/* ====================================================================
   R2. MATRIZ DE CLIENTES POR CATEGORÍA
   Devuelve una fila por cliente y una columna por cada categoría de la carga de muestra, incluso si el cliente no tiene compras.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R2_MATRIZ_CLIENTE_CATEGORIA
AS
BEGIN
    SET NOCOUNT ON;

    SELECT C.IdCliente, C.Nombre + ' ' + C.Apellido "Cliente",
           SUM(CASE WHEN V.IdCategoria = 1  THEN V.IngresoNeto ELSE 0 END) "Laptops",
           SUM(CASE WHEN V.IdCategoria = 2  THEN V.IngresoNeto ELSE 0 END) "Celulares",
           SUM(CASE WHEN V.IdCategoria = 3  THEN V.IngresoNeto ELSE 0 END) "Tablets",
           SUM(CASE WHEN V.IdCategoria = 4  THEN V.IngresoNeto ELSE 0 END) "Monitores",
           SUM(CASE WHEN V.IdCategoria = 5  THEN V.IngresoNeto ELSE 0 END) "Teclados",
           SUM(CASE WHEN V.IdCategoria = 6  THEN V.IngresoNeto ELSE 0 END) "Mouse",
           SUM(CASE WHEN V.IdCategoria = 7  THEN V.IngresoNeto ELSE 0 END) "Audifonos",
           SUM(CASE WHEN V.IdCategoria = 8  THEN V.IngresoNeto ELSE 0 END) "Impresoras",
           SUM(CASE WHEN V.IdCategoria = 9  THEN V.IngresoNeto ELSE 0 END) "Almacenamiento",
           SUM(CASE WHEN V.IdCategoria = 10 THEN V.IngresoNeto ELSE 0 END) "Accesorios",
           ISNULL(SUM(V.IngresoNeto), 0) "Total"
    FROM CLIENTE C
        LEFT JOIN VW_LINEAS_VENDIDAS V ON V.IdCliente = C.IdCliente
    GROUP BY C.IdCliente, C.Nombre, C.Apellido
    ORDER BY C.IdCliente;
END
GO


/* ====================================================================
   R3. VENTAS MENSUALES POR MARCA
   Devuelve los doce meses de cada marca para el año indicado, con cero cuando no hubo ventas.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R3_VENTAS_MENSUALES_MARCA
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT M.IdMarca, M.Nombre "Marca", ME.Mes,
           ISNULL(S.Ventas, 0) "Ventas"
    FROM MARCA M
        CROSS JOIN MESES ME
        LEFT JOIN (SELECT V.IdMarca, MONTH(V.Fecha) Mes, SUM(V.IngresoNeto) Ventas
                   FROM VW_LINEAS_VENDIDAS V
                   WHERE YEAR(V.Fecha) = @Anio
                   GROUP BY V.IdMarca, MONTH(V.Fecha)) S
               ON S.IdMarca = M.IdMarca AND S.Mes = ME.Mes
    ORDER BY M.Nombre, ME.Mes;
END
GO


/* ====================================================================
   R4. EVOLUCIÓN MENSUAL
   Devuelve ventas, cantidad de pedidos y ticket promedio por mes para Power BI. El ticket es NULL si no hubo pedidos.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R4_EVOLUCION_MENSUAL
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT ME.Mes,
           ISNULL(S.Ventas, 0)  "Ventas",
           ISNULL(S.Pedidos, 0) "Pedidos",
           CAST(CASE WHEN ISNULL(S.Pedidos, 0) = 0 THEN NULL
                     ELSE S.Ventas / S.Pedidos END AS DECIMAL(12,2)) "Ticket promedio"
    FROM MESES ME
        LEFT JOIN (SELECT MONTH(V.Fecha) Mes,
                          SUM(V.IngresoNeto) Ventas,
                          COUNT(DISTINCT V.IdPedido) Pedidos
                   FROM VW_LINEAS_VENDIDAS V
                   WHERE YEAR(V.Fecha) = @Anio
                   GROUP BY MONTH(V.Fecha)) S ON S.Mes = ME.Mes
    ORDER BY ME.Mes;
END
GO


/* ====================================================================
   R5. PRODUCTOS MÁS VENDIDOS
   Devuelve un top 10 por unidades y otro por ingresos. Cada lista desempata por la otra métrica y luego por SKU.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R5_TOP10_PRODUCTOS
AS
BEGIN
    SET NOCOUNT ON;

    -- Top 10 por unidades.
    SELECT TOP 10
           ROW_NUMBER() OVER (ORDER BY SUM(V.Cantidad) DESC, SUM(V.IngresoNeto) DESC, P.SKU) "Puesto",
           P.SKU, P.Nombre "Producto", MA.Nombre "Marca", CA.Nombre "Categoria",
           SUM(V.Cantidad) "Unidades", SUM(V.IngresoNeto) "Ingresos"
    FROM VW_LINEAS_VENDIDAS V
        INNER JOIN PRODUCTO P   ON P.IdProducto = V.IdProducto
        INNER JOIN MARCA MA     ON MA.IdMarca = P.IdMarca
        INNER JOIN CATEGORIA CA ON CA.IdCategoria = P.IdCategoria
    GROUP BY P.SKU, P.Nombre, MA.Nombre, CA.Nombre
    ORDER BY "Puesto";

    -- Top 10 por ingresos.
    SELECT TOP 10
           ROW_NUMBER() OVER (ORDER BY SUM(V.IngresoNeto) DESC, SUM(V.Cantidad) DESC, P.SKU) "Puesto",
           P.SKU, P.Nombre "Producto", MA.Nombre "Marca", CA.Nombre "Categoria",
           SUM(V.Cantidad) "Unidades", SUM(V.IngresoNeto) "Ingresos"
    FROM VW_LINEAS_VENDIDAS V
        INNER JOIN PRODUCTO P   ON P.IdProducto = V.IdProducto
        INNER JOIN MARCA MA     ON MA.IdMarca = P.IdMarca
        INNER JOIN CATEGORIA CA ON CA.IdCategoria = P.IdCategoria
    GROUP BY P.SKU, P.Nombre, MA.Nombre, CA.Nombre
    ORDER BY "Puesto";
END
GO


/* ====================================================================
   R6. INVENTARIO CRÍTICO
   Muestra los productos activos bajo el mínimo y estima el costo de reponer las unidades faltantes.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R6_INVENTARIO_CRITICO
AS
BEGIN
    SET NOCOUNT ON;

    SELECT P.SKU, P.Nombre "Producto", P.Existencia "Stock actual", P.StockMinimo "Stock minimo",
           P.StockMinimo - P.Existencia "Unidades faltantes",
           (P.StockMinimo - P.Existencia) * P.Costo "Costo estimado de reponer"
    FROM PRODUCTO P
    WHERE P.Activo = 1
      AND P.Existencia < P.StockMinimo
    ORDER BY "Costo estimado de reponer" DESC;
END
GO


/* ====================================================================
   R7. RENTABILIDAD POR CATEGORÍA
   Calcula utilidad bruta con el ingreso neto y el costo histórico de las líneas vendidas. El margen es NULL si el ingreso es cero.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R7_RENTABILIDAD_CATEGORIA
AS
BEGIN
    SET NOCOUNT ON;

    WITH TotalesCategoria AS (
        SELECT CA.IdCategoria, CA.Nombre,
               ISNULL(CAST(SUM(V.IngresoNeto) AS DECIMAL(28,2)), 0) IngresoNeto,
               ISNULL(CAST(SUM(V.CostoTotal) AS DECIMAL(28,2)), 0) CostoHistorico
        FROM CATEGORIA CA
            LEFT JOIN VW_LINEAS_VENDIDAS V ON V.IdCategoria = CA.IdCategoria
        GROUP BY CA.IdCategoria, CA.Nombre
    )
    SELECT T.IdCategoria, T.Nombre "Categoria",
           T.IngresoNeto "Ingreso neto",
           T.CostoHistorico "Costo historico",
           T.IngresoNeto - T.CostoHistorico "Utilidad bruta",
           CAST((T.IngresoNeto - T.CostoHistorico) * 100.0 / NULLIF(T.IngresoNeto, 0)
                AS DECIMAL(6,2)) "Margen %"
    FROM TotalesCategoria T
    ORDER BY "Utilidad bruta" DESC;
END
GO


/* ====================================================================
   R8. CLIENTES SIN COMPRAS
   Consulta clientes activos. Sin fechas, muestra quienes nunca han comprado. Con fechas, también incluye quienes no compraron en el intervalo.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R8_CLIENTES_SIN_COMPRAS
    @FechaInicio DATE = NULL,
    @FechaFin    DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT C.IdCliente, C.Nombre + ' ' + C.Apellido "Cliente", C.Correo, C.FechaRegistro,
           CASE WHEN NOT EXISTS (SELECT 1 FROM VW_LINEAS_VENDIDAS V
                                 WHERE V.IdCliente = C.IdCliente)
                THEN 'Nunca ha comprado'
                ELSE 'No compro en el periodo' END "Situacion"
    FROM CLIENTE C
    WHERE C.Activo = 1
      AND NOT EXISTS (SELECT 1
                      FROM VW_LINEAS_VENDIDAS V
                      WHERE V.IdCliente = C.IdCliente
                        AND (@FechaInicio IS NULL OR V.Fecha >= @FechaInicio)
                        AND (@FechaFin IS NULL OR V.Fecha < DATEADD(DAY, 1, @FechaFin)))
    ORDER BY "Situacion", C.IdCliente;
END
GO


/* ====================================================================
   R9. COMPARACIÓN MENSUAL
   Compara cada mes con el anterior mediante LAG. Enero se compara con diciembre del año anterior. Si las ventas anteriores son cero o no hay base de comparación, el porcentaje es NULL.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R9_COMPARACION_MENSUAL
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT X.Anio, X.Mes, X.Ventas, X.VentasMesAnterior "Ventas mes anterior",
           X.Ventas - X.VentasMesAnterior "Variacion absoluta",
           CAST(CASE WHEN X.VentasMesAnterior IS NULL OR X.VentasMesAnterior = 0 THEN NULL
                     ELSE (X.Ventas - X.VentasMesAnterior) * 100.0 / X.VentasMesAnterior
                END AS DECIMAL(8,2)) "Variacion %"
    FROM (SELECT T.Anio, T.Mes, T.Ventas,
                 LAG(T.Ventas) OVER (ORDER BY T.Anio, T.Mes) VentasMesAnterior
          FROM (-- Agrega diciembre del año anterior para comparar enero.
                SELECT P.Anio, P.Mes, ISNULL(S.Ventas, 0) Ventas
                FROM (SELECT @Anio Anio, Mes FROM MESES
                      UNION ALL
                      SELECT @Anio - 1, 12) P
                    LEFT JOIN (SELECT YEAR(V.Fecha) Anio, MONTH(V.Fecha) Mes,
                                      CAST(SUM(V.IngresoNeto) AS DECIMAL(28,2)) Ventas
                               FROM VW_LINEAS_VENDIDAS V
                               GROUP BY YEAR(V.Fecha), MONTH(V.Fecha)) S
                           ON S.Anio = P.Anio AND S.Mes = P.Mes) T
         ) X
    WHERE X.Anio = @Anio                       -- El filtro se aplica después de calcular LAG.
    ORDER BY X.Mes;
END
GO


/* ====================================================================
   R10. RESUMEN DE PEDIDOS
   Muestra una fila por pedido, incluidos los cancelados. Los filtros de fecha y estado son opcionales.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_R10_RESUMEN_PEDIDOS
    @FechaInicio DATE = NULL,
    @FechaFin    DATE = NULL,
    @Estado      VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT PE.IdPedido, C.Nombre + ' ' + C.Apellido "Cliente",
           PE.Fecha, PE.Estado,
           COUNT(L.NumeroLinea) "Lineas",
           PE.Total
    FROM PEDIDO PE
        INNER JOIN CLIENTE C      ON C.IdCliente = PE.IdCliente
        LEFT JOIN PEDIDO_LINEA L  ON L.IdPedido = PE.IdPedido
    WHERE (@FechaInicio IS NULL OR PE.Fecha >= @FechaInicio)
      AND (@FechaFin IS NULL OR PE.Fecha < DATEADD(DAY, 1, @FechaFin))   -- Incluye todo el día final.
      AND (@Estado IS NULL OR PE.Estado = @Estado)
    GROUP BY PE.IdPedido, C.Nombre, C.Apellido, PE.Fecha, PE.Estado, PE.Total
    ORDER BY PE.Fecha;
END
GO
