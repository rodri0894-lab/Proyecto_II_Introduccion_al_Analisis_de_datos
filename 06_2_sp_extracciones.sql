/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 06_2: EXTRACCIONES PARA CIENCIA DE DATOS A1 A A5
  - Crea o actualiza los cinco SP de extracciones, con una sola tabla de salida por extracción.
  - La ficha de cada SP indica su granularidad, clave, parámetros, columnas, unidades y significado de NULL.
  - Ejemplos de exportación en 07_1_exec_reportes_y_extracciones.sql.
  - Comprobaciones en 07_2_1_exec_comprobaciones_y_pruebas.sql.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   A1. DETALLE DE VENTAS EN FORMATO PLANO
   ------------------------------------------------------------------
   FICHA
   - Granularidad: Una fila por línea vendida (pedido válido).
   - Clave: (id_pedido, numero_linea)  -> no se repite.
   - Parámetros: @FechaInicio, @FechaFin (DATE, opcionales; NULL = sin limite).
   - Columnas:
       id_pedido INT, numero_linea INT, fecha DATE, id_cliente INT,
       sku VARCHAR, categoría VARCHAR, marca VARCHAR,
       cantidad INT (unidades), precio_unitario DECIMAL (colones, histórico),
       descuento DECIMAL (colones), ingreso_neto DECIMAL (colones)
   - Privacidad: solo el ID del cliente, SIN nombre ni correo.
   - NULL: no hay columnas que puedan ser NULL (descuento sin promo = 0).
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_A1_DETALLE_VENTAS
    @FechaInicio DATE = NULL,
    @FechaFin    DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT V.IdPedido                   id_pedido,
           V.NumeroLinea                numero_linea,
           CAST(V.Fecha AS DATE)        fecha,
           V.IdCliente                  id_cliente,
           V.SKU                        sku,
           CA.Nombre                    categoria,
           MA.Nombre                    marca,
           V.Cantidad                   cantidad,
           V.PrecioUnitario             precio_unitario,
           V.DescuentoLinea             descuento,
           V.IngresoNeto                ingreso_neto
    FROM VW_LINEAS_VENDIDAS V
        INNER JOIN CATEGORIA CA ON CA.IdCategoria = V.IdCategoria
        INNER JOIN MARCA MA     ON MA.IdMarca = V.IdMarca
    WHERE (@FechaInicio IS NULL OR V.Fecha >= @FechaInicio)
      AND (@FechaFin IS NULL OR V.Fecha < DATEADD(DAY, 1, @FechaFin))
    ORDER BY V.IdPedido, V.NumeroLinea;
END
GO


