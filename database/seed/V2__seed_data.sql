-- ============================================================
-- Bar Code App - Seed Data
-- Version: 1.0.0 | Date: 2026-11-25
-- ============================================================

-- ── AUTH DB Seed ───────────────────────────────────────────
\connect barcode_auth_db

-- Admin user (password: Admin@1234 - BCrypt hash)
INSERT INTO users (id, email, password, first_name, last_name, role, provider, enabled, email_verified)
VALUES (
    uuid_generate_v4(),
    'admin@barcode.com',
    '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewdBPj4oq7Ej6/IS',
    'System',
    'Admin',
    'ADMIN',
    'LOCAL',
    true,
    true
) ON CONFLICT (email) DO NOTHING;

-- Demo user (password: Demo@1234)
INSERT INTO users (id, email, password, first_name, last_name, role, provider, enabled, email_verified)
VALUES (
    uuid_generate_v4(),
    'demo@barcode.com',
    '$2a$12$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'Demo',
    'User',
    'USER',
    'LOCAL',
    true,
    true
) ON CONFLICT (email) DO NOTHING;

-- ── PRODUCT DB Seed ────────────────────────────────────────
\connect barcode_product_db

-- Categories
INSERT INTO categories (id, name, description, level)
VALUES
    ('550e8400-e29b-41d4-a716-446655440001', 'Electronics', 'Electronic devices and accessories', 0),
    ('550e8400-e29b-41d4-a716-446655440002', 'Food & Beverages', 'Food products and drinks', 0),
    ('550e8400-e29b-41d4-a716-446655440003', 'Household', 'Home and household products', 0),
    ('550e8400-e29b-41d4-a716-446655440004', 'Clothing', 'Apparel and accessories', 0),
    ('550e8400-e29b-41d4-a716-446655440005', 'Books', 'Books and publications', 0)
ON CONFLICT (name) DO NOTHING;

-- Products with real-ish EAN-13 barcodes
INSERT INTO products (id, name, description, barcode, barcode_type, category_id, brand, price, sku, active)
VALUES
    (
        '660e8400-e29b-41d4-a716-446655440001',
        'Wireless Bluetooth Headphones',
        'Premium noise-cancelling over-ear headphones with 30-hour battery life',
        '5901234123457',
        'EAN_13',
        '550e8400-e29b-41d4-a716-446655440001',
        'SoundMax',
        149.99,
        'SKU-HEADPH-001',
        true
    ),
    (
        '660e8400-e29b-41d4-a716-446655440002',
        'Organic Green Tea',
        '100% organic Japanese green tea, 50 tea bags',
        '8901234567890',
        'EAN_13',
        '550e8400-e29b-41d4-a716-446655440002',
        'TeaLeaf',
        12.99,
        'SKU-TEA-001',
        true
    ),
    (
        '660e8400-e29b-41d4-a716-446655440003',
        'Smart USB Power Strip',
        '6-outlet power strip with 3 USB ports and surge protection',
        '7891234567891',
        'EAN_13',
        '550e8400-e29b-41d4-a716-446655440003',
        'PowerPro',
        34.99,
        'SKU-POWER-001',
        true
    ),
    (
        '660e8400-e29b-41d4-a716-446655440004',
        'Stainless Steel Water Bottle',
        'Insulated 32oz water bottle, keeps drinks cold 24hrs, hot 12hrs',
        '6901234567892',
        'EAN_13',
        '550e8400-e29b-41d4-a716-446655440003',
        'HydroFlask',
        39.95,
        'SKU-BOTTLE-001',
        true
    ),
    (
        '660e8400-e29b-41d4-a716-446655440005',
        'JavaScript: The Good Parts',
        'Douglas Crockford''s classic JavaScript programming book',
        '9780596517748',
        'EAN_13',
        '550e8400-e29b-41d4-a716-446655440005',
        'O''Reilly Media',
        29.99,
        'SKU-BOOK-001',
        true
    )
ON CONFLICT (barcode) DO NOTHING;

-- ── INVENTORY DB Seed ──────────────────────────────────────
\connect barcode_inventory_db

INSERT INTO inventory_items (id, product_id, product_name, barcode, quantity, min_stock_level, max_stock_level, location)
VALUES
    (uuid_generate_v4(), '660e8400-e29b-41d4-a716-446655440001', 'Wireless Bluetooth Headphones', '5901234123457', 25, 10, 100, 'Shelf-A1'),
    (uuid_generate_v4(), '660e8400-e29b-41d4-a716-446655440002', 'Organic Green Tea', '8901234567890', 150, 20, 500, 'Shelf-B2'),
    (uuid_generate_v4(), '660e8400-e29b-41d4-a716-446655440003', 'Smart USB Power Strip', '7891234567891', 8, 10, 50, 'Shelf-C3'),
    (uuid_generate_v4(), '660e8400-e29b-41d4-a716-446655440004', 'Stainless Steel Water Bottle', '6901234567892', 42, 15, 100, 'Shelf-D4'),
    (uuid_generate_v4(), '660e8400-e29b-41d4-a716-446655440005', 'JavaScript: The Good Parts', '9780596517748', 3, 5, 30, 'Shelf-E5')
ON CONFLICT (product_id) DO NOTHING;
