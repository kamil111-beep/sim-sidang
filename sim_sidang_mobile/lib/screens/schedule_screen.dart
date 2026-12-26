import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/api_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<dynamic> _schedules = [];
  bool _loading = true;
  bool _usingMockData = false;
  String _selectedFilter = 'semua';
  final _searchCtrl = TextEditingController();

  // Data jadwal simulasi (dummy) saat akun belum memiliki jadwal di database
  final List<JsonMap> _mockSchedules = [
    {
      'id': 901,
      'defense_type': 'seminar_proposal',
      'thesis_title': 'Rancang Bangun Sistem Informasi Keuangan dan Persediaan Kios (SIKIOS) Berbasis Web',
      'scheduled_date': '2026-12-04',
      'start_time': '09:00',
      'end_time': '10:30',
      'room_or_link': 'Ruang Sidang 1 • Gedung Utama Lt. 2',
      'penguji_1': 'Dr. Ahmad Fauzi, M.Kom.',
      'penguji_2': 'Siti Rahmah, S.Kom., M.Cs.',
      'status': 'terjadwal',
      'countdown_tag': 'H-5',
      'mode': 'Luring (Offline)',
    },
    {
      'id': 902,
      'defense_type': 'sidang_akhir',
      'thesis_title': 'Rancang Bangun Sistem Informasi Keuangan dan Persediaan Kios (SIKIOS) Berbasis Web',
      'scheduled_date': '2026-12-18',
      'start_time': '13:30',
      'end_time': '15:00',
      'room_or_link': 'Aula Fakultas Ilmu Komputer',
      'penguji_1': 'Prof. Dr. Ir. Hendra Gunawan, M.T.',
      'penguji_2': 'Rizki Pratama, M.Kom.',
      'status': 'menunggu',
      'countdown_tag': 'H-19',
      'mode': 'Luring (Offline)',
    },
    {
      'id': 903,
      'defense_type': 'yudisium',
      'thesis_title': 'Yudisium Sarjana Komputer Periode Ganjil TA 2026/2027',
      'scheduled_date': '2026-12-28',
      'start_time': '08:30',
      'end_time': '12:00',
      'room_or_link': 'Auditorium Universitas Bina Bangsa Getsempena',
      'penguji_1': 'Dekan Fakultas Ilmu Komputer',
      'penguji_2': 'Ketua Program Studi Ilmu Komputer',
      'status': 'menunggu',
      'countdown_tag': 'H-29',
      'mode': 'Seremonial',
    },
  ];

  final List<StringMap> _filters = [
    {'key': 'semua', 'label': 'Semua Jadwal'},
    {'key': 'seminar_proposal', 'label': 'Sempro'},
    {'key': 'sidang_akhir', 'label': 'Sidang Akhir'},
    {'key': 'yudisium', 'label': 'Yudisium'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchSchedules();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchSchedules() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.getSchedules();
      if (!mounted) return;
      final List<dynamic> apiData = (res['success'] == true && res['data'] is List)
          ? res['data']
          : [];

      setState(() {
        if (apiData.isNotEmpty) {
          _schedules = apiData;
          _usingMockData = false;
        } else {
          _schedules = _mockSchedules;
          _usingMockData = true;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _schedules = _mockSchedules;
        _usingMockData = true;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<dynamic> get _filteredSchedules {
    final query = _searchCtrl.text.trim().toLowerCase();
    return _schedules.where((item) {
      final type = (item['defense_type'] ?? '').toString();
      final matchesFilter = _selectedFilter == 'semua' || type == _selectedFilter;
      final title = (item['thesis_title'] ?? '').toString().toLowerCase();
      final room = (item['room_or_link'] ?? '').toString().toLowerCase();
      final p1 = (item['penguji_1'] ?? '').toString().toLowerCase();
      final matchesQuery = query.isEmpty ||
          title.contains(query) ||
          room.contains(query) ||
          p1.contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  String _formatType(String raw) {
    switch (raw) {
      case 'seminar_proposal':
        return 'Seminar Proposal';
      case 'sidang_akhir':
        return 'Sidang Skripsi Utama';
      case 'yudisium':
        return 'Yudisium Kelulusan';
      default:
        return raw.replaceAll('_', ' ').toUpperCase();
    }
  }

  void _showScheduleDetail(dynamic item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.primary50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _formatType((item['defense_type'] ?? '').toString()),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary700,
                      ),
                    ),
                  ),
                  StatusBadge(status: item['status'] ?? 'terjadwal'),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item['thesis_title'] ?? '-',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              _DetailRow(
                icon: Icons.calendar_today_rounded,
                label: 'Tanggal & Waktu',
                value: '${item['scheduled_date']} • ${item['start_time']} - ${item['end_time']} WIB',
              ),
              const SizedBox(height: 10),
              _DetailRow(
                icon: Icons.meeting_room_rounded,
                label: 'Lokasi / Ruangan',
                value: item['room_or_link'] ?? '-',
              ),
              const SizedBox(height: 10),
              _DetailRow(
                icon: Icons.person_outline_rounded,
                label: 'Ketua Penguji / Penguji 1',
                value: item['penguji_1'] ?? '-',
              ),
              const SizedBox(height: 10),
              _DetailRow(
                icon: Icons.people_outline_rounded,
                label: 'Anggota Penguji / Penguji 2',
                value: item['penguji_2'] ?? '-',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A2E26),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Tutup Detail Jadwal',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final featured = _schedules.isNotEmpty ? _schedules.first : null;
    final list = _filteredSchedules;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _fetchSchedules,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
                  children: [
                    // 1. HEADER BERSIH ALA MODERN DISCOVERY UI
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jadwal Sidang',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDark,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Pantau sesi seminar, sidang & penguji',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                        if (_usingMockData)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFFDE68A)),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.auto_awesome, size: 12, color: Color(0xFFB45309)),
                                SizedBox(width: 4),
                                Text(
                                  'Mode Preview',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 2. SEARCH BAR KAPSUL (GAYA JOBFINDER)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Cari nama dosen penguji atau ruangan...',
                          hintStyle: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppTheme.textMuted),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. FEATURED HERO CARD (JADWAL TERDEKAT)
                    if (featured != null) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Jadwal Terdekat',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            featured['countdown_tag'] ?? 'Segera',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => _showScheduleDetail(featured),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0A2E26), Color(0xFF134E4A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0A2E26).withOpacity(0.24),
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
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.14),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: const Icon(
                                      Icons.event_available_rounded,
                                      color: Color(0xFF34D399),
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _formatType((featured['defense_type'] ?? '').toString()),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          featured['room_or_link'] ?? '-',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFFCBD5E1),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF34D399).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      featured['countdown_tag'] ?? 'AKTIF',
                                      style: const TextStyle(
                                        color: Color(0xFF34D399),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                featured['thesis_title'] ?? '-',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _DarkPillTag(
                                    icon: Icons.calendar_month_rounded,
                                    text: featured['scheduled_date'] ?? '-',
                                  ),
                                  _DarkPillTag(
                                    icon: Icons.schedule_rounded,
                                    text: '${featured['start_time']} - ${featured['end_time']} WIB',
                                  ),
                                  _DarkPillTag(
                                    icon: Icons.location_on_outlined,
                                    text: featured['mode'] ?? 'Luring',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Penguji 1: ${featured['penguji_1'] ?? '-'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF94A3B8),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  const Row(
                                    children: [
                                      Text(
                                        'Detail',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(Icons.arrow_forward_rounded, size: 15, color: Colors.white),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],

                    // 4. CATEGORY FILTER PILLS HORIZONTAL
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final f = _filters[idx];
                          final active = f['key'] == _selectedFilter;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedFilter = f['key']!),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active ? const Color(0xFF0F172A) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: active ? const Color(0xFF0F172A) : AppTheme.border,
                                ),
                              ),
                              child: Text(
                                f['label']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: active ? Colors.white : AppTheme.textDark,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 5. DAFTAR KARTU JADWAL (CLEAN CARD LIST DENGAN BADGE TAGS)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Daftar Agenda Akademik',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '${list.length} Agenda',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (list.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Center(
                          child: Text(
                            'Tidak ada jadwal yang cocok dengan filter pencarian.',
                            style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                          ),
                        ),
                      )
                    else
                      ...list.map(
                        (item) => GestureDetector(
                          onTap: () => _showScheduleDetail(item),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.school_outlined,
                                        color: Color(0xFF0A2E26),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _formatType((item['defense_type'] ?? '').toString()),
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item['room_or_link'] ?? '-',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusBadge(status: item['status'] ?? 'terjadwal'),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  item['thesis_title'] ?? '-',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textDark,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    _LightPillTag(text: item['scheduled_date'] ?? '-'),
                                    _LightPillTag(
                                      text: '${item['start_time']} - ${item['end_time']} WIB',
                                    ),
                                    _LightPillTag(text: item['mode'] ?? 'Luring'),
                                  ],
                                ),
                                const Divider(height: 22, color: AppTheme.border),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Penguji: ${item['penguji_1'] ?? '-'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ),
                                    const Text(
                                      'Lihat Penguji →',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primary700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _DarkPillTag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _DarkPillTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF34D399)),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LightPillTag extends StatelessWidget {
  final String text;
  const _LightPillTag({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Color(0xFF334155),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF0A2E26)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}