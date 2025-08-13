<?php
requireAuth();

$barcode = $_GET['barcode'] ?? '';

if (empty($barcode)) {
    sendResponse(false, null, [
        'code' => 'MISSING_BARCODE',
        'message' => 'Barkod gerekli'
    ], 400);
}

// Search by GTIN first, then SKU
$stmt = $db->prepare("
    SELECT id, sku, gtin, title, price, stock_qty, tax_rate, is_active 
    FROM products 
    WHERE (gtin = ? OR sku = ?) AND is_active = 1 
    LIMIT 1
");
$stmt->execute([$barcode, $barcode]);
$product = $stmt->fetch();

if (!$product) {
    sendResponse(false, null, [
        'code' => 'PRODUCT_NOT_FOUND',
        'message' => 'Barkod bulunamadı: ' . $barcode
    ], 404);
}

sendResponse(true, $product);
?>
