-- ============================================
-- Food Manager Database Schema for Supabase
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 1. Food & Beverages Table
-- ============================================
CREATE TABLE food_beverages (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 2. Shops Table
-- ============================================
CREATE TABLE shops (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 3. Shop Food Beverages (Junction Table with Price)
-- ============================================
CREATE TABLE shop_food_beverages (
    id BIGSERIAL PRIMARY KEY,
    shop_id BIGINT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
    food_beverage_id BIGINT NOT NULL REFERENCES food_beverages(id) ON DELETE CASCADE,
    price DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(shop_id, food_beverage_id)
);

-- ============================================
-- 4. Orders Table
-- ============================================
CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    shop_id BIGINT NOT NULL REFERENCES shops(id) ON DELETE CASCADE,
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 5. Order Rounds Table
-- ============================================
CREATE TABLE order_rounds (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    round_number INTEGER NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 6. Order Items Table
-- ============================================
CREATE TABLE order_items (
    id BIGSERIAL PRIMARY KEY,
    order_round_id BIGINT NOT NULL REFERENCES order_rounds(id) ON DELETE CASCADE,
    food_beverage_id BIGINT NOT NULL REFERENCES food_beverages(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL,
    sold_qty INTEGER,
    price DECIMAL(10, 2) NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- Indexes for Performance
-- ============================================
CREATE INDEX idx_shop_food_beverages_shop_id ON shop_food_beverages(shop_id);
CREATE INDEX idx_shop_food_beverages_food_beverage_id ON shop_food_beverages(food_beverage_id);
CREATE INDEX idx_orders_shop_id ON orders(shop_id);
CREATE INDEX idx_orders_order_date ON orders(order_date);
CREATE INDEX idx_order_rounds_order_id ON order_rounds(order_id);
CREATE INDEX idx_order_items_order_round_id ON order_items(order_round_id);
CREATE INDEX idx_order_items_food_beverage_id ON order_items(food_beverage_id);

-- ============================================
-- Functions for updated_at timestamp
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION set_sold_qty_default()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.sold_qty IS NULL THEN
        NEW.sold_qty := NEW.quantity;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- Triggers for updated_at
-- ============================================
CREATE TRIGGER update_food_beverages_updated_at
    BEFORE UPDATE ON food_beverages
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_shops_updated_at
    BEFORE UPDATE ON shops
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_shop_food_beverages_updated_at
    BEFORE UPDATE ON shop_food_beverages
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at
    BEFORE UPDATE ON orders
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_order_rounds_updated_at
    BEFORE UPDATE ON order_rounds
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_order_items_updated_at
    BEFORE UPDATE ON order_items
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_set_sold_qty_default
    BEFORE INSERT ON order_items
    FOR EACH ROW
    EXECUTE FUNCTION set_sold_qty_default();

-- ============================================
-- Row Level Security (RLS) - Optional
-- Enable if you want user-based access control
-- ============================================
-- ALTER TABLE food_beverages ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE shops ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE shop_food_beverages ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE order_rounds ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- ============================================
-- Sample Data (Optional)
-- ============================================

-- Insert sample food & beverages
INSERT INTO food_beverages (name) VALUES
    ('Rolls'),
    ('Rotti'),
    ('Pizza'),
    ('Burger'),
    ('Coffee'),
    ('Tea');



-- ============================================
-- Views for Common Queries (Optional but Recommended)
-- ============================================

-- View: Orders with shop details and date
CREATE OR REPLACE VIEW orders_summary AS
SELECT
    o.id,
    o.shop_id,
    s.name as shop_name,
    o.order_date,
    o.total_amount,
    o.created_at
FROM orders o
JOIN shops s ON o.shop_id = s.id
ORDER BY o.order_date DESC, o.created_at DESC;

-- View: Complete order details with rounds and items
CREATE OR REPLACE VIEW order_details AS
SELECT
    o.id as order_id,
    o.shop_id,
    s.name as shop_name,
    o.order_date,
    o.total_amount as order_total,
    r.id as round_id,
    r.round_number,
    r.total_amount as round_total,
    i.id as item_id,
    fb.name as food_beverage_name,
    i.quantity,
    i.price,
    i.total_amount as item_total
FROM orders o
JOIN shops s ON o.shop_id = s.id
JOIN order_rounds r ON o.id = r.order_id
JOIN order_items i ON r.id = i.order_round_id
JOIN food_beverages fb ON i.food_beverage_id = fb.id
ORDER BY o.order_date DESC, o.id, r.round_number, i.id;

-- View: Orders grouped by date
CREATE OR REPLACE VIEW orders_by_date AS
SELECT
    o.order_date,
    o.shop_id,
    s.name as shop_name,
    SUM(o.total_amount) as total_amount,
    COUNT(o.id) as order_count
FROM orders o
JOIN shops s ON o.shop_id = s.id
GROUP BY o.order_date, o.shop_id, s.name
ORDER BY o.order_date DESC, s.name;

-- ============================================
-- PostgreSQL Functions for Business Logic
-- ============================================

-- Function: Get shop food beverages with details
CREATE OR REPLACE FUNCTION get_shop_menu(p_shop_id BIGINT)
RETURNS TABLE (
    id BIGINT,
    food_beverage_id BIGINT,
    food_beverage_name VARCHAR,
    price DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        sfb.id,
        sfb.food_beverage_id,
        fb.name,
        sfb.price
    FROM shop_food_beverages sfb
    JOIN food_beverages fb ON sfb.food_beverage_id = fb.id
    WHERE sfb.shop_id = p_shop_id
    ORDER BY fb.name;
END;
$$ LANGUAGE plpgsql;

-- Function: Calculate order totals (for validation)
CREATE OR REPLACE FUNCTION calculate_order_total(p_order_id BIGINT)
RETURNS DECIMAL AS $$
DECLARE
    v_total DECIMAL;
BEGIN
    SELECT COALESCE(SUM(total_amount), 0)
    INTO v_total
    FROM order_rounds
    WHERE order_id = p_order_id;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- Database Setup Complete!
-- ============================================
-- Next steps:
-- 1. Copy this SQL and run it in your Supabase SQL Editor
-- 2. All tables will be created with automatic REST APIs
-- 3. Use Supabase client in your Flutter app to interact with the database
