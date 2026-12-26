<?php
function jsonResponse(int $code, bool $success, string $message, $data = null): void {
    http_response_code($code);
    header('Content-Type: application/json; charset=utf-8');
    $res = ['success' => $success, 'message' => $message];
    if ($data !== null) $res['data'] = $data;
    echo json_encode($res, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function getJsonInput(): array {
    $data = json_decode(file_get_contents('php://input'), true);
    return is_array($data) ? $data : [];
}