import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'kode_tiket.dart';

const _hijau = Color(0xFF047857);
const _hijauGelap = Color(0xFF064E3B);
const _kuning = Color(0xFFF59E0B);

class TiketPage extends StatefulWidget {
  const TiketPage({super.key});
  @override
  State<TiketPage> createState() => _TiketPageState();
}

class _TiketPageState extends State<TiketPage> {
  DateTime tanggal = DateTime.now();
  int jumlah = 2;
  bool terbeli = false;
  bool memproses = false;
  String? kode;
  final namaCtrl = TextEditingController();
  final waCtrl = TextEditingController();
  static const harga = 5000;

  String get tgl =>
      '${tanggal.day.toString().padLeft(2, '0')}/${tanggal.month.toString().padLeft(2, '0')}/${tanggal.year}';
  String rupiah(int n) =>
      'Rp${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

  @override
  Widget build(BuildContext context) {
    final total = harga * jumlah;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 54, 20, 28),
      children: [
        const Text('Tiket Masuk', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
        const Text('Wisata Pelang Tuban', style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_hijauGelap, _hijau]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('HARGA PER ORANG', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
              Text('Rp5.000', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
              Text('Anak & dewasa sama', style: TextStyle(color: Colors.white70)),
            ])),
            Icon(Icons.confirmation_number, color: _kuning, size: 52),
          ]),
        ),
        const SizedBox(height: 16),
        _kartu(child: Row(children: [
          const CircleAvatar(backgroundColor: Color(0xFFD1FAE5), child: Icon(Icons.calendar_month, color: _hijau)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Tanggal Kunjungan', style: TextStyle(color: Colors.black54, fontSize: 12)),
            Text(tgl, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          ])),
          TextButton(
            onPressed: () async {
              final d = await showDatePicker(
                context: context, initialDate: tanggal,
                firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (d != null) setState(() { tanggal = d; terbeli = false; });
            },
            child: const Text('Ganti', style: TextStyle(color: _hijau, fontWeight: FontWeight.w900)),
          ),
        ])),
        const SizedBox(height: 12),
        _kartu(child: Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Jumlah Pengunjung', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            Text('Rp5.000 x orang', style: TextStyle(color: Colors.black54)),
          ])),
          _tombol(Icons.remove, () { if (jumlah > 1) setState(() { jumlah--; terbeli = false; }); }),
          SizedBox(width: 44, child: Text('$jumlah', textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900))),
          _tombol(Icons.add, () { if (jumlah < 100) setState(() { jumlah++; terbeli = false; }); }),
        ])),
        const SizedBox(height: 12),
        _kartu(child: Column(children: [
          TextField(controller: namaCtrl, textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nama Pemesan', prefixIcon: Icon(Icons.person, color: _hijau), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: waCtrl, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Nomor WhatsApp', prefixIcon: Icon(Icons.chat, color: _hijau), border: OutlineInputBorder())),
        ])),
        const SizedBox(height: 12),
        _kartu(child: Column(children: [
          _baris('Tiket x $jumlah', rupiah(total)),
          const Divider(height: 24),
          Row(children: [
            const Expanded(child: Text('Total Bayar', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
            Text(rupiah(total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _hijau)),
          ]),
        ])),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: memproses ? null : () async {
            if (Supabase.instance.client.auth.currentUser == null) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login dulu di menu Profil untuk memesan tiket')));
              return;
            }
            if (namaCtrl.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi nama pemesan dulu')));
              return;
            }
            setState(() => memproses = true);
            try {
              final kodeBaru = await buatKodeTiket();
              await Supabase.instance.client.from('pemesanan').insert({
                'kode': kodeBaru,
                'nama_pemesan': namaCtrl.text.trim(),
                'no_wa': waCtrl.text.trim(),
                'tanggal_kunjungan': tanggal.toIso8601String().substring(0, 10),
                'jumlah': jumlah,
                'total': total,
                'status': 'menunggu',
                'sumber': 'online',
                'pemesan_id': Supabase.instance.client.auth.currentUser!.id,
              });
              setState(() { kode = kodeBaru; terbeli = true; });
            } catch (e) {
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memesan: $e')));
            } finally {
              if (mounted) setState(() => memproses = false);
            }
          },
          style: FilledButton.styleFrom(
            backgroundColor: _kuning, foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: Text(memproses ? 'Memproses...' : 'Pesan Tiket  •  ${rupiah(total)}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        ),
        if (terbeli) ...[
          const SizedBox(height: 20),
          _kartu(child: Column(children: [
            const Icon(Icons.hourglass_top, color: _kuning, size: 40),
            const SizedBox(height: 8),
            const Text('Pesanan Diterima, Belum Dibayar', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            Text('$jumlah orang  •  $tgl  •  ${rupiah(total)}', style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 16),
            QrImageView(data: 'WISATA-PELANG|${kode ?? ''}|$tgl|$jumlah|$total', size: 190),
            const SizedBox(height: 8),
            Text(kode ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 10),
            const Text('Tunjukkan kode ini di loket dan bayar di sana.\nQR masuk aktif setelah pembayaran diterima petugas.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          ])),
        ],
      ],
    );
  }

  Widget _kartu({required Widget child}) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: child,
      );

  Widget _baris(String a, String b) => Row(children: [
        Expanded(child: Text(a, style: const TextStyle(color: Colors.black54))),
        Text(b, style: const TextStyle(fontWeight: FontWeight.w800)),
      ]);

  Widget _tombol(IconData icon, VoidCallback onTap) => Material(
        color: const Color(0xFFD1FAE5), shape: const CircleBorder(),
        child: InkWell(customBorder: const CircleBorder(), onTap: onTap,
            child: Padding(padding: const EdgeInsets.all(9), child: Icon(icon, color: _hijau))),
      );
}
