-- POS System Index Optimization
-- Additional indexes for better performance
USE pos_system;

-- Composite indexes for common queries
CREATE INDEX idx_sales_user_status_date ON sales(user_id, payment_status, created_at);
CREATE INDEX idx_products_active_category ON products(is_active, category);
CREATE INDEX idx_stock_movements_product_type_date ON stock_movements(product_id, movement_type, created_at);
CREATE INDEX idx_sync_queue_status_next_retry ON sync_queue(status, next_retry_at, priority);

-- Indexes for reporting queries
CREATE INDEX idx_sales_completed_date ON sales(completed_at) WHERE payment_status = 'completed';
CREATE INDEX idx_payments_type_date ON payments(payment_type, processed_at);
CREATE INDEX idx_audit_logs_action_date ON audit_logs(action, created_at);

-- Full-text search optimization
-- ALTER TABLE products ADD FULLTEXT(title, description, sku, gtin);

-- Partitioning for large datasets (optional, for high-volume stores)
-- ALTER TABLE audit_logs PARTITION BY RANGE (YEAR(created_at) * 100 + MONTH(created_at)) (
--     PARTITION p202401 VALUES LESS THAN (202402),
--     PARTITION p202402 VALUES LESS THAN (202403),
--     PARTITION p202403 VALUES LESS THAN (202404),
--     PARTITION p202404 VALUES LESS THAN (202405),
--     PARTITION p202405 VALUES LESS THAN (202406),
--     PARTITION p202406 VALUES LESS THAN (202407),
--     PARTITION p202407 VALUES LESS THAN (202408),
--     PARTITION p202408 VALUES LESS THAN (202409),
--     PARTITION p202409 VALUES LESS THAN (202410),
--     PARTITION p202410 VALUES LESS THAN (202411),
--     PARTITION p202411 VALUES LESS THAN (202412),
--     PARTITION p202412 VALUES LESS THAN (202501),
--     PARTITION p_future VALUES LESS THAN MAXVALUE
-- );
