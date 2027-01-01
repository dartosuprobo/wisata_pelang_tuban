import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _hijau = Color(0xFF047857);
const _semuaIzin = ['loket', 'pintu', 'parkir'];

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<Map<String, dynamic>> orang = [];
  Map<String, Set<String>> izinOrang = {};
  String roleSaya = '';
  bool memuat = true;

  @override
  void initState() { super.initState(); _muat(); }

  Future<void> _muat() async {
    final db = Supabase.instance.client;
    final saya = db.auth.currentUser!;
    final profilSaya = await db.from('profiles').select('role').eq('id', saya.id).single();
    final daftar = await db.from('profiles').select().order('email');
    final semuaIzin = await db.from('izin_petugas').select();
    final peta = <String, Set<String>>{};
    for (final i in semuaIzin) {
      peta.putIfAbsent(i['user_id'].toString(), () => {}).add(i['izin'].toString());
    }
    setState(() {
      roleSaya = profilSaya['role'].toString();
      orang = List<Map<String, dynamic>>.from(daftar);
      izinOrang = peta;
      memuat = false;
    });
  }

  Future<void> _gantiIzin(String userId, String izin, bool nyala) async {
    final db = Supabase.instance.client;
    try {
      if (nyala) {
        await db.from('izin_petugas').insert({'user_id': userId, 'izin': izin});
      } else {
        await db.from('izin_petugas').delete().eq('user_id', userId).eq('izin', izin);
      }
      setState(() {
        final set = izinOrang.putIfAbsent(userId, () => {});
        nyala ? set.add(izin) : set.remove(izin);
      });
    } catch (e) {
      _gagal(e);
    }
  }

  Future<void> _gantiRole(String userId, String role) async {
    try {
      await Supabase.instance.client.from('profiles')
          .update({'role': role}).eq('id', userId);
      _muat();
    } catch (e) {
      _gagal(e);
    }
  }

  void _gagal(Object e) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('Gagal: $e')));

  @override
  Widget build(BuildContext context) {
    final sayaId = Supabase.instance.client.auth.currentUser!.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Admin: Pengguna & Izin'),
          backgroundColor: _hijau, foregroundColor: Colors.white),
      body: memuat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muat,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: orang.length,
                itemBuilder: (_, i) {
                  final o = orang[i];
                  final id = o['id'].toString();
                  final izinDia = izinOrang[id] ?? {};
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o['email'].toString(),
                              style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          if (roleSaya == 'superadmin' && id != sayaId)
                            DropdownButton<String>(
                              value: o['role'].toString(),
                              items: ['pengunjung', 'petugas', 'admin', 'superadmin']
                                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                                  .toList(),
                              onChanged: (r) { if (r != null) _gantiRole(id, r); },
                            )
                          else
                            Text('role: ${o['role']}',
                                style: const TextStyle(color: Colors.black54)),
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, children: [
                            for (final izin in _semuaIzin)
                              FilterChip(
                                label: Text(izin),
                                selected: izinDia.contains(izin),
                                selectedColor: _hijau.withValues(alpha: .2),
                                onSelected: (nyala) => _gantiIzin(id, izin, nyala),
                              ),
                          ]),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
