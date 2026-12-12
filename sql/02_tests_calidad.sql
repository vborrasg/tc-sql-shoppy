-- SHOPPY: TESTS DE CALIDAD
-- Objetivo: comprobar la calidad e integridad de los datos sintéticos generados.


-- TEST 1: CLAVES PRIMARIAS DUPLICADAS

-- Categorías

SELECT codigo_categoria, COUNT(*) AS total
FROM categorias
GROUP BY codigo_categoria
HAVING COUNT(*) > 1;

-- Proveedores

SELECT codigo_proveedor, COUNT(*) AS total
FROM proveedores
GROUP BY codigo_proveedor
HAVING COUNT(*) > 1;

-- Piezas

SELECT codigo_pieza, COUNT(*) AS total
FROM piezas
GROUP BY codigo_pieza
HAVING COUNT(*) > 1;

-- Suministros

SELECT codigo_suministros, COUNT(*) AS total
FROM suministros
GROUP BY codigo_suministros
HAVING COUNT(*) > 1;


-- TEST 2: Campos obligatorios vacíos

-- Categorías

SELECT *
FROM categorias
WHERE nombre_categoria IS NULL
OR TRIM(nombre_categoria) = '';

-- Proveedores

SELECT *
FROM proveedores
WHERE nombre_proveedor IS NULL
OR TRIM(nombre_proveedor) = ''
OR direccion IS NULL
OR TRIM(direccion) = ''
OR ciudad IS NULL
OR TRIM(ciudad) = ''
OR provincia IS NULL
OR TRIM(provincia) = '';

-- Piezas

SELECT *
FROM piezas
WHERE nombre_pieza IS NULL
OR TRIM(nombre_pieza) = ''
OR color IS NULL
OR TRIM(color) = ''
OR precio_actual IS NULL
OR codigo_categoria_pieza IS NULL;

-- Suministros

SELECT *
FROM suministros
WHERE codigo_proveedor_sum IS NULL
OR codigo_pieza_sum IS NULL
OR cantidad IS NULL
OR importe IS NULL
OR fecha_entrega IS NULL
OR TRIM(fecha_entrega) = '';


-- TEST 3: Claves foráneas huérfanas

-- Piezas con categorías inexistentes

SELECT p.*
FROM piezas AS p
LEFT JOIN categorias AS c
ON p.codigo_categoria_pieza = c.codigo_categoria
WHERE c.codigo_categoria IS NULL;

-- Suministros con proveedores inexistentes

SELECT s.*
FROM suministros AS s
LEFT JOIN proveedores AS p
ON s.codigo_proveedor_sum = p.codigo_proveedor
WHERE p.codigo_proveedor IS NULL;

-- Suministros con piezas inexistentes

SELECT s.*
FROM suministros AS s
LEFT JOIN piezas AS p
ON s.codigo_pieza_sum = p.codigo_pieza
WHERE p.codigo_pieza IS NULL;


-- TEST 4: Cantidades no positivas

SELECT *
FROM suministros
WHERE cantidad <= 0;


-- TEST 5: Precios e importes negativos

-- Precios negativos en piezas

SELECT *
FROM piezas
WHERE precio_actual < 0;

-- Importes negativos en suministros

SELECT *
FROM suministros
WHERE importe < 0;


-- TEST 6: Fechas futuras

SELECT *
FROM suministros
WHERE fecha_entrega > DATETIME('now', 'localtime');


-- TEST 7: Validación del cálculo de importes

-- Comprobamos que el trigger calcula correctamente el importe
-- de cada suministro, multiplicando el precio actual de la
-- pieza por la cantidad y redondeando a dos decimales.


SELECT s.*
FROM suministros AS s
JOIN piezas AS p
ON s.codigo_pieza_sum = p.codigo_pieza
WHERE s.importe != ROUND(p.precio_actual * s.cantidad, 2);


-- Suministros con importe cero y precio positivo

-- Detectamos posibles fallos del trigger comprobando que
-- no existan suministros con importe igual a cero cuando
-- tanto la cantidad como el precio de la pieza sean positivos.


SELECT s.*
FROM suministros AS s
JOIN piezas AS p
ON s.codigo_pieza_sum = p.codigo_pieza
WHERE s.cantidad > 0
AND p.precio_actual > 0
AND s.importe = 0;