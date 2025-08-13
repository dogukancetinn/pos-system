<?php
define('JWT_SECRET', 'your-super-secret-jwt-key-change-this-in-production');
define('JWT_ALGORITHM', 'HS256');
define('JWT_EXPIRATION', 8 * 3600); // 8 hours

// WooCommerce API settings
define('WC_BASE_URL', 'https://your-woocommerce-site.com');
define('WC_CONSUMER_KEY', 'ck_your_consumer_key_here');
define('WC_CONSUMER_SECRET', 'cs_your_consumer_secret_here');

// Bridge settings
define('BRIDGE_SECRET', 'bridge-secret-key-change-this');
define('BRIDGE_BASE_URL', 'http://localhost:3001');

// System settings
define('DEFAULT_TAX_RATE', 18.00);
define('RECEIPT_HEADER', "MAĞAZA ADI\nAdres Bilgisi\nTel: 0212 XXX XX XX");

// Error reporting
ini_set('display_errors', 0);
ini_set('log_errors', 1);
ini_set('error_log', __DIR__ . '/../logs/php_errors.log');

// Timezone
date_default_timezone_set('Europe/Istanbul');
?>
