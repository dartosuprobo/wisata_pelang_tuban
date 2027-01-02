import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _hijau = Color(0xFF047857);
const _kuning = Color(0xFFF59E0B);

String fotoUntuk(String nama) => nama.contains('Koi') ? 'assets/hero.jpg'
    : nama.contains('Perahu') ? 'assets/perahu.jpg' : 'assets/kuliner.jpg';

bool _cocok(String kategori, String nama) => switch (kategori) {
      'Ikan' => nama.contains('Koi') || nama.contains('Ikan'),
      'Kolam' => nama.contains('Kolam'),
      'Alam' => nama.contains('Perahu') || nama.contains('Sagu'),
      'Kuliner' => nama.contains('Kuliner'),
      _ => true,
    };

void bukaDetail(BuildContext context, Map d, VoidCallback onBeli) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
    appBar: AppBar(title: Text(d['nama'].toString()),
        backgroundColor: _hijau, foregroundColor: Colors.white),
    body: ListView(children: [
      Image.asset(fotoUntuk(d['nama'].toString()), height: 260,
          width: double.infinity, fit: BoxFit.cover),
      Padding(padding: const EdgeInsets.all(20), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(d['nama'].toString(),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.star, color: _kuning, size: 18),
            const SizedBox(width: 4),
            Text(d['rating'].toString(),
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 12),
          Text((d['keterangan'] ?? '').toString(),
              style: const TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            onPressed: () { Navigator.pop(context); onBeli(); },
            icon: const Icon(Icons.confirmation_number_outlined),
            label: const Text('Beli Tiket  •  Rp5.000',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            style: FilledButton.styleFrom(backgroundColor: _hijau,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16))),
          )),
        ])),
    ]),
  )));
}

void bukaKategori(BuildContext context, String kategori, VoidCallback onBeli) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
    appBar: AppBar(
        title: Text(kategori == 'Lainnya' ? 'Semua Destinasi' : kategori),
        backgroundColor: _hijau, foregroundColor: Colors.white),
    body: FutureBuilder<List<dynamic>>(
      future: Supabase.instance.client.from('destinasi').select().order('urutan'),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: _hijau));
        }
        final daftar = (snap.data ?? [])
            .where((d) => _cocok(kategori, d['nama'].toString())).toList();
        if (daftar.isEmpty) {
          return const Center(child: Text('Belum ada destinasi di kategori ini'));
        }
        return ListView(padding: const EdgeInsets.all(16), children: [
          for (final d in daftar)
            Card(margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                leading: ClipRRect(borderRadius: BorderRadius.circular(12),
                    child: Image.asset(fotoUntuk(d['nama'].toString()),
                        width: 64, height: 64, fit: BoxFit.cover)),
                title: Text(d['nama'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text('${d['keterangan'] ?? ''}\n★ ${d['rating']}'),
                isThreeLine: true,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => bukaDetail(context, d, onBeli),
              )),
        ]);
      },
    ),
  )));
}
