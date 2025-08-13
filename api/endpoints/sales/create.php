<?php
$user = requireAuth();

$input = json_decode(file_get_contents('php://input'), true);

// Validate required fields
if (!isset($input['idempotency_key']) || !isset($input['items']) || empty($input['items'])) {
    sendResponse(false, null, [
        'code' => 'INVALID_INPUT',
        'message' => 'Idempotency key ve ürün listesi gerekli'
    ], 400);
}

// Check idempotency
$idempotency = validateIdempotencyKey($input['idempotency_key'], 'create_sale');
if ($idempotency['duplicate']) {
    if (isset($idempotency['result'])) {
        sendResponse(true, $idempotency['result']);
    } else {
        sendResponse(false, null, [
            'code' => 'PROCESSING',
            'message' => 'İşlem devam ediyor'
        ], 202);
    }
}

try {
    $db->beginTransaction();
    
    // Generate sale number
    $sale_number = 'POS-' . date('Ymd') . '-' . str_pad(rand(1, 9999), 4, '0', STR_PAD_LEFT);
    
    // Calculate totals
    $subtotal = 0;
    $tax_amount = 0;
    $discount_amount = $input['discount_amount'] ?? 0;
    
    foreach ($input['items'] as $item) {
        $line_total = $item['quantity'] * $item['unit_price'];
        $subtotal += $line_total;
        $tax_amount += $line_total * ($item['tax_rate'] ?? DEFAULT_TAX_RATE) / 100;
    }
    
    $total_amount = $subtotal + $tax_amount - $discount_amount;
    
    // Create sale record
    $stmt = $db->prepare("
        INSERT INTO sales (sale_number, user_id, terminal_id, subtotal, tax_amount, discount_amount, total_amount, idempotency_key, created_at) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
    ");
    
    $stmt->execute([
        $sale_number,
        $user['user_id'],
        $input['terminal_id'] ?? 1,
        $subtotal,
        $tax_amount,
        $discount_amount,
        $total_amount,
        $input['idempotency_key']
    ]);
    
    $sale_id = $db->lastInsertId();
    
    // Create sale items and update stock
    foreach ($input['items'] as $item) {
        // Check stock availability
        $stmt = $db->prepare("SELECT stock_qty FROM products WHERE id = ?");
        $stmt->execute([$item['product_id']]);
        $product = $stmt->fetch();
        
        if (!$product || $product['stock_qty'] < $item['quantity']) {
            throw new Exception("Yetersiz stok: Ürün ID " . $item['product_id']);
        }
        
        // Create sale item
        $stmt = $db->prepare("
            INSERT INTO sale_items (sale_id, product_id, quantity, unit_price, unit_cost, discount_amount, tax_rate, tax_amount, line_total) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ");
        
        $line_total = $item['quantity'] * $item['unit_price'];
        $item_tax = $line_total * ($item['tax_rate'] ?? DEFAULT_TAX_RATE) / 100;
        
        $stmt->execute([
            $sale_id,
            $item['product_id'],
            $item['quantity'],
            $item['unit_price'],
            $item['unit_cost'] ?? 0,
            $item['discount_amount'] ?? 0,
            $item['tax_rate'] ?? DEFAULT_TAX_RATE,
            $item_tax,
            $line_total
        ]);
        
        // Update product stock
        $stmt = $db->prepare("UPDATE products SET stock_qty = stock_qty - ? WHERE id = ?");
        $stmt->execute([$item['quantity'], $item['product_id']]);
        
        // Log stock movement
        $stmt = $db->prepare("
            INSERT INTO stock_movements (product_id, movement_type, quantity_change, old_quantity, new_quantity, reference_type, reference_id, user_id, created_at) 
            VALUES (?, 'sale', ?, ?, ?, 'sale', ?, ?, NOW())
        ");
        
        $stmt->execute([
            $item['product_id'],
            -$item['quantity'],
            $product['stock_qty'],
            $product['stock_qty'] - $item['quantity'],
            $sale_id,
            $user['user_id']
        ]);
        
        // Add to sync queue for WooCommerce
        addToSyncQueue('stock_update', [
            'product_id' => $item['product_id'],
            'sale_id' => $sale_id,
            'new_stock' => $product['stock_qty'] - $item['quantity']
        ]);
    }
    
    $db->commit();
    
    $result = [
        'sale_id' => $sale_id,
        'sale_number' => $sale_number,
        'subtotal' => $subtotal,
        'tax_amount' => $tax_amount,
        'discount_amount' => $discount_amount,
        'total_amount' => $total_amount,
        'payment_status' => 'pending',
        'created_at' => date('c')
    ];
    
    completeIdempotency($input['idempotency_key'], $result);
    logAudit('sale_created', 'sales', $sale_id, null, $result);
    
    sendResponse(true, $result, null, 201);
    
} catch (Exception $e) {
    $db->rollback();
    error_log("Sale creation error: " . $e->getMessage());
    
    sendResponse(false, null, [
        'code' => 'SALE_CREATION_FAILED',
        'message' => $e->getMessage()
    ], 400);
}
?>
