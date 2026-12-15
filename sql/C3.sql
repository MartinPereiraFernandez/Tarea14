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