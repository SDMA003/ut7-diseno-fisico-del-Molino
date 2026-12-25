-- Nombre: Sheila del Molino Ejercicio: 4  Fecha: 2026-12-25
USE tienda_ut7;

-- ==========================================================
-- C1. Pedidos del 15 de marzo de 2025 (debe devolver 137 filas)
-- ==========================================================
SELECT id, importe
FROM pedidos_carga
WHERE DATE(fecha_pedido) = '2025-03-15';

EXPLAIN
SELECT id, importe
FROM pedidos_carga
WHERE DATE(fecha_pedido) = '2025-03-15';

ANALYZE
SELECT id, importe
FROM pedidos_carga
WHERE DATE(fecha_pedido) = '2025-03-15';

-- Versión optimizada (rango de fechas en vez de DATE())
SELECT id, importe
FROM pedidos_carga
WHERE fecha_pedido >= '2025-03-15 00:00:00'
  AND fecha_pedido <  '2025-03-16 00:00:00';

EXPLAIN
SELECT id, importe
FROM pedidos_carga
WHERE fecha_pedido >= '2025-03-15 00:00:00'
  AND fecha_pedido <  '2025-03-16 00:00:00';

ANALYZE
SELECT id, importe
FROM pedidos_carga
WHERE fecha_pedido >= '2025-03-15 00:00:00'
  AND fecha_pedido <  '2025-03-16 00:00:00';


-- ==========================================================
-- C2. Pedidos con el cupón DTO500 (debe devolver 100 filas)
-- ==========================================================
SELECT id, importe
FROM pedidos_carga
WHERE COALESCE(cupon, '') = 'DTO500';

EXPLAIN
SELECT id, importe
FROM pedidos_carga
WHERE COALESCE(cupon, '') = 'DTO500';

ANALYZE
SELECT id, importe
FROM pedidos_carga
WHERE COALESCE(cupon, '') = 'DTO500';

-- Versión optimizada (sin COALESCE)
SELECT id, importe
FROM pedidos_carga
WHERE cupon = 'DTO500';

EXPLAIN
SELECT id, importe
FROM pedidos_carga
WHERE cupon = 'DTO500';

ANALYZE
SELECT id, importe
FROM pedidos_carga
WHERE cupon = 'DTO500';


-- ==========================================================
-- C3. Fechas de todos los pedidos del cliente 1234
-- ==========================================================
SELECT *
FROM pedidos_carga
WHERE id_cliente = 1234;

EXPLAIN
SELECT *
FROM pedidos_carga
WHERE id_cliente = 1234;

ANALYZE
SELECT *
FROM pedidos_carga
WHERE id_cliente = 1234;

-- Versión optimizada (solo columnas del índice -> Using index)
SELECT id_cliente, fecha_pedido
FROM pedidos_carga
WHERE id_cliente = 1234;

EXPLAIN
SELECT id_cliente, fecha_pedido
FROM pedidos_carga
WHERE id_cliente = 1234;

ANALYZE
SELECT id_cliente, fecha_pedido
FROM pedidos_carga
WHERE id_cliente = 1234;


-- ==========================================================
-- C4. Pedidos por encima de la media de su cliente (1 a 50)
-- ==========================================================
SELECT p.id, p.id_cliente, p.importe
FROM pedidos_carga p
WHERE p.id_cliente BETWEEN 1 AND 50
  AND p.importe > (
      SELECT AVG(p2.importe)
      FROM pedidos_carga p2
      WHERE p2.id_cliente = p.id_cliente
  );

EXPLAIN
SELECT p.id, p.id_cliente, p.importe
FROM pedidos_carga p
WHERE p.id_cliente BETWEEN 1 AND 50
  AND p.importe > (
      SELECT AVG(p2.importe)
      FROM pedidos_carga p2
      WHERE p2.id_cliente = p.id_cliente
  );

ANALYZE
SELECT p.id, p.id_cliente, p.importe
FROM pedidos_carga p
WHERE p.id_cliente BETWEEN 1 AND 50
  AND p.importe > (
      SELECT AVG(p2.importe)
      FROM pedidos_carga p2
      WHERE p2.id_cliente = p.id_cliente
  );

-- Versión optimizada (tabla derivada + JOIN)
SELECT p.id, p.id_cliente, p.importe
FROM pedidos_carga p
JOIN (
    SELECT id_cliente, AVG(importe) AS media_cliente
    FROM pedidos_carga
    WHERE id_cliente BETWEEN 1 AND 50
    GROUP BY id_cliente
) m ON m.id_cliente = p.id_cliente
WHERE p.id_cliente BETWEEN 1 AND 50
  AND p.importe > m.media_cliente;

EXPLAIN
SELECT p.id, p.id_cliente, p.importe
FROM pedidos_carga p
JOIN (
    SELECT id_cliente, AVG(importe) AS media_cliente
    FROM pedidos_carga
    WHERE id_cliente BETWEEN 1 AND 50
    GROUP BY id_cliente
) m ON m.id_cliente = p.id_cliente
WHERE p.id_cliente BETWEEN 1 AND 50
  AND p.importe > m.media_cliente;

ANALYZE
SELECT p.id, p.id_cliente, p.importe
FROM pedidos_carga p
JOIN (
    SELECT id_cliente, AVG(importe) AS media_cliente
    FROM pedidos_carga
    WHERE id_cliente BETWEEN 1 AND 50
    GROUP BY id_cliente
) m ON m.id_cliente = p.id_cliente
WHERE p.id_cliente BETWEEN 1 AND 50
  AND p.importe > m.media_cliente;


-- ==========================================================
-- RESPUESTAS E4 (comprobar tus números reales de EXPLAIN/ANALYZE)
-- ==========================================================
-- C1 (137 filas):
--   Usar DATE(fecha_pedido) impedía usar el índice de fecha y obligaba a recorrer la tabla.
--   Al cambiarlo por un rango (>= '2025-03-15 00:00:00' AND < '2025-03-16 00:00:00'),
--   MariaDB puede usar el índice idx_pedidos_fecha (type = range).
--
-- C2 (100 filas):
--   COALESCE(cupon, '') impedía usar el índice idx_pedidos_cupon.
--   Como un NULL nunca es igual a 'DTO500' (en COALESCE lo convertía a '' que tampoco
--   es 'DTO500'), escribir simplemente cupon = 'DTO500' devuelve las mismas 100 filas
--   y sí aprovecha el índice (type = ref).
--
-- C3 (20 filas):
--   SELECT * obligaba a ir a la tabla a leer todas las columnas aunque no hicieran falta.
--   Como la app solo usa id_cliente y fecha_pedido, y ambas están en el índice compuesto
--   del ejercicio 3, MariaDB lo resuelve solo con el índice (Extra = Using index).
--
-- C4 (mismas filas que la original):
--   La subconsulta correlacionada original vuelve a calcular el AVG por cada pedido que
--   evalúa (muchas veces más trabajo). Con la tabla derivada + JOIN, la media se calcula
--   una sola vez por cliente (50 grupos en total), reduciendo drásticamente las lecturas
--   reales (r_rows) de la subconsulta.

