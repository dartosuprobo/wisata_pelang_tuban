import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';
import 'petugas_page.dart';
import 'admin_page.dart';
import 'loket_page.dart';
import 'parkir_page.dart';
import 'tiket_saya_page.dart';
import 'kelola_konten_page.dart';

const _hijau = Color(0xFF047857);

class ProfilPageBaru extends StatefulWidget {
  const ProfilPageBaru({super.key});
  @override
  State<ProfilPageBaru> createState() => _ProfilPageBaruState();
}

class _ProfilPageBaruState extends State<ProfilPageBaru> {
  String? role;
  List<String> izin = [];
  bool memuat = true;

  @override
  void initState() { super.initState(); _muat(); }

  Future<void> _muat() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) { setState(() => memuat = false); return; }
    final db = Supabase.instance.client;
    final profil = await db.from('profiles').select('role').eq('id', user.id).maybeSingle();
    final daftarIzin = await db.from('izin_petugas').select('izin').eq('user_id', user.id);
    setState(() {
      role = profil?['role']?.toString() ?? 'pengunjung';
      izin = daftarIzin.map((e) => e['izin'].toString()).toList();
      memuat = false;
    });
  }

  bool boleh(String nama) =>
      role == 'admin' || role == 'superadmin' || izin.contains(nama);

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    if (memuat) return const Center(child: CircularProgressIndicator(color: _hijau));
    if (user == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircleAvatar(radius: 42, backgroundColor: Color(0xFFD1FAE5),
            child: Icon(Icons.person, size: 48, color: _hijau)),
        const SizedBox(height: 16),
        const Text('Belum masuk', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));
            setState(() => memuat = true); _muat();
          },
          style: FilledButton.styleFrom(backgroundColor: _hijau,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          child: const Text('Masuk / Daftar', style: TextStyle(fontWeight: FontWeight.w900)),
        ),
      ]));
    }
    return ListView(padding: const EdgeInsets.all(24), children: [
      const CircleAvatar(radius: 42, backgroundColor: Color(0xFFD1FAE5),
          child: Icon(Icons.person, size: 48, color: _hijau)),
      const SizedBox(height: 16),
      Text(user.email ?? '-', textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      Text('Role: ${role ?? '-'}', textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54)),
      if (izin.isNotEmpty)
        Padding(padding: const EdgeInsets.only(top: 10),
          child: Wrap(alignment: WrapAlignment.center, spacing: 8,
            children: izin.map((i) => Chip(label: Text('Petugas $i'))).toList())),
      const SizedBox(height: 28),
      _menu(Icons.confirmation_number, 'Tiket Saya',
          () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const TiketSayaPage()))),
      if (role == 'admin' || role == 'superadmin')
        _menu(Icons.admin_panel_settings, 'Admin: Pengguna & Izin',
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage()))),
      if (role == 'admin' || role == 'superadmin')
        _menu(Icons.edit_note, 'Kelola Konten (Destinasi & Video)',
            () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => const KelolaKontenPage()))),
      if (boleh('pintu')) _menu(Icons.qr_code_scanner, 'Scan QR Pintu Masuk',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PetugasPage()))),
      if (boleh('loket')) _menu(Icons.confirmation_number, 'Loket Tiket', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoketPage()))),
      if (boleh('parkir')) _menu(Icons.local_parking, 'Petugas Parkir', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ParkirPage()))),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: () async {
          await Supabase.instance.client.auth.signOut();
          setState(() { role = null; izin = []; });
        },
        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    ]);
  }

  void _nanti(String nama) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('Modul $nama menyusul')));

  Widget _menu(IconData ikon, String judul, VoidCallback aksi) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: FilledButton.icon(
          onPressed: aksi, icon: Icon(ikon), label: Text(judul),
          style: FilledButton.styleFrom(backgroundColor: _hijau,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        ),
      );
}
