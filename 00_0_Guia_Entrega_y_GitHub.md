# Guía de ejecución, defensa y publicación en GitHub

> Complementa el archivo [`00_1_README.md`](00_1_README.md). El README explica cómo ejecutar el proyecto; esta guía sirve para **preparar la entrega**, generar evidencia verificable y publicar un repositorio ordenado.

## Alcance de la evaluación actualizada

La evaluación vigente está definida en `../Rubrica evaluacion.xlsx` y dura 30 minutos.

### Se evalúa en vivo

- Datos y carga reproducible.
- Modelo ER, diccionario e histórico.
- Restricciones, índices y permisos.
- CRUD, catálogo, carrito, promociones, inventario y reseñas.
- Compra, atomicidad, cancelación, estados y concurrencia.
- Vistas y auditoría multi-fila.
- Reportes: **R1, R2, R3, R4, R7 y R9**.
- Extracciones: **A1, A2, A3 y A4**.
- Power BI conectado a SQL Server mediante un procedimiento almacenado.

### Fuera de alcance para puntaje

La rúbrica actualizada excluye del puntaje: aplicación, repositorio Git con participación identificable, R5/R6/R8/R10 y A5. Aun así, estos archivos se conservan porque hacen el proyecto más completo.

---

## 1. Estructura esperada del proyecto

No cambiar los nombres de scripts SQL sin actualizar sus referencias en el README y esta guía.

```text
Proyecto/
├── 00_0_Guia_Entrega_y_GitHub.md
├── 00_1_README.md
├── 00_2_Documentacion_y_Evidencias.pdf
├── 00_3_Diagrama_ER_Tienda_Tecnologia.png
├── 01_esquema_e_indices.sql
├── 02_vistas.sql
├── 03_1_sp_operativos.sql
├── 03_2_sp_operativos.sql
├── 04_triggers.sql
├── 05_1_carga_datos.sql
├── 05_2_carga_datos.sql
├── 06_1_sp_reportes.sql
├── 06_2_sp_extracciones.sql
├── 07_1_exec_reportes_y_extracciones.sql
├── 07_2_1_exec_comprobaciones_y_pruebas.sql
├── 07_2_2_prueba9_sesion_A.sql
├── 07_2_3_prueba9_sesion_B.sql
├── 08_seguridad.sql
├── 09_PowerBI_R4_Evolucion_Mensual.pbix
├── A1_detalle_ventas.csv
├── A2_serie_mensual.csv
├── A3_perfil_clientes.csv
├── A4_canasta.csv
├── A5_calidad.csv
├── R4_evolucion_mensual.csv
├── R7_rentabilidad.csv
└── Pedido_4.pdf
```

---

## 2. Preparación antes de ejecutar

### Requisitos

- SQL Server y SQL Server Management Studio (SSMS).
- Permisos para crear la base `TIENDA_TECNOLOGIA` y sus objetos.
- Power BI Desktop en el equipo donde se hará la defensa.
- Dos ventanas de SSMS para ejecutar la prueba P9 de concurrencia.

### Reglas de seguridad

- No subir contraseñas, archivos `.env`, tokens ni cadenas de conexión reales.
- Usar autenticación de Windows para la demostración de Power BI cuando sea posible.
- Ejecutar pruebas sobre una base de demostración, no sobre datos personales o productivos.

---

## 3. Instalación desde base vacía

Abrir SSMS y ejecutar, en este orden:

1. `01_esquema_e_indices.sql`
2. `02_vistas.sql`
3. `03_1_sp_operativos.sql`
4. `03_2_sp_operativos.sql`
5. `04_triggers.sql`
6. `05_1_carga_datos.sql`
7. `05_2_carga_datos.sql`
8. `06_1_sp_reportes.sql`
9. `06_2_sp_extracciones.sql`
10. `08_seguridad.sql`

Después ejecutar, sin modificar la carga base:

11. `07_1_exec_reportes_y_extracciones.sql`
12. `07_2_1_exec_comprobaciones_y_pruebas.sql`
13. `07_2_2_prueba9_sesion_A.sql` y `07_2_3_prueba9_sesion_B.sql` en ventanas separadas.

> La carga está pensada para ejecutarse una vez por base. Si se desea repetir toda la demostración, recrear la base desde `01_esquema_e_indices.sql` en vez de ejecutar la carga nuevamente sobre datos existentes.

---

## 4. Checklist técnico de la rúbrica

