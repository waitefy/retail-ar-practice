BEGIN;

INSERT INTO products (product_id, name, description, product_url) VALUES
    (
        'P001',
        'Учебная помада «Мягкий цвет»',
        'Демонстрационный товар для сравнения оттенков и предварительного выбора варианта с приближённым цветовым наложением.',
        'https://retail-ar.example/products/soft-color'
    );

INSERT INTO shades (shade_id, name, red, green, blue) VALUES
    ('S001', 'Розовый', 190, 90, 120),
    ('S002', 'Ягодный', 135, 45, 85);

INSERT INTO materials (material_id, kind, title, url) VALUES
    (
        'M001', 'palette', 'Общая палитра двух оттенков',
        'https://retail-ar.example/materials/soft-color-palette.png'
    ),
    (
        'M002', 'photo', 'Упаковка полноразмерной помады без обозначения оттенка',
        'https://retail-ar.example/materials/soft-color-full-size.png'
    ),
    (
        'M003', 'photo', 'Упаковка мини-версии помады',
        'https://retail-ar.example/materials/soft-color-mini.png'
    );

INSERT INTO variants (variant_id, product_id, shade_id, sku, net_weight_g) VALUES
    ('V001', 'P001', 'S001', 'DEMO-001', 3.5),
    ('V002', 'P001', 'S002', 'DEMO-002', 3.5),
    ('V003', 'P001', 'S001', 'DEMO-003', 1.5);

INSERT INTO variant_materials (variant_id, material_id, display_role, display_order) VALUES
    ('V001', 'M002', 'packaging', 1),
    ('V001', 'M001', 'shade_comparison', 2),
    ('V002', 'M002', 'packaging', 1),
    ('V002', 'M001', 'shade_comparison', 2),
    ('V003', 'M003', 'packaging', 1),
    ('V003', 'M001', 'shade_comparison', 2);

COMMIT;
