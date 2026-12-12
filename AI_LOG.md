# AI_LOG · Team Challenge SQL (Murder Mystery y Shoppy)

Este registro no cuenta para la nota. Sirve para ver dónde vais solos y dónde os apoyáis. Si no habéis usado IA en una parte, dejad el nivel en 0: también es un dato útil.

**Grupo:** Grupo 6 — Víctor Borrás García, Jean-Marc Lostetter, Santiago González Palacios y Almudena Mata Núñez

**Herramientas usadas:** Gemini (Almudena Mata Núñez y Víctor Borrás García), ChatGPT (Santiago González Palacios y Jean-Marc Lostetter) y buscador de Google con IA (Jean-Marc Lostetter para el script DDL inicial)

> El repositorio es público: no pongáis datos personales, IDs de proyecto ni contraseñas en los prompts que copiéis aquí.

---

## Resumen por parte

Niveles: **0** sin IA · **1** consulta puntual, el trabajo es nuestro · **2** la IA escribe partes y las adaptamos · **3** casi todo lo escribe la IA

| Parte | Quién la ha llevado | Nivel de IA (0-3) | Nº de prompts | ¿Lo podríais repetir sin IA? (sí / en parte / no) |
|---|---|---|---|---|
| I · Murder Mystery | Víctor Borrás García (Scrum Master) | 0 | 0 | sí |
| II · Diseño del modelo | Jean-Marc Lostetter (Developer_1) | 0 | 0 | sí |
| II · Esquema SQL | Jean-Marc Lostetter (Developer_1) | 1 | ~3 *(repartidos con la función de tests)* | en parte |
| II · Datos sintéticos y tests | Santiago González Palacios (Developer_2) y Jean-Marc Lostetter (Developer_1) | 2 | ~3 | en parte |
| III · BigQuery | Almudena Mata Núñez (Developer_3) | 1 | ~10 | en parte |
| Transversal · Soporte GitHub y presentación HTML | Víctor Borrás García (Scrum Master) | 2 | ~3 | en parte |

### Resumen por integrante

| Integrante | Rol | Herramienta de IA | Nivel de IA (0-3) | Tareas / archivos con apoyo de IA | ¿Repetir sin IA? |
|---|---|---|---|---|---|
| **Víctor Borrás García** | Scrum Master | Gemini | 0 en Parte I · 2 en soporte transversal | Resolución de dudas/errores en GitHub y presentación en HTML *(Murder Mystery realizado sin IA)* | en parte |
| **Jean-Marc Lostetter** | Developer_1 | Buscador de Google (IA) y ChatGPT | 0 en diseño E/R · 1 en esquema SQL y función de tests | `sql/01_esquema.sql` (DDL base) y función `ejecutar_tests_calidad()` en `02_Modelo_Shoppy.ipynb` | en parte |
| **Santiago González Palacios** | Developer_2 | ChatGPT | 2 | `generar_datos.py`, `data/shoppy.db` y `sql/02_tests_calidad.sql` | en parte |
| **Almudena Mata Núñez** | Developer_3 | Gemini | 1 | Vistas de negocio (`sql/bigquery/02_vistas.sql`) y consultas (`sql/bigquery/03_consultas.sql`) | en parte |

---

## Registro de prompts

### Parte II (Esquema SQL) · Prompt 1 — Jean-Marc Lostetter

- **Objetivo:** Generar el script DDL SQLite (`sql/01_esquema.sql`) a partir del esquema entidad-relación final diseñado previamente en `dbdiagram.io`.
- **Prompt:** *(Resumido a partir de lo reportado por el autor, no literal)* Solicitud al buscador de Google para transformar el esquema final de `dbdiagram.io` (tablas `categorias`, `proveedores`, `piezas` y `suministros` con sus columnas y relaciones) en un script SQL para SQLite.
- **Respuesta relevante:** Sentencias `CREATE TABLE` con claves primarias, claves foráneas y restricciones básicas para SQLite.
- **Cambios:** Se revisó manualmente todo el script generado, se ajustaron restricciones (`CHECK`, `ON UPDATE CASCADE`, `ON DELETE RESTRICT`, `DROP TABLE IF EXISTS`) y se añadió manualmente el trigger `trg_calcular_importe_suministro` para calcular automáticamente el `importe` de cada suministro al insertarlo.
- **Comprobación:** Ejecución completa del esquema desde `generar_datos.py` y validación de que el trigger calcula correctamente los importes al generar `data/shoppy.db`.
- **Decisión propia:** Todo el diseño previo de tablas, campos, normalización (1FN, 2FN, 3FN), justificación del campo `importe` histórico y la inclusión de hora en `fecha_entrega` se definió sin IA antes de generar el SQL.

