-- ============================================================================
-- Fichero: sql/01_esquema.sql
-- Motor: SQLite
-- Descripción: Creación de tablas, restricciones y cálculo automático de importe
-- ============================================================================

-- Activar el soporte y comprobación de claves foráneas en SQLite
PRAGMA foreign_keys = ON;

-- 1. Eliminación de disparadores y tablas si existen (en orden inverso)
DROP TRIGGER IF EXISTS trg_calcular_importe_suministro;
DROP TABLE IF EXISTS suministros;
DROP TABLE IF EXISTS piezas;
DROP TABLE IF EXISTS proveedores;
DROP TABLE IF EXISTS categorias;

-- 2. Creación de tablas padre
CREATE TABLE categorias (
    codigo_categoria INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_categoria TEXT NOT NULL UNIQUE CHECK (LENGTH(TRIM(nombre_categoria)) > 0)
);

CREATE TABLE proveedores (
    codigo_proveedor INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_proveedor TEXT NOT NULL CHECK (LENGTH(TRIM(nombre_proveedor)) > 0),
    direccion TEXT NOT NULL CHECK (LENGTH(TRIM(direccion)) > 0),
    ciudad TEXT NOT NULL CHECK (LENGTH(TRIM(ciudad)) > 0),
    provincia TEXT NOT NULL CHECK (LENGTH(TRIM(provincia)) > 0)
);

-- 3. Creación de tablas hijas
CREATE TABLE piezas (
    codigo_pieza INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_pieza TEXT NOT NULL CHECK (LENGTH(TRIM(nombre_pieza)) > 0),
    color TEXT NOT NULL CHECK (LENGTH(TRIM(color)) > 0),
    precio_actual REAL NOT NULL CHECK (precio_actual >= 0),
    codigo_categoria_pieza INTEGER NOT NULL,
    FOREIGN KEY (codigo_categoria_pieza) 
        REFERENCES categorias(codigo_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE suministros (
    codigo_suministros INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo_proveedor_sum INTEGER NOT NULL,
    codigo_pieza_sum INTEGER NOT NULL,
    cantidad INTEGER NOT NULL CHECK (cantidad > 0),
    importe REAL NOT NULL DEFAULT 0 CHECK (importe >= 0),
    fecha_entrega TEXT NOT NULL DEFAULT (datetime('now', 'localtime')) CHECK (LENGTH(TRIM(fecha_entrega)) > 0),
    FOREIGN KEY (codigo_proveedor_sum) 
        REFERENCES proveedores(codigo_proveedor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (codigo_pieza_sum) 
        REFERENCES piezas(codigo_pieza)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 4. Trigger para calcular el importe automáticamente al crear un suministro
CREATE TRIGGER trg_calcular_importe_suministro
AFTER INSERT ON suministros
FOR EACH ROW
BEGIN
    UPDATE suministros
    SET importe = ROUND(
        NEW.cantidad * (SELECT precio_actual FROM piezas WHERE codigo_pieza = NEW.codigo_pieza_sum),
        2
    )
    WHERE codigo_suministros = NEW.codigo_suministros;
END;