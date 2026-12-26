<?php
class BimbinganController {
    private static function hanya(array $user, string $role): void {
        if ($user['role'] !== $role) jsonResponse(403, false, "Khusus $role.");
    }

    private static function query(PDO $pdo, string $sql, array $p = []): PDOStatement {
        $s = $pdo->prepare($sql);
        $s->execute($p);
        return $s;
    }

    public static function daftarDosen(PDO $pdo): void {
        $rows = self::query($pdo, "SELECT id, name, nim_nidn, prodi FROM users WHERE role = 'dosen' ORDER BY name")->fetchAll();
        jsonResponse(200, true, 'Daftar dosen.', $rows);
    }

    public static function pilihPembimbing(PDO $pdo, array $user): void {
        self::hanya($user, 'mahasiswa');
        $dosen = (int)(getJsonInput()['dosen_id'] ?? 0);
        if (!self::query($pdo, "SELECT id FROM users WHERE id = ? AND role = 'dosen'", [$dosen])->fetch())
            jsonResponse(422, false, 'Dosen tidak ditemukan.');
        if (self::query($pdo, "SELECT id FROM pembimbing_requests WHERE student_id = ? AND status = 'menunggu'", [$user['id']])->fetch())
            jsonResponse(422, false, 'Masih ada permintaan yang menunggu.');
        self::query($pdo, "INSERT INTO pembimbing_requests (student_id, dosen_id) VALUES (?, ?)", [$user['id'], $dosen]);
        jsonResponse(201, true, 'Permintaan pembimbing terkirim.');
    }

    public static function lihat(PDO $pdo, array $user): void {
        $kolom = $user['role'] === 'dosen' ? 'r.dosen_id' : 'r.student_id';
        $permintaan = self::query($pdo, "SELECT r.*, m.name AS mahasiswa, d.name AS dosen
            FROM pembimbing_requests r
            JOIN users m ON m.id = r.student_id
            JOIN users d ON d.id = r.dosen_id
            WHERE $kolom = ? ORDER BY r.id DESC", [$user['id']])->fetchAll();

        $filter = $user['role'] === 'dosen' ? 't.supervisor_1_id' : 't.student_id';
        $pengajuan = self::query($pdo, "SELECT s.id, s.defense_type, s.document_url, s.notes,
                t.title, m.name AS mahasiswa,
                COALESCE(v.keputusan, 'menunggu') AS keputusan, v.catatan, v.nilai
            FROM defense_submissions s
            JOIN thesis_topics t ON t.id = s.topic_id
            JOIN users m ON m.id = t.student_id
            LEFT JOIN bimbingan_reviews v ON v.id =
                (SELECT MAX(id) FROM bimbingan_reviews WHERE submission_id = s.id)
            WHERE $filter = ? ORDER BY s.id DESC", [$user['id']])->fetchAll();

        jsonResponse(200, true, 'Data bimbingan.', ['permintaan' => $permintaan, 'pengajuan' => $pengajuan]);
    }

    public static function jawab(PDO $pdo, array $user): void {
        self::hanya($user, 'dosen');
        $in = getJsonInput();
        $status = $in['keputusan'] ?? '';
        if (!in_array($status, ['diterima', 'ditolak'])) jsonResponse(422, false, 'Keputusan tidak valid.');
        $r = self::query($pdo, "SELECT * FROM pembimbing_requests WHERE id = ? AND dosen_id = ? AND status = 'menunggu'",
            [(int)($in['request_id'] ?? 0), $user['id']])->fetch();
        if (!$r) jsonResponse(404, false, 'Permintaan tidak ditemukan.');
        self::query($pdo, "UPDATE pembimbing_requests SET status = ? WHERE id = ?", [$status, $r['id']]);
        if ($status === 'diterima')
            self::query($pdo, "UPDATE thesis_topics SET supervisor_1_id = ? WHERE student_id = ?", [$user['id'], $r['student_id']]);
        jsonResponse(200, true, "Mahasiswa $status.");
    }

    public static function review(PDO $pdo, array $user): void {
        self::hanya($user, 'dosen');
        $in = getJsonInput();
        $id = (int)($in['submission_id'] ?? 0);
        $k = $in['keputusan'] ?? '';
        $nilai = $in['nilai'] ?? null;
        if (!in_array($k, ['disetujui', 'revisi', 'ditolak'])) jsonResponse(422, false, 'Keputusan tidak valid.');
        if ($nilai !== null && (!is_numeric($nilai) || $nilai < 0 || $nilai > 100))
            jsonResponse(422, false, 'Nilai harus 0-100.');
        $ok = self::query($pdo, "SELECT s.id FROM defense_submissions s JOIN thesis_topics t ON t.id = s.topic_id
            WHERE s.id = ? AND t.supervisor_1_id = ?", [$id, $user['id']])->fetch();
        if (!$ok) jsonResponse(403, false, 'Bukan mahasiswa bimbingan Anda.');
        self::query($pdo, "INSERT INTO bimbingan_reviews (submission_id, dosen_id, keputusan, catatan, nilai) VALUES (?, ?, ?, ?, ?)",
            [$id, $user['id'], $k, trim($in['catatan'] ?? ''), $nilai]);
        jsonResponse(201, true, 'Penilaian tersimpan.');
    }
}
