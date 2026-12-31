import 'package:flutter/material.dart';
import 'tiket_page.dart';
import 'video_page.dart';

void main() => runApp(const WisataPelangApp());

const hijau = Color(0xFF047857);
const hijauGelap = Color(0xFF064E3B);
const kuning = Color(0xFFF59E0B);

class WisataPelangApp extends StatelessWidget {
  const WisataPelangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wisata Pelang Tuban',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7F4),
        colorScheme: ColorScheme.fromSeed(seedColor: hijau),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int menu = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: menu == 1 ? VideoPage(onBeli: () => setState(() => menu = 2)) : menu == 2 ? const TiketPage() : menu == 3 ? const ProfilPage() : BerandaPage(onBeli: () => setState(() => menu = 2)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: menu,
        onDestinationSelected: (i) => setState(() => menu = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD1FAE5),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: hijau), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.play_circle_outline), selectedIcon: Icon(Icons.play_circle, color: hijau), label: 'Video'),
          NavigationDestination(icon: Icon(Icons.confirmation_number_outlined), selectedIcon: Icon(Icons.confirmation_number, color: hijau), label: 'Tiket'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: hijau), label: 'Profil'),
        ],
      ),
    );
  }
}

class BerandaPage extends StatelessWidget {
  final VoidCallback onBeli;
  const BerandaPage({super.key, required this.onBeli});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Stack(
          children: [
            SizedBox(
              height: 390,
              width: double.infinity,
              child: Image.asset('assets/images/hero_pelang.jpg', fit: BoxFit.cover),
            ),
            Container(
              height: 390,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black45, Colors.transparent, Colors.black87],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: kuning,
                      child: Icon(Icons.park, color: Colors.black),
                    ),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Halo, Pengunjung', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        Text('Mau healing ke mana?', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.notifications_none, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned(
              left: 20,
              right: 20,
              bottom: 72,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Chip(
                    label: Text('Buka 08.00 - 17.00 WIB', style: TextStyle(fontWeight: FontWeight.w700)),
                    backgroundColor: kuning,
                    side: BorderSide.none,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Wisata\nPelang Tuban',
                    style: TextStyle(color: Colors.white, fontSize: 42, height: 1.02, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Sungai ikan warna-warni di tengah kebun sagu yang sejuk',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: hijau),
                    SizedBox(width: 10),
                    Text('Cari tiket, kuliner, spot foto...', style: TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [hijauGelap, hijau]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TIKET MASUK', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                      SizedBox(height: 4),
                      Text('Rp5.000', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
                      Text('Anak & dewasa sama', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: onBeli,
                  style: FilledButton.styleFrom(
                    backgroundColor: kuning,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Beli Tiket', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Row(
            children: [
              Text('Jelajahi Pelang', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
              Spacer(),
              Text('Lihat semua', style: TextStyle(color: hijau, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        SizedBox(
          height: 210,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: const [
              FotoCard(
                judul: 'Ikan Warna-Warni',
                sub: 'Sungai jernih',
                gambar: 'assets/images/hero_pelang.jpg',
              ),
              FotoCard(
                judul: 'Bubur & Gendos Sagu',
                sub: 'Kuliner langka',
                gambar: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
              ),
              FotoCard(
                judul: 'Kebun Sagu',
                sub: 'Teduh & asri',
                gambar: 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800',
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Text('Info Pengunjung', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            children: [
              InfoRow(icon: Icons.location_on, judul: 'Desa Pelang, Tuban', sub: 'Ketuk untuk rute Google Maps'),
              InfoRow(icon: Icons.qr_code_2, judul: 'Bayar QRIS', sub: 'Tiket QR langsung masuk HP'),
              InfoRow(icon: Icons.groups, judul: 'Rombongan & Sekolah', sub: 'Hubungi Pokdarwis untuk reservasi'),
            ],
          ),
        ),
      ],
    );
  }
}

class FotoCard extends StatelessWidget {
  final String judul;
  final String sub;
  final String gambar;

  const FotoCard({super.key, required this.judul, required this.sub, required this.gambar});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      margin: const EdgeInsets.only(right: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            gambar.startsWith('assets/') ? Image.asset(gambar, fit: BoxFit.cover) : Image.network(gambar, fit: BoxFit.cover),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  Text(sub, style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String sub;

  const InfoRow({super.key, required this.icon, required this.judul, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: const Color(0xFFD1FAE5), child: Icon(icon, color: hijau)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(judul, style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(sub, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.black38),
        ],
      ),
    );
  }
}


class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      CircleAvatar(radius: 42, backgroundColor: Color(0xFFD1FAE5), child: Icon(Icons.person, size: 48, color: hijau)),
      SizedBox(height: 16),
      Text('Pengunjung Pelang', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      Text('Masuk untuk menyimpan tiketmu', style: TextStyle(color: Colors.black54)),
    ]));
  }
}
