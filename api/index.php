<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once 'config/database.php';
require_once 'config/config.php';
require_once 'includes/auth.php';
require_once 'includes/functions.php';

// Simple routing - handle both /api and /pos-system/api paths
$request_uri = $_SERVER['REQUEST_URI'];
$path = parse_url($request_uri, PHP_URL_PATH);

// Remove both /pos-system/api and /api prefixes
$path = str_replace('/pos-system/api', '', $path);
$path = str_replace('/api', '', $path);

// If path is empty, set to root
if (empty($path)) {
    $path = '/';
}

$method = $_SERVER['REQUEST_METHOD'];

// Add health check endpoint
if ($path === '/health' && $method === 'GET') {
    echo json_encode([
        'success' => true,
        'message' => 'API is working',
        'timestamp' => date('Y-m-d H:i:s')
    ]);
    exit();
}

// Route handling
try {
    switch (true) {
        // Authentication
        case $path === '/auth/login' && $method === 'POST':
            require 'endpoints/auth/login.php';
            break;
        case $path === '/auth/refresh' && $method === 'POST':
            require 'endpoints/auth/refresh.php';
            break;
            
        // Products
        case $path === '/products' && $method === 'GET':
            require 'endpoints/products/list.php';
            break;
        case preg_match('/^\/products\/(\d+)$/', $path, $matches) && $method === 'GET':
            $_GET['id'] = $matches[1];
            require 'endpoints/products/get.php';
            break;
        case preg_match('/^\/products\/search\/(.+)$/', $path, $matches) && $method === 'GET':
            $_GET['barcode'] = urldecode($matches[1]);
            require 'endpoints/products/search.php';
            break;
        case $path === '/products/sync' && $method === 'POST':
            require 'endpoints/products/sync.php';
            break;
            
        // Sales
        case $path === '/sales' && $method === 'GET':
            require 'endpoints/sales/list.php';
            break;
        case $path === '/sales/create' && $method === 'POST':
            require 'endpoints/sales/create.php';
            break;
        case preg_match('/^\/sales\/(\d+)$/', $path, $matches) && $method === 'GET':
            $_GET['id'] = $matches[1];
            require 'endpoints/sales/get.php';
            break;
            
        // Payments
        case $path === '/payments/initiate' && $method === 'POST':
            require 'endpoints/payments/initiate.php';
            break;
        case $path === '/payments/complete' && $method === 'POST':
            require 'endpoints/payments/complete.php';
            break;
            
        // Bridge callbacks
        case $path === '/bridge/callback' && $method === 'POST':
            require 'endpoints/bridge/callback.php';
            break;
        case $path === '/bridge/status' && $method === 'GET':
            require 'endpoints/bridge/status.php';
            break;
            
        // WooCommerce webhooks
        case $path === '/webhook/wc/product' && $method === 'POST':
            require 'endpoints/webhook/wc-product.php';
            break;
            
        // Reports
        case $path === '/reports/daily-sales' && $method === 'GET':
            require 'endpoints/reports/daily-sales.php';
            break;
        case $path === '/reports/stock-levels' && $method === 'GET':
            require 'endpoints/reports/stock-levels.php';
            break;
            
        default:
            http_response_code(404);
            echo json_encode([
                'success' => false,
                'error' => [
                    'code' => 'ENDPOINT_NOT_FOUND',
                    'message' => 'API endpoint bulunamadı: ' . $path,
                    'method' => $method,
                    'debug' => [
                        'request_uri' => $request_uri,
                        'parsed_path' => $path
                    ]
                ]
            ]);
            break;
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => [
            'code' => 'INTERNAL_ERROR',
            'message' => 'Sunucu hatası oluştu: ' . $e->getMessage()
        ]
    ]);
    
    error_log("API Error: " . $e->getMessage());
}
?>
