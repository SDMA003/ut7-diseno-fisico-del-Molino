-- Nombre: Sheila del Molino Ejercicio: 1 Fecha: 2026-12-25
USE tienda_ut7;

CREATE OR REPLACE VIEW v_ventas_por_tipo AS
SELECT
    pr.tipo,
    COUNT(DISTINCT pr.id) AS num_productos,
    COALESCE(SUM(lp.cantidad), 0) AS unidades,
    COALESCE(SUM(lp.cantidad * lp.precio_unitario), 0.00) AS importe
FROM productos pr
LEFT JOIN lineas_pedido lp ON lp.id_producto = pr.id
GROUP BY pr.tipo;

SELECT * FROM v_ventas_por_tipo ORDER BY importe DESC;

SELECT pr.id, pr.nombre, pr.tipo
FROM productos pr
LEFT JOIN lineas_pedido lp ON lp.id_producto = pr.id
WHERE lp.id_producto IS NULL;

-- Versión directa (NO usar; deja comentada porque duplica filas y da el gasto inflado):
-- SELECT c.id, c.nombre, COUNT(p.id) AS pedidos, COALESCE(SUM(p.total), 0) AS gasto,
--        COUNT(v.id) AS num_val, ROUND(AVG(v.puntuacion), 2) AS media
-- FROM clientes c
-- LEFT JOIN pedidos p ON p.id_cliente = c.id
-- LEFT JOIN valoraciones v ON v.id_cliente = c.id
-- GROUP BY c.id, c.nombre;

CREATE OR REPLACE VIEW v_ficha_cliente AS
SELECT
    c.id,
    c.nombre,
    COALESCE(p_agg.num_pedidos, 0) AS num_pedidos,
    COALESCE(p_agg.gasto_total, 0.00) AS gasto_total,
    COALESCE(v_agg.num_valoraciones, 0) AS num_valoraciones,
    v_agg.nota_media
FROM clientes c
LEFT JOIN (
    SELECT id_cliente, COUNT(*) AS num_pedidos, SUM(total) AS gasto_total
    FROM pedidos
    GROUP BY id_cliente
) p_agg ON p_agg.id_cliente = c.id
LEFT JOIN (
    SELECT id_cliente, COUNT(*) AS num_valoraciones, ROUND(AVG(puntuacion), 2) AS nota_media
    FROM valoraciones
    GROUP BY id_cliente
) v_agg ON v_agg.id_cliente = c.id;

-- Respuestas E1:
-- 1) ¿Por qué la versión directa infla el gasto de Ana García y cuánto da?
--    Al unir pedidos y valoraciones a la vez sin agrupar antes, se multiplican las filas
--    (2 pedidos x 3 valoraciones = 6 combinaciones para Ana García 1), así que SUM(p.total)
--    suma repetido el importe de sus pedidos (en vez de 1067.50 € sale inflado, p. ej. 3202.50 €).
-- 2) ¿Por qué en A el importe sin ventas es 0,00 y en B la nota media sin valoraciones es NULL?
--    En ventas, 0,00 € significa que no hubo ingresos (dato conocido). En valoraciones, si no hay
--    notas no existe media real: poner 0 falsearía el promedio como si hubiera suspensos.