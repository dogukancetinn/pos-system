<?php
$user = requireAuth();

$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['idempotency_key']) || !isset($input['sale_id']) || !isset($input['amount'])) {
    sendResponse(false, null, [
        'code' => 'INVALID_INPUT',
        'message' => 'Idempotency key, sale ID ve tutar gerekli'
    ], 400);
}

// Check idempotency
$idempotency = validateIdempotencyKey($input['idempotency_key'], 'complete_payment');
if ($idempotency['duplicate']) {
    if (isset($idempotency['result'])) {
        sendResponse(true, $idempotency['result']);
    }
}

try {
    $db->beginTransaction();
    
    // Get sale info
    $stmt = $db->prepare("SELECT * FROM sales WHERE id = ? AND payment_status = 'pending'");
    $stmt->execute([$input['sale_id']]);
    $sale = $stmt->fetch();
    
    if (!$sale) {
        throw new Exception("Satış bulunamadı veya zaten ödenmiş");
    }
    
    $cash_received = $input['cash_received'] ?? $input['amount'];
    $cash_change = max(0, $cash_received - $sale['total_amount']);
    
    // Create payment record
    $stmt = $db->prepare("
        INSERT INTO payments (sale_id, payment_type, amount, cash_received, cash_change, status, processed_at) 
        VALUES (?, ?, ?, ?, ?, 'completed', NOW())
    ");
    
    $stmt->execute([
        $input['sale_id'],
        $input['payment_type'] ?? 'cash',
        $input['amount'],
        $cash_received,
        $cash_change
    ]);
    
    $payment_id = $db->lastInsertId();
    
    // Update sale status
    $stmt = $db->prepare("UPDATE sales SET payment_status = 'completed', sale_status = 'completed', completed_at = NOW() WHERE id = ?");
    $stmt->execute([$input['sale_id']]);
    
    $db->commit();
    
    $result = [
        'payment_id' => $payment_id,
        'cash_change' => $cash_change,
        'receipt_data' => [
            'sale_number' => $sale['sale_number'],
            'total' => $sale['total_amount'],
            'cash_received' => $cash_received,
            'change' => $cash_change,
            'timestamp' => date('c')
        ]
    ];
    
    completeIdempotency($input['idempotency_key'], $result);
    logAudit('payment_completed', 'payments', $payment_id);
    
    sendResponse(true, $result);
    
} catch (Exception $e) {
    $db->rollback();
    error_log("Payment completion error: " . $e->getMessage());
    
    sendResponse(false, null, [
        'code' => 'PAYMENT_FAILED',
        'message' => $e->getMessage()
    ], 400);
}
?>
