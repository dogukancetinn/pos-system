-- POS System Initial Data
USE pos_system;

-- Default admin user (password: admin123)
INSERT INTO users (username, password_hash, full_name, role) VALUES 
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sistem Yöneticisi', 'admin'),
('kasiyer1', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Kasiyer 1', 'cashier');

-- Default terminal
INSERT INTO terminals (terminal_code, name, model, connection_type, connection_config, is_active, status) VALUES 
('TERM001', 'Ana Kasa Terminali', 'Generic POS', 'serial', '{"port": "COM1", "baudRate": 9600}', TRUE, 'offline'),
('TERM002', 'Yedek Terminal', 'Mock Terminal', 'tcp', '{"host": "localhost", "port": 3001}', TRUE, 'offline');

-- System settings
INSERT INTO settings (setting_key, setting_value, setting_type, description, is_public) VALUES 
('wc_base_url', 'https://your-woocommerce-site.com', 'string', 'WooCommerce site URL', FALSE),
('wc_consumer_key', 'ck_placeholder', 'string', 'WooCommerce Consumer Key', FALSE),
('wc_consumer_secret', 'cs_placeholder', 'string', 'WooCommerce Consumer Secret', FALSE),
('wc_webhook_secret', 'webhook_secret_placeholder', 'string', 'WooCommerce Webhook Secret', FALSE),
('offline_mode', 'enabled', 'string', 'Offline mod durumu (enabled/disabled)', TRUE),
('tax_rate', '18.00', 'string', 'Varsayılan KDV oranı', TRUE),
('receipt_header', 'MAĞAZA ADI\nAdres Bilgisi\nTel: 0212 XXX XX XX\nVergi No: 1234567890', 'string', 'Fiş başlığı', TRUE),
('sync_interval', '900', 'integer', 'Sync worker çalışma aralığı (saniye)', FALSE),
('bridge_secret', 'bridge_secret_placeholder', 'string', 'Terminal Bridge Secret Key', FALSE),
('currency_symbol', '₺', 'string', 'Para birimi sembolü', TRUE),
('decimal_places', '2', 'integer', 'Ondalık basamak sayısı', TRUE);

-- Sample product categories
INSERT INTO products (wc_id, sku, gtin, title, description, price, cost, stock_qty, min_stock_level, category, is_active) VALUES 
(NULL, 'SAMPLE001', '1234567890123', 'Örnek Ürün 1', 'Test için örnek ürün', 29.99, 15.50, 100, 10, 'Genel', TRUE),
(NULL, 'SAMPLE002', '1234567890124', 'Örnek Ürün 2', 'Test için ikinci örnek ürün', 45.00, 25.00, 50, 5, 'Genel', TRUE),
(NULL, 'SAMPLE003', '1234567890125', 'Örnek Ürün 3', 'Test için üçüncü örnek ürün', 12.50, 8.00, 200, 20, 'İçecek', TRUE);
