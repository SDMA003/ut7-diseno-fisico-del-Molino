-- Nombre: Sheila del Molino Ejercicio: 5 Fecha: 2026-12-25
USE tienda_ut7;

CREATE TABLE pedidos_historico (
    id INT NOT NULL,
    id_cliente INT NOT NULL,
    canal VARCHAR(10) NOT NULL,
    metodo_pago VARCHAR(15) NOT NULL,
    estado VARCHAR(15) NOT NULL,
    importe DECIMAL(8,2) NOT NULL,
    cupon VARCHAR(10),
    fecha_pedido DATETIME NOT NULL,
    PRIMARY KEY (id, fecha_pedido)
)
PARTITION BY RANGE COLUMNS (fecha_pedido) (
    PARTITION p2024t1 VALUES LESS THAN ('2024-04-01'),
    PARTITION p2024t2 VALUES LESS THAN ('2024-07-01'),
    PARTITION p2024t3 VALUES LESS THAN ('2024-10-01'),
    PARTITION p2024t4 VALUES LESS THAN ('2025-01-01'),
    PARTITION p2025t1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025t2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025t3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025t4 VALUES LESS THAN ('2026-01-01'),
    PARTITION pmax VALUES LESS THAN MAXVALUE
);

INSERT INTO pedidos_historico SELECT * FROM pedidos_carga;

SELECT PARTITION_NAME, TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'tienda_ut7' AND TABLE_NAME = 'pedidos_historico';

EXPLAIN PARTITIONS SELECT SUM(importe) FROM pedidos_historico WHERE fecha_pedido >= '2025-12-01' AND fecha_pedido < '2026-01-01';
EXPLAIN PARTITIONS SELECT SUM(importe) FROM pedidos_historico WHERE fecha_pedido >= '2024-04-01' AND fecha_pedido < '2024-10-01';
EXPLAIN PARTITIONS SELECT * FROM pedidos_historico WHERE id_cliente = 1234;

ALTER TABLE pedidos_historico REORGANIZE PARTITION pmax INTO (
    PARTITION p2026t1 VALUES LESS THAN ('2026-04-01'),
    PARTITION pmax VALUES LESS THAN MAXVALUE
);

CREATE TABLE pedidos_archivo LIKE pedidos_carga;
INSERT INTO pedidos_archivo SELECT * FROM pedidos_historico PARTITION (p2024t1);
ALTER TABLE pedidos_historico DROP PARTITION p2024t1;

CREATE TABLE resumen_mensual (
    anyo INT NOT NULL,
    mes TINYINT NOT NULL,
    canal VARCHAR(10) NOT NULL,
    num_pedidos INT NOT NULL,
    importe_total DECIMAL(12,2) NOT NULL,
    fecha_actualizacion DATETIME NOT NULL,
    PRIMARY KEY (anyo, mes, canal)
);

INSERT INTO resumen_mensual
SELECT YEAR(fecha_pedido), MONTH(fecha_pedido), canal, COUNT(*), SUM(importe), NOW()
FROM pedidos_carga
WHERE estado <> 'cancelado'
GROUP BY YEAR(fecha_pedido), MONTH(fecha_pedido), canal;

-- Refresco repetible:
TRUNCATE TABLE resumen_mensual;
INSERT INTO resumen_mensual
SELECT YEAR(fecha_pedido), MONTH(fecha_pedido), canal, COUNT(*), SUM(importe), NOW()
FROM pedidos_carga
WHERE estado <> 'cancelado'
GROUP BY YEAR(fecha_pedido), MONTH(fecha_pedido), canal;

ANALYZE SELECT canal, SUM(importe_total) FROM resumen_mensual WHERE anyo = 2025 GROUP BY canal;

-- Respuestas E5:
-- - DROP PARTITION es mejor que DELETE porque quita el bloque de golpe sin generar tanto undo/fragmentación.
-- - Con resumen_mensual ganas velocidad instantánea; pierdes el dato al segundo si no refrescas.