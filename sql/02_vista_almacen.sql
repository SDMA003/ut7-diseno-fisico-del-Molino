-- Nombre: Sheila del Molino Ejercicio: 2 Fecha: 2026-12-25
USE tienda_ut7;

CREATE OR REPLACE VIEW v_reposicion AS
SELECT id, nombre, tipo, stock
FROM productos
WHERE stock < 20;

DROP USER IF EXISTS 'almacen'@'localhost';
CREATE USER 'almacen'@'localhost' IDENTIFIED BY 'AlmacenPrueba_2026!';
GRANT SELECT ON tienda_ut7.v_reposicion TO 'almacen'@'localhost';
GRANT UPDATE (stock) ON tienda_ut7.v_reposicion TO 'almacen'@'localhost';
FLUSH PRIVILEGES;

-- Pruebas como almacen (anotar salidas en capturas):
SELECT * FROM v_reposicion; -> ve 3 productos.
UPDATE v_reposicion SET stock = 25 WHERE id = 2; -- > funciona sin CHECK OPTION y desaparece de la vista.
UPDATE v_reposicion SET precio = 999 WHERE id = 2; -- >  error de columna desconocida/sin permiso.
SELECT * FROM productos; -- -> error 1142 (SELECT command denied).

-- Como root con WITH CHECK OPTION:
CREATE OR REPLACE VIEW v_reposicion AS
SELECT id, nombre, tipo, stock
FROM productos
WHERE stock < 20
WITH CHECK OPTION;

UPDATE productos SET stock = 5 WHERE id = 2;
-- Como almacen, repetir 
UPDATE v_reposicion SET stock = 25 WHERE id = 2; -- > error 1369.

-- Limpieza final:
UPDATE productos SET stock = 5 WHERE id = 2;
DROP USER IF EXISTS 'almacen'@'localhost';
FLUSH PRIVILEGES;

-- Respuesta E2:
-- ¿Con o sin WITH CHECK OPTION? Mejor CON WITH CHECK OPTION si queremos evitar que
-- el operario suba el stock por encima de 20 y "pierda" el producto de la pantalla de reposición
-- sin querer; sin ella solo sirve si el flujo normal es sacar el artículo de la cola al reponerlo.