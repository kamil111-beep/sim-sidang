import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/api_service.dart';

class SubmissionScreen extends StatefulWidget {
  const SubmissionScreen({super.key});

  @override
  State<SubmissionScreen> createState() => _SubmissionScreenState();
}

class _SubmissionScreenState extends State<SubmissionScreen> {
  List<dynamic> _items = [];
  bool _loading = true;
  bool _submitting = false;
  int _activeIndex = 0;

  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  PlatformFile? _pickedFile;

  // Berkas & Checkbox Persyaratan Khusus Tahap 2 (Seminar Proposal)
  PlatformFile? _accPembimbingFile;
  PlatformFile? _logbookFile;
  PlatformFile? _transkripFile;
  bool _checkSks = false;
  bool _checkTurnitin = false;

  final List<JsonMap> _stages = [
    {
      'key': 'pengajuan_judul',
      'step': 'TAHAP 1 DARI 4',
      'title': 'Pengajuan\nJudul Skripsi',
      'shortTitle': 'Pengajuan Judul',
      'subtitle': 'Usulan topik penelitian & pembimbing',
      'fileHint': 'Unggah Outline / Sinopsis Judul (PDF)',
      'noteHint': 'Tuliskan bidang minat atau usulan dosen pembimbing...',
      'icon': Icons.lightbulb_rounded,
      'color': const Color(0xFF0A2E26),
      'accent': const Color(0xFF34D399),
    },
    {
      'key': 'seminar_proposal',
      'step': 'TAHAP 2 DARI 4',
      'title': 'Pendaftaran\nSeminar Proposal',
      'shortTitle': 'Daftar Sempro',
      'subtitle': 'Lengkapi 5 syarat wajib naik Sempro',
      'fileHint': 'Unggah Draft Naskah Proposal Bab 1–3 (PDF)',
      'noteHint': 'Catatan tambahan kesiapan seminar proposal...',
      'icon': Icons.co_present_rounded,
      'color': const Color(0xFF1E3A8A),
      'accent': const Color(0xFF93C5FD),
    },
    {
      'key': 'sidang_akhir',
      'step': 'TAHAP 3 DARI 4',
      'title': 'Sidang Akhir\nTugas Akhir',
      'shortTitle': 'Daftar Sidang',
      'subtitle': 'Ujian komprehensif naskah Bab 1–5',
      'fileHint': 'Unggah Naskah Skripsi Lengkap Bab 1–5 (PDF)',
      'noteHint': 'Catatan kelengkapan berkas sidang akhir...',
      'icon': Icons.school_rounded,
      'color': const Color(0xFF312E81),
      'accent': const Color(0xFFA5B4FC),
    },
    {
      'key': 'yudisium',
      'step': 'TAHAP 4 DARI 4',
      'title': 'Pendaftaran\nYudisium Akhir',
      'shortTitle': 'Daftar Yudisium',
      'subtitle': 'Validasi kelulusan & bebas pustaka',
      'fileHint': 'Unggah Lembar Pengesahan & Bebas Pustaka (PDF)',
      'noteHint': 'Nomor surat bebas pustaka / bukti revisi selesai...',
      'icon': Icons.workspace_premium_rounded,
      'color': const Color(0xFF7F1D1D),
      'accent': const Color(0xFFFCA5A5),
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchSubmissions();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  JsonMap get _currentStage => _stages[_activeIndex];
  String get _selectedType => _currentStage['key'] as String;

  int get _semproCompletedCount {
    int count = 0;
    if (_accPembimbingFile != null) count++;
    if (_logbookFile != null) count++;
    if (_transkripFile != null) count++;
    if (_checkSks) count++;
    if (_checkTurnitin) count++;
    return count;
  }

  Future<void> _fetchSubmissions() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.getSubmissions();
      if (mounted && res['success'] == true) {
        setState(() => _items = res['data'] ?? []);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickPdfFor(Function(PlatformFile) onSelected) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (files.isNotEmpty) {
      setState(() => onSelected(files.first));
    }
  }

  Future<void> _submitForm() async {
    if (_selectedType == 'pengajuan_judul' && _titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul tugas akhir wajib diisi pada tahap Pengajuan Judul.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedType == 'seminar_proposal' && _semproCompletedCount < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lengkapi seluruh 5 persyaratan Sempro terlebih dahulu ($_semproCompletedCount/5 terpenuhi).'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      Uint8List? mainBytes;
      if (_pickedFile != null) {
        mainBytes = await _pickedFile!.readAsBytes();
      }

      final Map<String, Uint8List> extraBytes = {};
      final StringMap extraNames = {};
      String? checklistSummary;

      if (_selectedType == 'seminar_proposal') {
        if (_accPembimbingFile != null) {
          extraBytes['file_acc_pembimbing'] = await _accPembimbingFile!.readAsBytes();
          extraNames['file_acc_pembimbing'] = _accPembimbingFile!.name;
        }
        if (_logbookFile != null) {
          extraBytes['file_logbook'] = await _logbookFile!.readAsBytes();
          extraNames['file_logbook'] = _logbookFile!.name;
        }
        if (_transkripFile != null) {
          extraBytes['file_transkrip'] = await _transkripFile!.readAsBytes();
          extraNames['file_transkrip'] = _transkripFile!.name;
        }
        checklistSummary = 'Syarat Sempro Lengkap (5/5: ACC Pembimbing, Log Book >= 8x, Transkrip >= 110 SKS, Turnitin < 25%)';
      }

      final res = await ApiService.createSubmission(
        defenseType: _selectedType,
        thesisTitle: _selectedType == 'pengajuan_judul' ? _titleCtrl.text.trim() : null,
        checklistSummary: checklistSummary,
        notes: _notesCtrl.text.trim(),
        filePath: kIsWeb ? null : _pickedFile?.path,
        fileBytes: mainBytes,
        fileName: _pickedFile?.name,
        extraFileBytes: extraBytes.isEmpty ? null : extraBytes,
        extraFileNames: extraNames.isEmpty ? null : extraNames,
      );

      if (!mounted) return;
      if (res['success'] == true) {
        _titleCtrl.clear();
        _notesCtrl.clear();
        setState(() {
          _pickedFile = null;
          _accPembimbingFile = null;
          _logbookFile = null;
          _transkripFile = null;
          _checkSks = false;
          _checkTurnitin = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Pengajuan berhasil dikirim!'),
            backgroundColor: AppTheme.primary700,
          ),
        );
        _fetchSubmissions();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Gagal mengirim pengajuan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _nextStage() {
    setState(() {
      _activeIndex = (_activeIndex + 1) % _stages.length;
      _pickedFile = null;
    });
  }

  void _prevStage() {
    setState(() {
      _activeIndex = (_activeIndex - 1 + _stages.length) % _stages.length;
      _pickedFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stage = _currentStage;
    final prevStage = _stages[(_activeIndex - 1 + _stages.length) % _stages.length];
    final nextStage = _stages[(_activeIndex + 1) % _stages.length];
    final farNextStage = _stages[(_activeIndex + 2) % _stages.length];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text(
          'Alur Pengajuan Akademik',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSubmissions,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pilih Tahapan Pengajuan',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                Text(
                  'Geser kartu / klik panah',
                  style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 1. STACKED CARD CAROUSEL
            GestureDetector(
              onHorizontalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < -150) {
                  _nextStage();
                } else if ((details.primaryVelocity ?? 0) > 150) {
                  _prevStage();
                }
              },
              child: SizedBox(
                height: 228,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 24,
                              height: 164,
                              decoration: BoxDecoration(
                                color: (farNextStage['color'] as Color).withOpacity(0.55),
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            Container(
                              width: 24,
                              height: 164,
                              decoration: BoxDecoration(
                                color: (farNextStage['color'] as Color).withOpacity(0.55),
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      right: 10,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: _prevStage,
                            child: Container(
                              width: 34,
                              height: 192,
                              decoration: BoxDecoration(
                                color: (prevStage['color'] as Color).withOpacity(0.85),
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _nextStage,
                            child: Container(
                              width: 34,
                              height: 192,
                              decoration: BoxDecoration(
                                color: (nextStage['color'] as Color).withOpacity(0.85),
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: Container(
                          key: ValueKey<int>(_activeIndex),
                          width: double.infinity,
                          height: 224,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: stage['color'] as Color,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: (stage['color'] as Color).withOpacity(0.32),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -10,
                                top: 8,
                                child: Icon(
                                  stage['icon'] as IconData,
                                  size: 132,
                                  color: Colors.white.withOpacity(0.14),
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      stage['step'] as String,
                                      style: TextStyle(
                                        color: stage['accent'] as Color,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    stage['title'] as String,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    stage['subtitle'] as String,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.78),
                                      fontSize: 11,
                                    ),
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Container(
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF3F4F6),
                                            borderRadius: BorderRadius.circular(24),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            'Isi ${stage['shortTitle']}',
                                            style: const TextStyle(
                                              color: Color(0xFF0F172A),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      InkWell(
                                        onTap: _nextStage,
                                        borderRadius: BorderRadius.circular(22),
                                        child: Container(
                                          width: 44,
                                          height: 44,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFF3F4F6),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.arrow_forward_rounded,
                                            color: Color(0xFF0F172A),
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ],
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

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_stages.length, (index) {
                final selected = index == _activeIndex;
                return GestureDetector(
                  onTap: () => setState(() {
                    _activeIndex = index;
                    _pickedFile = null;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: selected ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: selected ? (stage['color'] as Color) : const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),

            // 2. PANEL KHUSUS PERSYARATAN NAIK SEMINAR PROPOSAL (TAHAP 2)
            if (_selectedType == 'seminar_proposal') ...[
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.fact_check_rounded, color: Color(0xFF0F172A), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Syarat Wajib Naik Sempro',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _semproCompletedCount == 5
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$_semproCompletedCount / 5 Syarat',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: _semproCompletedCount == 5
                                  ? Colors.white
                                  : AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Lengkapi berkas dan konfirmasi syarat di bawah ini.',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 14),

                    _RequirementUploadTile(
                      number: '1',
                      title: 'Lembar Persetujuan (ACC) Pembimbing 1 & 2',
                      subtitle: 'Scan tanda tangan persetujuan maju Sempro (PDF)',
                      fileName: _accPembimbingFile?.name,
                      onTap: () => _pickPdfFor((f) => _accPembimbingFile = f),
                    ),
                    const SizedBox(height: 10),

                    _RequirementUploadTile(
                      number: '2',
                      title: 'Kartu Bimbingan / Log Book Skripsi',
                      subtitle: 'Bukti bimbingan minimal 8 kali pertemuan (PDF)',
                      fileName: _logbookFile?.name,
                      onTap: () => _pickPdfFor((f) => _logbookFile = f),
                    ),
                    const SizedBox(height: 10),

                    _RequirementUploadTile(
                      number: '3',
                      title: 'Transkrip Nilai Sementara',
                      subtitle: 'Telah menempuh minimal 110 SKS dengan IPK ≥ 2.75 (PDF)',
                      fileName: _transkripFile?.name,
                      onTap: () => _pickPdfFor((f) => _transkripFile = f),
                    ),
                    const Divider(height: 24, color: AppTheme.border),

                    // CHECKLIST GAYA LINGKARAN HITAM MINIMALIS (SEPERTI REFERENSI)
                    _CleanCircleCheckItem(
                      checked: _checkSks,
                      label: 'Lulus Metodologi Penelitian & Minimal 110 SKS',
                      onTap: () => setState(() => _checkSks = !_checkSks),
                    ),
                    const SizedBox(height: 12),
                    _CleanCircleCheckItem(
                      checked: _checkTurnitin,
                      label: 'Bebas Plagiarisme (Indeks Turnitin < 25%)',
                      onTap: () => setState(() => _checkTurnitin = !_checkTurnitin),
                    ),
                  ],
                ),
              ),
            ],

            // 3. FORMULIR PENGAJUAN UTAMA
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.primary50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          stage['step'] as String,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Formulir ${stage['shortTitle']}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (_selectedType == 'pengajuan_judul') ...[
                    const Text(
                      'Usulan Judul Tugas Akhir',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _titleCtrl,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Masukkan judul lengkap penelitian/skripsi Anda...',
                        filled: true,
                        fillColor: AppTheme.bgScaffold,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppTheme.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppTheme.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  const Text(
                    'Berkas Naskah Utama (PDF)',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: () => _pickPdfFor((f) => _pickedFile = f),
                    icon: const Icon(Icons.upload_file_rounded, color: AppTheme.primary700),
                    label: Text(
                      _pickedFile != null ? _pickedFile!.name : (stage['fileHint'] as String),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                      side: const BorderSide(color: AppTheme.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  const Text(
                    'Keterangan / Catatan',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: stage['noteHint'] as String,
                      filled: true,
                      fillColor: AppTheme.bgScaffold,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppTheme.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppTheme.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        _submitting ? 'Mengirim...' : 'Kirim ${stage['shortTitle']}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. RIWAYAT PENGAJUAN
            const Text(
              'Riwayat Pengajuan Saya',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 10),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_items.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: const Center(
                  child: Text(
                    'Belum ada riwayat pengajuan. Mulai dari Tahap 1 (Pengajuan Judul).',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ),
              )
            else
              ..._items.map(
                (item) => Container(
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
                          Text(
                            (item['defense_type'] ?? '')
                                .toString()
                                .replaceAll('_', ' ')
                                .toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: AppTheme.primary900,
                            ),
                          ),
                          StatusBadge(status: item['status'] ?? 'menunggu'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item['notes'] ?? '-',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textDark, height: 1.4),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Berkas Utama: ${item['document_url'] ?? '-'}',
                        style: const TextStyle(fontSize: 11, color: AppTheme.primary700, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CleanCircleCheckItem extends StatelessWidget {
  final bool checked;
  final String label;
  final VoidCallback onTap;

  const _CleanCircleCheckItem({
    required this.checked,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: checked ? const Color(0xFF0A0A0A) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: checked ? const Color(0xFF0A0A0A) : const Color(0xFFCBD5E1),
                  width: 1.6,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: checked ? FontWeight.w600 : FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequirementUploadTile extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final String? fileName;
  final VoidCallback onTap;

  const _RequirementUploadTile({
    required this.number,
    required this.title,
    required this.subtitle,
    this.fileName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final uploaded = fileName != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: uploaded ? AppTheme.primary50 : AppTheme.bgScaffold,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: uploaded ? AppTheme.primary500 : AppTheme.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: uploaded ? const Color(0xFF0A0A0A) : const Color(0xFFE2E8F0),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: uploaded
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : Text(
                      number,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    uploaded ? fileName! : subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: uploaded ? AppTheme.primary700 : AppTheme.textMuted,
                      fontWeight: uploaded ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              uploaded ? Icons.change_circle_outlined : Icons.upload_file_rounded,
              size: 20,
              color: uploaded ? const Color(0xFF0A0A0A) : AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}