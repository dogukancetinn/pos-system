<?php
requireAuth();

// Check admin permission
$user = getCurrentUser();
if ($user['role'] !== 'admin') {
    sendResponse(false, null, [
        'code' => 'INSUFFICIENT_PERMISSIONS',
        'message' => 'Bu işlem için admin yetkisi gerekli'
    ], 403);
}

try {
    $input = json_decode(file_get_contents('php://input'), true);
    $idempotencyKey = $input['idempotency_key'] ?? uniqid('sync_', true);
    $forceFullSync = $input['force_full_sync'] ?? false;
    $wcProductIds = $input['wc_product_ids'] ?? null;

    // Check for duplicate request
    $stmt = $db->prepare("SELECT * FROM sync_queue WHERE idempotency_key = ?");
    $stmt->execute([$idempotencyKey]);
    if ($stmt->fetch()) {
        sendResponse(true, [
            'message' => 'Sync işlemi zaten başlatılmış',
            'status' => 'duplicate'
        ]);
    }

    // Get WooCommerce settings
    $wcSettings = getWooCommerceSettings();
    if (!$wcSettings['wc_base_url'] || !$wcSettings['wc_consumer_key'] || !$wcSettings['wc_consumer_secret']) {
        throw new Exception('WooCommerce API ayarları eksik. Lütfen ayarları kontrol edin.');
    }

    // Start sync process
    $syncJobId = 'sync_' . time() . '_' . substr($idempotencyKey, 0, 8);
    
    // Add to sync queue
    $stmt = $db->prepare("
        INSERT INTO sync_queue (type, payload, idempotency_key, status, created_at) 
        VALUES (?, ?, ?, 'pending', NOW())
    ");
    
    $payload = json_encode([
        'action' => 'sync_products',
        'force_full_sync' => $forceFullSync,
        'wc_product_ids' => $wcProductIds,
        'sync_job_id' => $syncJobId
    ]);
    
    $stmt->execute(['product_sync', $payload, $idempotencyKey]);

    // Perform immediate sync
    $syncedCount = performWooCommerceSync($wcSettings, $forceFullSync, $wcProductIds);

    sendResponse(true, [
        'sync_job_id' => $syncJobId,
        'message' => 'WooCommerce senkronizasyonu tamamlandı',
        'synced_products' => $syncedCount
    ]);

} catch (Exception $e) {
    sendResponse(false, null, [
        'code' => 'SYNC_ERROR',
        'message' => 'Senkronizasyon hatası: ' . $e->getMessage()
    ], 500);
}

function getWooCommerceSettings() {
    global $db;
    
    $settings = [];
    $stmt = $db->prepare("SELECT setting_key, setting_value FROM settings WHERE setting_key IN ('wc_base_url', 'wc_consumer_key', 'wc_consumer_secret')");
    $stmt->execute();
    
    while ($row = $stmt->fetch()) {
        $settings[$row['setting_key']] = $row['setting_value'];
    }
    
    return $settings;
}

function performWooCommerceSync($wcSettings, $forceFullSync = false, $productIds = null) {
    $baseUrl = rtrim($wcSettings['wc_base_url'], '/');
    $consumerKey = $wcSettings['wc_consumer_key'];
    $consumerSecret = $wcSettings['wc_consumer_secret'];
    
    $url = $baseUrl . '/wp-json/wc/v3/products';
    $params = [
        'consumer_key' => $consumerKey,
        'consumer_secret' => $consumerSecret,
        'per_page' => 100
    ];
    
    if ($productIds && is_array($productIds)) {
        $params['include'] = implode(',', $productIds);
    }
    
    if (!$forceFullSync) {
        $params['modified_after'] = date('c', strtotime('-24 hours'));
    }
    
    $queryString = http_build_query($params);
    $fullUrl = $url . '?' . $queryString;
    
    $context = stream_context_create([
        'http' => [
            'method' => 'GET',
            'timeout' => 30,
            'header' => 'User-Agent: POS-System/1.0'
        ]
    ]);
    
    $response = @file_get_contents($fullUrl, false, $context);
    
    if ($response === false) {
        throw new Exception('WooCommerce API bağlantı hatası. URL ve API anahtarlarını kontrol edin.');
    }
    
    $products = json_decode($response, true);
    
    if (!is_array($products)) {
        throw new Exception('WooCommerce API geçersiz yanıt: ' . substr($response, 0, 200));
    }
    
    return syncProductsToDatabase($products);
}

function syncProductsToDatabase($wcProducts) {
    global $db;
    
    $syncedCount = 0;
    
    foreach ($wcProducts as $wcProduct) {
        try {
            // Extract product data
            $gtin = extractMetaValue($wcProduct['meta_data'] ?? [], 'gtin') ?: $wcProduct['sku'];
            $cost = extractMetaValue($wcProduct['meta_data'] ?? [], 'alis_fiyatimiz') ?: 0;
            
            // Check if product exists
            $stmt = $db->prepare("SELECT id FROM products WHERE wc_id = ?");
            $stmt->execute([$wcProduct['id']]);
            $existingProduct = $stmt->fetch();
            
            if ($existingProduct) {
                // Update existing product
                $stmt = $db->prepare("
                    UPDATE products SET 
                        sku = ?, gtin = ?, title = ?, price = ?, cost = ?, 
                        stock_qty = ?, last_synced = NOW(), version = version + 1,
                        raw_json = ?
                    WHERE wc_id = ?
                ");
                $stmt->execute([
                    $wcProduct['sku'],
                    $gtin,
                    $wcProduct['name'],
                    floatval($wcProduct['price']),
                    floatval($cost),
                    intval($wcProduct['stock_quantity'] ?? 0),
                    json_encode($wcProduct),
                    $wcProduct['id']
                ]);
            } else {
                // Insert new product
                $stmt = $db->prepare("
                    INSERT INTO products (wc_id, sku, gtin, title, price, cost, stock_qty, last_synced, raw_json, created_at)
                    VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), ?, NOW())
                ");
                $stmt->execute([
                    $wcProduct['id'],
                    $wcProduct['sku'],
                    $gtin,
                    $wcProduct['name'],
                    floatval($wcProduct['price']),
                    floatval($cost),
                    intval($wcProduct['stock_quantity'] ?? 0),
                    json_encode($wcProduct)
                ]);
            }
            
            $syncedCount++;
            
        } catch (Exception $e) {
            error_log("Product sync error for WC ID {$wcProduct['id']}: " . $e->getMessage());
        }
    }
    
    return $syncedCount;
}

function extractMetaValue($metaData, $key) {
    foreach ($metaData as $meta) {
        if ($meta['key'] === $key) {
            return $meta['value'];
        }
    }
    return null;
}
?>
