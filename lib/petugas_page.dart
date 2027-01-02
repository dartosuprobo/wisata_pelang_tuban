import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _hijau = Color(0xFF047857);

class PetugasPage extends StatefulWidget {
  const PetugasPage({super.key});
  @override
  State<PetugasPage> createState() => _PetugasPageState();
}

class _PetugasPageState extends State<PetugasPage> {
  bool sibuk = false;
  Map<String, dynamic>? hasil;
  String? pesan;

  Future<void> _cek(String mentah) async {
    if (sibuk) return;
    final bagian = mentah.split('|');
    final kode = bagian.length > 1 ? bagian[1] : mentah.trim();
    setState(() { sibuk = true; pesan = null; });
    try {
      final data = await Supabase.instance.client
          .from('pemesanan').select().eq('kode', kode).maybeSingle();
      setState(() {
        hasil = data;
        pesan = data == null ? 'Kode $kode tidak ditemukan' : null;
      });
    } catch (e) {
      setState(() => pesan = 'Gagal memeriksa: $e');
    } finally {
      setState(() => sibuk = false);
    }
  }

  Future<void> _tandai() async {
    await Supabase.instance.client
        .from('pemesanan').update({'status': 'terpakai'}).eq('kode', hasil!['kode']);
    setState(() => hasil = {...hasil!, 'status': 'terpakai'});
  }

  @override
  Widget build(BuildContext context) {
    final status = hasil?['status']?.toString();
    final terpakai = status == 'terpakai';
    final belumBayar = status == 'menunggu';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Tiket Petugas'),
        backgroundColor: _hijau, foregroundColor: Colors.white,
      ),
      body: Column(children: [
        SizedBox(
          height: 320,
          child: MobileScanner(onDetect: (capture) {
            final nilai = capture.barcodes.firstOrNull?.rawValue;
            if (nilai != null && hasil == null) _cek(nilai);
          }),
        ),
        Expanded(child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (sibuk) const Center(child: CircularProgressIndicator(color: _hijau)),
            if (pesan != null)
              Text(pesan!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w800, fontSize: 16)),
            if (hasil == null && pesan == null && !sibuk)
              const Text('Arahkan kamera ke QR tiket pengunjung',
                  style: TextStyle(color: Colors.black54, fontSize: 16)),
            if (hasil != null) ...[
              Icon(terpakai ? Icons.cancel : belumBayar ? Icons.payments : Icons.check_circle,
                  color: terpakai ? Colors.red : belumBayar ? const Color(0xFFD97706) : _hijau, size: 56),
              const SizedBox(height: 10),
              Text(terpakai ? 'TIKET SUDAH TERPAKAI' : belumBayar ? 'BELUM DIBAYAR' : 'TIKET VALID',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900,
                      color: terpakai ? Colors.red : belumBayar ? const Color(0xFFD97706) : _hijau)),
              const SizedBox(height: 16),
              _baris('Kode', hasil!['kode'].toString()),
              _baris('Nama', hasil!['nama_pemesan'].toString()),
              _baris('Tanggal', hasil!['tanggal_kunjungan'].toString()),
              _baris('Jumlah', '${hasil!['jumlah']} orang'),
              _baris('Total', 'Rp${hasil!['total']}'),
              _baris('Status', status ?? '-'),
              const SizedBox(height: 20),
              if (belumBayar)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(16)),
                  child: const Text(
                      'Pengunjung belum membayar. Arahkan ke loket untuk '
                      'membayar, setelah lunas baru scan ulang di sini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              if (!terpakai && !belumBayar)
                FilledButton(
                  onPressed: _tandai,
                  style: FilledButton.styleFrom(backgroundColor: _hijau,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: const Text('Tandai Terpakai & Izinkan Masuk',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => setState(() { hasil = null; pesan = null; }),
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: const Text('Scan Tiket Berikutnya', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ],
        )),
      ]),
    );
  }

  Widget _baris(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          SizedBox(width: 90, child: Text(a, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(b, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        ]),
      );
}