### Parte II (Datos sintéticos) · Prompt 1 — Santiago González Palacios

- **Objetivo:** Aprender a generar datos sintéticos realistas y reproducibles con la librería `Faker` e insertarlos en SQLite respetando el esquema creado por Developer_1 (`sql/01_esquema.sql`).
- **Prompt:** `Explícame paso a paso cómo generar datos ficticios con Faker y guardarlos en la base de datos SQLite utilizando el esquema que ha creado mi compañero.`
- **Respuesta relevante:** Explicación paso a paso de cómo conectar con `sqlite3`, activar `PRAGMA foreign_keys = ON`, fijar semillas (`random.seed()` y `Faker.seed()`), generar datos con `Faker("es_ES")` y hacer inserciones parametrizadas en `generar_datos.py`.
- **Cambios:** Se adaptó el código al esquema exacto de Shoppy (`categorias`, `proveedores`, `piezas`, `suministros`), definiendo listas coherentes de ciudades/provincias españolas, rangos de precios por categoría, formato `REF-X` para piezas y generación de 3.000 suministros con fechas y horas en el rango `2024-01-01` a `2025-12-31`.
- **Comprobación:** Ejecución paso a paso de `generar_datos.py` comprobando conteos (`6`, `30`, `100`, `3.000`), ejemplos de filas y que al volver a ejecutar el script se obtenían exactamente los mismos registros en `data/shoppy.db`.
- **Decisión propia:** Elección de la semilla (`42`), coherencia geográfica ciudad-provincia, intervalos de precios por tipo de componente y ajuste posterior para incluir la hora en `fecha_entrega`.

### Parte II (Tests de calidad) · Prompt 2 — Santiago González Palacios

- **Objetivo:** Crear la batería de consultas SQL de validación (`sql/02_tests_calidad.sql`) para verificar integridad, restricciones y coherencia de los datos generados, comprendiendo cada instrucción SQL.
- **Prompt:** `¿Cómo puedo comprobar que los datos que hemos generado son correctos mediante consultas SQL? Explícame qué hace cada instrucción.`
- **Respuesta relevante:** Estructura de consultas que devuelven 0 filas cuando los datos son válidos: detección de duplicados con `GROUP BY ... HAVING COUNT(*) > 1`, comprobación de nulos o cadenas vacías con `TRIM()`, detección de claves huérfanas con `LEFT JOIN ... WHERE ... IS NULL` y filtros de rangos inválidos.
- **Cambios:** Se adaptaron todas las comprobaciones a los nombres exactos de tablas y columnas de `sql/01_esquema.sql`, incorporando mejoras sugeridas por el equipo (como la validación del cálculo de importes generado por el trigger y la detección de importes a cero con precio positivo).
- **Comprobación:** Ejecución de las 17 consultas de `sql/02_tests_calidad.sql` contra `data/shoppy.db`, verificando que todas devolvían 0 registros erróneos.
- **Decisión propia:** Definición de los criterios de calidad críticos del modelo de Shoppy (incluyendo los tests de verificación del trigger y fechas futuras) e integración de las mejoras propuestas por el equipo.

### Parte II (Función de tests en notebook) · Prompt 3 — Jean-Marc Lostetter

