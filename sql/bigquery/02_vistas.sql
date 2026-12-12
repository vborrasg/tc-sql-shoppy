
CREATE OR REPLACE VIEW shoppy.vw_suministros_detalle AS
SELECT
    s.codigo_suministros AS id_suministro,
    s.fecha_entrega AS fecha,
    DATE_TRUNC(s.fecha_entrega, MONTH) AS mes,
    p.codigo_proveedor AS id_proveedor,
    p.nombre_proveedor AS proveedor,
    p.ciudad,
    p.provincia,
    pz.codigo_pieza AS id_pieza,
    pz.nombre_pieza AS pieza,
    pz.color,
    c.nombre_categoria AS categoria,
    s.cantidad,
    pz.precio_actual AS precio,
    (s.cantidad * pz.precio_actual) AS importe
FROM shoppy.suministros AS s
INNER JOIN shoppy.proveedores AS p
    ON s.codigo_proveedor_sum = p.codigo_proveedor
INNER JOIN shoppy.piezas AS pz
    ON s.codigo_pieza_sum = pz.codigo_pieza
INNER JOIN shoppy.categorias AS c
    ON pz.codigo_categoria_pieza = c.codigo_categoria;


CREATE OR REPLACE VIEW shoppy.vw_resumen_mensual_proveedor AS
SELECT
    mes,
    id_proveedor,
    ANY_VALUE(proveedor) AS proveedor,
    COUNT(*) AS lotes,
    SUM(cantidad) AS unidades,
    SUM(importe) AS importe
FROM shoppy.vw_suministros_detalle
GROUP BY
    mes,
    id_proveedor;


CREATE OR REPLACE VIEW shoppy.vw_riesgo_proveedor_unico AS
SELECT
    id_pieza,
    ANY_VALUE(pieza) AS pieza,
    ANY_VALUE(categoria) AS categoria,
    ANY_VALUE(proveedor) AS unico_proveedor,
    SUM(cantidad) AS unidades_totales,
    MAX(fecha) AS ultimo_suministro
FROM shoppy.vw_suministros_detalle
GROUP BY
    id_pieza
HAVING
    COUNT(DISTINCT id_proveedor) = 1;