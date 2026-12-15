CREATE TABLE visitas_comerciales (
    id SERIAL PRIMARY KEY,
    cliente_id INTEGER NOT NULL REFERENCES res_partner(id),
    fecha DATE NOT NULL,
    resumen VARCHAR(200),
    pedido_conseguido BOOLEAN DEFAULT FALSE
);

INSERT INTO visitas_comerciales (cliente_id, fecha, resumen) VALUES
(8, '2026-12-01', 'Presentación de la gama de productos'),
(9, '2026-12-03', 'Revisión del contrato anual'),
(10, '2026-12-07', 'Visita de seguimiento tras la última factura');

SELECT * FROM visitas_comerciales;

UPDATE visitas_comerciales
SET pedido_conseguido = true
WHERE id = 1;

SELECT * FROM visitas_comerciales;

DELETE FROM visitas_comerciales WHERE id = 3;

SELECT * FROM visitas_comerciales;

INSERT INTO visitas_comerciales (cliente_id, fecha, resumen)
VALUES (999, '2026-12-10', 'Visita a un cliente inexistente');

SELECT id, name, email, parent_id
FROM res_partner
WHERE id = 8 OR parent_id = 8;

UPDATE res_partner
SET email = replace(email, '@example.com', '@nuevodominio.es')
WHERE id = 8 OR parent_id = 8;

SELECT id, name, email, parent_id
FROM res_partner
WHERE id = 8 OR parent_id = 8;