- **Objetivo:** Automatizar en `02_Modelo_Shoppy.ipynb` la ejecución y presentación legible de todas las consultas definidas en `sql/02_tests_calidad.sql`.
- **Prompt:** *(Resumido a partir de lo reportado por el autor, no literal)* Generación de la función Python `def ejecutar_tests_calidad():` a partir del contenido de `sql/02_tests_calidad.sql` de Santiago y de una primera versión propia que contemplaba una estructura SQL ligeramente distinta.
- **Respuesta relevante:** Código Python para leer el fichero `.sql`, dividir las sentencias por `;`, extraer los comentarios de cabecera de cada test, ejecutar cada consulta con `pandas.read_sql_query` y mostrar un resumen con el estado de cada comprobación (`[OK]` / `[FALLO]`).
- **Cambios:** Se adaptó el parseo de comentarios (`TEST `, `SHOPPY:`, `OBJETIVO:`) al formato definitivo de `sql/02_tests_calidad.sql`.
- **Comprobación:** Ejecución de `ejecutar_tests_calidad()` en la celda correspondiente de `02_Modelo_Shoppy.ipynb`, obteniendo 17 comprobaciones pasadas con 0 errores.
- **Decisión propia:** Diseño inicial de la función de ejecución automática y formato de reporte visual por bloques dentro del notebook.

### Parte III (BigQuery · Vistas y consultas) · Prompt 1 — Almudena Mata Núñez

- **Objetivo:** Apoyo puntual (nivel 1, ~10 prompts) en la redacción y adaptación al dialecto de Google BigQuery de las vistas de negocio (`sql/bigquery/02_vistas.sql`) y de las consultas analíticas (`sql/bigquery/03_consultas.sql`).
- **Prompt:** *(Resumido a partir de lo reportado por el autor, sin incluir identificadores de proyecto)* Consultas puntuales en Gemini sobre funciones y sintaxis de BigQuery para construir las tres vistas desnormalizadas (`DATE_TRUNC`, `ANY_VALUE`) y las cinco consultas de negocio (`EXTRACT`, `DATE_DIFF`, `ROW_NUMBER()` con `QUALIFY`).
- **Respuesta relevante:** Ejemplos de sintaxis válida en BigQuery SQL para agregaciones sobre vistas base, cálculos de días entre fechas y filtrado por ventana con `QUALIFY`.
- **Cambios:** Adaptación a los nombres exactos de tablas y columnas del dataset de Shoppy, evitando `SELECT *` y construyendo `vw_resumen_mensual_proveedor` y `vw_riesgo_proveedor_unico` sobre `vw_suministros_detalle`.
- **Comprobación:** Revisión previa de bytes leídos con la función `coste()` (`dry_run=True`, entre `0,076 MB` y `0,101 MB` por consulta) y ejecución en `03_Shoppy_BigQuery.ipynb` validando los resultados frente a los datos de SQLite.
- **Decisión propia:** Selección de columnas, estructura encadenada de las vistas y validación de resultados de negocio en el notebook.

### Transversal (GitHub y presentación HTML) · Prompt 1 — Víctor Borrás García

- **Objetivo:** Resolver dudas sobre errores de flujo en GitHub (ramas, fusiones y sincronización del equipo) y apoyar la elaboración de la presentación en HTML del proyecto *(pendiente de subir al repositorio en una fase posterior)*.
- **Prompt:** *(Resumido a partir de lo reportado por el autor, nivel 2, ~3 prompts en Gemini)* Consultas sobre resolución de errores en GitHub al trabajar con ramas/PRs y generación de estructura y estilos para la presentación HTML del proyecto.
- **Respuesta relevante:** Comandos y pasos de diagnóstico para resolver conflictos/errores en GitHub y plantilla base HTML/CSS para la presentación.
- **Cambios:** Aplicación de las soluciones en el repositorio del equipo y adaptación de los contenidos de la presentación a los resultados reales de las tres partes.
- **Comprobación:** Verificación de la integración de ramas en el repositorio remoto y revisión visual de la presentación HTML en navegador.
- **Decisión propia:** Organización del flujo de trabajo en equipo como Scrum Master, resolución de la Parte I (*Murder Mystery*) sin uso de IA y estructuración final de la documentación y presentación.
