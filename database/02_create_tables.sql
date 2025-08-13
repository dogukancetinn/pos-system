-- POS System Tables Creation Script
USE pos_system;

-- Users table
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('cashier', 'admin', 'auditor') NOT NULL DEFAULT 'cashier',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP NULL,
    
    INDEX idx_username (username),
    INDEX idx_role (role),
    INDEX idx_active (is_active)
);

-- Products table (WooCommerce sync)
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    wc_id INT NULL UNIQUE COMMENT 'WooCommerce product ID',
    sku VARCHAR(100) NULL,
    gtin VARCHAR(50) NULL COMMENT 'Barkod - GTIN formatı',
    title VARCHAR(255) NOT NULL,
    description TEXT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    cost DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT 'Alış fiyatı (alis_fiyatimiz meta)',
    stock_qty INT NOT NULL DEFAULT 0,
    min_stock_level INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    tax_rate DECIMAL(5,2) NOT NULL DEFAULT 18.00,
    category VARCHAR(100) NULL,
    last_synced TIMESTAMP NULL COMMENT 'Son WooCommerce senkronizasyon zamanı',
    version INT NOT NULL DEFAULT 1 COMMENT 'Conflict resolution için',
    raw_json JSON NULL COMMENT 'WooCommerce ham verisi',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_wc_id (wc_id),
    UNIQUE KEY uk_sku (sku),
    UNIQUE KEY uk_gtin (gtin),
    INDEX idx_title (title),
    INDEX idx_active (is_active),
    INDEX idx_stock (stock_qty),
    INDEX idx_last_synced (last_synced),
    INDEX idx_category (category),
    FULLTEXT idx_search (title, description, sku, gtin)
);

-- Terminals table
CREATE TABLE terminals (
    id INT PRIMARY KEY AUTO_INCREMENT,
    terminal_code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    model VARCHAR(50) NULL,
    serial_number VARCHAR(100) NULL,
    connection_type ENUM('serial', 'tcp', 'usb') NOT NULL DEFAULT 'serial',
    connection_config JSON NULL COMMENT 'Port, baud rate, IP vs.',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    last_heartbeat TIMESTAMP NULL,
    status ENUM('online', 'offline', 'error') NOT NULL DEFAULT 'offline',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_active (is_active),
    INDEX idx_status (status),
    INDEX idx_heartbeat (last_heartbeat)
);

-- Sales table
CREATE TABLE sales (
    id INT PRIMARY KEY AUTO_INCREMENT,
    sale_number VARCHAR(50) NOT NULL UNIQUE COMMENT 'Fiş numarası',
    user_id INT NOT NULL COMMENT 'Kasiyer',
    terminal_id INT NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    payment_status ENUM('pending', 'completed', 'failed', 'refunded') NOT NULL DEFAULT 'pending',
    sale_status ENUM('draft', 'completed', 'cancelled') NOT NULL DEFAULT 'draft',
    sync_status ENUM('pending', 'synced', 'failed') NOT NULL DEFAULT 'pending',
    idempotency_key VARCHAR(36) NOT NULL UNIQUE COMMENT 'UUID for duplicate prevention',
    notes TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (terminal_id) REFERENCES terminals(id),
    INDEX idx_sale_number (sale_number),
    INDEX idx_user_date (user_id, created_at),
    INDEX idx_payment_status (payment_status),
    INDEX idx_sync_status (sync_status),
    INDEX idx_idempotency (idempotency_key),
    INDEX idx_created_at (created_at),
    INDEX idx_completed_at (completed_at)
);

-- Sale items table
CREATE TABLE sale_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    sale_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    tax_rate DECIMAL(5,2) NOT NULL DEFAULT 18.00,
    tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    line_total DECIMAL(10,2) NOT NULL,
    product_snapshot JSON NULL COMMENT 'Satış anındaki ürün bilgileri',
    
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id),
    INDEX idx_sale_id (sale_id),
    INDEX idx_product_id (product_id)
);

