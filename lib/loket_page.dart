import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _hijau = Color(0xFF047857);
const _kuning = Color(0xFFF59E0B);

class LoketPage extends StatefulWidget {
  const LoketPage({super.key});
  @override
  State<LoketPage> createState() => _LoketPageState();
}

class _LoketPageState extends State<LoketPage> {
  static const harga = 5000;
  int jumlah = 1;
  int uang = 0;
  bool memproses = false;
  String? kodeTerakhir;
  int jumlahTerakhir = 0;
  int transaksiHariIni = 0;
  int omzetHariIni = 0;
  final namaCtrl = TextEditingController();

  int get total => harga * jumlah;
  int get kembalian => uang - total;
  String rupiah(int n) =>
      'Rp${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';
  String get hariIni => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() { super.initState(); _muatRingkasan(); }

  Future<void> _muatRingkasan() async {
    final db = Supabase.instance.client;
    final rows = await db.from('pemesanan').select('total')
        .eq('sumber', 'loket')
        .eq('petugas_id', db.auth.currentUser!.id)
        .eq('tanggal_kunjungan', hariIni);
    setState(() {
      transaksiHariIni = rows.length;
      omzetHariIni = rows.fold(0, (a, r) => a + (r['total'] as num).toInt());
    });
  }

  Future<void> _jual() async {
    setState(() => memproses = true);
    final db = Supabase.instance.client;
    final kode = 'WP-${100000 + Random().nextInt(900000)}';
    try {
      await db.from('pemesanan').insert({
        'kode': kode,
        'nama_pemesan': namaCtrl.text.trim().isEmpty ? 'Pengunjung Loket' : namaCtrl.text.trim(),
        'no_wa': '',
        'tanggal_kunjungan': hariIni,
        'jumlah': jumlah,
        'total': total,
        'status': 'aktif',
        'sumber': 'loket',
        'petugas_id': db.auth.currentUser!.id,
      });
      setState(() { kodeTerakhir = kode; jumlahTerakhir = jumlah; });
      _muatRingkasan();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menjual: $e')));
    } finally {
      if (mounted) setState(() => memproses = false);
    }
  }

  void _transaksiBaru() => setState(() {
        kodeTerakhir = null; jumlah = 1; uang = 0; namaCtrl.clear();
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loket Tiket'),
          backgroundColor: _hijau, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(18)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _angka('$transaksiHariIni', 'Transaksi hari ini'),
            _angka(rupiah(omzetHariIni), 'Omzet saya'),
          ]),
        ),
        const SizedBox(height: 20),
        if (kodeTerakhir != null) ...[
          const Icon(Icons.check_circle, color: _hijau, size: 44),
          const SizedBox(height: 8),
          Text('Terjual $jumlahTerakhir tiket',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const Text('Pengunjung boleh foto QR ini untuk pintu masuk',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 14),
          Center(child: QrImageView(
              data: 'WISATA-PELANG|$kodeTerakhir|$hariIni|$jumlahTerakhir',
              size: 210)),
          Text(kodeTerakhir!, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _transaksiBaru,
            style: FilledButton.styleFrom(backgroundColor: _hijau,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: const Text('Transaksi Berikutnya',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
        ] else ...[
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Jumlah orang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Row(children: [
              IconButton.filledTonal(
                  onPressed: jumlah > 1 ? () => setState(() => jumlah--) : null,
                  icon: const Icon(Icons.remove)),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text('$jumlah',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900))),
              IconButton.filledTonal(
                  onPressed: () => setState(() => jumlah++),
                  icon: const Icon(Icons.add)),
            ]),
          ]),
          const SizedBox(height: 12),
          TextField(controller: namaCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nama pengunjung (boleh kosong)',
                  border: OutlineInputBorder())),
          const SizedBox(height: 16),
          const Text('Uang diterima', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Uang pas'),
                selected: uang == total,
                onSelected: (_) => setState(() => uang = total)),
            for (final nominal in [10000, 20000, 50000, 100000])
              ChoiceChip(label: Text(rupiah(nominal)),
                  selected: uang == nominal,
                  onSelected: (_) => setState(() => uang = nominal)),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(rupiah(total),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _hijau)),
          ]),
          if (uang > 0)
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Kembalian'),
              Text(kembalian >= 0 ? rupiah(kembalian) : 'Kurang ${rupiah(-kembalian)}',
                  style: TextStyle(fontWeight: FontWeight.w900,
                      color: kembalian >= 0 ? _hijau : Colors.red)),
            ]),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: (memproses || uang < total) ? null : _jual,
            style: FilledButton.styleFrom(backgroundColor: _kuning,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            child: Text(memproses ? 'Memproses...' : 'Jual Tiket  •  ${rupiah(total)}',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          ),
        ],
      ]),
    );
  }

  Widget _angka(String nilai, String label) => Column(children: [
        Text(nilai, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: _hijau)),
        Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ]);
}
