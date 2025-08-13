-- POS System Stored Procedures
USE pos_system;

DELIMITER //

-- Procedure to get daily sales summary
CREATE PROCEDURE GetDailySalesSummary(IN report_date DATE)
BEGIN
    SELECT 
        DATE(created_at) as sale_date,
        COUNT(*) as total_sales,
        SUM(total_amount) as total_revenue,
        SUM(CASE WHEN p.payment_type = 'cash' THEN p.amount ELSE 0 END) as cash_sales,
        SUM(CASE WHEN p.payment_type IN ('card', 'credit_card') THEN p.amount ELSE 0 END) as card_sales,
        AVG(total_amount) as average_sale
    FROM sales s
    LEFT JOIN payments p ON s.id = p.sale_id
    WHERE DATE(s.created_at) = report_date 
    AND s.payment_status = 'completed'
    GROUP BY DATE(created_at);
END //

-- Procedure to get low stock products
CREATE PROCEDURE GetLowStockProducts()
BEGIN
    SELECT 
        id,
        sku,
        gtin,
        title,
        stock_qty,
        min_stock_level,
        category,
        (min_stock_level - stock_qty) as shortage
    FROM products 
    WHERE stock_qty <= min_stock_level 
    AND is_active = 1
    ORDER BY shortage DESC;
END //

-- Procedure to update product stock with audit
CREATE PROCEDURE UpdateProductStock(
    IN p_product_id INT,
    IN p_quantity_change INT,
    IN p_movement_type VARCHAR(20),
    IN p_reference_type VARCHAR(20),
    IN p_reference_id INT,
    IN p_user_id INT,
    IN p_notes TEXT
)
BEGIN
    DECLARE old_stock INT;
    DECLARE new_stock INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get current stock
    SELECT stock_qty INTO old_stock FROM products WHERE id = p_product_id FOR UPDATE;
    
    -- Calculate new stock
    SET new_stock = old_stock + p_quantity_change;
    
    -- Prevent negative stock
    IF new_stock < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stok negatif olamaz';
    END IF;
    
    -- Update product stock
    UPDATE products SET stock_qty = new_stock WHERE id = p_product_id;
    
    -- Log stock movement
    INSERT INTO stock_movements (
        product_id, movement_type, quantity_change, old_quantity, 
        new_quantity, reference_type, reference_id, user_id, notes, created_at
    ) VALUES (
        p_product_id, p_movement_type, p_quantity_change, old_stock,
        new_stock, p_reference_type, p_reference_id, p_user_id, p_notes, NOW()
    );
    
    COMMIT;
END //

-- Procedure to clean old audit logs
CREATE PROCEDURE CleanOldAuditLogs(IN days_to_keep INT)
BEGIN
    DELETE FROM audit_logs 
    WHERE created_at < DATE_SUB(NOW(), INTERVAL days_to_keep DAY);
    
    SELECT ROW_COUNT() as deleted_records;
END //

-- Procedure to get product sales statistics
CREATE PROCEDURE GetProductSalesStats(
    IN p_product_id INT,
    IN start_date DATE,
    IN end_date DATE
)
BEGIN
    SELECT 
        p.title,
        p.sku,
        p.current_stock,
        SUM(si.quantity) as total_sold,
        SUM(si.line_total) as total_revenue,
        AVG(si.unit_price) as avg_price,
        COUNT(DISTINCT si.sale_id) as sale_count
    FROM products p
    LEFT JOIN sale_items si ON p.id = si.product_id
    LEFT JOIN sales s ON si.sale_id = s.id
    WHERE p.id = p_product_id
    AND (start_date IS NULL OR DATE(s.created_at) >= start_date)
    AND (end_date IS NULL OR DATE(s.created_at) <= end_date)
    AND s.payment_status = 'completed'
    GROUP BY p.id;
END //

DELIMITER ;
