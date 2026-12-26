<?php
function requireAuth(PDO $pdo): array {
    $headers = function_exists('apache_request_headers') ? apache_request_headers() : [];
    $auth = $headers['Authorization'] ?? $headers['authorization'] ?? $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (!preg_match('/Bearer\s(\S+)/', $auth, $m)) {
        jsonResponse(401, false, 'Unauthorized: Token tidak ditemukan.');
    }
    $stmt = $pdo->prepare("SELECT u.* FROM personal_access_tokens t JOIN users u ON u.id = t.user_id WHERE t.token = ?");
    $stmt->execute([$m[1]]);
    $user = $stmt->fetch();
    if (!$user) jsonResponse(401, false, 'Unauthorized: Token tidak valid.');
    unset($user['password']);
    $user['token'] = $m[1];
    return $user;
}