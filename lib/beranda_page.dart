import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'destinasi_page.dart';

final _destinasiFuture = Supabase.instance.client.from('destinasi').select().order('urutan');

const hijauB = Color(0xFF047857);
const kuningB = Color(0xFFF59E0B);

class BerandaPage extends StatelessWidget {
  final VoidCallback onBeli;
  const BerandaPage({super.key, required this.onBeli});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              const SizedBox(height: 542, width: double.infinity),
              Positioned(
                top: 0, left: 0, right: 0, height: 500,
                child: Image.asset('assets/hero.jpg', fit: BoxFit.cover),
              ),
              Container(
                height: 500,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black54, Colors.transparent, Colors.black45],
                    stops: [0, 0.4, 1],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.waves, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Wisata Pelang', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                        Text('Sumber Air Alami', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.notifications_none, size: 20),
                    ),
                  ]),
                ),
              ),
              const Positioned(
                left: 20, right: 20, top: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat datang di', style: TextStyle(color: Colors.white, fontSize: 15)),
                    SizedBox(height: 6),
                    Text.rich(TextSpan(children: [
                      TextSpan(text: 'Wisata Pelang\n', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, height: 1.05)),
                      TextSpan(text: 'Tuban', style: TextStyle(color: kuningB, fontSize: 40, fontWeight: FontWeight.w900, height: 1.05)),
                    ])),
                    SizedBox(height: 10),
                    Text('Rasakan kesegaran mata air alami\ndengan ribuan ikan yang berenang bebas.', style: TextStyle(color: Colors.white, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
              Positioned(
                left: 20, right: 20, bottom: 70,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      color: Colors.white.withOpacity(0.18),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _InfoMini(Icons.schedule, 'Buka Setiap Hari', '08.00 - 17.00 WIB'),
                          _InfoMini(Icons.location_on_outlined, 'Lokasi', 'Pelang, Tuban'),
                          _InfoMini(Icons.star, 'Rating', '4.9 (2.3rb)'),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0, right: 0, bottom: 0,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, 10))],
                  ),
                  child: Row(children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tiket Masuk', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          SizedBox(height: 4),
                          Text.rich(TextSpan(children: [
                            TextSpan(text: 'Rp5.000', style: TextStyle(color: hijauB, fontWeight: FontWeight.w900, fontSize: 18)),
                            TextSpan(text: ' / orang', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ])),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: onBeli,
                      icon: const Icon(Icons.confirmation_number_outlined, size: 18),
                      label: const Text('Beli Tiket'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hijauB,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Jelajahi Pelang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Kategori(Icons.set_meal, 'Ikan', const Color(0xFFDBEAFE), const Color(0xFF2563EB), () => bukaKategori(context, 'Ikan', onBeli)),
                _Kategori(Icons.pool, 'Kolam', const Color(0xFFCCFBF1), const Color(0xFF0D9488), () => bukaKategori(context, 'Kolam', onBeli)),
                _Kategori(Icons.park, 'Alam', const Color(0xFFDCFCE7), const Color(0xFF16A34A), () => bukaKategori(context, 'Alam', onBeli)),
                _Kategori(Icons.restaurant, 'Kuliner', const Color(0xFFFFEDD5), const Color(0xFFEA580C), () => bukaKategori(context, 'Kuliner', onBeli)),
                _Kategori(Icons.grid_view, 'Lainnya', const Color(0xFFF3E8FF), const Color(0xFF9333EA), () => bukaKategori(context, 'Lainnya', onBeli)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              const Text('Destinasi Populer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              const Spacer(),
              InkWell(onTap: () => bukaKategori(context, 'Lainnya', onBeli),
                child: const Text('Lihat Semua', style: TextStyle(color: hijauB, fontWeight: FontWeight.w700))),
            ]),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: FutureBuilder<List<dynamic>>(
              future: _destinasiFuture,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: hijauB));
                }
                if (snap.hasError || !snap.hasData || snap.data!.isEmpty) {
                  return const Center(child: Text('Gagal memuat destinasi', style: TextStyle(color: Colors.grey)));
                }
                return ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    for (final d in snap.data!)
                      _Destinasi(
                        fotoUntuk(d['nama'].toString()),
                        d['nama'].toString(),
                        (d['keterangan'] ?? '').toString(),
                        d['rating'].toString(),
                        () => bukaDetail(context, d, onBeli),
                      ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 28),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Lokasi Wisata Pelang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, 8))]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 230,
                child: FlutterMap(
                  options: const MapOptions(initialCenter: LatLng(-6.885358, 111.984986), initialZoom: 15),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.wisata_pelang_tuban'),
                    const MarkerLayer(markers: [
                      Marker(
                        point: LatLng(-6.885358, 111.984986), width: 90, height: 64,
                        child: Column(children: [
                          Icon(Icons.location_on, color: Color(0xFFDC2626), size: 42),
                          Text('Wisata Pelang', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, backgroundColor: Colors.white70)),
                        ]),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.location_on, color: hijauB, size: 22),
              SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Wisata Pelang', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                SizedBox(height: 3),
                Text('Desa Pelang, Kecamatan Merakurak, Kabupaten Tuban, Jawa Timur', style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.35)),
              ])),
            ]),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => launchUrl(
                  Uri.parse('https://www.google.com/maps/dir/?api=1&destination=-6.885358,111.984986&travelmode=driving'),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.navigation, size: 20),
                label: const Text('Mulai Perjalanan'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijauB, foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _InfoMini extends StatelessWidget {
  final IconData ikon; final String atas; final String bawah;
  const _InfoMini(this.ikon, this.atas, this.bawah);
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(ikon, color: kuningB, size: 20),
      const SizedBox(height: 6),
      Text(atas, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      Text(bawah, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ],
  );
}

class _Kategori extends StatelessWidget {
  final IconData ikon; final String label; final Color latar; final Color warna;
  final VoidCallback onTap;
  const _Kategori(this.ikon, this.label, this.latar, this.warna, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(18),
    child: Column(children: [
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(18)),
      child: Icon(ikon, color: warna, size: 26),
    ),
    const SizedBox(height: 8),
    Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
  ]));
}

class _Destinasi extends StatelessWidget {
  final String foto; final String nama; final String ket; final String rating;
  final VoidCallback onTap;
  const _Destinasi(this.foto, this.nama, this.ket, this.rating, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap, child: Container(
    width: 210,
    margin: const EdgeInsets.only(right: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, 8))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          child: Image.asset(foto, height: 130, width: 210, fit: BoxFit.cover),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nama, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 3),
              Text(ket, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.star, color: kuningB, size: 16),
                const SizedBox(width: 4),
                Text(rating, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              ]),
            ],
          ),
        ),
      ],
    ),
  ));
}
