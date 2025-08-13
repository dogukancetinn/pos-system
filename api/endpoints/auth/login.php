<?php
$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['username']) || !isset($input['password'])) {
    sendResponse(false, null, [
        'code' => 'MISSING_CREDENTIALS',
        'message' => 'Kullanıcı adı ve şifre gerekli'
    ], 400);
}

$stmt = $db->prepare("SELECT * FROM users WHERE username = ? AND is_active = 1");
$stmt->execute([$input['username']]);
$user = $stmt->fetch();

if (!$user || !password_verify($input['password'], $user['password_hash'])) {
    sendResponse(false, null, [
        'code' => 'INVALID_CREDENTIALS',
        'message' => 'Kullanıcı adı veya şifre hatalı'
    ], 401);
}

// Update last login
$stmt = $db->prepare("UPDATE users SET last_login_at = NOW() WHERE id = ?");
$stmt->execute([$user['id']]);

$token = createJWT($user);

logAudit('user_login', 'users', $user['id']);

sendResponse(true, [
    'token' => $token,
    'user' => [
        'id' => $user['id'],
        'username' => $user['username'],
        'full_name' => $user['full_name'],
        'role' => $user['role']
    ],
    'expires_at' => date('c', time() + JWT_EXPIRATION)
]);
?>
