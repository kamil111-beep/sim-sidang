<?php
class AppController {
    public static function dashboard(PDO $pdo, array $user): void {
        $stmt = $pdo->prepare("
            SELECT t.*, u1.name AS pembimbing_1, u2.name AS pembimbing_2
            FROM thesis_topics t
            LEFT JOIN users u1 ON u1.id = t.supervisor_1_id
            LEFT JOIN users u2 ON u2.id = t.supervisor_2_id
            WHERE t.student_id = ? LIMIT 1
        ");
        $stmt->execute([$user['id']]);
        $topic = $stmt->fetch();

        $subCount = 0;
        $revPending = 0;
        $subs = [];
        $latestSched = null;

        if ($topic) {
            $q1 = $pdo->prepare("SELECT * FROM defense_submissions WHERE topic_id = ? ORDER BY id DESC");
            $q1->execute([$topic['id']]);
            $subs = $q1->fetchAll();
            $subCount = count($subs);

            $qSched = $pdo->prepare("
                SELECT s.* FROM defense_schedules s
                JOIN defense_submissions sub ON sub.id = s.submission_id
                WHERE sub.topic_id = ? ORDER BY s.id DESC LIMIT 1
            ");
            $qSched->execute([$topic['id']]);
            $latestSched = $qSched->fetch() ?: null;

            $q2 = $pdo->prepare("
                SELECT COUNT(*) FROM defense_revisions r
                JOIN defense_schedules s ON s.id = r.schedule_id
                JOIN defense_submissions sub ON sub.id = s.submission_id
                WHERE sub.topic_id = ? AND r.status != 'disetujui'
            ");
            $q2->execute([$topic['id']]);
            $revPending = (int)$q2->fetchColumn();
        }

        $types = array_column($subs, 'defense_type');
        $hasJudul    = in_array('pengajuan_judul', $types) || ($topic && $topic['title'] !== 'Judul Tugas Akhir (Belum Diatur)');
        $hasSempro   = in_array('seminar_proposal', $types);
        $hasSidang   = in_array('sidang_akhir', $types) || ($latestSched !== null);
        $hasYudisium = in_array('yudisium', $types);

        $currentStep = 1;
        $stageTitle  = 'Tahap 1: Pengajuan Judul Skripsi';
        $statusLabel = 'Belum Mengajukan';
        $docStatus   = 'Silakan Ajukan Judul';
        $isVerified  = false;

        if ($hasYudisium) {
            $currentStep = 4;
            $stageTitle  = 'Tahap 4: Pendaftaran Yudisium';
            $statusLabel = 'Proses Yudisium';
            $docStatus   = 'Berkas Yudisium Terkirim';
            $isVerified  = true;
        } elseif ($hasSidang) {
            $currentStep = 3;
            $stageTitle  = 'Tahap 3: Sidang Skripsi Utama';
            $statusLabel = $latestSched ? 'Terjadwal (Scheduled)' : 'Pengajuan Sidang';
            $docStatus   = $latestSched ? 'Lengkap & Terverifikasi' : 'Menunggu Verifikasi Sidang';
            $isVerified  = (bool)$latestSched;
        } elseif ($hasSempro) {
            $currentStep = 2;
            $stageTitle  = 'Tahap 2: Seminar Proposal (Sempro)';
            $statusLabel = 'Pengajuan Sempro';
            $docStatus   = 'Syarat Sempro Terunggah';
            $isVerified  = true;
        } elseif ($hasJudul) {
            $currentStep = 1;
            $stageTitle  = 'Tahap 1: Verifikasi Judul Skripsi';
            $statusLabel = 'Judul Diajukan';
            $docStatus   = 'Menunggu ACC Pembimbing';
            $isVerified  = true;
        }

        jsonResponse(200, true, 'Data dashboard berhasil dimuat.', [
            'user' => $user,
            'topic' => $topic,
            'stats' => [
                'total_pengajuan' => $subCount,
                'revisi_tersisa' => $revPending,
                'current_step' => $currentStep,
                'stage_title' => $stageTitle,
                'status_label' => $statusLabel,
                'doc_status' => $docStatus,
                'is_verified' => $isVerified,
            ]
        ]);
    }

    public static function getSubmissions(PDO $pdo, array $user): void {
        $stmt = $pdo->prepare("
            SELECT sub.*, t.title AS thesis_title
            FROM defense_submissions sub
            JOIN thesis_topics t ON t.id = sub.topic_id
            WHERE t.student_id = ?
            ORDER BY sub.id DESC
        ");
        $stmt->execute([$user['id']]);
        jsonResponse(200, true, 'Daftar pengajuan berhasil dimuat.', $stmt->fetchAll());
    }

    private static function saveUploadedFile(string $fieldName, string $prefix): ?string {
        if (!empty($_FILES[$fieldName]['name'])) {
            if (!is_dir(__DIR__ . '/../uploads')) {
                mkdir(__DIR__ . '/../uploads', 0777, true);
            }
            $ext = pathinfo($_FILES[$fieldName]['name'], PATHINFO_EXTENSION);
            if (!in_array(strtolower($ext), ['pdf','doc','docx','jpg','jpeg','png'])) {
                jsonResponse(422, false, 'Jenis file tidak diizinkan.');
            }
            $filename = $prefix . '_' . time() . '_' . rand(100, 999) . '.' . $ext;
            move_uploaded_file($_FILES[$fieldName]['tmp_name'], __DIR__ . '/../uploads/' . $filename);
            return 'uploads/' . $filename;
        }
        return null;
    }

    public static function createSubmission(PDO $pdo, array $user): void {
        $in = !empty($_POST) ? $_POST : getJsonInput();
        $type  = $in['defense_type'] ?? 'pengajuan_judul';
        $title = trim($in['thesis_title'] ?? '');
        $notes = trim($in['notes'] ?? '');
        $extraChecklist = trim($in['checklist_summary'] ?? '');

        $stmt = $pdo->prepare("SELECT id, title FROM thesis_topics WHERE student_id = ? LIMIT 1");
        $stmt->execute([$user['id']]);
        $topic = $stmt->fetch();

        if (!$topic) {
            $pdo->prepare("INSERT INTO thesis_topics (student_id, supervisor_1_id, supervisor_2_id, title, status) VALUES (?, 2, 3, ?, 'aktif')")
                ->execute([$user['id'], $title ?: 'Judul Tugas Akhir']);
            $topicId = (int)$pdo->lastInsertId();
        } else {
            $topicId = (int)$topic['id'];
            if ($type === 'pengajuan_judul' && $title !== '') {
                $pdo->prepare("UPDATE thesis_topics SET title = ? WHERE id = ?")->execute([$title, $topicId]);
            }
        }

        $docUrl = self::saveUploadedFile('document_file', $type) ?? ('uploads/berkas_' . time() . '.pdf');

        // Simpan file persyaratan tambahan khusus Sempro jika diunggah
        $accUrl       = self::saveUploadedFile('file_acc_pembimbing', 'acc_pembimbing');
        $logbookUrl   = self::saveUploadedFile('file_logbook', 'logbook_bimbingan');
        $transkripUrl = self::saveUploadedFile('file_transkrip', 'transkrip_nilai');

        $detailParts = [];
        if ($extraChecklist !== '') $detailParts[] = $extraChecklist;
        if ($accUrl)       $detailParts[] = "ACC Pembimbing: $accUrl";
        if ($logbookUrl)   $detailParts[] = "Log Book: $logbookUrl";
        if ($transkripUrl) $detailParts[] = "Transkrip: $transkripUrl";
        if ($notes !== '') $detailParts[] = "Catatan: $notes";

        $finalNotes = implode(' | ', $detailParts);

        $ins = $pdo->prepare("INSERT INTO defense_submissions (topic_id, defense_type, document_url, notes, status) VALUES (?, ?, ?, ?, 'menunggu')");
        $ins->execute([$topicId, $type, $docUrl, $finalNotes]);

        jsonResponse(201, true, 'Pengajuan tahap ' . str_replace('_', ' ', $type) . ' berhasil dikirim.', [
            'id' => $pdo->lastInsertId()
        ]);
    }

    public static function getSchedules(PDO $pdo, array $user): void {
        $stmt = $pdo->prepare("
            SELECT s.*, sub.defense_type, t.title AS thesis_title,
                   u1.name AS penguji_1, u2.name AS penguji_2
            FROM defense_schedules s
            JOIN defense_submissions sub ON sub.id = s.submission_id
            JOIN thesis_topics t ON t.id = sub.topic_id
            JOIN users u1 ON u1.id = s.examiner_1_id
            JOIN users u2 ON u2.id = s.examiner_2_id
            WHERE t.student_id = ?
            ORDER BY s.scheduled_date DESC
        ");
        $stmt->execute([$user['id']]);
        jsonResponse(200, true, 'Jadwal sidang berhasil dimuat.', $stmt->fetchAll());
    }

    public static function getGradesAndRevisions(PDO $pdo, array $user): void {
        $stmt = $pdo->prepare("
            SELECT a.*, u.name AS evaluator_name
            FROM defense_assessments a
            JOIN users u ON u.id = a.evaluator_id
            JOIN defense_schedules s ON s.id = a.schedule_id
            JOIN defense_submissions sub ON sub.id = s.submission_id
            JOIN thesis_topics t ON t.id = sub.topic_id
            WHERE t.student_id = ?
        ");
        $stmt->execute([$user['id']]);
        $assessments = $stmt->fetchAll();

        $avg = 0;
        if (count($assessments) > 0) {
            $avg = round(array_sum(array_column($assessments, 'final_score')) / count($assessments), 2);
        }

        $revStmt = $pdo->prepare("
            SELECT r.*, u.name AS examiner_name
            FROM defense_revisions r
            JOIN users u ON u.id = r.examiner_id
            JOIN defense_schedules s ON s.id = r.schedule_id
            JOIN defense_submissions sub ON sub.id = s.submission_id
            JOIN thesis_topics t ON t.id = sub.topic_id
            WHERE t.student_id = ?
        ");
        $revStmt->execute([$user['id']]);

        jsonResponse(200, true, 'Data nilai dan revisi berhasil dimuat.', [
            'average_score' => $avg,
            'grade_letter' => $avg == 0 ? '-' : ($avg >= 85 ? 'A' : ($avg >= 75 ? 'B' : 'C')),
            'assessments' => $assessments,
            'revisions' => $revStmt->fetchAll()
        ]);
    }
}