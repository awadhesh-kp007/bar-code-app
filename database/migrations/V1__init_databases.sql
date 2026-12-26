-- ============================================================
-- Bar Code App - Database Initialization
-- Version: 1.0.0 | Date: 2026-11-25
-- ============================================================
-- This script runs in the default 'barcode_db' database on startup.
-- It creates all service-specific databases and tables.
-- ============================================================

-- ── Create service-specific databases ──────────────────────
SELECT 'CREATE DATABASE barcode_auth_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_auth_db')\gexec

SELECT 'CREATE DATABASE barcode_product_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_product_db')\gexec

SELECT 'CREATE DATABASE barcode_barcode_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_barcode_db')\gexec

SELECT 'CREATE DATABASE barcode_inventory_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_inventory_db')\gexec

SELECT 'CREATE DATABASE barcode_scan_history_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_scan_history_db')\gexec

SELECT 'CREATE DATABASE barcode_analytics_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_analytics_db')\gexec

SELECT 'CREATE DATABASE barcode_notification_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_notification_db')\gexec

SELECT 'CREATE DATABASE barcode_admin_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'barcode_admin_db')\gexec

-- ── AUTH DB ────────────────────────────────────────────────
\connect barcode_auth_db

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

CREATE TABLE IF NOT EXISTS users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email           VARCHAR(255) UNIQUE NOT NULL,
    password        VARCHAR(255),
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100) NOT NULL,
    role            VARCHAR(20) NOT NULL DEFAULT 'USER',
    provider        VARCHAR(20) NOT NULL DEFAULT 'LOCAL',
    provider_id     VARCHAR(255),
    enabled         BOOLEAN NOT NULL DEFAULT true,
    email_verified  BOOLEAN NOT NULL DEFAULT false,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_users_email ON users (email);

CREATE TABLE IF NOT EXISTS refresh_tokens (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    token       VARCHAR(1000) UNIQUE NOT NULL,
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    expires_at  TIMESTAMP NOT NULL,
    revoked     BOOLEAN NOT NULL DEFAULT false,
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_refresh_tokens_token ON refresh_tokens (token);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens (user_id);

-- ── PRODUCT DB ─────────────────────────────────────────────
\connect barcode_product_db

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

CREATE TABLE IF NOT EXISTS categories (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name        VARCHAR(100) UNIQUE NOT NULL,
    description VARCHAR(500),
    parent_id   UUID REFERENCES categories(id),
    level       INTEGER NOT NULL DEFAULT 0,
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS products (
    id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name         VARCHAR(255) NOT NULL,
    description  TEXT,
    barcode      VARCHAR(100) UNIQUE NOT NULL,
    barcode_type VARCHAR(20),
    category_id  UUID REFERENCES categories(id),
    brand        VARCHAR(100),
    price        DECIMAL(15, 2),
    sku          VARCHAR(100) UNIQUE,
    image_url    VARCHAR(1000),
    active       BOOLEAN NOT NULL DEFAULT true,
    metadata     JSONB,
    created_at   TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_products_barcode ON products (barcode);
CREATE INDEX IF NOT EXISTS idx_products_sku ON products (sku);
CREATE INDEX IF NOT EXISTS idx_products_active ON products (active);
CREATE INDEX IF NOT EXISTS idx_products_category_id ON products (category_id);
CREATE INDEX IF NOT EXISTS idx_products_name_trgm ON products USING GIN (name gin_trgm_ops);

-- ── BARCODE DB ─────────────────────────────────────────────
\connect barcode_barcode_db

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS barcode_records (
    id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id      UUID NOT NULL,
    barcode_type VARCHAR(30) NOT NULL,
    value        VARCHAR(500) NOT NULL,
    raw_data     VARCHAR(2000),
    image_url    VARCHAR(1000),
    product_id   UUID,
    scanned_at   TIMESTAMP,
    device_info  VARCHAR(500),
    latitude     DECIMAL(10, 8),
    longitude    DECIMAL(11, 8),
    scan_result  VARCHAR(20),
    created_at   TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_barcode_records_user_id ON barcode_records (user_id);
CREATE INDEX IF NOT EXISTS idx_barcode_records_value ON barcode_records (value);
CREATE INDEX IF NOT EXISTS idx_barcode_records_scanned_at ON barcode_records (scanned_at DESC);
CREATE INDEX IF NOT EXISTS idx_barcode_records_type ON barcode_records (barcode_type);

-- ── INVENTORY DB ───────────────────────────────────────────
\connect barcode_inventory_db

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS inventory_items (
    id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    product_id       UUID UNIQUE NOT NULL,
    product_name     VARCHAR(255) NOT NULL,
    barcode          VARCHAR(100),
    quantity         INTEGER NOT NULL DEFAULT 0,
    min_stock_level  INTEGER NOT NULL DEFAULT 10,
    max_stock_level  INTEGER NOT NULL DEFAULT 100,
    location         VARCHAR(255),
    warehouse_id     UUID,
    last_restocked   TIMESTAMP,
    created_at       TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_inventory_product_id ON inventory_items (product_id);
CREATE INDEX IF NOT EXISTS idx_inventory_quantity ON inventory_items (quantity);

CREATE TABLE IF NOT EXISTS stock_movements (
    id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    inventory_item_id UUID NOT NULL REFERENCES inventory_items(id),
    type             VARCHAR(20) NOT NULL,
    quantity         INTEGER NOT NULL,
    quantity_before  INTEGER NOT NULL,
    quantity_after   INTEGER NOT NULL,
    reason           VARCHAR(500),
    user_id          UUID,
    reference_id     VARCHAR(255),
    moved_at         TIMESTAMP NOT NULL DEFAULT NOW(),
    created_at       TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_stock_movements_item ON stock_movements (inventory_item_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_moved_at ON stock_movements (moved_at DESC);

-- ── SCAN HISTORY DB ────────────────────────────────────────
\connect barcode_scan_history_db

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS scan_history (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id       UUID NOT NULL,
    barcode_value VARCHAR(500) NOT NULL,
    barcode_type  VARCHAR(30),
    product_id    UUID,
    product_name  VARCHAR(255),
    scanned_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    device_info   VARCHAR(500),
    latitude      DECIMAL(10, 8),
    longitude     DECIMAL(11, 8),
    scan_result   VARCHAR(20) NOT NULL DEFAULT 'SUCCESS',
    created_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_scan_history_user_id ON scan_history (user_id);
CREATE INDEX IF NOT EXISTS idx_scan_history_scanned_at ON scan_history (scanned_at DESC);
CREATE INDEX IF NOT EXISTS idx_scan_history_barcode_value ON scan_history (barcode_value);
CREATE INDEX IF NOT EXISTS idx_scan_history_user_date ON scan_history (user_id, scanned_at DESC);
