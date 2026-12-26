import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/api_service.dart';

class GradeScreen extends StatefulWidget {
  const GradeScreen({super.key});

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _GradeScreenState extends State<GradeScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  Future<void> _loadGrades() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.getGradesAndRevisions();
      if (mounted && res['success'] == true) {
        setState(() => _data = res['data']);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final assessments = (_data?['assessments'] as List?) ?? [];
    final revisions = (_data?['revisions'] as List?) ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Nilai & Revisi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Kartu Ringkasan Skor Akhir
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primary900,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nilai Rata-Rata Sidang', style: TextStyle(color: Color(0xFFA7F3D0), fontSize: 12)),
                          const SizedBox(height: 6),
                          Text(
                            '${_data?['average_score'] ?? 0}',
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                        alignment: Alignment.center,
                        child: Text(
                          '${_data?['grade_letter'] ?? '-'}',
                          style: const TextStyle(color: AppTheme.primary900, fontSize: 28, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                const Text('Rincian Penilaian Dosen', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 10),
                ...assessments.map((a) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a['evaluator_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                Text(
                                  (a['evaluator_role'] ?? '').toString().replaceAll('_', ' ').toUpperCase(),
                                  style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${a['final_score']}',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.primary700),
                          ),
                        ],
                      ),
                    )),

                const SizedBox(height: 16),
                const Text('Daftar Catatan Revisi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 10),
                ...revisions.map((r) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(r['examiner_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                              StatusBadge(status: r['status'] ?? 'perlu_revisi'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(r['revision_note'] ?? '', style: const TextStyle(fontSize: 13, height: 1.4)),
                        ],
                      ),
                    )),
              ],
            ),
    );
  }
}