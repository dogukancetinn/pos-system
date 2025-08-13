-- POS System Test Data
-- Run this to add sample data for testing
USE pos_system;

-- Additional test users
INSERT INTO users (username, password_hash, full_name, role) VALUES 
('kasiyer2', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Kasiyer 2', 'cashier'),
('auditor1', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Denetçi 1', 'auditor');

-- More test products
INSERT INTO products (sku, gtin, title, description, price, cost, stock_qty, min_stock_level, category, is_active) VALUES 
('TEA001', '8690123456789', 'Çay 500gr', 'Kaliteli çay', 25.00, 18.00, 150, 15, 'İçecek', TRUE),
('COFFEE001', '8690123456790', 'Kahve 250gr', 'Türk kahvesi', 35.00, 22.00, 80, 10, 'İçecek', TRUE),
('BREAD001', '8690123456791', 'Ekmek', 'Taze ekmek', 3.50, 2.00, 50, 5, 'Gıda', TRUE),
('MILK001', '8690123456792', 'Süt 1L', 'Tam yağlı süt', 8.50, 6.00, 120, 12, 'Süt Ürünleri', TRUE),
('WATER001', '8690123456793', 'Su 1.5L', 'İçme suyu', 2.50, 1.50, 300, 30, 'İçecek', TRUE),
('BISCUIT001', '8690123456794', 'Bisküvi Paketi', 'Çikolatalı bisküvi', 12.00, 8.50, 75, 8, 'Atıştırmalık', TRUE),
('CHEESE001', '8690123456795', 'Beyaz Peynir 500gr', 'Tam yağlı peynir', 45.00, 32.00, 40, 5, 'Süt Ürünleri', TRUE),
('YOGURT001', '8690123456796', 'Yoğurt 500gr', 'Doğal yoğurt', 15.00, 10.00, 60, 6, 'Süt Ürünleri', TRUE);

-- Sample sales for testing reports
INSERT INTO sales (sale_number, user_id, terminal_id, subtotal, tax_amount, discount_amount, total_amount, payment_status, sale_status, sync_status, idempotency_key, created_at, completed_at) VALUES 
('POS-20240115-001', 2, 1, 50.00, 9.00, 0.00, 59.00, 'completed', 'completed', 'synced', UUID(), '2024-01-15 10:30:00', '2024-01-15 10:31:00'),
('POS-20240115-002', 2, 1, 75.50, 13.59, 5.00, 84.09, 'completed', 'completed', 'synced', UUID(), '2024-01-15 11:15:00', '2024-01-15 11:16:00'),
('POS-20240115-003', 2, 1, 25.00, 4.50, 0.00, 29.50, 'completed', 'completed', 'pending', UUID(), '2024-01-15 14:20:00', '2024-01-15 14:21:00');

-- Sample sale items
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price, unit_cost, tax_rate, tax_amount, line_total) VALUES 
-- Sale 1
(1, 4, 2, 25.00, 18.00, 18.00, 9.00, 50.00),
-- Sale 2  
(2, 5, 1, 35.00, 22.00, 18.00, 6.30, 35.00),
(2, 7, 1, 45.00, 32.00, 18.00, 8.10, 45.00),
-- Sale 3
(3, 4, 1, 25.00, 18.00, 18.00, 4.50, 25.00);

-- Sample payments
INSERT INTO payments (sale_id, payment_type, amount, status, cash_received, cash_change, processed_at) VALUES 
(1, 'cash', 59.00, 'completed', 60.00, 1.00, '2024-01-15 10:31:00'),
(2, 'card', 84.09, 'completed', NULL, NULL, '2024-01-15 11:16:00'),
(3, 'cash', 29.50, 'completed', 30.00, 0.50, '2024-01-15 14:21:00');

-- Sample stock movements
INSERT INTO stock_movements (product_id, movement_type, quantity_change, old_quantity, new_quantity, reference_type, reference_id, user_id, created_at) VALUES 
(4, 'sale', -2, 150, 148, 'sale', 1, 2, '2024-01-15 10:30:00'),
(5, 'sale', -1, 80, 79, 'sale', 2, 2, '2024-01-15 11:15:00'),
(7, 'sale', -1, 40, 39, 'sale', 2, 2, '2024-01-15 11:15:00'),
(4, 'sale', -1, 148, 147, 'sale', 3, 2, '2024-01-15 14:20:00');

-- Sample sync queue entries
INSERT INTO sync_queue (type, payload, status, idempotency_key, priority, created_at) VALUES 
('stock_update', '{"product_id": 4, "new_stock": 147, "sale_id": 3}', 'pending', UUID(), 3, '2024-01-15 14:21:00'),
('product_update', '{"wc_id": 123, "price": 29.99, "stock": 95}', 'completed', UUID(), 5, '2024-01-15 09:00:00');

-- Sample audit logs
INSERT INTO audit_logs (user_id, action, table_name, record_id, new_values, ip_address, created_at) VALUES 
(1, 'user_login', 'users', 1, '{"login_time": "2024-01-15 09:00:00"}', '127.0.0.1', '2024-01-15 09:00:00'),
(2, 'sale_created', 'sales', 1, '{"sale_number": "POS-20240115-001", "total": 59.00}', '127.0.0.1', '2024-01-15 10:30:00'),
(2, 'payment_completed', 'payments', 1, '{"payment_type": "cash", "amount": 59.00}', '127.0.0.1', '2024-01-15 10:31:00');
