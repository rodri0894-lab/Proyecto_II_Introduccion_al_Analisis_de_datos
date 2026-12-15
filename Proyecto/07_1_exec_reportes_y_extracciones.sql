/*
  TEC - BA1002 Introducción a la Administración de Datos
  Proyecto II: Tienda de tecnologia
  Estudiantes: Yara Pérez Gutiérrez
               Santiago Mora Zúñiga
               Rodrigo Arroyo Acuña

  SCRIPT 07_1: EXEC DE REPORTES Y EXTRACCIONES
  - Ejemplos de ejecución de R1 a R10 y A1 a A5, y detalle del pedido 4.
  - Incluye resultados esperados, nombres de exportación y el cotejo con Power BI.
  - Para los archivos de entrega, usar los datos de la carga base.
*/

USE TIENDA_TECNOLOGIA
GO


/* ====================================================================
   EJECUCIÓN DE LOS REPORTES R1 A R10 Y RESULTADOS ESPERADOS
   Para revisar un reporte por separado, seleccionar su bloque y presionar F5. 
   En R8 y R10 se puede seleccionar cada EXEC por separado.
   ==================================================================== */
-- R1. Top 5 clientes
-- Resultado esperado: 5 filas, ordenadas de mayor a menor monto.
EXEC SP_R1_TOP5_CLIENTES;

-- R2. Matriz cliente por categoría
-- Resultado esperado: 20 filas, con montos en cero para los clientes 16 a 20.
EXEC SP_R2_MATRIZ_CLIENTE_CATEGORIA;

-- R3. Ventas mensuales por marca
-- Resultado esperado: 120 filas (10 marcas por 12 meses), con ventas en cero en abril.
EXEC SP_R3_VENTAS_MENSUALES_MARCA @Anio = 2026;

-- R4. Evolución mensual
-- Resultado esperado: 12 filas. Abril y diciembre tienen 0 pedidos y ticket promedio NULL.
EXEC SP_R4_EVOLUCION_MENSUAL @Anio = 2026;

-- R5. Productos más vendidos
-- Resultado esperado: Dos resultados de 10 filas, uno por unidades y otro por ingresos.
EXEC SP_R5_TOP10_PRODUCTOS;

-- R6. Inventario crítico
-- Resultado esperado: Productos activos con existencias por debajo del mínimo.
EXEC SP_R6_INVENTARIO_CRITICO;

-- R7. Rentabilidad por categoría
-- Resultado esperado: 10 filas, una por categoría.
EXEC SP_R7_RENTABILIDAD_CATEGORIA;

-- R8. Clientes sin compras
-- Resultado esperado: Clientes 16 a 20, que nunca han comprado.
EXEC SP_R8_CLIENTES_SIN_COMPRAS;

-- Resultado esperado: Clientes que nunca han comprado o que no compraron en noviembre.
EXEC SP_R8_CLIENTES_SIN_COMPRAS '2026-11-01', '2026-11-30';

-- R9. Comparación mensual
-- Resultado esperado: 12 filas, con variación porcentual NULL en enero y mayo.
EXEC SP_R9_COMPARACION_MENSUAL @Anio = 2026;

-- R10. Resumen de pedidos
-- Resultado esperado: 30 pedidos, incluidos los 3 cancelados.
EXEC SP_R10_RESUMEN_PEDIDOS;

-- Resultado esperado: Solo los 3 pedidos cancelados.
EXEC SP_R10_RESUMEN_PEDIDOS @Estado = 'Cancelado';
GO


/* ====================================================================
   EJECUCIÓN DE LAS EXTRACCIONES A1 A A5 Y RESULTADOS ESPERADOS
   Para revisar una extracción por separado, seleccionar su bloque y presionar F5.
   ==================================================================== */
-- A1. Detalle de ventas en formato plano
-- Resultado esperado: 87 líneas vendidas, con clave única e ingreso neto igual a R4.
-- Archivo: A1_detalle_ventas.csv
EXEC SP_A1_DETALLE_VENTAS;

-- A2. Serie mensual en formato largo
-- Resultado esperado: 120 filas y ventas en cero para abril.
-- Archivo: A2_serie_mensual.csv
EXEC SP_A2_SERIE_MENSUAL_CATEGORIA @Anio = 2026;

-- A3. Perfil de clientes a una fecha de corte
-- Resultado esperado: una fila por cliente registrado al 30 de junio de 2026.
-- Archivo: A3_perfil_clientes.csv
EXEC SP_A3_PERFIL_CLIENTES @FechaCorte = '2026-06-30';

-- A4. Canasta de productos
-- Resultado esperado: 137 pares distintos, sin repetir pares en sentido inverso.
-- Archivo: A4_canasta.csv
EXEC SP_A4_CANASTA_PRODUCTOS;

-- A5. Calidad de datos
-- Resultado esperado: cinco controles con cero incidencias en la carga base.
-- Archivo: A5_calidad.csv
EXEC SP_A5_CALIDAD_DATOS;
GO


/* ====================================================================
   EXPORTACIONES Y COTEJO CON POWER BI
   Para los CSV de entrega, usar los datos de la carga base.
   P4 y P9 dejan pedidos cancelados de prueba que A5 incluye en su conteo.
   Ejecutar el bloque correspondiente en cuadrícula y usar
   Guardar resultados como. Verificar que el CSV incluya los encabezados.
   - R4: R4_evolucion_mensual.csv. En febrero se esperan 2 772 000 colones.
   - R7: R7_rentabilidad.csv.
   - A1 a A5: usar los nombres indicados en sus ejemplos de EXEC.
   - Pedido 4: Pedido_4.pdf. Imprimir los resultados del detalle como PDF.
   ==================================================================== */
EXEC SP_PEDIDO_DETALLE @IdPedido = 4;
GO
