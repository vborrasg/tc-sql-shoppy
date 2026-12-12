-- 1. Los cinco proveedores con más importe suministrado en 2025
SELECT
    id_proveedor,
    ANY_VALUE(proveedor) AS proveedor,
    SUM(importe) AS importe_total_2025
FROM shoppy.vw_resumen_mensual_proveedor
WHERE EXTRACT(YEAR FROM mes) = 2025
GROUP BY
    id_proveedor
ORDER BY
    importe_total_2025 DESC
LIMIT 5;


-- 2. Las unidades suministradas por categoría y año
SELECT
    categoria,
    EXTRACT(YEAR FROM fecha) AS anio,
    SUM(cantidad) AS unidades_totales
FROM shoppy.vw_suministros_detalle
GROUP BY
    categoria,
    anio
ORDER BY
    categoria,
    anio;


-- 3. Las diez piezas de riesgo (un único proveedor) con más unidades
SELECT
    id_pieza,
    pieza,
    categoria,
    unico_proveedor,
    unidades_totales,
    ultimo_suministro
FROM shoppy.vw_riesgo_proveedor_unico
ORDER BY
    unidades_totales DESC
LIMIT 10;


-- 4. Las diez piezas que llevan más días sin recibir un suministro, a 30 de noviembre de 2026
SELECT
    id_pieza,
    ANY_VALUE(pieza) AS pieza,
    ANY_VALUE(categoria) AS categoria,
    MAX(fecha) AS ultimo_suministro,
    DATE_DIFF(DATE '2026-11-30', DATE(MAX(fecha)), DAY) AS dias_sin_suministro
FROM shoppy.vw_suministros_detalle
GROUP BY
    id_pieza
ORDER BY
    dias_sin_suministro DESC
LIMIT 10;


-- 5. El proveedor principal (más importe) de cada categoría
SELECT
    categoria,
    id_proveedor,
    proveedor,
    SUM(importe) AS importe_categoria
FROM shoppy.vw_suministros_detalle
GROUP BY
    categoria,
    id_proveedor,
    proveedor
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY categoria
    ORDER BY SUM(importe) DESC
) = 1
ORDER BY
    categoria;