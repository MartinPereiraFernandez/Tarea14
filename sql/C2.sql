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