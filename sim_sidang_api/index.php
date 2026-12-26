<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/helpers/response.php';
require_once __DIR__ . '/helpers/auth.php';
require_once __DIR__ . '/controllers/AuthController.php';
require_once __DIR__ . '/controllers/AppController.php';
require_once __DIR__ . '/controllers/BimbinganController.php';

$method = $_SERVER['REQUEST_METHOD'];
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$path = rtrim($path, '/');

// Sajikan berkas unggahan (hanya dokumen/gambar)
if (preg_match('#^/uploads/[\w\-]+\.(pdf|docx?|jpe?g|png)$#i', $path)) return false;

if ($method === 'GET' && ($path === '' || $path === '/api/v1')) {
    jsonResponse(200, true, 'SIM-Sidang API v1.0 Aktif');
} elseif ($method === 'POST' && $path === '/api/v1/auth/login') {
    AuthController::login($pdo);
} elseif ($method === 'POST' && $path === '/api/v1/auth/register') {
    AuthController::register($pdo);
} elseif ($method === 'POST' && $path === '/api/v1/auth/logout') {
    $user = requireAuth($pdo);
    AuthController::logout($pdo, $user);
} elseif ($method === 'GET' && $path === '/api/v1/dashboard') {
    $user = requireAuth($pdo);
    AppController::dashboard($pdo, $user);
} elseif ($method === 'GET' && $path === '/api/v1/submissions') {
    $user = requireAuth($pdo);
    AppController::getSubmissions($pdo, $user);
} elseif ($method === 'POST' && $path === '/api/v1/submissions') {
    $user = requireAuth($pdo);
    AppController::createSubmission($pdo, $user);
} elseif ($method === 'GET' && $path === '/api/v1/schedules') {
    $user = requireAuth($pdo);
    AppController::getSchedules($pdo, $user);
} elseif ($method === 'GET' && $path === '/api/v1/grades-revisions') {
    $user = requireAuth($pdo);
    AppController::getGradesAndRevisions($pdo, $user);
} elseif ($method === 'GET' && $path === '/api/v1/dosen') {
    requireAuth($pdo);
    BimbinganController::daftarDosen($pdo);
} elseif ($method === 'POST' && $path === '/api/v1/pembimbing') {
    BimbinganController::pilihPembimbing($pdo, requireAuth($pdo));
} elseif ($method === 'GET' && $path === '/api/v1/bimbingan') {
    BimbinganController::lihat($pdo, requireAuth($pdo));
} elseif ($method === 'POST' && $path === '/api/v1/bimbingan/pembimbing') {
    BimbinganController::jawab($pdo, requireAuth($pdo));
} elseif ($method === 'POST' && $path === '/api/v1/bimbingan/review') {
    BimbinganController::review($pdo, requireAuth($pdo));
} else {
    jsonResponse(404, false, 'Endpoint tidak ditemukan: ' . $path);
}