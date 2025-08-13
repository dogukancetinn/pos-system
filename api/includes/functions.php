<?php
function generateUUID() {
    return sprintf('%04x%04x-%04x-%04x-%04x-%04x%04x%04x',
        mt_rand(0, 0xffff), mt_rand(0, 0xffff),
        mt_rand(0, 0xffff),
        mt_rand(0, 0x0fff) | 0x4000,
        mt_rand(0, 0x3fff) | 0x8000,
        mt_rand(0, 0xffff), mt_rand(0, 0xffff), mt_rand(0, 0xffff)
    );
}

function formatCurrency($amount) {
    return number_format($amount, 2, ',', '.') . ' ₺';
}

function validateIdempotencyKey($key, $operation) {
    global $db;
    
    $stmt = $db->prepare("SELECT * FROM idempotency_log WHERE idempotency_key = ? AND operation = ?");
    $stmt->execute([$key, $operation]);
    $existing = $stmt->fetch();
    
    if ($existing) {
        if ($existing['status'] === 'completed') {
            return ['duplicate' => true, 'result' => json_decode($existing['result'], true)];
        } elseif ($existing['status'] === 'processing') {
            return ['duplicate' => true, 'status' => 'processing'];
        }
    }
    
    // Create new idempotency record
    $stmt = $db->prepare("INSERT INTO idempotency_log (idempotency_key, operation, status, created_at) VALUES (?, ?, 'processing', NOW())");
    $stmt->execute([$key, $operation]);
    
    return ['duplicate' => false];
}

function completeIdempotency($key, $result) {
    global $db;
    
    $stmt = $db->prepare("UPDATE idempotency_log SET status = 'completed', result = ?, completed_at = NOW() WHERE idempotency_key = ?");
    $stmt->execute([json_encode($result), $key]);
}

function logAudit($action, $table_name = null, $record_id = null, $old_values = null, $new_values = null) {
    global $db;
    
    $user = getCurrentUser();
    $user_id = $user['user_id'] ?? null;
    
    $stmt = $db->prepare("
        INSERT INTO audit_logs (user_id, action, table_name, record_id, old_values, new_values, ip_address, user_agent, created_at) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())
    ");
    
    $stmt->execute([
        $user_id,
        $action,
        $table_name,
        $record_id,
        $old_values ? json_encode($old_values) : null,
        $new_values ? json_encode($new_values) : null,
        $_SERVER['REMOTE_ADDR'] ?? 'unknown',
        $_SERVER['HTTP_USER_AGENT'] ?? 'unknown'
    ]);
}

function addToSyncQueue($type, $payload, $priority = 5) {
    global $db;
    
    $stmt = $db->prepare("
        INSERT INTO sync_queue (type, payload, idempotency_key, priority, status, created_at) 
        VALUES (?, ?, ?, ?, 'pending', NOW())
    ");
    
    $stmt->execute([
        $type,
        json_encode($payload),
        generateUUID(),
        $priority
    ]);
    
    return $db->lastInsertId();
}

function sendResponse($success, $data = null, $error = null, $http_code = 200) {
    http_response_code($http_code);
    
    $response = ['success' => $success];
    
    if ($data !== null) {
        $response['data'] = $data;
    }
    
    if ($error !== null) {
        $response['error'] = $error;
    }
    
    echo json_encode($response, JSON_UNESCAPED_UNICODE);
    exit();
}
?>
