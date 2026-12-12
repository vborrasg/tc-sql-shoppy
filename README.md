![Team Challenge SQL](img/banner_tc_sql.png)

# Team Challenge · SQL — Murder Mystery y Shoppy

![Python](https://img.shields.io/badge/Python-%3E%3D3.13-3776AB?logo=python&logoColor=white)
![uv](https://img.shields.io/badge/Gestor-uv-DE5FE9?logo=uv&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white)
![BigQuery](https://img.shields.io/badge/Google_BigQuery-4285F4?logo=googlecloud&logoColor=white)
![Grupo](https://img.shields.io/badge/Grupo-6-2ea44f)

> **Índice rápido:** [1. Introducción](#1-introducción) · [2. Integrantes del equipo](#2-integrantes-del-equipo) · [3. Estructura del repositorio](#3-estructura-del-repositorio) · [4. Instalación](#4-instalación) · [5. Parte I – Murder Mystery](#5-parte-i--murder-mystery) · [6. Parte II – Modelo Shoppy](#6-parte-ii--modelo-shoppy) · [7. Parte III – BigQuery](#7-parte-iii--bigquery) · [8. Registro de IA](#8-registro-de-ia)

---

## 1. Introducción

Este repositorio contiene el desarrollo del **Team Challenge de SQL (Sprint 06)** realizado por el **Grupo 6**. El reto abarca desde la investigación exploratoria con consultas SQL hasta el diseño de una base de datos relacional normalizada en SQLite y su posterior despliegue y explotación analítica en un *data warehouse* en **Google BigQuery**.

El proyecto se divide en tres partes complementarias:

| Parte | Notebook principal | Objetivo |
|---|---|---|
| **I · Murder Mystery** | [`01_Murder_Mystery.ipynb`](01_Murder_Mystery.ipynb) | Resolver un caso policial en *SQL City* encadenando consultas SQL sobre SQLite. |
| **II · Modelo Shoppy** | [`02_Modelo_Shoppy.ipynb`](02_Modelo_Shoppy.ipynb) | Diseñar el modelo E/R de suministros de Shoppy, construir el esquema SQL, generar datos sintéticos reproducibles y validarlos con tests de calidad. |
| **III · BigQuery** | [`03_Shoppy_BigQuery.ipynb`](03_Shoppy_BigQuery.ipynb) | Migrar la base de datos de Shoppy a Google BigQuery, cuadrar la carga con tests de calidad, crear vistas desnormalizadas y responder preguntas de negocio controlando el coste. |

---

## 2. Integrantes del equipo

| Integrante | GitHub | Rol | Responsabilidades principales |
|---|---|---|---|
| **Víctor Borrás García** | [@vborrasg](https://github.com/vborrasg) | Scrum Master | Configuración inicial del repositorio y entorno `uv`, Parte I (*Murder Mystery*), documentación (`README.md`, `AI_LOG.md`) y presentación HTML. |
| **Jean-Marc Lostetter** | [@jeanmarclostetter](https://github.com/jeanmarclostetter) | Developer_1 | Diseño del modelo E/R ([`docs/modelo_shoppy.png`](docs/modelo_shoppy.png)), esquema SQL + trigger ([`sql/01_esquema.sql`](sql/01_esquema.sql)) y notebook [`02_Modelo_Shoppy.ipynb`](02_Modelo_Shoppy.ipynb). |
| **Santiago González Palacios** | [@Uzink](https://github.com/Uzink) | Developer_2 | Generación de datos sintéticos reproducibles ([`generar_datos.py`](generar_datos.py), [`data/shoppy.db`](data/shoppy.db)) y tests de calidad ([`sql/02_tests_calidad.sql`](sql/02_tests_calidad.sql)). |
| **Almudena Mata Núñez** | [@almmatnun](https://github.com/almmatnun) | Developer_3 | Parte III BigQuery ([`03_Shoppy_BigQuery.ipynb`](03_Shoppy_BigQuery.ipynb)), tablas, vistas de negocio, consultas analíticas y tests en `sql/bigquery/`. |

---

## 3. Estructura del repositorio

```text
tc-sql-shoppy/
├── 01_Murder_Mystery.ipynb              # Parte I: resolución del caso con SQLite
├── 02_Modelo_Shoppy.ipynb               # Parte II: diseño, carga y tests de calidad
├── 03_Shoppy_BigQuery.ipynb             # Parte III: migración, vistas y análisis en BigQuery
├── AI_LOG.md                            # Registro detallado de uso de IA del equipo
├── README.md                            # Documentación principal del proyecto
├── generar_datos.py                     # Script reproducible para generar data/shoppy.db
├── pyproject.toml                       # Definición del proyecto y dependencias Python
├── uv.lock                              # Lockfile de dependencias resueltas con uv
├── data/
│   ├── sql-murder-mystery.db            # Base de datos SQLite del caso Murder Mystery
│   └── shoppy.db                        # Base de datos SQLite generada para Shoppy
├── docs/
│   └── modelo_shoppy.png                # Diagrama entidad-relación del modelo Shoppy
├── img/
│   ├── banner_tc_sql.png                # Banner de cabecera de los notebooks y README
│   └── modelo_murder_mystery.png        # Esquema relacional de SQL Murder Mystery
└── sql/
    ├── 01_esquema.sql                   # DDL SQLite (tablas, restricciones y trigger)
    ├── 02_tests_calidad.sql             # 17 consultas de calidad sobre SQLite
    └── bigquery/
        ├── 01_tablas.sql                # DDL BigQuery (tipos nativos y claves NOT ENFORCED)
        ├── 02_vistas.sql                # 3 vistas desnormalizadas de negocio
        ├── 03_consultas.sql             # 5 consultas analíticas sobre las vistas
        └── 04_tests_calidad_bigquery.sql# Tests de calidad adaptados al dialecto BigQuery
```

---

## 4. Instalación

### Requisitos previos

- **Python `>= 3.13`**
- **[`uv`](https://docs.astral.sh/uv/)** para la gestión reproducible del entorno virtual y dependencias.
- Editor compatible con Jupyter Notebooks (VS Code con extensión Jupyter o **JupyterLab**).
- *(Solo para la Parte III)* Cuenta personal de Google (Gmail) con permisos sobre el proyecto de BigQuery **`shoppy-tc-grupo6`**.

### Puesta en marcha

1. Clona el repositorio y accede a la carpeta del proyecto:

```bash
git clone https://github.com/vborrasg/tc-sql-shoppy.git
cd tc-sql-shoppy
```

2. Crea el entorno virtual e instala todas las dependencias declaradas en [`pyproject.toml`](pyproject.toml) (`pandas`, `faker`, `google-cloud-bigquery`, `pydata-google-auth`, `db-dtypes`, `pyarrow`, `ipykernel`):

```bash
uv sync
```

3. Selecciona el kernel del entorno `.venv` en tu editor (o inicia JupyterLab directamente dentro del entorno):

```bash
uv run jupyter lab
```

---

## 5. Parte I – Murder Mystery

El primer bloque resuelve el clásico **SQL Murder Mystery** (Knight Lab, Northwestern University) sobre la base de datos [`data/sql-murder-mystery.db`](data/sql-murder-mystery.db): investigar un asesinato ocurrido el **15 de enero de 2018** en **SQL City** hasta identificar tanto al autor material como al instigador del crimen.

### Cómo reproducirlo

1. Asegúrate de haber completado el paso de [Instalación](#4-instalación).
2. Abre [`01_Murder_Mystery.ipynb`](01_Murder_Mystery.ipynb) con el kernel `.venv`.
3. Ejecuta las celdas secuencialmente desde el principio:
   - La celda inicial establece la conexión con `data/sql-murder-mystery.db` y define el helper `consulta(sql)`.
   - Los pasos documentados encadenan las pistas desde `crime_scene_report` hasta `person`, `interview`, `get_fit_now_member`, `get_fit_now_check_in`, `drivers_license`, `facebook_event_checkin` e `income`.
   - La función `comprobar("Nombre Apellido")` valida mediante *hash* los dos culpables encontrados sin exponer las soluciones en el código.

---

## 6. Parte II – Modelo Shoppy

Shoppy es un e-commerce B2B de componentes electrónicos que necesita registrar de forma trazable **qué cantidad de cada pieza entrega cada proveedor y en qué fecha**.

### Diagrama Entidad-Relación

El diagrama completo con tablas, tipos de datos, claves primarias/foráneas y cardinalidades está guardado en **[`docs/modelo_shoppy.png`](docs/modelo_shoppy.png)**:

![Modelo de datos de Shoppy](docs/modelo_shoppy.png)

### Decisiones de diseño y normalización

El esquema implementado en [`sql/01_esquema.sql`](sql/01_esquema.sql) consta de 4 tablas normalizadas hasta 3FN:

- **`categorias`** (`codigo_categoria`, `nombre_categoria`): separa las categorías de piezas para evitar redundancia y errores tipográficos.
- **`proveedores`** (`codigo_proveedor`, `nombre_proveedor`, `direccion`, `ciudad`, `provincia`): almacena los datos de cada proveedor.
- **`piezas`** (`codigo_pieza`, `nombre_pieza`, `color`, `precio_actual`, `codigo_categoria_pieza`): referencia a `categorias` mediante clave foránea (`ON UPDATE CASCADE`, `ON DELETE RESTRICT`).
- **`suministros`** (`codigo_suministros`, `codigo_proveedor_sum`, `codigo_pieza_sum`, `cantidad`, `importe`, `fecha_entrega`): resuelve la relación N:M entre proveedores y piezas registrando cada lote individual.
  - Incluye hora exacta en `fecha_entrega` (`YYYY-MM-DD HH:MM:SS`) para permitir múltiples entregas de una misma pieza por un mismo proveedor en el mismo día.
  - Conserva la columna `importe` calculada automáticamente mediante el trigger `trg_calcular_importe_suministro` (`AFTER INSERT ON suministros`), preservando el importe histórico del lote aunque `precio_actual` cambie en el futuro.
  - Aplica `PRAGMA foreign_keys = ON` junto con restricciones `NOT NULL`, `UNIQUE` y `CHECK` (`cantidad > 0`, `precio_actual >= 0`, `importe >= 0`, cadenas no vacías).

### Generación de datos sintéticos reproducibles

El script [`generar_datos.py`](generar_datos.py) recrea desde cero [`data/shoppy.db`](data/shoppy.db) ejecutando [`sql/01_esquema.sql`](sql/01_esquema.sql). Fija las semillas `random.seed(42)` y `Faker.seed(42)` (con localización `es_ES`) para garantizar resultados 100 % deterministas:

| Tabla | Filas generadas | Detalle |
|---|---|---|
| `categorias` | **6** | Resistencias, Condensadores, Transistores, Diodos, Circuitos integrados, Conectores |
| `proveedores` | **30** | Empresas ficticias en ciudades españolas coherentes con su provincia |
| `piezas` | **100** | Asignadas a las 6 categorías con rangos de precio realistas por tipo |
| `suministros` | **3.000** | Lotes repartidos entre `2024-01-01` y `2025-12-31` con cantidades entre 1 y 500 |

Para regenerar la base de datos desde la terminal:

```bash
uv run python generar_datos.py
```

### Tests de calidad y verificación

Al ejecutar [`02_Modelo_Shoppy.ipynb`](02_Modelo_Shoppy.ipynb) (que invoca `generar_datos.py` y ejecuta [`sql/02_tests_calidad.sql`](sql/02_tests_calidad.sql) mediante la función `ejecutar_tests_calidad()`):

- Se lanzan **17 comprobaciones de calidad** (claves primarias duplicadas, campos obligatorios nulos o vacíos, claves foráneas huérfanas, cantidades no positivas, precios/importes negativos, fechas futuras y validación del cálculo del trigger).
- **Resultado:** todas las comprobaciones devuelven **0 filas erróneas (0 errores)**, además de las consultas iniciales de negocio por categoría, por proveedor y por rango de fechas.

---

## 7. Parte III – BigQuery

En la tercera parte se lleva el modelo operativo de SQLite a **Google BigQuery** para preparar una capa analítica desnormalizada y responder preguntas de negocio controlando el volumen de datos leídos.

### Configuración del proyecto

- **ID del proyecto de BigQuery:** `shoppy-tc-grupo6`
- **Dataset:** `shoppy`
- **Ubicación:** `EU`
- **Autenticación:** entorno Sandbox gratuito mediante OAuth de usuario (`pydata-google-auth`). La primera ejecución abre el navegador para iniciar sesión con una cuenta de Google autorizada; las credenciales se guardan localmente y nunca se suben al repositorio.

### Pasos de reproducción

Abre [`03_Shoppy_BigQuery.ipynb`](03_Shoppy_BigQuery.ipynb) con el kernel `.venv` y ejecuta el flujo en orden:

1. **Autenticación y dataset:** configura `PROYECTO = "shoppy-tc-grupo6"`, `DATASET = "shoppy"`, `UBICACION = "EU"` y crea el dataset si no existe.
2. **Creación de tablas ([`sql/bigquery/01_tablas.sql`](sql/bigquery/01_tablas.sql)):** traduce los tipos a `INT64`, `STRING`, `NUMERIC` y `DATE`, declarando claves primarias y foráneas con `NOT ENFORCED`.
3. **Carga y cuadre de datos:** la función `cargar_tabla()` lee las 4 tablas de `data/shoppy.db` y las sube a BigQuery respetando el esquema de destino (`6`, `30`, `100` y `3.000` filas respectivamente).
4. **Tests de calidad en BigQuery ([`sql/bigquery/04_tests_calidad_bigquery.sql`](sql/bigquery/04_tests_calidad_bigquery.sql)):** replica las 17 validaciones en dialecto BigQuery; todas devuelven **0 filas**.
5. **Vistas de negocio ([`sql/bigquery/02_vistas.sql`](sql/bigquery/02_vistas.sql)):** desnormaliza el modelo en tres vistas para evitar JOINs repetitivos al analizar:
   - `shoppy.vw_suministros_detalle`: vista base a nivel de lote con proveedor, ubicación, pieza, categoría, cantidad, precio e importe.
   - `shoppy.vw_resumen_mensual_proveedor`: agregación mensual por proveedor (`lotes`, `unidades`, `importe`) construida sobre `vw_suministros_detalle`.
   - `shoppy.vw_riesgo_proveedor_unico`: piezas suministradas por un único proveedor (gestión de riesgo de compras).
6. **Preguntas de negocio ([`sql/bigquery/03_consultas.sql`](sql/bigquery/03_consultas.sql)):** ejecuta 5 consultas analíticas sobre las vistas (sin `SELECT *`), verificando antes los bytes procesados con `coste()` (`dry_run=True`, entre **0,076 MB** y **0,101 MB** por consulta):
   1. Top 5 proveedores con mayor importe suministrado en 2025.
   2. Unidades suministradas por categoría y año.
   3. Top 10 piezas de riesgo (proveedor único) con más unidades acumuladas.
   4. Top 10 piezas que llevan más días sin recibir suministro a fecha 30 de noviembre de 2026.
   5. Proveedor principal por categoría usando `ROW_NUMBER()` y `QUALIFY`.

> **Nota sobre la carga de los tests en BigQuery:** en el repositorio, el fichero de tests adaptado a BigQuery se encuentra en [`sql/bigquery/04_tests_calidad_bigquery.sql`](sql/bigquery/04_tests_calidad_bigquery.sql) (mientras la celda correspondiente del notebook hace referencia a `sql/bigquery/04_tests_calidad.sql`).

---

## 8. Registro de IA

El detalle completo de herramientas empleadas, nivel de uso por parte del proyecto, prompts utilizados y validaciones realizadas por el equipo se encuentra documentado en **[`AI_LOG.md`](AI_LOG.md)**.
