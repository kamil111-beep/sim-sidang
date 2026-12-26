import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/api_service.dart';
import 'grade_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int) onSwitchTab;
  const DashboardScreen({super.key, required this.onSwitchTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _data;
  List<dynamic> _schedules = [];
  bool _loading = true;
  String _semesterLabel = 'Semester 8';
  String _taLabel = 'TA 2026/2027';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final dashRes = await ApiService.getDashboard();
      final schedRes = await ApiService.getSchedules();
      if (!mounted) return;

      Map<String, dynamic>? dashData;
      if (dashRes['success'] == true && dashRes['data'] is Map<String, dynamic>) {
        dashData = dashRes['data'] as Map<String, dynamic>;
      }
      final dynamic userObj = dashData != null ? dashData['user'] : null;
      final String userKey = (userObj is Map)
          ? (userObj['email'] ?? userObj['id'] ?? 'default').toString()
          : 'default';

      final period = await ApiService.getAcademicPeriod(userKey);

      if (!mounted) return;
      setState(() {
        if (dashData != null) _data = dashData;
        if (schedRes['success'] == true) _schedules = schedRes['data'] ?? [];
        _semesterLabel = period['semester'] ?? 'Semester 8';
        _taLabel = period['ta'] ?? 'TA 2026/2027';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final user = _data?['user'];
    final topic = _data?['topic'];
    final stats = _data?['stats'] ?? {};
    final nextSchedule = _schedules.isNotEmpty ? _schedules.first : null;

    final int currentStep = (stats['current_step'] ?? 1) as int;
    final String stageTitle = stats['stage_title'] ?? 'Pengajuan Judul & Seminar';
    final String statusLabel = stats['status_label'] ?? 'Tahap Pengajuan';
    final String docStatus = stats['doc_status'] ?? 'Belum Ada Pengajuan';
    final bool isVerified = stats['is_verified'] == true;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadAll,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. TOP BAR
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0A2E26),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: const Icon(
                                  Icons.school_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SIM-Sidang',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.textDark,
                                      ),
                                    ),
                                    Text(
                                      'Home',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Stack(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Tidak ada notifikasi baru'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.notifications_none_rounded,
                                      color: AppTheme.textDark,
                                      size: 24,
                                    ),
                                  ),
                                  if (currentStep > 1)
                                    Positioned(
                                      right: 11,
                                      top: 10,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFEF4444),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => widget.onSwitchTab(3),
                                child: CircleAvatar(
                                  radius: 17,
                                  backgroundColor: AppTheme.primary900,
                                  child: Text(
                                    (user?['name'] ?? 'M').toString().substring(0, 1).toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // 2. BADGE SEMESTER (RESPONSIVE ANTI-OVERFLOW) & AKUN AKTIF
                          Row(
                            children: [
                              Flexible(
                                child: GestureDetector(
                                  onTap: () => widget.onSwitchTab(3),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primary50,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: const Color(0xFFA7F3D0)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.circle, size: 6, color: AppTheme.primary500),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            '$_semesterLabel • $_taLabel',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.primary700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.edit_outlined, size: 11, color: AppTheme.primary700),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppTheme.surface,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.verified_user_outlined, size: 12, color: AppTheme.primary700),
                                    SizedBox(width: 4),
                                    Text(
                                      'Akun Aktif',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primary700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // 3. SAPAAN PENGGUNA
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_greeting()}, ${(user?['name'] ?? 'Mahasiswa').toString().split(' ').first}',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.textDark,
                                        letterSpacing: -0.4,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'NIM: ${user?['nim_nidn'] ?? '-'} • ${user?['prodi'] ?? 'Ilmu Komputer'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0A2E26),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  (user?['name'] ?? 'M').toString().substring(0, 1).toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 4. KARTU GELAP TAHAP AKTIF MAHASISWA
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF071E1A), Color(0xFF0E332B)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF071E1A).withOpacity(0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'TAHAP AKTIF MAHASISWA',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isVerified
                                              ? AppTheme.primary500.withOpacity(0.18)
                                              : const Color(0xFFF59E0B).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.circle,
                                              size: 6,
                                              color: isVerified
                                                  ? const Color(0xFF34D399)
                                                  : const Color(0xFFFBBF24),
                                            ),
                                            const SizedBox(width: 5),
                                            Flexible(
                                              child: Text(
                                                statusLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: isVerified
                                                      ? const Color(0xFF34D399)
                                                      : const Color(0xFFFBBF24),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  stageTitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '"${topic?['title'] ?? 'Judul Tugas Akhir (Belum Diatur)'}"',
                                  style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Progres Skripsi',
                                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                    ),
                                    Text(
                                      'Tahap $currentStep dari 4',
                                      style: const TextStyle(
                                        color: Color(0xFF34D399),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(child: _StepBar(active: currentStep >= 1)),
                                    const SizedBox(width: 6),
                                    Expanded(child: _StepBar(active: currentStep >= 2)),
                                    const SizedBox(width: 6),
                                    Expanded(child: _StepBar(active: currentStep >= 3)),
                                    const SizedBox(width: 6),
                                    Expanded(child: _StepBar(active: currentStep >= 4)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    _StepLabel(label: 'Judul', isCurrent: currentStep == 1, isDone: currentStep > 1),
                                    _StepLabel(label: 'Sempro', isCurrent: currentStep == 2, isDone: currentStep > 2),
                                    _StepLabel(label: 'Sidang', isCurrent: currentStep == 3, isDone: currentStep > 3),
                                    _StepLabel(label: 'Yudisium', isCurrent: currentStep == 4, isDone: false),
                                  ],
                                ),
                                const Divider(color: Color(0xFF1E3A34), height: 24),
                                Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 15, color: Color(0xFF94A3B8)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Pembimbing 1: ${topic?['pembimbing_1'] ?? 'Belum ditentukan'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      isVerified ? Icons.verified_outlined : Icons.pending_actions_outlined,
                                      size: 15,
                                      color: isVerified ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'Status Berkas: ',
                                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                    ),
                                    Expanded(
                                      child: Text(
                                        docStatus,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isVerified ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // 5. JADWAL SIDANG TERDEKAT
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: nextSchedule == null
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: const Icon(Icons.event_busy_outlined, size: 19, color: AppTheme.textMuted),
                                          ),
                                          const SizedBox(width: 10),
                                          const Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Belum Ada Jadwal Sidang',
                                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                                                ),
                                                Text(
                                                  'Silakan ajukan berkas seminar atau sidang terlebih dahulu',
                                                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: () => widget.onSwitchTab(2),
                                        icon: const Icon(Icons.upload_file_rounded, size: 17),
                                        label: const Text('Mulai Pengajuan Sekarang', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppTheme.primary900,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: const Icon(Icons.timer_outlined, size: 19, color: AppTheme.textDark),
                                          ),
                                          const SizedBox(width: 10),
                                          const Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Jadwal Sidang Terdekat',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppTheme.textDark,
                                                  ),
                                                ),
                                                Text(
                                                  'Hitung mundur sesi ujian skripsi',
                                                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEEF2FF),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Text(
                                              'H-3',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF3730A3),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      const Row(
                                        children: [
                                          Expanded(child: _CountdownBox(value: '03', label: 'Hari')),
                                          SizedBox(width: 10),
                                          Expanded(child: _CountdownBox(value: '14', label: 'Jam')),
                                          SizedBox(width: 10),
                                          Expanded(child: _CountdownBox(value: '25', label: 'Menit')),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      Row(
                                        children: [
                                          const Icon(Icons.calendar_today_outlined, size: 14, color: AppTheme.textMuted),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '${nextSchedule['scheduled_date']} • ${nextSchedule['start_time']} - ${nextSchedule['end_time']} WIB',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.textDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.meeting_room_outlined, size: 15, color: Color(0xFF334155)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                nextSchedule['room_or_link'] ?? 'Ruang Sidang Utama',
                                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton(
                                        onPressed: () => widget.onSwitchTab(1),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFFEFF6FF),
                                          foregroundColor: const Color(0xFF0F172A),
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                        child: const Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text('Lihat Detail Sidang', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                            SizedBox(width: 6),
                                            Icon(Icons.arrow_forward_rounded, size: 16),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          const SizedBox(height: 18),

                          // 6. MENU PINTAR
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Menu Pintar',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                              ),
                              Text(
                                'Akses Cepat',
                                style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _QuickMenuCard(
                                  icon: Icons.description_outlined,
                                  label: 'Pengajuan',
                                  hasDot: currentStep == 1,
                                  onTap: () => widget.onSwitchTab(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _QuickMenuCard(
                                  icon: Icons.calendar_month_outlined,
                                  label: 'Jadwal',
                                  onTap: () => widget.onSwitchTab(1),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _QuickMenuCard(
                                  icon: Icons.cloud_upload_outlined,
                                  label: 'Upload',
                                  onTap: () => widget.onSwitchTab(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _QuickMenuCard(
                                  icon: Icons.fact_check_outlined,
                                  label: 'Nilai & Rev',
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const GradeScreen()),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // 7. AKTIVITAS & PENGUMUMAN
                          const Row(
                            children: [
                              Icon(Icons.notifications_active_outlined, size: 17, color: AppTheme.textDark),
                              SizedBox(width: 6),
                              Text(
                                'Aktivitas & Pengumuman',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const _ActivityCard(
                            icon: Icons.campaign_outlined,
                            iconBg: Color(0xFFFEF3C7),
                            iconColor: Color(0xFFD97706),
                            title: 'Biro Akademik & Kemahasiswaan',
                            time: 'Info Akademik',
                            body: 'Pastikan berkas persyaratan seminar/sidang diunggah melalui menu Pengajuan sebelum batas penutupan periode.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _StepBar extends StatelessWidget {
  final bool active;
  const _StepBar({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 5,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF34D399) : const Color(0xFF1E3A34),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _StepLabel extends StatelessWidget {
  final String label;
  final bool isCurrent;
  final bool isDone;

  const _StepLabel({
    required this.label,
    required this.isCurrent,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (isCurrent || isDone) ...[
          Icon(
            isDone ? Icons.check_circle : Icons.radio_button_checked,
            size: 11,
            color: const Color(0xFF34D399),
          ),
          const SizedBox(width: 3),
        ],
        Text(
          label,
          style: TextStyle(
            color: (isCurrent || isDone) ? Colors.white : const Color(0xFF64748B),
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _CountdownBox extends StatelessWidget {
  final String value;
  final String label;
  const _CountdownBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDark,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

class _QuickMenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool hasDot;
  final VoidCallback onTap;

  const _QuickMenuCard({
    required this.icon,
    required this.label,
    this.hasDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: AppTheme.textDark),
                ),
                if (hasDot)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.textDark),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String time;
  final String body;

  const _ActivityCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.time,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                    Text(time, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}