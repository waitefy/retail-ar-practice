-- Сведения о V002 и материалы в порядке показа.
SELECT p.name AS product_name, v.variant_id, v.sku, v.net_weight_g,
       s.name AS shade_name, s.red, s.green, s.blue,
       m.material_id, m.title AS material_title, vm.display_role, vm.display_order
FROM variants AS v
JOIN products AS p ON p.product_id = v.product_id
JOIN shades AS s ON s.shade_id = v.shade_id
LEFT JOIN variant_materials AS vm ON vm.variant_id = v.variant_id
LEFT JOIN materials AS m ON m.material_id = vm.material_id
WHERE v.variant_id = 'V002'
ORDER BY vm.display_order;

-- Выборы V002 от новых к старым. После загрузки учебных данных список пуст.
SELECT selection_id, variant_id, selected_at
FROM selection_history
WHERE variant_id = 'V002'
ORDER BY selection_id DESC;
