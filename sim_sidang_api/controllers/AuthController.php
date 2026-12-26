<?php
class AuthController {
    public static function login(PDO $pdo): void {
        $in = getJsonInput();
        $email = trim($in['email'] ?? '');
        $pass  = trim($in['password'] ?? '');

        if (!$email || !$pass) {
            jsonResponse(422, false, 'Email/NIM dan password wajib diisi.');
        }

        $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ? OR nim_nidn = ? LIMIT 1");
        $stmt->execute([$email, $email]);
        $user = $stmt->fetch();

        if (!$user || ($pass !== $user['password'] && !password_verify($pass, $user['password']))) {
            jsonResponse(401, false, 'Email/NIM atau password salah.');
        }

        $token = bin2hex(random_bytes(24));
        $pdo->prepare("INSERT INTO personal_access_tokens (user_id, token) VALUES (?, ?)")
            ->execute([$user['id'], $token]);

        unset($user['password']);
        jsonResponse(200, true, 'Login berhasil.', ['token' => $token, 'user' => $user]);
    }

    public static function register(PDO $pdo): void {
        $in = getJsonInput();
        $name     = trim($in['name'] ?? '');
        $nimNidn  = trim($in['nim_nidn'] ?? '');
        $email    = trim($in['email'] ?? '');
        $prodi    = trim($in['prodi'] ?? 'Ilmu Komputer');
        $role     = in_array($in['role'] ?? '', ['mahasiswa', 'dosen']) ? $in['role'] : 'mahasiswa';
        $pass     = trim($in['password'] ?? '');

        if (!$name || !$nimNidn || !$email || !$pass) {
            jsonResponse(422, false, 'Nama, NIM/NIDN, email, dan password wajib diisi.');
        }

        $cek = $pdo->prepare("SELECT id FROM users WHERE email = ? OR nim_nidn = ? LIMIT 1");
        $cek->execute([$email, $nimNidn]);
        if ($cek->fetch()) {
            jsonResponse(422, false, 'Email atau NIM/NIDN sudah terdaftar.');
        }

        $hashed = password_hash($pass, PASSWORD_BCRYPT);
        $stmt = $pdo->prepare("INSERT INTO users (name, email, password, role, nim_nidn, prodi) VALUES (?, ?, ?, ?, ?, ?)");
        $stmt->execute([$name, $email, $hashed, $role, $nimNidn, $prodi]);
        $userId = (int)$pdo->lastInsertId();

        if ($role === 'mahasiswa') {
            $pdo->prepare("INSERT INTO thesis_topics (student_id, supervisor_1_id, supervisor_2_id, title, status) VALUES (?, 2, 3, 'Judul Tugas Akhir (Belum Diatur)', 'aktif')")
                ->execute([$userId]);
        }

        $token = bin2hex(random_bytes(24));
        $pdo->prepare("INSERT INTO personal_access_tokens (user_id, token) VALUES (?, ?)")
            ->execute([$userId, $token]);

        $userStmt = $pdo->prepare("SELECT id, name, email, role, nim_nidn, prodi FROM users WHERE id = ?");
        $userStmt->execute([$userId]);

        jsonResponse(201, true, 'Pendaftaran berhasil.', [
            'token' => $token,
            'user' => $userStmt->fetch()
        ]);
    }

    public static function logout(PDO $pdo, array $user): void {
        $pdo->prepare("DELETE FROM personal_access_tokens WHERE token = ?")->execute([$user['token']]);
        jsonResponse(200, true, 'Logout berhasil.');
    }
}