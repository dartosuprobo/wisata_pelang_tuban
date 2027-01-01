import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
              SizedBox(
                height: 500, width: double.infinity,
                child: Image.asset(
                  'assets/hero.jpg',
                  fit: BoxFit.cover,
                ),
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
                left: 0, right: 0, bottom: -42,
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
          const SizedBox(height: 66),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Jelajahi Pelang', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Kategori(Icons.set_meal, 'Ikan', Color(0xFFDBEAFE), Color(0xFF2563EB)),
                _Kategori(Icons.pool, 'Kolam', Color(0xFFCCFBF1), Color(0xFF0D9488)),
                _Kategori(Icons.park, 'Alam', Color(0xFFDCFCE7), Color(0xFF16A34A)),
                _Kategori(Icons.restaurant, 'Kuliner', Color(0xFFFFEDD5), Color(0xFFEA580C)),
                _Kategori(Icons.grid_view, 'Lainnya', Color(0xFFF3E8FF), Color(0xFF9333EA)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Text('Destinasi Populer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              Spacer(),
              Text('Lihat Semua', style: TextStyle(color: hijauB, fontWeight: FontWeight.w700)),
            ]),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: const [
                _Destinasi('assets/hero.jpg', 'Kolam Koi', 'Ribuan ikan warna-warni', '4.9'),
                _Destinasi('assets/perahu.jpg', 'Perahu Kanal', 'Menyusuri pohon sagu', '4.8'),
                _Destinasi('assets/kuliner.jpg', 'Kuliner Sagu', 'Ikan bakar khas Pelang', '4.9'),
              ],
            ),
          ),
          const SizedBox(height: 28),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Fasilitas', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 14),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: GridView.count(crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 14, childAspectRatio: 0.82, children: [
              _Fasilitas(Icons.local_parking, 'Parkir Luas'),
              _Fasilitas(Icons.mosque, 'Musholla'),
              _Fasilitas(Icons.wc, 'Toilet'),
              _Fasilitas(Icons.deck, 'Gazebo'),
              _Fasilitas(Icons.storefront, 'Warung Kuliner'),
              _Fasilitas(Icons.photo_camera, 'Spot Foto'),
              _Fasilitas(Icons.child_care, 'Kolam Anak'),
              _Fasilitas(Icons.wifi, 'WiFi'),
            ]),
          ),
          const SizedBox(height: 28),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Info Kunjungan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18, offset: const Offset(0, 8))]),
            child: const Column(children: [
              _InfoBaris(Icons.schedule, 'Jam Buka', 'Setiap hari 08.00 - 17.00'),
              _InfoBaris(Icons.confirmation_number, 'Tiket Masuk', 'Rp5.000 / orang'),
              _InfoBaris(Icons.two_wheeler, 'Parkir Motor', 'Rp2.000'),
              _InfoBaris(Icons.directions_car, 'Parkir Mobil', 'Rp5.000'),
              _InfoBaris(Icons.location_on, 'Alamat', 'Desa Pelang, Kec. Rengel, Kab. Tuban'),
            ]),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => launchUrl(
                  Uri.parse('https://www.google.com/maps/search/?api=1&query=Wisata+Pelang+Rengel+Tuban'),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.directions, size: 20),
                label: const Text('Petunjuk Arah ke Pelang'),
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
  const _Kategori(this.ikon, this.label, this.latar, this.warna);
  @override
  Widget build(BuildContext context) => Column(children: [
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(18)),
      child: Icon(ikon, color: warna, size: 26),
    ),
    const SizedBox(height: 8),
    Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
  ]);
}

class _Destinasi extends StatelessWidget {
  final String foto; final String nama; final String ket; final String rating;
  const _Destinasi(this.foto, this.nama, this.ket, this.rating);
  @override
  Widget build(BuildContext context) => Container(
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
  );
}

class _Fasilitas extends StatelessWidget {
  final IconData ikon; final String label;
  const _Fasilitas(this.ikon, this.label);
  @override
  Widget build(BuildContext context) => Column(children: [
    Container(
      padding: const EdgeInsets.all(14),
      decoration: const BoxDecoration(color: Color(0xFFECFDF5), shape: BoxShape.circle),
      child: Icon(ikon, color: hijauB, size: 24),
    ),
    const SizedBox(height: 7),
    Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.15)),
  ]);
}

class _InfoBaris extends StatelessWidget {
  final IconData ikon; final String label; final String nilai;
  const _InfoBaris(this.ikon, this.label, this.nilai);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9)))),
    child: Row(children: [
      Container(
        padding: const EdgeInsets.all(9),
        decoration: const BoxDecoration(color: Color(0xFFECFDF5), shape: BoxShape.circle),
        child: Icon(ikon, color: hijauB, size: 18),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(nilai, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      ])),
    ]),
  );
}
