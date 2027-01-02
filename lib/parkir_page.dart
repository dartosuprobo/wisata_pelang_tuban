import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

const _hijau = Color(0xFF047857);
const _kuning = Color(0xFFF59E0B);
const _tarif = {'motor': 2000, 'mobil': 5000, 'bus': 10000};
const _label = {'motor': 'Motor', 'mobil': 'Mobil', 'bus': 'Bus / Elf'};
const _ikon = {'motor': Icons.two_wheeler, 'mobil': Icons.directions_car, 'bus': Icons.directions_bus};

class ParkirPage extends StatefulWidget {
  const ParkirPage({super.key});
  @override
  State<ParkirPage> createState() => _ParkirPageState();
}

class _ParkirPageState extends State<ParkirPage> {
  String jenis = 'motor';
  int uang = 0;
  bool memproses = false;
  String? kodeTerakhir;
  String jenisTerakhir = '';
  String platTerakhir = '';
  int tarifTerakhir = 0;
  String waktuTerakhir = '';
  int kendaraanHariIni = 0;
  int omzetHariIni = 0;
  final platCtrl = TextEditingController();

  int get tarif => _tarif[jenis]!;
  int get kembalian => uang - tarif;
  String rupiah(int n) =>
      'Rp${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';
  String get hariIni => DateTime.now().toIso8601String().substring(0, 10);
  String _jam(DateTime t) =>
      '${t.day}/${t.month}/${t.year} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  void initState() { super.initState(); _muatRingkasan(); }

  Future<void> _muatRingkasan() async {
    final db = Supabase.instance.client;
    final rows = await db.from('parkir').select('tarif')
        .eq('petugas_id', db.auth.currentUser!.id)
        .gte('waktu_masuk', hariIni);
    if (!mounted) return;
    setState(() {
      kendaraanHariIni = rows.length;
      omzetHariIni = rows.fold(0, (a, r) => a + (r['tarif'] as num).toInt());
    });
  }

  Future<void> _catat() async {
    setState(() => memproses = true);
    final db = Supabase.instance.client;
    final kode = 'PK-${100000 + Random().nextInt(900000)}';
    final plat = platCtrl.text.trim().toUpperCase();
    try {
      await db.from('parkir').insert({
        'kode': kode, 'jenis': jenis,
        'plat': plat.isEmpty ? null : plat,
        'tarif': tarif, 'status': 'masuk',
        'petugas_id': db.auth.currentUser!.id,
      });
      setState(() {
        kodeTerakhir = kode; jenisTerakhir = jenis; platTerakhir = plat;
        tarifTerakhir = tarif; waktuTerakhir = _jam(DateTime.now());
      });
      _muatRingkasan();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal mencatat: $e')));
    } finally {
      if (mounted) setState(() => memproses = false);
    }
  }

  Future<Uint8List> _buatPdf() async {
    final doc = pw.Document();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (_) => pw.Column(mainAxisSize: pw.MainAxisSize.min, children: [
        pw.Text('PARKIR WISATA PELANG',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.Text('Tuban', style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 8),
        pw.BarcodeWidget(barcode: pw.Barcode.qrCode(),
            data: 'WISATA-PELANG-PARKIR|$kodeTerakhir|$jenisTerakhir|$platTerakhir',
            width: 120, height: 120),
        pw.SizedBox(height: 6),
        pw.Text(kodeTerakhir!,
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
        pw.Divider(),
        pw.Text('${_label[jenisTerakhir]}${platTerakhir.isEmpty ? '' : '  •  $platTerakhir'}'),
        pw.Text('Masuk: $waktuTerakhir'),
        pw.Text('Tarif: ${rupiah(tarifTerakhir)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Text('Simpan karcis ini, tunjukkan saat keluar',
            style: const pw.TextStyle(fontSize: 9)),
      ]),
    ));
    return doc.save();
  }

  Future<void> _cetak() =>
      Printing.layoutPdf(onLayout: (_) => _buatPdf(), name: 'parkir-$kodeTerakhir');

  Future<void> _simpanPdf() async {
    await Printing.sharePdf(bytes: await _buatPdf(), filename: 'parkir-$kodeTerakhir.pdf');
  }

  void _berikutnya() => setState(() {
        kodeTerakhir = null; uang = 0; platCtrl.clear();
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Petugas Parkir'),
          backgroundColor: _hijau, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(18)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _angka('$kendaraanHariIni', 'Kendaraan hari ini'),
            _angka(rupiah(omzetHariIni), 'Omzet saya'),
          ]),
        ),
        const SizedBox(height: 20),
        if (kodeTerakhir != null) ...[
          const Icon(Icons.check_circle, color: _hijau, size: 44),
          const SizedBox(height: 8),
          Text('${_label[jenisTerakhir]}${platTerakhir.isEmpty ? '' : '  •  $platTerakhir'}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          Text('Masuk $waktuTerakhir  •  ${rupiah(tarifTerakhir)}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 14),
          Center(child: QrImageView(
              data: 'WISATA-PELANG-PARKIR|$kodeTerakhir|$jenisTerakhir|$platTerakhir',
              size: 200)),
          Text(kodeTerakhir!, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: _cetak, icon: const Icon(Icons.print),
              label: const Text('Cetak', style: TextStyle(fontWeight: FontWeight.w900)),
              style: OutlinedButton.styleFrom(foregroundColor: _hijau,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            )),
            const SizedBox(width: 12),
            Expanded(child: FilledButton.icon(
              onPressed: _simpanPdf, icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Simpan PDF', style: TextStyle(fontWeight: FontWeight.w900)),
              style: FilledButton.styleFrom(backgroundColor: _kuning,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            )),
          ]),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _berikutnya,
            style: FilledButton.styleFrom(backgroundColor: _hijau,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            child: const Text('Kendaraan Berikutnya',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          ),
        ] else ...[
          Row(children: [
            for (final j in _tarif.keys) ...[
              Expanded(child: ChoiceChip(
                avatar: Icon(_ikon[j], size: 18,
                    color: jenis == j ? Colors.white : _hijau),
                label: Text('${_label[j]}\n${rupiah(_tarif[j]!)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w900,
                        color: jenis == j ? Colors.white : Colors.black)),
                selected: jenis == j,
                selectedColor: _hijau,
                showCheckmark: false,
                padding: const EdgeInsets.symmetric(vertical: 10),
                onSelected: (_) => setState(() { jenis = j; uang = 0; }),
              )),
              if (j != 'bus') const SizedBox(width: 8),
            ],
          ]),
          const SizedBox(height: 16),
          TextField(controller: platCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                  labelText: 'Plat nomor (boleh kosong)',
                  hintText: 'S 1234 AB',
                  border: OutlineInputBorder())),
          const SizedBox(height: 16),
          const Text('Uang diterima', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Uang pas'),
                selected: uang == tarif,
                onSelected: (_) => setState(() => uang = tarif)),
            for (final nominal in [2000, 5000, 10000, 20000, 50000, 100000])
              if (nominal > tarif)
                ChoiceChip(label: Text(rupiah(nominal)),
                    selected: uang == nominal,
                    onSelected: (_) => setState(() => uang = nominal)),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Tarif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(rupiah(tarif),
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
            onPressed: (memproses || uang < tarif) ? null : _catat,
            style: FilledButton.styleFrom(backgroundColor: _kuning,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            child: Text(memproses ? 'Memproses...' : 'Catat Masuk  •  ${rupiah(tarif)}',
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
