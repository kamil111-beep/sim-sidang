import 'package:flutter/material.dart';
import '../core/api_service.dart';
import '../core/app_theme.dart';

class DosenScreen extends StatefulWidget {
  const DosenScreen({super.key});

  @override
  State<DosenScreen> createState() => _DosenScreenState();
}

class _DosenScreenState extends State<DosenScreen> {
  List permintaan = [], pengajuan = [];
  String nama = '', info = '';
  bool memuat = true;

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    try {
      final d = await ApiService.getDashboard();
      final b = await ApiService.call('bimbingan');
      if (!mounted) return;
      setState(() {
        nama = '${d['data']?['user']?['name'] ?? 'Dosen'}';
        info = b['success'] == true ? '' : '${b['message']}';
        permintaan = b['data']?['permintaan'] ?? [];
        pengajuan = b['data']?['pengajuan'] ?? [];
        memuat = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          info = 'Gagal memuat: $e';
          memuat = false;
        });
      }
    }
  }

  Future<void> kirim(String path, Map<String, dynamic> data) async {
    String pesan;
    try {
      pesan = '${(await ApiService.call(path, data))['message']}';
    } catch (e) {
      pesan = 'Gagal: $e';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
    await muat();
  }

  Future<void> periksa(Map p) async {
    final catatan = TextEditingController(), nilai = TextEditingController();
    final k = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Periksa: ${p['mahasiswa']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(controller: catatan, maxLines: 3, decoration: const InputDecoration(labelText: 'Catatan untuk mahasiswa')),
          TextField(controller: nilai, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nilai 0-100 (opsional)')),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'disetujui'), child: const Text('Setujui')),
          OutlinedButton(onPressed: () => Navigator.pop(ctx, 'revisi'), child: const Text('Minta Revisi')),
          TextButton(onPressed: () => Navigator.pop(ctx, 'ditolak'), child: const Text('Tolak', style: TextStyle(color: Colors.red))),
        ]),
      ),
    );
    if (k == null) return;
    await kirim('bimbingan/review', {
      'submission_id': p['id'],
      'keputusan': k,
      'catatan': catatan.text,
      if (nilai.text.trim().isNotEmpty) 'nilai': nilai.text.trim().replaceAll(',', '.'),
    });
  }

  Widget kartu(Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: child,
      );

  Widget angka(String label, int n) => Expanded(
        child: Column(children: [
          Text('$n', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: AppTheme.primary50, fontSize: 12)),
        ]),
      );

  Widget daftar(List<Widget> isi) => RefreshIndicator(
        onRefresh: muat,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: isi.isEmpty
              ? [const Padding(padding: EdgeInsets.all(32), child: Text('Belum ada data.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMuted)))]
              : isi,
        ),
      );

  Widget berkas(Map p) {
    final host = ApiService.baseUrl.replaceAll('/api/v1', '');
    return kartu(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text('${p['mahasiswa']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
        StatusBadge(status: '${p['keputusan']}'),
      ]),
      Text('${p['defense_type']}'.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(color: AppTheme.primary700, fontSize: 11, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text('${p['title']}'),
      if (p['nilai'] != null) Text('Nilai: ${p['nilai']}'),
      if ('${p['catatan'] ?? ''}'.isNotEmpty) Text('Catatan: ${p['catatan']}', style: const TextStyle(color: AppTheme.textMuted)),
      const SizedBox(height: 8),
      SelectableText('$host/${p['document_url']}', style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => periksa(p), icon: const Icon(Icons.rate_review_outlined), label: const Text('Periksa'))),
    ]));
  }

  Widget mahasiswa(Map r) => kartu(Column(children: [
        Row(children: [
          const CircleAvatar(backgroundColor: AppTheme.primary50, child: Icon(Icons.person, color: AppTheme.primary700)),
          const SizedBox(width: 12),
          Expanded(child: Text('${r['mahasiswa']}', style: const TextStyle(fontWeight: FontWeight.bold))),
          StatusBadge(status: '${r['status']}'),
        ]),
        if (r['status'] == 'menunggu')
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: () => kirim('bimbingan/pembimbing', {'request_id': r['id'], 'keputusan': 'ditolak'}), child: const Text('Tolak')),
            FilledButton(onPressed: () => kirim('bimbingan/pembimbing', {'request_id': r['id'], 'keputusan': 'diterima'}), child: const Text('Terima')),
          ]),
      ]));

  @override
  Widget build(BuildContext context) {
    final menunggu = pengajuan.where((p) => p['keputusan'] == 'menunggu').toList();
    final diperiksa = pengajuan.where((p) => p['keputusan'] != 'menunggu').toList();
    final baru = permintaan.where((r) => r['status'] == 'menunggu').length;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: memuat
                ? const Center(child: CircularProgressIndicator())
                : DefaultTabController(
                    length: 3,
                    child: Column(children: [
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppTheme.primary900, AppTheme.primary700]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(children: [
                          Row(children: [
                            Expanded(child: Text('Selamat datang,\n$nama', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
                            IconButton(onPressed: muat, icon: const Icon(Icons.refresh, color: Colors.white)),
                          ]),
                          const SizedBox(height: 16),
                          Row(children: [angka('Perlu diperiksa', menunggu.length), angka('Sudah diperiksa', diperiksa.length), angka('Permintaan baru', baru)]),
                        ]),
                      ),
                      if (info.isNotEmpty) Text(info, style: const TextStyle(color: Colors.red)),
                      const TabBar(tabs: [Tab(text: 'Menunggu'), Tab(text: 'Riwayat'), Tab(text: 'Mahasiswa')]),
                      Expanded(
                        child: TabBarView(children: [
                          daftar([for (final p in menunggu) berkas(p)]),
                          daftar([for (final p in diperiksa) berkas(p)]),
                          daftar([for (final r in permintaan) mahasiswa(r)]),
                        ]),
                      ),
                    ]),
                  ),
          ),
        ),
      ),
    );
  }
}
