import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/api_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onPeriodUpdated;
  const ProfileScreen({super.key, this.onPeriodUpdated});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;

  String _selectedSemester = 'Semester 8';
  String _selectedTa = 'TA 2026/2027';

  final List<String> _semesterOptions = [
    'Semester 1',
    'Semester 2',
    'Semester 3',
    'Semester 4',
    'Semester 5',
    'Semester 6',
    'Semester 7',
    'Semester 8',
    'Semester 9',
    'Semester 10',
    'Semester 11',
    'Semester 12',
    'Semester 13',
    'Semester 14',
  ];

  final List<String> _taOptions = [
    'TA 2024/2025',
    'TA 2025/2026',
    'TA 2026/2027',
    'TA 2027/2028',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  String get _userKey => (_user?['email'] ?? _user?['id'] ?? 'default').toString();

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.getDashboard();
      if (!mounted) return;
      if (res['success'] == true) {
        _user = res['data']?['user'];
        final period = await ApiService.getAcademicPeriod(_userKey);
        if (!mounted) return;
        setState(() {
          _selectedSemester = _semesterOptions.contains(period['semester'])
              ? period['semester']!
              : 'Semester 8';
          _selectedTa = _taOptions.contains(period['ta'])
              ? period['ta']!
              : 'TA 2026/2027';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveAcademicSettings() async {
    await ApiService.saveAcademicPeriod(_userKey, _selectedSemester, _selectedTa);
    widget.onPeriodUpdated?.call();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tersimpan: $_selectedSemester • $_selectedTa'),
        backgroundColor: AppTheme.primary700,
      ),
    );
  }

  Future<void> _handleLogout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = (_user?['name'] ?? 'Mahasiswa').toString();
    final initial = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'M';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          'Profil & Akun',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                // 1. KARTU IDENTITAS MAHASISWA
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: const Color(0xFF0A2E26),
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'NIM: ${_user?['nim_nidn'] ?? '-'}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primary700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_user?['prodi'] ?? 'Ilmu Komputer'} • ${_user?['email'] ?? '-'}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. PENGATURAN SEMESTER & TAHUN AJARAN
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.tune_rounded, size: 19, color: Color(0xFF0A2E26)),
                          SizedBox(width: 8),
                          Text(
                            'Status Semester Aktif',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Pilih semester dan tahun ajaran yang tampil di halaman Home.',
                        style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 14),

                      const Text(
                        'Semester Saat Ini',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedSemester,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppTheme.bgScaffold,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.border),
                          ),
                        ),
                        items: _semesterOptions
                            .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedSemester = val);
                        },
                      ),
                      const SizedBox(height: 12),

                      const Text(
                        'Tahun Ajaran (TA)',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedTa,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppTheme.bgScaffold,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppTheme.border),
                          ),
                        ),
                        items: _taOptions
                            .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedTa = val);
                        },
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: _saveAcademicSettings,
                          icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                          label: const Text(
                            'Simpan Perubahan',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0A2E26),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // 3. TOMBOL KELUAR AKUN
                SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: _handleLogout,
                    icon: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626), size: 18),
                    label: const Text(
                      'Keluar dari Akun',
                      style: TextStyle(
                        color: Color(0xFFDC2626),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      backgroundColor: const Color(0xFFFEF2F2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}