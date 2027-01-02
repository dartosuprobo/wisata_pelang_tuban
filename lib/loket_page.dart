import 'dart:typed_data';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'kode_tiket.dart';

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
  int totalTerakhir = 0;
  String namaTerakhir = '';
  String tanggalTerakhir = '';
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

  List<String> kodeList = [];

  Future<void> _jual() async {
    setState(() => memproses = true);
    final db = Supabase.instance.client;
    try {
      final codes = <String>[];
      for (var i = 0; i < jumlah; i++) {
        final kode = await buatKodeTiket();
        codes.add(kode);
        await db.from('pemesanan').insert({
        'kode': kode,
        'nama_pemesan': namaCtrl.text.trim().isEmpty ? 'Pengunjung Loket' : namaCtrl.text.trim(),
        'no_wa': '',
        'tanggal_kunjungan': hariIni,
        'jumlah': 1,
        'total': total ~/ jumlah,
        'status': 'lunas',
        'sumber': 'loket',
        'petugas_id': db.auth.currentUser!.id,
        });
      }
      setState(() { kodeList = codes; kodeTerakhir = codes.first; jumlahTerakhir = jumlah;
        totalTerakhir = total ~/ jumlah; tanggalTerakhir = hariIni;
        namaTerakhir = namaCtrl.text.trim().isEmpty ? 'Pengunjung Loket' : namaCtrl.text.trim(); });
      _muatRingkasan();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal menjual: $e')));
    } finally {
      if (mounted) setState(() => memproses = false);
    }
  }

  Future<Uint8List> _buatPdf() async {
    final doc = pw.Document();
    for (var i = 1; i <= jumlahTerakhir; i++) {
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (_) => pw.Column(mainAxisSize: pw.MainAxisSize.min, children: [
        pw.Text('WISATA PELANG', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.Text('Tuban', style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 8),
        pw.BarcodeWidget(barcode: pw.Barcode.qrCode(),
            data: 'WISATA-PELANG|${kodeList[i - 1]}|$tanggalTerakhir|1',
            width: 130, height: 130),
        pw.SizedBox(height: 6),
        pw.Text(kodeList[i - 1], style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
        pw.Divider(),
        pw.Text('Nama: $namaTerakhir'),
        pw.Text('Tanggal: $tanggalTerakhir'),
        pw.Text('Jumlah: 1 orang'),
        pw.Text('Total: ${rupiah(totalTerakhir)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Text('Tunjukkan QR ini di pintu masuk', style: const pw.TextStyle(fontSize: 9)),
      ]),
    ));
    }
    return doc.save();
  }

  Future<void> _cetak() =>
      Printing.layoutPdf(onLayout: (_) => _buatPdf(), name: 'tiket-$kodeTerakhir');

  Future<void> _simpanPdf() async {
    await Printing.sharePdf(
        bytes: await _buatPdf(), filename: 'tiket-$kodeTerakhir.pdf');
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
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: _cetak,
              icon: const Icon(Icons.print),
              label: const Text('Cetak', style: TextStyle(fontWeight: FontWeight.w900)),
              style: OutlinedButton.styleFrom(foregroundColor: _hijau,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            )),
            const SizedBox(width: 12),
            Expanded(child: FilledButton.icon(
              onPressed: _simpanPdf,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Simpan PDF', style: TextStyle(fontWeight: FontWeight.w900)),
              style: FilledButton.styleFrom(backgroundColor: _kuning,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            )),
          ]),
          const SizedBox(height: 12),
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
