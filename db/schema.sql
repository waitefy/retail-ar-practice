BEGIN;

CREATE TABLE products (
    product_id text PRIMARY KEY CHECK (product_id ~ '[^[:space:]]'),
    name text NOT NULL CHECK (name ~ '[^[:space:]]'),
    description text NOT NULL CHECK (description ~ '[^[:space:]]'),
    product_url text NOT NULL CHECK (
        product_url ~* '^https?://[^/?#[:space:]]+' AND product_url !~ '[[:space:]]'
    )
);

CREATE TABLE shades (
    shade_id text PRIMARY KEY CHECK (shade_id ~ '[^[:space:]]'),
    name text NOT NULL CHECK (name ~ '[^[:space:]]'),
    red smallint NOT NULL CHECK (red BETWEEN 0 AND 255),
    green smallint NOT NULL CHECK (green BETWEEN 0 AND 255),
    blue smallint NOT NULL CHECK (blue BETWEEN 0 AND 255)
);

CREATE TABLE materials (
    material_id text PRIMARY KEY CHECK (material_id ~ '[^[:space:]]'),
    kind text NOT NULL CHECK (kind ~ '[^[:space:]]'),
    title text NOT NULL CHECK (title ~ '[^[:space:]]'),
    url text NOT NULL CHECK (
        url ~* '^https?://[^/?#[:space:]]+' AND url !~ '[[:space:]]'
    )
);

CREATE TABLE variants (
    variant_id text PRIMARY KEY CHECK (variant_id ~ '[^[:space:]]'),
    product_id text NOT NULL REFERENCES products (product_id) ON DELETE RESTRICT,
    shade_id text NOT NULL REFERENCES shades (shade_id) ON DELETE RESTRICT,
    sku text NOT NULL UNIQUE CHECK (sku ~ '[^[:space:]]'),
    net_weight_g numeric NOT NULL CHECK (
        net_weight_g > 0 AND net_weight_g < 'Infinity'::numeric
    )
);

CREATE TABLE variant_materials (
    variant_id text NOT NULL REFERENCES variants (variant_id) ON DELETE RESTRICT,
    material_id text NOT NULL REFERENCES materials (material_id) ON DELETE RESTRICT,
    display_role text NOT NULL CHECK (display_role ~ '[^[:space:]]'),
    display_order numeric NOT NULL CHECK (
        display_order > 0
        AND display_order < 'Infinity'::numeric
        AND display_order = trunc(display_order)
    ),
    PRIMARY KEY (variant_id, material_id),
    UNIQUE (variant_id, display_order)
);

CREATE TABLE selection_history (
    selection_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    variant_id text NOT NULL REFERENCES variants (variant_id) ON DELETE RESTRICT,
    selected_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX selection_history_variant_id_idx
    ON selection_history (variant_id, selection_id DESC);

COMMIT;
