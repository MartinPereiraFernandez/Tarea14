SELECT 'contactos' AS que, count(*) FROM res_partner
UNION ALL SELECT 'facturas', count(*) FROM account_move WHERE move_type <> 'entry'
UNION ALL SELECT 'adjuntos', count(*) FROM ir_attachment;