/* ====================================================================
   A2. SERIE MENSUAL EN FORMATO LARGO
   ------------------------------------------------------------------
   FICHA
   - Granularidad: Una fila por mes x UNA categoría.
   - Clave: (inicio_mes, id_categoria).
   - Parámetro: @Anio INT (obligatorio).
   - Columnas:
       inicio_mes DATE (primer día del mes), id_categoria INT,
       unidades INT (unidades vendidas), ingreso_neto DECIMAL (colones)
   - Incluye TODAS las combinaciones del año, aun sin ventas (en 0):
     10 categorías x 12 meses = 120 filas.
   - NULL: nunca. Un mes sin ventas da unidades = 0 e ingreso_neto = 0.

   R2 usa una columna por categoría. A2 usa una fila por mes y categoría.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_A2_SERIE_MENSUAL_CATEGORIA
    @Anio INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT DATEFROMPARTS(@Anio, ME.Mes, 1)  inicio_mes,
           CA.IdCategoria                   id_categoria,
           ISNULL(S.Unidades, 0)            unidades,
           CAST(ISNULL(S.Ingreso, 0) AS DECIMAL(14,2)) ingreso_neto
    FROM CATEGORIA CA
        CROSS JOIN MESES ME
        LEFT JOIN (SELECT V.IdCategoria, MONTH(V.Fecha) Mes,
                          SUM(V.Cantidad) Unidades, SUM(V.IngresoNeto) Ingreso
                   FROM VW_LINEAS_VENDIDAS V
                   WHERE YEAR(V.Fecha) = @Anio
                   GROUP BY V.IdCategoria, MONTH(V.Fecha)) S
               ON S.IdCategoria = CA.IdCategoria AND S.Mes = ME.Mes
    WHERE CA.Activo = 1
    ORDER BY inicio_mes, id_categoria;
END
GO


/* ====================================================================
   A3. PERFIL DE CLIENTES A UNA FECHA DE CORTE
   ------------------------------------------------------------------
   FICHA
   - Granularidad: Una fila por cliente registrado hasta la fecha de corte.
   - Clave: id_cliente.
   - Parámetro: @FechaCorte DATE (obligatorio).
   - Columnas:
       id_cliente INT,
       dias_desde_ultima_compra INT (días entre su ultima compra y el corte),
       pedidos INT (pedidos validos hasta el corte),
       monto_acumulado DECIMAL (colones, ingreso neto hasta el corte)
   - Usa el último estado de cada pedido registrado hasta el cierre del día de corte.
   - NULL: dias_desde_ultima_compra = NULL si el cliente no tenia compras
     al corte (no hay "ultima compra"). En ese caso pedidos = 0 y monto = 0.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_A3_PERFIL_CLIENTES
    @FechaCorte DATE
AS
BEGIN
    SET NOCOUNT ON;

    WITH VentasAlCorte AS (
        SELECT P.IdCliente, P.IdPedido, P.Fecha,
               L.Cantidad * L.PrecioUnitario - L.DescuentoLinea ingreso_neto
        FROM PEDIDO P
            CROSS APPLY (
                SELECT TOP (1) H.EstadoNuevo
                FROM PEDIDO_ESTADO_HISTORIAL H
                WHERE H.IdPedido = P.IdPedido
                  AND H.Fecha < DATEADD(DAY, 1, @FechaCorte)
                ORDER BY H.Fecha DESC, H.IdHistorial DESC
            ) E
            INNER JOIN PEDIDO_LINEA L ON L.IdPedido = P.IdPedido
        WHERE P.Fecha < DATEADD(DAY, 1, @FechaCorte)
          AND E.EstadoNuevo IN ('Confirmado', 'En preparacion', 'Enviado', 'Entregado')
    )
    SELECT C.IdCliente                                         id_cliente,
           DATEDIFF(DAY, MAX(V.Fecha), @FechaCorte)             dias_desde_ultima_compra,
           COUNT(DISTINCT V.IdPedido)                          pedidos,
           CAST(ISNULL(SUM(V.ingreso_neto), 0) AS DECIMAL(14,2)) monto_acumulado
    FROM CLIENTE C
        LEFT JOIN VentasAlCorte V ON V.IdCliente = C.IdCliente
    WHERE C.FechaRegistro <= @FechaCorte
    GROUP BY C.IdCliente
    ORDER BY C.IdCliente;
END
GO


/* ====================================================================
   A4. CANASTA DE PRODUCTOS
   ------------------------------------------------------------------
   FICHA
   - Granularidad: Una fila por par de SKU distintos que aparecieron
     juntos en al menos un pedido válido.
   - Clave: (sku_a, sku_b) con sku_a < sku_b.
   - Parámetros: ninguno.
   - Columnas: sku_a VARCHAR, sku_b VARCHAR, pedidos INT (pedidos distintos
     que contienen el par).
   - NULL: nunca.

   El orden de los SKU evita duplicar pares en sentido inverso.
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_A4_CANASTA_PRODUCTOS
AS
BEGIN
    SET NOCOUNT ON;

    SELECT A.SKU                      sku_a,
           B.SKU                      sku_b,
           COUNT(DISTINCT A.IdPedido) pedidos
    FROM VW_LINEAS_VENDIDAS A
        INNER JOIN VW_LINEAS_VENDIDAS B
                ON B.IdPedido = A.IdPedido
               AND A.SKU < B.SKU                  -- par ordenado, sin repetir
    GROUP BY A.SKU, B.SKU
    ORDER BY pedidos DESC, sku_a, sku_b;
END
GO


/* ====================================================================
   A5. CALIDAD DE DATOS
   ------------------------------------------------------------------
   FICHA
   - Granularidad: Una fila por control de calidad.
   - Clave: control.
   - Parámetros: ninguno.
   - Columnas:
       control VARCHAR (nombre del control),
       población VARCHAR (que registros se evaluan),
       registros_evaluados INT, registros_con_incidencia INT,
       porcentaje DECIMAL (incidencias * 100 / evaluados)
   - NULL: porcentaje = NULL si no hay registros evaluados (sin denominador).
   - Cero incidencias indica que el control no encontró defectos en los datos evaluados.

   CONTROLES Y SU POBLACIÓN
     1. SKU duplicado ............ todos los productos      (lo previene UNIQUE)
     2. Categoría ausente ........ todos los productos      (lo previenen NOT NULL + FK)
     3. Total que no concilia .... todos los pedidos        (lo garantiza SP_PEDIDO_COMPRAR)
     4. Stock negativo ........... todos los productos      (lo previene CHECK)
     5. Stock que no concilia .... productos con movimientos (existencia = suma de movimientos)
   ==================================================================== */
