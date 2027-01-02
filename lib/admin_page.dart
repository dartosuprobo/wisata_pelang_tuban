import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _hijau = Color(0xFF047857);
const _kuning = Color(0xFFF59E0B);
const _semuaIzin = ['loket', 'pintu', 'parkir'];

String rupiah(int n) {
  final s = n.toString();
  final b = StringBuffer('Rp');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<Map<String, dynamic>> orang = [];
  List<Map<String, dynamic>> transaksi = [];
  List<Map<String, dynamic>> parkir = [];
  Map<String, Set<String>> izinOrang = {};
  String roleSaya = '';
  String filterStatus = 'semua';
  bool memuat = true;

  String get hariIni => DateTime.now().toIso8601String().substring(0, 10);
  bool _lunas(Map t) => t['status'] == 'lunas' || t['status'] == 'terpakai';
  int _total(Map t) => (t['total'] as num?)?.toInt() ?? 0;
  int _jumlah(Map t) => (t['jumlah'] as num?)?.toInt() ?? 0;

  @override
  void initState() { super.initState(); _muat(); }

  Future<void> _muat() async {
    final db = Supabase.instance.client;
    final saya = db.auth.currentUser!;
    final profilSaya = await db.from('profiles')
        .select('role').eq('id', saya.id).single();
    final daftar = await db.from('profiles').select().order('email');
    final semuaIzin = await db.from('izin_petugas').select();
    final sejak = DateTime.now().subtract(const Duration(days: 30))
        .toIso8601String().substring(0, 10);
    final trx = await db.from('pemesanan').select()
        .gte('tanggal_kunjungan', sejak)
        .order('created_at', ascending: false).limit(1000);
    final prk = await db.from('parkir').select()
        .gte('waktu_masuk', sejak)
        .order('waktu_masuk', ascending: false).limit(1000);
    final peta = <String, Set<String>>{};
    for (final i in semuaIzin) {
      peta.putIfAbsent(i['user_id'].toString(), () => {})
          .add(i['izin'].toString());
    }
    if (!mounted) return;
    setState(() {
      roleSaya = profilSaya['role'].toString();
      orang = List<Map<String, dynamic>>.from(daftar);
      transaksi = List<Map<String, dynamic>>.from(trx);
      parkir = List<Map<String, dynamic>>.from(prk);
      izinOrang = peta;
      memuat = false;
    });
  }

  Future<void> _gantiIzin(String userId, String izin, bool nyala) async {
    final db = Supabase.instance.client;
    try {
      if (nyala) {
        await db.from('izin_petugas')
            .insert({'user_id': userId, 'izin': izin});
      } else {
        await db.from('izin_petugas').delete()
            .eq('user_id', userId).eq('izin', izin);
      }
      setState(() {
        final set = izinOrang.putIfAbsent(userId, () => {});
        nyala ? set.add(izin) : set.remove(izin);
      });
    } catch (e) { _gagal(e); }
  }

  Future<void> _gantiRole(String userId, String role) async {
    try {
      await Supabase.instance.client.from('profiles')
          .update({'role': role}).eq('id', userId);
      _muat();
    } catch (e) { _gagal(e); }
  }

  void _gagal(Object e) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('Gagal: $e')));

  Widget _kartuStat(String judul, String nilai, IconData ikon, Color warna) =>
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(ikon, color: warna, size: 26),
        const SizedBox(height: 8),
        Text(nilai,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        Text(judul,
            style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );

  Widget _grafik7Hari({bool parkirMode = false}) {
    final hari = List.generate(
        7, (i) => DateTime.now().subtract(Duration(days: 6 - i)));
    final nilai = hari.map((h) {
      final tgl = h.toIso8601String().substring(0, 10);
      if (parkirMode) {
        return parkir
            .where((t) => t['waktu_masuk'].toString().substring(0, 10) == tgl)
            .fold(0, (a, t) => a + ((t['tarif'] as num?)?.toInt() ?? 0));
      }
      return transaksi
          .where((t) => t['tanggal_kunjungan'].toString() == tgl && _lunas(t))
          .fold(0, (a, t) => a + _total(t));
    }).toList();
    final maks = nilai.fold(1, (a, b) => b > a ? b : a);
    const namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(parkirMode
                ? 'Pendapatan Parkir 7 Hari Terakhir'
                : 'Pendapatan Tiket 7 Hari Terakhir',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 16),
        SizedBox(height: 140, child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(child: Column(
                  mainAxisAlignment: MainAxisAlignment.end, children: [
                Text(nilai[i] == 0 ? '' : '${(nilai[i] / 1000).round()}rb',
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Container(
                  height: 90.0 * nilai[i] / maks + 4,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                      color: i == 6 ? _kuning : _hijau,
                      borderRadius: BorderRadius.circular(6)),
                ),
                const SizedBox(height: 6),
                Text(namaHari[hari[i].weekday - 1],
                    style: const TextStyle(
                        fontSize: 11, color: Colors.black54)),
              ])),
          ],
        )),
      ]),
    );
  }

  Widget _tabRingkasan() {
    final hari = transaksi
        .where((t) => t['tanggal_kunjungan'].toString() == hariIni).toList();
    final pendapatan = hari.where(_lunas).fold(0, (a, t) => a + _total(t));
    final tiket = hari.where(_lunas).fold(0, (a, t) => a + _jumlah(t));
    final masuk = hari.where((t) => t['status'] == 'terpakai')
        .fold(0, (a, t) => a + _jumlah(t));
    final menunggu = transaksi.where((t) => t['status'] == 'menunggu').length;
    final online = hari.where((t) => t['sumber'] == 'online' && _lunas(t))
        .fold(0, (a, t) => a + _total(t));
    final loket = hari.where((t) => t['sumber'] == 'loket' && _lunas(t))
        .fold(0, (a, t) => a + _total(t));
    final bulan = transaksi.where(_lunas).fold(0, (a, t) => a + _total(t));
    final parkirHari = parkir.where((t) =>
        t['waktu_masuk'].toString().substring(0, 10) == hariIni).toList();
    final parkirRp = parkirHari.fold(0,
        (a, t) => a + ((t['tarif'] as num?)?.toInt() ?? 0));
    final diDalam = parkir.where((t) => t['status'] == 'masuk').length;
    final parkirBulan = parkir.fold(0,
        (a, t) => a + ((t['tarif'] as num?)?.toInt() ?? 0));
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(padding: const EdgeInsets.all(14), children: [
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.35,
          children: [
            _kartuStat('Pendapatan hari ini', rupiah(pendapatan),
                Icons.payments, _hijau),
            _kartuStat('Tiket terjual hari ini', '$tiket',
                Icons.confirmation_number, _hijau),
            _kartuStat('Sudah masuk hari ini', '$masuk orang',
                Icons.door_front_door, _hijau),
            _kartuStat('Menunggu bayar', '$menunggu pesanan',
                Icons.hourglass_top, _kuning),
            _kartuStat('Online hari ini', rupiah(online),
                Icons.phone_android, _hijau),
            _kartuStat('Loket hari ini', rupiah(loket),
                Icons.storefront, _hijau),
            _kartuStat('Parkir hari ini', rupiah(parkirRp),
                Icons.local_parking, _hijau),
            _kartuStat('Kendaraan hari ini', '${parkirHari.length}',
                Icons.directions_car, _hijau),
            _kartuStat('Masih di dalam', '$diDalam kendaraan',
                Icons.login, _kuning),
            _kartuStat('Parkir 30 hari', rupiah(parkirBulan),
                Icons.local_parking, _hijau),
            _kartuStat('Pendapatan tiket 30 hari', rupiah(bulan),
                Icons.calendar_month, _hijau),
            _kartuStat('Total pengguna', '${orang.length} akun',
                Icons.people, _hijau),
          ],
        ),
        const SizedBox(height: 14),
        _grafik7Hari(),
        const SizedBox(height: 14),
        _grafik7Hari(parkirMode: true),
      ]),
    );
  }

  String _email(String? id) {
    for (final o in orang) {
      if (o['id'].toString() == id) return o['email'].toString();
    }
    return '-';
  }

  Future<void> _salinCsv() async {
    final b = StringBuffer('kode,nama,tanggal,jumlah,total,status,sumber\n');
    for (final t in transaksi) {
      b.writeln('${t['kode']},${t['nama_pemesan']},'
          '${t['tanggal_kunjungan']},${t['jumlah']},${t['total']},'
          '${t['status']},${t['sumber']}');
    }
    b.writeln('\nPARKIR');
    b.writeln('kode,jenis,plat,tarif,status,waktu_masuk');
    for (final t in parkir) {
      b.writeln('${t['kode']},${t['jenis']},${t['plat'] ?? ''},'
          '${t['tarif']},${t['status']},${t['waktu_masuk']}');
    }
    await Clipboard.setData(ClipboardData(text: b.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Laporan CSV tersalin, tempel di Excel/Sheets')));
    }
  }

  Widget _tabLaporan() {
    final tampil = transaksi.where((t) =>
        filterStatus == 'semua' || t['status'] == filterStatus).toList();
    final perPetugas = <String, int>{};
    for (final t in transaksi.where((t) => _lunas(t))) {
      final id = t['petugas_id']?.toString();
      if (id != null) perPetugas[id] = (perPetugas[id] ?? 0) + _total(t);
    }
    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(padding: const EdgeInsets.all(14), children: [
        Wrap(spacing: 8, children: [
          for (final s in ['semua', 'menunggu', 'lunas', 'terpakai', 'batal'])
            ChoiceChip(
              label: Text(s),
              selected: filterStatus == s,
              selectedColor: _hijau.withValues(alpha: .2),
              onSelected: (_) => setState(() => filterStatus = s),
            ),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _salinCsv,
          style: FilledButton.styleFrom(backgroundColor: _hijau),
          icon: const Icon(Icons.copy),
          label: const Text('Salin Laporan CSV (30 hari)'),
        ),
        const SizedBox(height: 16),
        const Text('Penjualan per Petugas (30 hari)',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 8),
        if (perPetugas.isEmpty)
          const Text('Belum ada penjualan loket',
              style: TextStyle(color: Colors.black54)),
        for (final e in perPetugas.entries)
          ListTile(
            dense: true,
            leading: const Icon(Icons.badge, color: _hijau),
            title: Text(_email(e.key)),
            trailing: Text(rupiah(e.value),
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        const SizedBox(height: 16),
        const Text('Parkir per Jenis (30 hari)',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 8),
        for (final j in ['motor', 'mobil', 'bus'])
          ListTile(
            dense: true,
            leading: Icon(
                j == 'motor' ? Icons.two_wheeler
                    : j == 'mobil' ? Icons.directions_car
                    : Icons.directions_bus,
                color: _hijau),
            title: Text('$j  •  '
                '${parkir.where((t) => t['jenis'] == j).length} kendaraan'),
            trailing: Text(rupiah(parkir
                .where((t) => t['jenis'] == j)
                .fold(0, (a, t) => a + ((t['tarif'] as num?)?.toInt() ?? 0))),
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        const SizedBox(height: 8),
        for (final t in parkir.take(20))
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${t['kode']}  •  ${t['jenis']}'
                  '${t['plat'] == null ? '' : '  •  ${t['plat']}'}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${t['waktu_masuk'].toString().substring(0, 16)}'
                  '  •  ${t['status']}  •  ${_email(t['petugas_id']?.toString())}'),
              trailing: Text(rupiah((t['tarif'] as num?)?.toInt() ?? 0),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        const SizedBox(height: 16),
        const Text('Transaksi Tiket Terbaru',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        const SizedBox(height: 8),
        for (final t in tampil.take(50))
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text('${t['kode']}  •  ${t['nama_pemesan']}',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${t['tanggal_kunjungan']}  •  '
                  '${t['jumlah']} orang  •  ${t['sumber']}  •  ${t['status']}'),
              trailing: Text(rupiah(_total(t)),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
      ]),
    );
  }

  Widget _tabPengguna() {
    final sayaId = Supabase.instance.client.auth.currentUser!.id;
    return RefreshIndicator(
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
                          .map((r) =>
                              DropdownMenuItem(value: r, child: Text(r)))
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F7F4),
        appBar: AppBar(
          title: Text(roleSaya == 'superadmin'
              ? 'Dashboard Superadmin' : 'Dashboard Admin'),
          backgroundColor: _hijau, foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white, unselectedLabelColor: Colors.white70,
            indicatorColor: _kuning,
            tabs: [
              Tab(icon: Icon(Icons.dashboard), text: 'Ringkasan'),
              Tab(icon: Icon(Icons.receipt_long), text: 'Laporan'),
              Tab(icon: Icon(Icons.people), text: 'Pengguna'),
            ],
          ),
        ),
        body: memuat
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(children: [
                _tabRingkasan(), _tabLaporan(), _tabPengguna(),
              ]),
      ),
    );
  }
}
