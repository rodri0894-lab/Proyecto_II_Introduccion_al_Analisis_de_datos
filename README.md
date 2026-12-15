# Tienda de tecnología — Guía de ejecución

Proyecto II de BA1002 Introducción a la Administración de Datos. Esta guía reproduce la base de muestra, los reportes, las pruebas y el informe de ventas en Power BI. La documentación técnica, el diccionario y las evidencias están en [00_2_Documentacion_y_Evidencias.pdf](00_2_Documentacion_y_Evidencias.pdf). El diagrama entidad-relación se entrega como [00_3_Diagrama_ER_Tienda_Tecnologia.png](00_3_Diagrama_ER_Tienda_Tecnologia.png).

## Ruta rápida de ejecución

1. [Conectate en SSMS](#preparar-ssms) y [creá y cargá la base](#crear-y-cargar) con los scripts 01 a 06.
2. [Generá los CSV y el PDF del pedido 4](#exportaciones) con 07.1.
3. [Ejecutá las comprobaciones y las pruebas](#pruebas) con 07.2, incluida P9 en dos sesiones.
4. [Configurá y comprobá los permisos](#seguridad) con el script 08.
5. [Actualizá el informe de Power BI y cotejá febrero](#power-bi).

**Antes de P4 y P9:** generá los CSV con la carga base. Esas pruebas dejan pedidos cancelados y cambian el conteo de A5.

<a id="preparar-ssms"></a>

## 1. Preparar SSMS

1. En Windows, confirmá que estén disponibles SQL Server Express, SQL Server Management Studio (SSMS) y Power BI Desktop.
2. Abrí SSMS y conectate con **Windows Authentication** a `localhost\SQLEXPRESS`. Si tu instancia tiene otro nombre, usá ese nombre tanto en SSMS como al actualizar Power BI.
3. Usá una instancia de pruebas y una cuenta con permisos para crear la base y sus objetos. Para reproducir la carga original desde cero, `TIENDA_TECNOLOGIA` debe estar disponible como nombre de una base nueva. Si la base ya existe, comprobá de quién es y si contiene información que debés conservar. Podés usar otra instancia de pruebas para ejecutar los scripts intactos.
4. Abrí los archivos desde esta carpeta con **File → Open → File**. **F5** ejecuta el archivo completo cuando no hay una selección. Para ejecutar un bloque, seleccioná desde su primera instrucción hasta su `GO` final, cuando exista, y presioná **F5**. Conservá la misma conexión a la instancia y confirmá la base seleccionada antes de ejecutar bloques sueltos.

<a id="crear-y-cargar"></a>

## 2. Crear y cargar la base

Ejecutá **cada archivo completo, uno por uno**, en este orden. Si SSMS muestra un error, resolvelo antes de pasar al siguiente.

| Orden | Archivo | Función y verificación |
| --- | --- | --- |
| 01 | [01_esquema_e_indices.sql](01_esquema_e_indices.sql) | Crea `TIENDA_TECNOLOGIA`, las 20 tablas del modelo, sus restricciones y cuatro índices no agrupados. La comprobación final del esquema debe listar 20 tablas. |
| 02 | [02_vistas.sql](02_vistas.sql) | Crea las vistas de promociones vigentes, catálogo y líneas vendidas. |
| 03.1 | [03_1_sp_operativos.sql](03_1_sp_operativos.sql) | Instala los procedimientos de catálogo, clientes, direcciones, métodos de pago e inventario. |
| 03.2 | [03_2_sp_operativos.sql](03_2_sp_operativos.sql) | Instala los procedimientos de promociones, reseñas, carritos, compras, estados, cancelaciones y detalle de pedidos. |
| 04 | [04_triggers.sql](04_triggers.sql) | Instala la auditoría de cambios de precio y costo y la protección contra el borrado físico de productos. |
| 05.1 | [05_1_carga_datos.sql](05_1_carga_datos.sql) | Carga una sola vez el catálogo y los datos iniciales mediante procedimientos. Verificá 50 productos, 20 clientes y cero diferencias en la conciliación de inventario. |
| 05.2 | [05_2_carga_datos.sql](05_2_carga_datos.sql) | Carga una sola vez promociones, pedidos y reseñas. Verificá 30 pedidos: 25 entregados, 3 cancelados, 1 confirmado y 1 enviado. Las conciliaciones de inventario y de total de pedido deben devolver cero filas. |
| 06.1 | [06_1_sp_reportes.sql](06_1_sp_reportes.sql) | Instala R1–R10 y la tabla auxiliar `MESES`. |
| 06.2 | [06_2_sp_extracciones.sql](06_2_sp_extracciones.sql) | Instala A1–A5 con sus contratos de salida. |

**Exportá inmediatamente después de la carga y antes de las pruebas P4 y P9.** Esas pruebas dejan pedidos cancelados de prueba y cambian, entre otros resultados, el conteo de pedidos evaluados por A5. Si ya las corriste, conservá las exportaciones tomadas con la carga original o reproducí la carga base en otra instancia de pruebas.

<a id="exportaciones"></a>

## 3. Ejecutar 07.1 y generar las exportaciones

Abrí [07_1_exec_reportes_y_extracciones.sql](07_1_exec_reportes_y_extracciones.sql) y ejecutá primero su bloque `USE TIENDA_TECNOLOGIA`. El archivo reúne ejemplos de R1–R10, A1–A5 y el detalle del pedido 4. Para revisar o exportar una salida, seleccioná **solo el EXEC correspondiente**. R5 tiene dos cuadrículas, una por unidades y otra por ingresos. R8 y R10 traen ejemplos separados con y sin filtros.

### CSV

1. En SSMS, habilitá **Tools → Options → Query Results → SQL Server → Results to Grid → Include column headers when copying or saving the results**. Si la opción no se refleja en tu pestaña actual, abrí una nueva ventana de consulta.
2. Seleccioná **Results to Grid** con **Ctrl+D**. Ejecutá el `EXEC` del archivo que querés generar.
3. En **Results**, hacé clic derecho en la cuadrícula y elegí **Save Results As…**. Guardá como CSV con el nombre indicado abajo. Repetí estos pasos para cada salida.
4. Abrí cada CSV en un editor de texto y verificá la fila de encabezados y el número de filas de datos. Los archivos de esta entrega usan coma como separador y punto decimal. Si Excel muestra todo en una columna, importá desde **Data → From Text/CSV** y elegí coma. Conservá los tickets sin pedidos como `NULL` en la exportación de SQL Server.

| Salida | EXEC en 07.1 | Archivo | Control con la carga base |
| --- | --- | --- | --- |
| R4 | `EXEC SP_R4_EVOLUCION_MENSUAL @Anio = 2026` | [R4_evolucion_mensual.csv](R4_evolucion_mensual.csv) | 12 meses, febrero ₡2 772 000. Abril y diciembre con cero pedidos. |
| R7 | `EXEC SP_R7_RENTABILIDAD_CATEGORIA` | [R7_rentabilidad.csv](R7_rentabilidad.csv) | 10 categorías. |
| A1 | `EXEC SP_A1_DETALLE_VENTAS` | [A1_detalle_ventas.csv](A1_detalle_ventas.csv) | 87 líneas, llave `(id_pedido, numero_linea)` única, ingreso neto total ₡15 412 250. |
| A2 | `EXEC SP_A2_SERIE_MENSUAL_CATEGORIA @Anio = 2026` | [A2_serie_mensual.csv](A2_serie_mensual.csv) | 120 filas, una por combinación de 12 meses y 10 categorías. |
| A3 | `EXEC SP_A3_PERFIL_CLIENTES @FechaCorte = '2026-06-30'` | [A3_perfil_clientes.csv](A3_perfil_clientes.csv) | 20 clientes al corte. |
| A4 | `EXEC SP_A4_CANASTA_PRODUCTOS` | [A4_canasta.csv](A4_canasta.csv) | 137 pares distintos de SKU en el CSV. |
| A5 | `EXEC SP_A5_CALIDAD_DATOS` | [A5_calidad.csv](A5_calidad.csv) | Cinco controles, cero incidencias y 30 pedidos evaluados en la conciliación de totales. |

### PDF del pedido 4

1. En la misma base ejecutá `EXEC dbo.SP_PEDIDO_DETALLE @IdPedido = 4;`.
2. Copiá **con encabezados** ambas cuadrículas de SSMS. La primera contiene el encabezado del pedido, con cliente, fecha, estado, dirección, medio de pago y totales. La segunda contiene las ocho líneas, con SKU, producto, cantidad, precio, descuento e importe de línea.
3. Pegá ambas cuadrículas en una hoja de Excel o en un documento de Word bajo el título **Pedido 4**. Ajustá columnas y orientación para que quepan los importes y encabezados. Verificá la vista previa y guardá como PDF mediante **File → Save As → PDF**. El archivo final debe llamarse [Pedido_4.pdf](Pedido_4.pdf).

<a id="pruebas"></a>

## 4. Ejecutar 07.2 y guardar evidencias

### Comprobaciones y pruebas P1–P8

Abrí [07_2_1_exec_comprobaciones_y_pruebas.sql](07_2_1_exec_comprobaciones_y_pruebas.sql), ejecutá su `USE` y corré **un bloque a la vez**. Empezá con las comprobaciones A1–A5. Capturá los resultados que demuestran la llave y conciliación de A1, las combinaciones de A2, los cortes de A3, la canasta de A4 y los controles de A5. En A4, los **144 pares por pedido** del bloque de comprobación cuentan apariciones antes de consolidarlas en **137 pares distintos** del CSV.

| Prueba | Resultado clave |
| --- | --- |
| P1 | Compra confirmada, pago aprobado y descuento de dos unidades del stock. La prueba revierte la compra. |
| P2–P3 | Error esperado `50206`. Saldos y conteos sin cambios. |
| P4 | El primer intento de cancelar repone tres unidades. El segundo devuelve `50312` sin volver a reponerlas. |
| P5 | Error `50303` al intentar una transición inválida. El pedido continúa confirmado. |
| P6 | Cambiar el precio de catálogo deja intactos el precio histórico de la línea y el ingreso. |
| P7 | La reseña duplicada devuelve `50114` y el SKU duplicado devuelve `50021`. |
| P8 | La operación sobre cinco productos genera cinco filas de auditoría. La prueba revierte el cambio. |

Guardá las capturas de **Results** con los resultados y los códigos esperados. Para los índices, ejecutá el último bloque con `SET STATISTICS IO ON` y capturá las cuatro líneas de lecturas lógicas en **Messages**. Si elegís documentar además el plan real, activalo con **Ctrl+M** antes de correr el bloque.

### P9 en dos sesiones

1. Abrí [07_2_2_prueba9_sesion_A.sql](07_2_2_prueba9_sesion_A.sql) en una ventana y [07_2_3_prueba9_sesion_B.sql](07_2_3_prueba9_sesion_B.sql) en otra, ambas contra la misma base. Hacé la prueba sin otras operaciones sobre esa base.
2. **A, paso 1.** Ejecutá únicamente ese bloque. Copiá `IdPrueba` y anotá `IdPedidoA`. Dejá abierta la ventana A con la transacción iniciada.
3. **B, paso 2.** Reemplazá `<IdPrueba de la ventana A>` por el valor copiado y ejecutá el bloque. B debe quedar esperando el bloqueo de A.
4. **A, paso 3.** Ejecutá `COMMIT TRANSACTION` mientras B espera. En B verificá y capturá el error `50206` y `Resultado = OK`.
5. **A, paso 4.** Verificá y capturá `StockFinal = 0`, una sola compra y `Resultado = OK`.
6. **A, paso 5.** Cancelá el pedido creado por la prueba mediante el bloque de limpieza y capturá `StockRestaurado = 1`. El pedido queda guardado como cancelado.

Si B termina antes de confirmar A, revisá el mensaje. Si A mantiene una transacción abierta de esta prueba, ejecutá `ROLLBACK TRANSACTION` en A antes de volver a iniciar. Conservá la misma ventana A durante toda la secuencia, porque contiene `#P9`.

<a id="seguridad"></a>

## 5. Ejecutar el script 08

Ejecutá [08_seguridad.sql](08_seguridad.sql) completo. Configura `ROL_REPORTES` y su usuario de prueba `USR_REPORTES`, con permiso para ejecutar R4. Guardá la captura de **Messages** con **S1 OK** para R4 y **S2 OK (229)** para la inserción de marca denegada. Al final, **Results** debe indicar `OK` al comprobar que se restauró el usuario original.

El usuario de prueba se crea con `WITHOUT LOGIN` para las comprobaciones dentro de SSMS. Power BI usa la cuenta de Windows con acceso a la base.

<a id="power-bi"></a>

## 6. Abrir, actualizar y cotejar Power BI

1. Abrí [09_PowerBI_R4_Evolucion_Mensual.pbix](09_PowerBI_R4_Evolucion_Mensual.pbix) en Power BI Desktop.
2. En **Home → Transform data**, seleccioná `Consulta1` y luego el paso **Origen**. Verificá el conector **SQL Server**, servidor `localhost\SQLEXPRESS`, base `TIENDA_TECNOLOGIA` y este comando en modo **Importar**:

   ```sql
   EXEC dbo.SP_R4_EVOLUCION_MENSUAL @Anio = 2026;
   ```

   Si la instancia tiene otro nombre, editá el paso **Origen** con el servidor que usaste en SSMS y conservá la base y la instrucción SQL. El informe importa directamente la salida de R4. El CSV de R4 es un archivo de entrega independiente.
3. Si Power BI solicita acceso, elegí **Windows → Use my current credentials → Connect**. Si no se establece la conexión, verificá el nombre de instancia, el permiso de ejecución y la configuración de cifrado del servidor.
4. Volvé con **Close & Apply** si estás en el editor y pulsá **Home → Refresh** en el informe. Confirmá que aparezcan los 12 meses de 2026.
5. Pasá el cursor por la barra del **mes 2**. El recuadro debe mostrar **2,772,000.00 colones**. Ejecutá el mismo `EXEC` en SSMS y compará la columna `Ventas` de la fila `Mes = 2`.
6. Guardá el informe con **Ctrl+S** y conservá las dos capturas del cotejo, una del gráfico con el importe exacto y otra de la cuadrícula de SSMS. La documentación técnica reúne esas capturas, junto con las de A1–A5, P1–P9, índices y S1–S2.

## Referencias de las herramientas

- [Resultados de consultas y exportación desde SSMS](https://learn.microsoft.com/en-us/ssms/quickstarts/work-with-query-results)
- [Conector SQL Server en Power Query](https://learn.microsoft.com/en-us/power-query/connectors/sql-server)
