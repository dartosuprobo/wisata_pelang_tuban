import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
const _hijau = Color(0xFF047857);
class KelolaKontenPage extends StatefulWidget {
  const KelolaKontenPage({super.key});
  @override State<KelolaKontenPage> createState() => _S();
}
class _S extends State<KelolaKontenPage> {
  List<Map<String, dynamic>> destinasi = [], video = [];
  bool memuat = true;
  @override void initState() { super.initState(); _muat(); }
  Future<void> _muat() async {
    final db = Supabase.instance.client;
    final d = await db.from('destinasi').select().order('urutan');
    final v = await db.from('video').select().order('urutan');
    if (mounted) setState(() {
      destinasi = List<Map<String, dynamic>>.from(d);
      video = List<Map<String, dynamic>>.from(v);
      memuat = false;
    });
  }
  Future<void> _hapus(String tabel, dynamic id) async {
    final ok = await showDialog<bool>(context: context, builder: (_) =>
      AlertDialog(title: const Text('Hapus data ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ]));
    if (ok == true) {
      await Supabase.instance.client.from(tabel).delete().eq('id', id);
      _muat();
    }
  }
  Future<void> _form(String tabel, List<List<String>> kolom,
      [Map<String, dynamic>? awal]) async {
    final ctrl = <String, TextEditingController>{for (final k in kolom)
      k[0]: TextEditingController(text: awal?[k[0]]?.toString() ?? '')};
    final ok = await showDialog<bool>(context: context, builder: (_) =>
      AlertDialog(
        title: Text(awal == null ? 'Tambah' : 'Ubah'),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            for (final k in kolom) Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(controller: ctrl[k[0]],
                maxLines: k[0] == 'keterangan' ? 3 : 1,
                keyboardType: (k[0] == 'rating' || k[0] == 'urutan')
                    ? TextInputType.number : TextInputType.text,
                decoration: InputDecoration(labelText: k[1],
                    border: const OutlineInputBorder()))),
          ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Simpan')),
        ]));
    if (ok != true) return;
    final data = <String, dynamic>{};
    for (final k in kolom) {
      final v = ctrl[k[0]]!.text.trim();
      data[k[0]] = k[0] == 'rating' ? double.tryParse(v) ?? 0
          : k[0] == 'urutan' ? int.tryParse(v) ?? 0 : v;
    }
    final db = Supabase.instance.client;
    try {
      if (awal == null) {
        await db.from(tabel).insert(data);
      } else {
        await db.from(tabel).update(data).eq('id', awal['id']);
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tersimpan')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e'),
              duration: const Duration(seconds: 8)));
    }
    _muat();
  }
