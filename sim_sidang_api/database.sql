-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 26 Des 2026 pada 08.12
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_sim_sidang`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `defense_assessments`
--

CREATE TABLE `defense_assessments` (
  `id` bigint(20) NOT NULL,
  `schedule_id` bigint(20) NOT NULL,
  `evaluator_id` bigint(20) NOT NULL,
  `evaluator_role` enum('pembimbing_1','pembimbing_2','penguji_1','penguji_2') NOT NULL,
  `presentation_score` decimal(5,2) NOT NULL,
  `mastery_score` decimal(5,2) NOT NULL,
  `document_score` decimal(5,2) NOT NULL,
  `final_score` decimal(5,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `defense_revisions`
--

CREATE TABLE `defense_revisions` (
  `id` bigint(20) NOT NULL,
  `schedule_id` bigint(20) NOT NULL,
  `examiner_id` bigint(20) NOT NULL,
  `revision_note` text NOT NULL,
  `proof_file_url` varchar(255) DEFAULT NULL,
  `status` enum('perlu_revisi','menunggu_acc','disetujui') DEFAULT 'perlu_revisi',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `defense_schedules`
--

CREATE TABLE `defense_schedules` (
  `id` bigint(20) NOT NULL,
  `submission_id` bigint(20) NOT NULL,
  `examiner_1_id` bigint(20) NOT NULL,
  `examiner_2_id` bigint(20) NOT NULL,
  `scheduled_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `room_or_link` varchar(150) NOT NULL,
  `status` enum('terjadwal','selesai','ditunda') DEFAULT 'terjadwal',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `defense_submissions`
--

CREATE TABLE `defense_submissions` (
  `id` bigint(20) NOT NULL,
  `topic_id` bigint(20) NOT NULL,
  `defense_type` enum('pengajuan_judul','seminar_proposal','seminar_hasil','sidang_akhir','yudisium') NOT NULL,
  `document_url` varchar(255) NOT NULL,
  `notes` text DEFAULT NULL,
  `status` enum('menunggu','disetujui','ditolak') DEFAULT 'menunggu',
  `submitted_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `thesis_topics`
--

CREATE TABLE `thesis_topics` (
  `id` bigint(20) NOT NULL,
  `student_id` bigint(20) NOT NULL,
  `supervisor_1_id` bigint(20) NOT NULL,
  `supervisor_2_id` bigint(20) DEFAULT NULL,
  `title` text NOT NULL,
  `status` enum('aktif','lulus','gugur') DEFAULT 'aktif',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` bigint(20) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('mahasiswa','dosen','admin') NOT NULL DEFAULT 'mahasiswa',
  `nim_nidn` varchar(20) NOT NULL,
  `prodi` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `defense_assessments`
--
ALTER TABLE `defense_assessments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `schedule_id` (`schedule_id`),
  ADD KEY `evaluator_id` (`evaluator_id`);

--
-- Indeks untuk tabel `defense_revisions`
--
ALTER TABLE `defense_revisions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `schedule_id` (`schedule_id`),
  ADD KEY `examiner_id` (`examiner_id`);

--
-- Indeks untuk tabel `defense_schedules`
--
ALTER TABLE `defense_schedules`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `submission_id` (`submission_id`),
  ADD KEY `examiner_1_id` (`examiner_1_id`),
  ADD KEY `examiner_2_id` (`examiner_2_id`);

--
-- Indeks untuk tabel `defense_submissions`
--
ALTER TABLE `defense_submissions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `topic_id` (`topic_id`);

--
-- Indeks untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token` (`token`),
  ADD KEY `user_id` (`user_id`);

--
-- Indeks untuk tabel `thesis_topics`
--
ALTER TABLE `thesis_topics`
  ADD PRIMARY KEY (`id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `supervisor_1_id` (`supervisor_1_id`),
  ADD KEY `supervisor_2_id` (`supervisor_2_id`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `nim_nidn` (`nim_nidn`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `defense_assessments`
--
ALTER TABLE `defense_assessments`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `defense_revisions`
--
ALTER TABLE `defense_revisions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `defense_schedules`
--
ALTER TABLE `defense_schedules`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `defense_submissions`
--
ALTER TABLE `defense_submissions`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `thesis_topics`
--
ALTER TABLE `thesis_topics`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `defense_assessments`
--
ALTER TABLE `defense_assessments`
  ADD CONSTRAINT `defense_assessments_ibfk_1` FOREIGN KEY (`schedule_id`) REFERENCES `defense_schedules` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `defense_assessments_ibfk_2` FOREIGN KEY (`evaluator_id`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `defense_revisions`
--
ALTER TABLE `defense_revisions`
  ADD CONSTRAINT `defense_revisions_ibfk_1` FOREIGN KEY (`schedule_id`) REFERENCES `defense_schedules` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `defense_revisions_ibfk_2` FOREIGN KEY (`examiner_id`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `defense_schedules`
--
ALTER TABLE `defense_schedules`
  ADD CONSTRAINT `defense_schedules_ibfk_1` FOREIGN KEY (`submission_id`) REFERENCES `defense_submissions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `defense_schedules_ibfk_2` FOREIGN KEY (`examiner_1_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `defense_schedules_ibfk_3` FOREIGN KEY (`examiner_2_id`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `defense_submissions`
--
ALTER TABLE `defense_submissions`
  ADD CONSTRAINT `defense_submissions_ibfk_1` FOREIGN KEY (`topic_id`) REFERENCES `thesis_topics` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD CONSTRAINT `personal_access_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `thesis_topics`
--
ALTER TABLE `thesis_topics`
  ADD CONSTRAINT `thesis_topics_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `thesis_topics_ibfk_2` FOREIGN KEY (`supervisor_1_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `thesis_topics_ibfk_3` FOREIGN KEY (`supervisor_2_id`) REFERENCES `users` (`id`);
CREATE TABLE IF NOT EXISTS pembimbing_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT NOT NULL,
  dosen_id INT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'menunggu',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS bimbingan_reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  submission_id INT NOT NULL,
  dosen_id INT NOT NULL,
  keputusan VARCHAR(20) NOT NULL,
  catatan TEXT,
  nilai DECIMAL(5,2) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
