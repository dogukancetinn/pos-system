<?php
require_once __DIR__ . '/../vendor/autoload.php';
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

function getCurrentUser() {
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? '';
    
    if (!preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
        return null;
    }
    
    $token = $matches[1];
    
    try {
        $decoded = JWT::decode($token, new Key(JWT_SECRET, JWT_ALGORITHM));
        return (array) $decoded;
    } catch (Exception $e) {
        return null;
    }
}

function requireAuth() {
    $user = getCurrentUser();
    if (!$user) {
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'error' => [
                'code' => 'UNAUTHORIZED',
                'message' => 'Giriş yapmanız gerekiyor'
            ]
        ]);
        exit();
    }
    return $user;
}

function hasPermission($role, $permission) {
    $permissions = [
        'cashier' => [
            'sales.create', 'sales.view_own', 'products.search', 
            'products.view', 'payments.process', 'receipts.print'
        ],
        'admin' => ['*'],
        'auditor' => [
            'sales.view_all', 'reports.view', 'audit_logs.view', 
            'stock_movements.view'
        ]
    ];
    
    if (!isset($permissions[$role])) {
        return false;
    }
    
    return in_array('*', $permissions[$role]) || in_array($permission, $permissions[$role]);
}

function createJWT($user) {
    $payload = [
        'iss' => 'pos-system',
        'aud' => 'pos-client',
        'iat' => time(),
        'exp' => time() + JWT_EXPIRATION,
        'user_id' => $user['id'],
        'username' => $user['username'],
        'role' => $user['role']
    ];
    
    return JWT::encode($payload, JWT_SECRET, JWT_ALGORITHM);
}
?>
