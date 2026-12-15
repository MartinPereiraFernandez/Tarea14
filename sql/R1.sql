CREATE TABLE prueba_ventas AS
SELECT g AS id,
       (random() * 2000)::int AS cliente,
       now() - random() * interval '730 days' AS fecha,
       round((random() * 1500)::numeric, 2) AS importe
FROM generate_series(1, 5000000) AS g;

ANALYZE prueba_ventas;