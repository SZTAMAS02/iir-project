-- IIR Project - PostgreSQL Initialization
-- Demo adatok és táblák létrehozása

-- Adatbázis és schema
CREATE SCHEMA IF NOT EXISTS iir_data;

-- 1. RAW adatok (nyers adatok)
CREATE TABLE IF NOT EXISTS iir_data.raw_sales (
    id SERIAL PRIMARY KEY,
    transaction_date TIMESTAMP NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    quantity INTEGER NOT NULL,
    price_per_unit DECIMAL(10, 2) NOT NULL,
    total_amount DECIMAL(12, 2),
    customer_id INTEGER,
    region VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. PROCESSED adatok (feldolgozott)
CREATE TABLE IF NOT EXISTS iir_data.processed_sales (
    id SERIAL PRIMARY KEY,
    transaction_date TIMESTAMP NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    quantity INTEGER NOT NULL,
    price_per_unit DECIMAL(10, 2) NOT NULL,
    total_amount DECIMAL(12, 2),
    customer_id INTEGER,
    region VARCHAR(100),
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. AGGREGATED adatok (összesítések)
CREATE TABLE IF NOT EXISTS iir_data.daily_summary (
    date DATE PRIMARY KEY,
    total_sales DECIMAL(15, 2),
    total_quantity INTEGER,
    num_transactions INTEGER,
    avg_transaction_value DECIMAL(12, 2),
    top_category VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. DIMENSIÓ - Termékek
CREATE TABLE IF NOT EXISTS iir_data.dim_products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    supplier VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. DIMENSIÓ - Régiók
CREATE TABLE IF NOT EXISTS iir_data.dim_regions (
    region_id SERIAL PRIMARY KEY,
    region_name VARCHAR(100) NOT NULL,
    country VARCHAR(100),
    manager VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. ETL Log tábla (monitorizáláshoz)
CREATE TABLE IF NOT EXISTS iir_data.etl_log (
    log_id SERIAL PRIMARY KEY,
    job_name VARCHAR(255) NOT NULL,
    status VARCHAR(50), -- SUCCESS, FAILED, RUNNING
    records_processed INTEGER,
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    duration_seconds INTEGER,
    error_message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Demo adatok betöltése
INSERT INTO iir_data.raw_sales (transaction_date, product_name, category, quantity, price_per_unit, total_amount, customer_id, region) VALUES
('2026-06-01 08:30:00', 'Laptop Pro', 'Electronics', 1, 1299.99, 1299.99, 1001, 'North'),
('2026-06-01 09:15:00', 'USB Cable', 'Accessories', 5, 9.99, 49.95, 1002, 'South'),
('2026-06-01 10:45:00', 'Monitor 4K', 'Electronics', 2, 499.99, 999.98, 1003, 'West'),
('2026-06-02 11:20:00', 'Keyboard Mechanical', 'Accessories', 3, 149.99, 449.97, 1001, 'East'),
('2026-06-02 14:00:00', 'Mouse Wireless', 'Accessories', 10, 29.99, 299.90, 1004, 'North'),
('2026-06-03 08:00:00', 'Webcam HD', 'Electronics', 4, 79.99, 319.96, 1005, 'South'),
('2026-06-03 16:30:00', 'Headphones', 'Accessories', 6, 199.99, 1199.94, 1002, 'West'),
('2026-06-04 09:00:00', 'SSD 1TB', 'Storage', 2, 199.99, 399.98, 1003, 'North'),
('2026-06-04 13:45:00', 'GPU RTX', 'Electronics', 1, 799.99, 799.99, 1006, 'East'),
('2026-06-05 10:00:00', 'RAM 32GB', 'Components', 8, 99.99, 799.92, 1001, 'South');

-- Termék dimenziók
INSERT INTO iir_data.dim_products (product_name, category, supplier) VALUES
('Laptop Pro', 'Electronics', 'TechCorp'),
('USB Cable', 'Accessories', 'CableSupply Inc'),
('Monitor 4K', 'Electronics', 'DisplayMaker'),
('Keyboard Mechanical', 'Accessories', 'KeyTech'),
('Mouse Wireless', 'Accessories', 'MouseMasters'),
('Webcam HD', 'Electronics', 'CamPro'),
('Headphones', 'Accessories', 'AudioWorld'),
('SSD 1TB', 'Storage', 'StorageHub'),
('GPU RTX', 'Electronics', 'GraphicsGiant'),
('RAM 32GB', 'Components', 'MemoryMax');

-- Régió dimenziók
INSERT INTO iir_data.dim_regions (region_name, country, manager) VALUES
('North', 'Hungary', 'Tamas Szekely'),
('South', 'Hungary', 'Anna Kovacs'),
('East', 'Romania', 'Ioan Popescu'),
('West', 'Romania', 'Maria Neagu');

-- ETL Log bejegyzés
INSERT INTO iir_data.etl_log (job_name, status, records_processed, start_time, end_time, duration_seconds) VALUES
('demo_etl_pipeline', 'SUCCESS', 10, CURRENT_TIMESTAMP - INTERVAL '10 minutes', CURRENT_TIMESTAMP, 600);

-- Indexek létrehozása (teljesítményt javít)
CREATE INDEX idx_raw_sales_date ON iir_data.raw_sales(transaction_date);
CREATE INDEX idx_raw_sales_region ON iir_data.raw_sales(region);
CREATE INDEX idx_raw_sales_category ON iir_data.raw_sales(category);
CREATE INDEX idx_etl_log_status ON iir_data.etl_log(status);

-- View: Napi összegzés (Real-time)
CREATE VIEW iir_data.vw_daily_sales AS
SELECT
    DATE(transaction_date) as sale_date,
    SUM(total_amount) as total_sales,
    SUM(quantity) as total_quantity,
    COUNT(*) as num_transactions,
    AVG(total_amount) as avg_transaction,
    MAX(category) as top_category
FROM iir_data.raw_sales
GROUP BY DATE(transaction_date)
ORDER BY sale_date DESC;

-- View: Régiónkénti teljesítmény
CREATE VIEW iir_data.vw_regional_performance AS
SELECT
    region,
    COUNT(*) as transaction_count,
    SUM(total_amount) as total_revenue,
    AVG(total_amount) as avg_transaction,
    SUM(quantity) as total_units_sold
FROM iir_data.raw_sales
GROUP BY region
ORDER BY total_revenue DESC;

-- Adatbázis-felhasználó jogosultságok
GRANT USAGE ON SCHEMA iir_data TO iiruser;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA iir_data TO iiruser;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA iir_data TO iiruser;

COMMIT;
