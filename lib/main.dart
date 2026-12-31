import 'package:flutter/material.dart';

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
      body: menu == 1 ? const VideoPage() : const BerandaPage(),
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
  const BerandaPage({super.key});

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
              child: Image.network(
                'https://images.unsplash.com/photo-1524704654690-b56c05c78a00?w=1200',
                fit: BoxFit.cover,
              ),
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
                  onPressed: () {},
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
                gambar: 'https://images.unsplash.com/photo-1524704654690-b56c05c78a00?w=800',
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
            Image.network(gambar, fit: BoxFit.cover),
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

class VideoPage extends StatelessWidget {
  const VideoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final videos = [
      ['Sungai Ikan Warna-Warni', 'Ribuan ikan di air sejernih kaca', 'https://images.unsplash.com/photo-1524704654690-b56c05c78a00?w=900'],
      ['Bubur & Gendos Sagu', 'Kuliner langka khas Wisata Pelang Tuban', 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=900'],
      ['Sejuknya Kebun Sagu', 'Teduh, asri, cocok buat healing keluarga', 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=900'],
    ];

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: videos.length,
      itemBuilder: (context, i) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.network(videos[i][2], fit: BoxFit.cover),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black38, Colors.transparent, Colors.black87],
                ),
              ),
            ),
            const Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: Colors.white,
                child: Icon(Icons.play_arrow, size: 42, color: hijau),
              ),
            ),
            Positioned(
              left: 20,
              right: 90,
              bottom: 36,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('@wisatapelangtuban', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(videos[i][0], style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                  Text(videos[i][1], style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(backgroundColor: kuning, foregroundColor: Colors.black),
                    child: const Text('Beli Tiket Rp5.000', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
            ),
            const Positioned(
              right: 18,
              bottom: 36,
              child: Column(
                children: [
                  Icon(Icons.favorite, color: Colors.white, size: 34),
                  Text('Suka', style: TextStyle(color: Colors.white)),
                  SizedBox(height: 18),
                  Icon(Icons.share, color: Colors.white, size: 32),
                  Text('Bagikan', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}