CREATE OR ALTER PROCEDURE SP_A5_CALIDAD_DATOS
AS
BEGIN
    SET NOCOUNT ON;

    SELECT Q.control, Q.poblacion, Q.registros_evaluados, Q.registros_con_incidencia,
           CAST(CASE WHEN Q.registros_evaluados = 0 THEN NULL              -- sin denominador
                     ELSE Q.registros_con_incidencia * 100.0 / Q.registros_evaluados
                END AS DECIMAL(6,2)) porcentaje
    FROM (
        -- 1. SKU duplicado
        SELECT 'SKU duplicado' control, 'Productos' poblacion,
               (SELECT COUNT(*) FROM PRODUCTO) registros_evaluados,
               (SELECT COUNT(*) FROM PRODUCTO P
                WHERE (SELECT COUNT(*) FROM PRODUCTO P2 WHERE P2.SKU = P.SKU) > 1) registros_con_incidencia

        UNION ALL
        -- 2. Categoría ausente (nula o que no existe)
        SELECT 'Categoria ausente', 'Productos',
               (SELECT COUNT(*) FROM PRODUCTO),
               (SELECT COUNT(*) FROM PRODUCTO P
                WHERE P.IdCategoria IS NULL
                   OR NOT EXISTS (SELECT 1 FROM CATEGORIA C WHERE C.IdCategoria = P.IdCategoria))

        UNION ALL
        -- 3. Total de pedido que no concilia con sus líneas
        SELECT 'Total de pedido que no concilia', 'Pedidos',
               (SELECT COUNT(*) FROM PEDIDO),
               (SELECT COUNT(*) FROM PEDIDO PE
                WHERE PE.Total <> COALESCE(
                    (SELECT CAST(SUM(L.Cantidad * L.PrecioUnitario - L.DescuentoLinea) AS DECIMAL(28,2))
                     FROM PEDIDO_LINEA L
                     WHERE L.IdPedido = PE.IdPedido), 0.00) + PE.CostoEnvio)

        UNION ALL
        -- 4. Stock negativo
        SELECT 'Stock negativo', 'Productos',
               (SELECT COUNT(*) FROM PRODUCTO),
               (SELECT COUNT(*) FROM PRODUCTO WHERE Existencia < 0)

        UNION ALL
        -- 5. Stock que no concilia con la suma de movimientos
        SELECT 'Stock que no concilia con movimientos', 'Productos con movimientos',
               (SELECT COUNT(DISTINCT IdProducto) FROM MOVIMIENTO_INVENTARIO),
               (SELECT COUNT(*) FROM PRODUCTO P
                WHERE EXISTS (SELECT 1 FROM MOVIMIENTO_INVENTARIO M WHERE M.IdProducto = P.IdProducto)
                  AND P.Existencia <> (SELECT SUM(M.Cantidad) FROM MOVIMIENTO_INVENTARIO M
                                       WHERE M.IdProducto = P.IdProducto))
    ) Q;
END
GO
