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