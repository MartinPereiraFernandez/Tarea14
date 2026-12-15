# Tarea 14 SXE

### PgAdmin:  
![img_1.png](img_1.png)

## Ejercicio 1: Copia y restauración:  
Demo y demo_rest en la lista de las bases de datos:  

![img.png](img.png)    

Recuento de las dos bases:  

![img_3.png](img_3.png)  
![img_4.png](img_4.png)

### Modelo, consultas y vista:  

## Ejercicio 2: Consultas: 

Consultas sobre la base de datos de demo:  

C1:

CONSULTA

SELECT p.name AS persona,
e.name AS empresa,
COALESCE(c.name->>'es_ES', c.name->>'en_US') AS pais_empresa
FROM res_partner p
JOIN res_partner e ON e.id = p.parent_id
LEFT JOIN res_country c ON c.id = e.country_id
WHERE p.is_company = false
ORDER BY e.name, p.name;

![img_6.png](img_6.png)    

![img_7.png](img_7.png)  

C2:  

CONSULTA:  

SELECT p.name AS cliente,
count(*) AS num_facturas,
sum(m.amount_untaxed) AS total_sin_iva,
sum(m.amount_total) AS total_con_iva,
CURRENT_DATE - max(m.invoice_date) AS dias_desde_ultima_factura
FROM account_move m
JOIN res_partner p ON p.id = m.partner_id
WHERE m.move_type = 'out_invoice'
AND m.state = 'posted'
GROUP BY p.id, p.name
HAVING count(*) > 2
ORDER BY total_con_iva DESC;  

![img_15.png](img_15.png)
![img_16.png](img_16.png)  

V1:   

CONSULTA:  

CREATE OR REPLACE VIEW v_mejores_clientes AS
SELECT p.name AS cliente,
count(*) AS num_facturas,
sum(m.amount_untaxed) AS total_sin_iva,
sum(m.amount_total) AS total_con_iva,
CURRENT_DATE - max(m.invoice_date) AS dias_desde_ultima
FROM account_move m
JOIN res_partner p ON p.id = m.partner_id
WHERE m.move_type = 'out_invoice'
AND m.state = 'posted'
AND m.company_id = 1
GROUP BY p.id, p.name
HAVING count(*) > 2;

SELECT * FROM v_mejores_clientes WHERE total_sin_iva > 10000;  

![img_21.png](img_21.png)  


C3:  

CONSULTA:  

SELECT e.id, e.name AS empresa
FROM res_partner e
WHERE e.is_company = true
AND NOT EXISTS (
SELECT 1
FROM account_move m
WHERE m.partner_id = e.id
AND m.move_type <> 'entry'
)
ORDER BY e.name;

![img_11.png](img_11.png)

C4:

CONSULTA:  

SELECT default_code AS referencia,
COALESCE(name->>'es_ES', name->>'en_US') AS nombre,
list_price AS precio_venta
FROM product_template
ORDER BY list_price DESC;

![img_12.png](img_12.png)
![img_13.png](img_13.png)
![img_14.png](img_14.png)

Foto de lista agrupada de Odoo:
![img_17.png](img_17.png)

Estas son 3 tablas que se relacionan account_move:  

![img_22.png](img_22.png)  

La columna que enlaza a una persona con su empresa es parent_id.

## Ejercicio 3: Modifucacion:  

1. Crear:    

CONSULTA:  

CREATE TABLE visitas_comerciales (
id SERIAL PRIMARY KEY,
cliente_id INTEGER NOT NULL REFERENCES res_partner(id),
fecha DATE NOT NULL,
resumen VARCHAR(200),
pedido_conseguido BOOLEAN DEFAULT FALSE
);  

![img_18.png](img_18.png)

2. Insertar:  

CONSULTA:  

INSERT INTO visitas_comerciales (cliente_id, fecha, resumen) VALUES
(ID1, '2026-12-01', 'Presentación de la gama de productos'),
(ID2, '2026-12-03', 'Revisión del contrato anual'),
(ID3, '2026-12-07', 'Visita de seguimiento tras la última factura');

SELECT * FROM visitas_comerciales;  

3. Borrar y insertar con error:  

Borrar: 

CONSULTA:  

delete from visitas_comerciales where id = 3;

![img_24.png](img_24.png)

![img_23.png](img_23.png)

Insertar con error:  

CONSULTA:
insert into visitas_comerciales(cliente_id,fecha,resumen) values (999,'2026-12-10', 'Visita a un cliente inexistente')

