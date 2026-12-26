import 'package:flutter/material.dart';
import '../core/api_service.dart';

class BimbinganScreen extends StatefulWidget {
  final bool isDosen;
  const BimbinganScreen({super.key, required this.isDosen});

  @override
  State<BimbinganScreen> createState() => _BimbinganScreenState();
}

class _BimbinganScreenState extends State<BimbinganScreen> {
  List permintaan = [], pengajuan = [], dosen = [];
  String info = 'Memuat...';

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    try {
      final b = await ApiService.call('bimbingan');
      final d = widget.isDosen ? null : await ApiService.call('dosen');
      if (!mounted) return;
      setState(() {
        info = b['success'] == true ? '' : '${b['message']}';
        permintaan = b['data']?['permintaan'] ?? [];
        pengajuan = b['data']?['pengajuan'] ?? [];
        dosen = d?['data'] ?? [];
      });
    } catch (e) {
      if (mounted) setState(() => info = 'Gagal memuat: $e');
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

  Future<void> nilai(Map p) async {
    final catatan = TextEditingController(), angka = TextEditingController();
    final keputusan = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${p['mahasiswa']}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: catatan, decoration: const InputDecoration(labelText: 'Catatan')),
          TextField(controller: angka, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nilai (opsional)')),
        ]),
        actions: [
          for (final k in const {'ditolak': 'Tolak', 'revisi': 'Revisi', 'disetujui': 'Setujui'}.entries)
            TextButton(onPressed: () => Navigator.pop(ctx, k.key), child: Text(k.value)),
        ],
      ),
    );
    if (keputusan == null) return;
    await kirim('bimbingan/review', {
      'submission_id': p['id'],
      'keputusan': keputusan,
      'catatan': catatan.text,
      if (angka.text.trim().isNotEmpty) 'nilai': angka.text.trim().replaceAll(',', '.'),
    });
  }

  Widget judul(String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      );

  @override
  Widget build(BuildContext context) {
    final host = ApiService.baseUrl.replaceAll('/api/v1', '');
    return Scaffold(
      appBar: AppBar(title: const Text('Bimbingan'), actions: [
        IconButton(onPressed: muat, icon: const Icon(Icons.refresh)),
      ]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (info.isNotEmpty) Text(info),
            if (!widget.isDosen) ...[
              judul('Pilih Dosen Pembimbing'),
              for (final d in dosen)
                Card(child: ListTile(
                  title: Text('${d['name']}'),
                  subtitle: Text('${d['nim_nidn']}'),
                  trailing: TextButton(
                    onPressed: () => kirim('pembimbing', {'dosen_id': d['id']}),
                    child: const Text('Pilih'),
                  ),
                )),
            ],
            judul('Permintaan Pembimbing'),
            for (final r in permintaan)
              Card(child: ListTile(
                title: Text('${widget.isDosen ? r['mahasiswa'] : r['dosen']}'),
                subtitle: Text('${r['status']}'),
                trailing: widget.isDosen && r['status'] == 'menunggu'
                    ? Row(mainAxisSize: MainAxisSize.min, children: [
                        for (final k in ['diterima', 'ditolak'])
                          IconButton(
                            tooltip: k,
                            icon: Icon(k == 'diterima' ? Icons.check : Icons.close),
                            onPressed: () => kirim('bimbingan/pembimbing', {'request_id': r['id'], 'keputusan': k}),
                          ),
                      ])
                    : null,
              )),
            judul('Progres Pengajuan'),
            for (final p in pengajuan)
              Card(child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${p['mahasiswa']} • ${'${p['defense_type']}'.replaceAll('_', ' ')}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${p['title']}'),
                  Text('Status: ${p['keputusan']}${p['nilai'] == null ? '' : ' • Nilai ${p['nilai']}'}'),
                  if ('${p['catatan'] ?? ''}'.isNotEmpty) Text('Catatan: ${p['catatan']}'),
                  SelectableText('$host/${p['document_url']}', style: const TextStyle(fontSize: 11)),
                  if (widget.isDosen)
                    FilledButton(onPressed: () => nilai(p as Map), child: const Text('Periksa')),
                ]),
              )),
          ]),
        ),
      ),
    );
  }
}
