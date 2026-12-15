EXPLAIN ANALYZE
SELECT * FROM prueba_ventas
WHERE cliente = 1234 AND fecha >= now() - interval '90 days';

CREATE INDEX idx_prueba_ventas_cliente_fecha ON prueba_ventas (cliente, fecha);

EXPLAIN ANALYZE
SELECT * FROM prueba_ventas
WHERE cliente = 1234 AND fecha >= now() - interval '90 days';