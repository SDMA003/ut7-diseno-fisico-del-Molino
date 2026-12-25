-- Nombre: Sheila  del Molino Ejercicio: 3  Fecha: 2026-12-25
USE tienda_ut7;

-- EXPLAIN antes de crear índices (Q1 a Q5)
EXPLAIN SELECT id, fecha_pedido, importe, estado FROM pedidos_carga WHERE id_cliente = 1234 ORDER BY fecha_pedido DESC;
EXPLAIN SELECT id, id_cliente, importe FROM pedidos_carga WHERE cupon = 'DTO500';
EXPLAIN SELECT id, importe FROM pedidos_carga WHERE id_cliente = 1234 AND estado = 'pagado';
EXPLAIN SELECT DATE(fecha_pedido) AS dia, SUM(importe) AS total FROM pedidos_carga WHERE fecha_pedido >= '2025-12-01' AND fecha_pedido < '2026-01-01' GROUP BY DATE(fecha_pedido);
EXPLAIN SELECT COUNT(*) FROM pedidos_carga WHERE canal = 'app' AND metodo_pago = 'bizum';

-- Selectividad aproximada (distintos / 100000)
SELECT
    COUNT(DISTINCT id_cliente)/COUNT(*) AS sel_cliente,
    COUNT(DISTINCT cupon)/COUNT(*) AS sel_cupon,
    COUNT(DISTINCT canal)/COUNT(*) AS sel_canal,
    COUNT(DISTINCT metodo_pago)/COUNT(*) AS sel_pago,
    COUNT(DISTINCT estado)/COUNT(*) AS sel_estado
FROM pedidos_carga;

-- Conjunto mínimo (3 índices <= 4):
CREATE INDEX idx_pedidos_cliente_fecha_estado ON pedidos_carga (id_cliente, fecha_pedido DESC, estado);
CREATE INDEX idx_pedidos_cupon ON pedidos_carga (cupon);
CREATE INDEX idx_pedidos_fecha ON pedidos_carga (fecha_pedido);

SHOW INDEX FROM pedidos_carga;

-- EXPLAIN después (copia tus type, key, rows y Extra)
EXPLAIN SELECT id, fecha_pedido, importe, estado FROM pedidos_carga WHERE id_cliente = 1234 ORDER BY fecha_pedido DESC;
EXPLAIN SELECT id, id_cliente, importe FROM pedidos_carga WHERE cupon = 'DTO500';
EXPLAIN SELECT id, importe FROM pedidos_carga WHERE id_cliente = 1234 AND estado = 'pagado';
EXPLAIN SELECT DATE(fecha_pedido) AS dia, SUM(importe) AS total FROM pedidos_carga WHERE fecha_pedido >= '2025-12-01' AND fecha_pedido < '2026-01-01' GROUP BY DATE(fecha_pedido);
EXPLAIN SELECT COUNT(*) FROM pedidos_carga WHERE canal = 'app' AND metodo_pago = 'bizum';

SELECT data_length / 1024 / 1024 AS datos_MB, index_length / 1024 / 1024 AS indices_MB
FROM information_schema.TABLES
WHERE table_schema = 'tienda_ut7' AND table_name = 'pedidos_carga';

-- Respuestas E3:
-- - idx_pedidos_cliente_fecha_estado: sirve para Q1 (filtra cliente y ordena por fecha) y Q3 por prefijo izquierdo.
-- - idx_pedidos_cupon: acelera Q2 porque casi todo es NULL y los cupones concretos son pocos.
-- - idx_pedidos_fecha: ayuda a acotar el rango de Q4.
-- - Q5 no lleva índice propio: canal y metodo_pago repiten mucho y no compensa el coste en INSERT.
-- - Coste de escrituras: más índices significan más MB y más trabajo al insertar cada pedido nuevo.
