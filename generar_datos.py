# Importación de librerías

import sqlite3
import random
from pathlib import Path
from datetime import datetime, timedelta
from faker import Faker


# Configuración de semillas aleatorias

'''
DOCUMENTACIÓN DE FAKER
When using Faker for unit testing, you will often want to generate the same data set.
For convenience, the generator also provides a seed() method,
which seeds the shared random number generator.
A Seed produces the same result when the same methods with the same version of faker are called.
'''

random.seed(42)  # Semilla para cantidades, precios, piezas, proveedores y fechas
Faker.seed(42)   # Semilla para nombres de empresas y direcciones

fake = Faker("es_ES")  # Datos ficticios adaptados a España


# Rutas del proyecto
BASE_DIR = Path(__file__).resolve().parent

DB_PATH = BASE_DIR / "data" / "shoppy.db"
SQL_PATH = BASE_DIR / "sql" / "01_esquema.sql"


# Creación de la carpeta data si no existe
DB_PATH.parent.mkdir(parents=True, exist_ok=True)

# Conexión y creación de la base de datos SQLite
conn = sqlite3.connect(DB_PATH)

# Activación de las claves foráneas
conn.execute("PRAGMA foreign_keys = ON")


# Lectura del esquema SQL de Dev1
with open(SQL_PATH, "r", encoding="utf-8") as archivo:
    esquema_sql = archivo.read()

# Ejecución del esquema SQL
conn.executescript(esquema_sql)

print("Base de datos creada correctamente.")


# Comprobación de las tablas creadas
cursor = conn.execute("""
    SELECT name
    FROM sqlite_master
    WHERE type = 'table'
    AND name NOT LIKE 'sqlite_%';
""")

print("Tablas creadas:", cursor.fetchall())


# CATEGORÍAS
# Generación de categorías

categorias = [
    "Resistencias",
    "Condensadores",
    "Transistores",
    "Diodos",
    "Circuitos integrados",
    "Conectores"
]


# Inserción de categorías en la base de datos

for categoria in categorias:
    conn.execute(
        "INSERT INTO categorias (nombre_categoria) VALUES (?)",
        (categoria,)
    )

conn.commit()


# Comprobación de las categorías insertadas

cursor = conn.execute("SELECT * FROM categorias")

print("Categorías generadas:")

for fila in cursor.fetchall():
    print(fila)


# PROVEEDORES
# Ciudades y provincias de los proveedores

localizaciones = [
    ("Madrid", "Madrid"),
    ("Barcelona", "Barcelona"),
    ("Valencia", "Valencia"),
    ("Sevilla", "Sevilla"),
    ("Oviedo", "Asturias"),
    ("Gijón", "Asturias"),
    ("Bilbao", "Vizcaya"),
    ("Vigo", "Pontevedra"),
    ("Málaga", "Málaga"),
    ("Zaragoza", "Zaragoza"),
    ("Alicante", "Alicante"),
    ("Santander", "Cantabria"),
    ("Valladolid", "Valladolid"),
    ("Santiago de Compostela", "A Coruña"),
    ("Toledo", "Toledo")
]

# Generación e inserción de proveedores

for i in range(30):

    nombre = fake.company()
    direccion = fake.street_address()
    ciudad, provincia = random.choice(localizaciones)

    conn.execute(
        """
        INSERT INTO proveedores
        (nombre_proveedor, direccion, ciudad, provincia)
        VALUES (?, ?, ?, ?)
        """,
        (nombre, direccion, ciudad, provincia)
    )

conn.commit()

# Comprobación de los proveedores insertados

cursor = conn.execute("SELECT * FROM proveedores")

print("Proveedores generados:")

for fila in cursor.fetchall():
    print(fila)

# PIEZAS
# Colores de las piezas

colores = [
    "Negro",
    "Blanco",
    "Gris",
    "Azul",
    "Verde",
    "Rojo",
    "Marrón"
]

# Tipos de piezas e intervalos de precios

tipos_piezas = [
    (1, "Resistencia", 0.05, 2),
    (2, "Condensador", 0.10, 5),
    (3, "Transistor", 0.50, 10),
    (4, "Diodo", 0.10, 3),
    (5, "Circuito integrado", 2, 80),
    (6, "Conector", 0.50, 15)
]

# Generación e inserción de piezas

for i in range(100):

    codigo_categoria, tipo, precio_min, precio_max = random.choice(tipos_piezas)

    nombre = f"{tipo} REF-{i + 1}" #Con esto podemos combinar texto con variables de Python (así podemos usar nombre + código)
    color = random.choice(colores)
    precio = round(random.uniform(precio_min, precio_max), 2) #Redondeamos a dos decimales

    conn.execute(
        """
        INSERT INTO piezas
        (nombre_pieza, color, precio_actual, codigo_categoria_pieza)
        VALUES (?, ?, ?, ?)
        """,
        (nombre, color, precio, codigo_categoria)
    )

conn.commit()


# Comprobación de las piezas insertadas

cursor = conn.execute("SELECT COUNT(*) FROM piezas")
print("Total de piezas generadas:", cursor.fetchone()[0])

cursor = conn.execute("SELECT * FROM piezas LIMIT 10")

print("Ejemplos de piezas generadas:")

for fila in cursor.fetchall():
    print(fila)

# SUMINISTROS
# Intervalo de fechas de los suministros

fecha_inicio = datetime(2024, 1, 1, 0, 0, 0)
fecha_fin = datetime(2025, 12, 31, 23, 59, 59)

segundos = int((fecha_fin - fecha_inicio).total_seconds())


# Obtener los códigos de proveedores

cursor = conn.execute("SELECT codigo_proveedor FROM proveedores")
codigos_proveedores = []

for fila in cursor.fetchall():
    codigos_proveedores.append(fila[0])


# Obtener los códigos de piezas

cursor = conn.execute("SELECT codigo_pieza FROM piezas")
codigos_piezas = []

for fila in cursor.fetchall():
    codigos_piezas.append(fila[0])


# Generación e inserción de suministros

for i in range(3000):

    proveedor = random.choice(codigos_proveedores)
    pieza = random.choice(codigos_piezas)
    cantidad = random.randint(1, 500)

    fecha = fecha_inicio + timedelta(seconds=random.randint(0, segundos))

    conn.execute(
        """
        INSERT INTO suministros
        (codigo_proveedor_sum, codigo_pieza_sum, cantidad, fecha_entrega)
        VALUES (?, ?, ?, ?)
        """,
        (proveedor, pieza, cantidad, fecha.isoformat(sep=" "))
    )

conn.commit()

# Comprobación de los suministros

cursor = conn.execute("SELECT COUNT(*) FROM suministros")
print("Total de suministros generados:", cursor.fetchone()[0])

cursor = conn.execute("SELECT * FROM suministros LIMIT 10")

print("Ejemplos de suministros generados:")

for fila in cursor.fetchall():
    print(fila)


# Comprobación del intervalo de fechas

cursor = conn.execute("""
    SELECT MIN(fecha_entrega), MAX(fecha_entrega)
    FROM suministros
""")

print("Intervalo de fechas:", cursor.fetchone())


# Cierre de la conexión
conn.close()