| Bloque | Evidencia que debe estar lista | Estado |
|---|---|---|
| D1 Datos | 10 marcas, 10 categorías, 50 productos, 20 clientes, 30 pedidos, 5 promociones, 20 reseñas y 30 movimientos | [ ] |
| M1 Modelo | Diagrama ER abierto, PK/FK, cardinalidad, opcionalidad y explicación de 3FN | [ ] |
| M2 Histórico | Precio, costo y descuento conservados en `PEDIDO_LINEA`; P6 listo | [ ] |
| E1 Integridad | Duplicado SKU/reseña rechazado; restricciones explicables | [ ] |
| E2 Índices | Cuatro índices y salida de `STATISTICS IO` / plan real | [ ] |
| S1 CRUD | Alta, modificación y baja lógica mediante SP | [ ] |
| S2 Carrito | Carrito, promociones, subtotal, descuento y envío conciliados | [ ] |
| S3 Inventario | Movimiento con motivo/responsable, bajo mínimo y reseña duplicada | [ ] |
| T1/T2 Compra | Compra válida y dos escenarios de falta de stock | [ ] |
| T3 Estados | Transición inválida y cancelación con reintegro único | [ ] |
| T4 Concurrencia | Sesión A y B preparadas, última unidad y limpieza final | [ ] |
| V1 Auditoría | Tres vistas y `UPDATE` multi-fila que genera auditoría | [ ] |
| Reportes | R1, R2, R3, R4, R7 y R9 con `EXEC` y resultado esperado | [ ] |
| Extracciones | A1, A2, A3 y A4 con CSV y comprobaciones | [ ] |
| Power BI | Refresh exitoso y cotejo con `SP_R4_EVOLUCION_MENSUAL` | [ ] |

---

## 5. Pruebas críticas para la defensa

### P1 — Compra válida

Demostrar que una compra crea de forma consistente:

- Pedido confirmado.
- Línea de pedido.
- Pago simulado aprobado.
- Movimiento de inventario de salida.
- Historial de estado.
- Disminución exacta de existencias.

### P2 y P3 — Stock insuficiente y atomicidad

Demostrar que, si falta stock en una o varias líneas:

- Se devuelve el error esperado.
- No queda pedido parcial.
- No queda pago parcial.
- No quedan movimientos parciales.
- El inventario permanece sin cambios.

### P4 y P5 — Cancelación y estados

Demostrar:

- Cancelación antes de envío.
- Reintegro de stock una sola vez.
- Segundo intento de cancelación rechazado.
- Transición de estado inválida rechazada.
- Historial con fecha y responsable.

### P6, P7 y P8 — Histórico, duplicados y trigger

Demostrar:

- Cambio de precio de catálogo sin alterar ventas históricas.
- Rechazo de SKU y reseña duplicados.
- Un `UPDATE` de varios productos genera una fila de auditoría por cada producto afectado.

### P9 — Concurrencia de última unidad

1. Abrir dos ventanas de SSMS: **sesión A** y **sesión B**.
2. Ejecutar los scripts `07_2_2_prueba9_sesion_A.sql` y `07_2_3_prueba9_sesion_B.sql` siguiendo los comentarios numerados.
3. Resultado esperado:
   - A confirma una única compra.
   - B recibe error `50206` por falta de stock.
   - Stock final en cero, nunca negativo.
   - El intento fallido no deja pedido, pago ni movimiento.
4. Ejecutar la limpieza indicada para devolver el stock a uno.

---

## 6. Índices: cómo demostrar el criterio E2

En SSMS:

1. Abrir `07_2_1_exec_comprobaciones_y_pruebas.sql`.
2. Ubicar el bloque de índices.
3. Activar el plan de ejecución real con **Ctrl+M**.
4. Ejecutar las consultas con `SET STATISTICS IO ON`.
5. Mostrar la pestaña **Mensajes** y el plan resultante.

Los cuatro índices que deben poder explicarse son:

| Índice | Uso principal |
|---|---|
| `IX_PEDIDO_Fecha_Estado` | Reportes por período y estado |
| `IX_PEDIDO_IdCliente` | Compras por cliente, R1/R8/A3 |
| `IX_PEDIDO_LINEA_IdProducto` | Productos y rentabilidad |
| `IX_PRODUCTO_IdCategoria` | Catálogo y análisis por categoría |

Con una carga pequeña SQL Server puede preferir un scan. No esconderlo: explicar que la justificación depende de filtros frecuentes y crecimiento esperado de pedidos/líneas.

---

## 7. Reportes y extracciones a defender

### Reportes vigentes

| Reporte | Qué se debe explicar |
|---|---|
| R1 | Top 5, desempate, pedidos distintos y productos distintos |
| R2 | Matriz cliente/categoría y monto neto |
| R3 | Doce meses por marca, incluidos meses en cero |
| R4 | Ventas netas, pedidos distintos, ticket y meses sin pedidos |
| R7 | Ingreso, costo histórico y utilidad bruta |
| R9 | `LAG`, variación absoluta/porcentual y casos `NULL` |

### Extracciones vigentes