-- Payments table
CREATE TABLE payments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    sale_id INT NOT NULL,
    payment_type ENUM('cash', 'card', 'credit_card') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    status ENUM('pending', 'completed', 'failed', 'timeout', 'cancelled') NOT NULL DEFAULT 'pending',
    
    -- Kart ödeme bilgileri (PCI-safe)
    provider_payment_id VARCHAR(100) NULL COMMENT 'Terminal provider transaction ID',
    approval_code VARCHAR(20) NULL,
    masked_card VARCHAR(20) NULL COMMENT 'Örn: ****1234',
    card_type VARCHAR(20) NULL COMMENT 'Visa, MasterCard vs.',
    
    -- Nakit ödeme bilgileri
    cash_received DECIMAL(10,2) NULL,
    cash_change DECIMAL(10,2) NULL,
    
    terminal_id INT NULL,
    processed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
    FOREIGN KEY (terminal_id) REFERENCES terminals(id) ON DELETE SET NULL,
    INDEX idx_sale_id (sale_id),
    INDEX idx_payment_type (payment_type),
    INDEX idx_status (status),
    INDEX idx_provider_payment_id (provider_payment_id)
);

-- Stock movements table (Audit trail)
CREATE TABLE stock_movements (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    movement_type ENUM('sale', 'adjustment', 'sync', 'return', 'damage') NOT NULL,
    quantity_change INT NOT NULL COMMENT 'Pozitif: giriş, Negatif: çıkış',
    old_quantity INT NOT NULL,
    new_quantity INT NOT NULL,
    reference_type ENUM('sale', 'manual', 'sync', 'return') NOT NULL,
    reference_id INT NULL COMMENT 'İlgili sale_id, sync_queue_id vs.',
    notes TEXT NULL,
    user_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_product_date (product_id, created_at),
    INDEX idx_movement_type (movement_type),
    INDEX idx_reference (reference_type, reference_id),
    INDEX idx_created_at (created_at)
);

-- Sync queue table
CREATE TABLE sync_queue (
    id INT PRIMARY KEY AUTO_INCREMENT,
    type ENUM('product_update', 'stock_update', 'sale_sync', 'webhook_retry') NOT NULL,
    payload JSON NOT NULL COMMENT 'İşlenecek veri',
    target_url VARCHAR(255) NULL COMMENT 'WooCommerce API endpoint',
    http_method ENUM('GET', 'POST', 'PUT', 'DELETE') NOT NULL DEFAULT 'POST',
    attempts INT NOT NULL DEFAULT 0,
    max_attempts INT NOT NULL DEFAULT 5,
    status ENUM('pending', 'processing', 'completed', 'failed', 'cancelled') NOT NULL DEFAULT 'pending',
    last_attempt_at TIMESTAMP NULL,
    next_retry_at TIMESTAMP NULL,
    error_message TEXT NULL,
    idempotency_key VARCHAR(36) NOT NULL COMMENT 'Duplicate prevention',
    priority INT NOT NULL DEFAULT 5 COMMENT '1=highest, 10=lowest',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    
    INDEX idx_status_priority (status, priority, next_retry_at),
    INDEX idx_type (type),
    INDEX idx_idempotency (idempotency_key),
    INDEX idx_next_retry (next_retry_at),
    INDEX idx_created_at (created_at)
);

-- Settings table
CREATE TABLE settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(100) NOT NULL UNIQUE,
    setting_value TEXT NULL,
    setting_type ENUM('string', 'integer', 'boolean', 'json') NOT NULL DEFAULT 'string',
    description TEXT NULL,
    is_public BOOLEAN NOT NULL DEFAULT FALSE COMMENT 'Frontend tarafından okunabilir mi',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_setting_key (setting_key)
);

-- Audit logs table
CREATE TABLE audit_logs (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    action VARCHAR(100) NOT NULL,
    table_name VARCHAR(50) NULL,
    record_id INT NULL,
    old_values JSON NULL,
    new_values JSON NULL,
    ip_address VARCHAR(45) NULL,
    user_agent TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_user_action (user_id, action),
    INDEX idx_table_record (table_name, record_id),
    INDEX idx_created_at (created_at)
);

-- Idempotency log table
CREATE TABLE idempotency_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    idempotency_key VARCHAR(36) NOT NULL,
    operation VARCHAR(100) NOT NULL,
    status ENUM('processing', 'completed', 'failed') NOT NULL DEFAULT 'processing',
    result JSON NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    
    UNIQUE KEY uk_key_operation (idempotency_key, operation),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
);