![img_25.png](img_25.png)  

Error:  

ERROR:  insert or update on table "visitas_comerciales" violates foreign key constraint "visitas_comerciales_cliente_id_fkey"
Key (cliente_id)=(999) is not present in table "res_partner".

SQL state: 23503
Detail: Key (cliente_id)=(999) is not present in table "res_partner".

4. Update:  

Voy a usar de ejemplo a Wood Corner con id = 8.

CONSULTA:  

SELECT id, name, email, parent_id
FROM res_partner
WHERE id = 8 OR parent_id = 8;

![img_27.png](img_27.png)

Ahora el update con replace. 

CONSULTA:  

UPDATE res_partner
SET email = replace(email, '@example.com', '@nuevodominio.es')
WHERE id = 8 OR parent_id = 8;

![img_28.png](img_28.png)

Comprobamos en odoo:  

![img_29.png](img_29.png)

![img_30.png](img_30.png)

Explica en el README, en dos o tres líneas, por qué PostgreSQL rechaza la inserción y por
qué no conviene modificar facturas por SQL:  

Rechaza la inserción ya que contiene la columna cliente_id referencia a res_partner y el valor 999 no existe en la tabla de datos. 

No conviene modificar facturas por SQL porque se salta Odoo: no recalcula los totales, no hace comprobaciones y no deja registro del cambio, así que la contabilidad puede quedar descuadrada.

## Ejercicio 4: Rendimiento:  

### R1: 

CONSULTA:  

CREATE TABLE prueba_ventas AS
SELECT g AS id,
(random() * 2000)::int AS cliente,
now() - random() * interval '730 days' AS fecha,
round((random() * 1500)::numeric, 2) AS importe
FROM generate_series(1, 5000000) AS g;
ANALYZE prueba_ventas;

![img_33.png](img_33.png)

### R2:  

Medicion sin el indice:  

CONSULTA:  

EXPLAIN ANALYZE
SELECT * FROM prueba_ventas
WHERE cliente = 1234 AND fecha >= now() - interval '90 days';

![img_34.png](img_34.png)

Creación indice:

CONSULTA:  

CREATE INDEX idx_prueba_ventas_cliente_fecha ON prueba_ventas (cliente, fecha);

![img_35.png](img_35.png)

Medición con índice: 

CONSULTA:  

EXPLAIN ANALYZE
SELECT * FROM prueba_ventas
WHERE cliente = 1234 AND fecha >= now() - interval '90 days';

![img_36.png](img_36.png)

Tabla:  
| Medición    | Recorrido        | Execution Time |
|-------------|------------------|----------------|
| Sin índice  |   Parallel Seq Scan | 84,699 ms         |
| Con índice  |   Bitmap Heap Scan| 2,680 ms         |

Tiempos de creación:  

- R1 (crear la tabla de 5 millones de filas): 6 s 42 ms
- CREATE INDEX: 2 s 21 ms

Conclusión:  

El contenedor que mas CPU consumió fue odoo19-db-1 (PostgreSQL) con un 92,09%, su memoria subió de 250 MiB a 525 MiB.
Cueswta tenerlo un tiempo de 2s.










### Declaracion de uso de IA:
No sabía donde tengo que pegar el sql por lo que le pregunte a Gemini. Me indicó que tengo que hacerlo individualmente dentro de las dos bases de datos, en el Query Tool.  

![img_2.png](img_2.png)

No se como hacer las consultas, por lo que se lo he pedido a Claude como son las que pide el ejercicio para poder entenderlas:  
C1:  
![img_5.png](img_5.png)  

C2:  
![img_8.png](img_8.png)
![img_20.png](img_20.png)

C3:
![img_9.png](img_9.png)

C4:  
![img_10.png](img_10.png)

Le he pedido también que me genere los inserts ya que no se me ocurria nada:  

INSERT INTO visitas_comerciales (cliente_id, fecha, resumen) VALUES
(8, '2026-12-01', 'Presentación de la gama de productos'),
(9, '2026-12-03', 'Revisión del contrato anual'),
(10, '2026-12-07', 'Visita de seguimiento tras la última factura');

SELECT * FROM visitas_comerciales;

Le he pedido la explicación del ejercicio 3:  

![img_31.png](img_31.png)

En su momento me he olvidado de crear los sqls, por lo que le he pasado el Readme a Claude para que me devolviese los sqls.

![img_37.png](img_37.png)