| Extracción | Contrato que se debe mencionar |
|---|---|
| A1 | Una fila por línea, clave pedido-línea y conciliación con R4 |
| A2 | Una fila por mes-categoría, 120 combinaciones y ceros |
| A3 | Una fila por cliente al corte; compras posteriores no afectan resultado |
| A4 | Una fila por par de SKU; `SKU_A < SKU_B`, sin inversos ni autopares |

Para cada extracción, mostrar el CSV correspondiente con encabezados y sin subtotales.

---

## 8. Power BI: verificación final

1. Abrir `09_PowerBI_R4_Evolucion_Mensual.pbix`.
2. Verificar que la fuente es SQL Server en modo **Importar**.
3. Confirmar que utiliza:

   ```sql
   EXEC dbo.SP_R4_EVOLUCION_MENSUAL @Anio = 2026;
   ```

4. Actualizar el informe.
5. Ejecutar el mismo `EXEC` en SSMS.
6. Cotejar febrero de 2026:

   ```text
   Power BI: ₡2 772 000
   SQL Server: 2772000.00
   ```

7. Verificar que el gráfico contiene pregunta, período, unidad y dos frases de interpretación.

### Riesgo de permisos

Antes de la defensa, la cuenta Windows que usa Power BI debe poder conectarse a `TIENDA_TECNOLOGIA` y ejecutar R4. Probar el refresh en el mismo equipo donde se presentará.

---

## 9. Guion sugerido para 30 minutos

| Minutos | Bloque | Responsable sugerido |
|---:|---|---|
| 0–3 | Modelo ER, 3FN y granularidad de línea | Integrante 1 |
| 3–6 | Restricciones, índices y permisos | Integrante 2 |
| 6–10 | CRUD, catálogo, carrito, promociones, inventario y reseñas | Integrante 3 |
| 10–17 | Compra, stock insuficiente, estados y cancelación | Integrante 1 |
| 17–20 | Concurrencia P9 en dos sesiones | Integrante 2 |
| 20–23 | Vistas y auditoría multi-fila | Integrante 3 |
| 23–27 | R1/R2/R3/R4/R7/R9 y A1/A2/A3/A4 | Todos |
| 27–30 | Refresh Power BI y cotejo de febrero | Integrante 1 |

Cada integrante debe poder explicar al menos una relación, un SP y una consulta analítica.

---

## 10. Publicación en GitHub

Aunque GitHub está fuera del puntaje actualizado, publicar el proyecto ordenadamente mejora la entrega y permite reconstruirla.

### Antes del primer commit

1. Revisar que no haya contraseñas, usuarios personales, tokens ni archivos `.env`.
2. Verificar que los CSV contienen solo datos ficticios.
3. Confirmar que el PBIX no contiene credenciales guardadas.
4. Mantener el README y esta guía en la raíz.
5. No subir copias temporales de SSMS ni archivos `.bak`.

### `.gitignore` recomendado

Crear un archivo `.gitignore` con:

```gitignore
# Credenciales y configuración local
.env
.env.*
*.local
*.local.*

# Python
__pycache__/
*.py[cod]
.venv/
venv/

# SQL Server y archivos temporales
*.bak
*.trn
*.log
*.tmp

# IDE
.vscode/
.idea/
```

### Comandos sugeridos

Desde la carpeta `Proyecto`:

```text
git init
git add .
git status
git commit -m "docs: add database project delivery package"
git branch -M main
git remote add origin <URL_DEL_REPOSITORIO>
git push -u origin main
```

Antes de `git add .`, revisar `git status` y confirmar que no se agreguen secretos ni archivos locales.

### Nombre y descripción sugeridos

**Repositorio:**

```text
Proyecto_SQL_Yara_Rodrigo_Santiago
```

**Descripción:**

```text
Proyecto académico de comercio electrónico en SQL Server: modelo relacional, SP operativos, transacciones, reportes, extracciones y Power BI.
```

---

## 11. Cierre antes de entregar

- [ ] La base se instaló desde cero en el orden indicado.
- [ ] La carga cumple los mínimos del proyecto.
- [ ] P1–P9 fueron ejecutadas en la base de demostración.
- [ ] La prueba P9 se hizo con dos sesiones reales.
- [ ] Se revisaron índices con `STATISTICS IO` y plan real.
- [ ] R1, R2, R3, R4, R7 y R9 están listos para ejecutar.
- [ ] A1, A2, A3 y A4 tienen CSV válidos.
- [ ] Power BI refresca contra SQL Server y coteja febrero.
- [ ] El diagrama, PDF, README y esta guía están incluidos.
- [ ] GitHub no contiene secretos ni archivos temporales.

Si todos los checks están completos, el proyecto queda listo para una defensa ordenada, reproducible y fácil de evaluar.
