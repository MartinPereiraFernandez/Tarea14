SELECT p.name AS persona,
       e.name AS empresa,
       COALESCE(c.name->>'es_ES', c.name->>'en_US') AS pais_empresa
FROM res_partner p
JOIN res_partner e ON e.id = p.parent_id
LEFT JOIN res_country c ON c.id = e.country_id
WHERE p.is_company = false
ORDER BY e.name, p.name;