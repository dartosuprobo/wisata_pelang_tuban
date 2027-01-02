import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
const _hijau = Color(0xFF047857);
class TiketSayaPage extends StatefulWidget {
  const TiketSayaPage({super.key});
  @override State<TiketSayaPage> createState() => _S();
}
class _S extends State<TiketSayaPage> {
  List<Map<String, dynamic>> tiket = [];
  bool memuat = true;
  @override void initState() { super.initState(); _muat(); }
  Future<void> _muat() async {
    final u = Supabase.instance.client.auth.currentUser;
    if (u == null) { setState(() => memuat = false); return; }
    final r = await Supabase.instance.client.from('pemesanan')
        .select().eq('pemesan_id', u.id)
        .order('created_at', ascending: false);
    if (mounted) setState(() {
      tiket = List<Map<String, dynamic>>.from(r); memuat = false; });
  }
  String _label(String s) => s == 'menunggu' ? 'Belum Dibayar'
      : s == 'lunas' ? 'Lunas' : s == 'terpakai' ? 'Terpakai' : s;
  Color _warna(String s) => s == 'menunggu'
      ? const Color(0xFFD97706) : s == 'lunas' ? _hijau : Colors.black45;
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tiket Saya'),
        backgroundColor: _hijau, foregroundColor: Colors.white),
    body: memuat
        ? const Center(child: CircularProgressIndicator(color: _hijau))
        : RefreshIndicator(onRefresh: _muat, child: tiket.isEmpty
            ? ListView(children: const [
                SizedBox(height: 180),
                Icon(Icons.confirmation_number_outlined,
                    size: 64, color: Colors.black26),
                SizedBox(height: 12),
                Text('Belum ada tiket.', textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54))])
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tiket.length,
                itemBuilder: (_, i) {
                  final t = tiket[i];
                  final st = t['status'].toString();
                  return Card(color: Colors.white, elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(shape: const Border(),
                      leading: Icon(Icons.confirmation_number,
                          color: _warna(st)),
                      title: Text(t['kode'].toString(), style: const
                          TextStyle(fontWeight: FontWeight.w900)),
                      subtitle: Text('${t['tanggal_kunjungan']} • '
                          '${t['jumlah']} orang • Rp${t['total']}'),
                      trailing: Chip(
                        label: Text(_label(st), style: TextStyle(
                            fontSize: 11, color: _warna(st),
                            fontWeight: FontWeight.w800)),
                        backgroundColor: _warna(st).withValues(alpha: .12),
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact),
                      children: [
                        QrImageView(size: 190, data:
                            'WISATA-PELANG|${t['kode']}|'
                            '${t['tanggal_kunjungan']}|'
                            '${t['jumlah']}|${t['total']}'),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                          child: Text(st == 'menunggu'
                              ? 'Tunjukkan kode ini di loket dan bayar di sana.'
                              : st == 'lunas'
                                  ? 'Tunjukkan QR ini ke petugas pintu.'
                                  : 'Tiket sudah digunakan.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.black54))),
                      ]));
                })),
  );
}
