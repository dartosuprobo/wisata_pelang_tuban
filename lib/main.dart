import 'package:flutter/material.dart';
import 'beranda_page.dart';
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => menu = 2),
        backgroundColor: hijau,
        shape: const CircleBorder(),
        child: const Icon(Icons.qr_code_2, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        elevation: 12,
        notchMargin: 8,
        shape: const CircularNotchedRectangle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(Icons.home_outlined, Icons.home, 'Beranda', menu == 0, () => setState(() => menu = 0)),
            _NavItem(Icons.play_circle_outline, Icons.play_circle, 'Video', menu == 1, () => setState(() => menu = 1)),
            const SizedBox(width: 56),
            _NavItem(Icons.confirmation_number_outlined, Icons.confirmation_number, 'Tiket', menu == 2, () => setState(() => menu = 2)),
            _NavItem(Icons.person_outline, Icons.person, 'Profil', menu == 3, () => setState(() => menu = 3)),
          ],
        ),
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

class _NavItem extends StatelessWidget {
  final IconData ikon; final IconData ikonAktif; final String label;
  final bool aktif; final VoidCallback onTap;
  const _NavItem(this.ikon, this.ikonAktif, this.label, this.aktif, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(aktif ? ikonAktif : ikon, color: aktif ? hijau : Colors.grey, size: 24),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: aktif ? FontWeight.w800 : FontWeight.w500, color: aktif ? hijau : Colors.grey)),
          const SizedBox(height: 3),
          Container(
            width: 5, height: 5,
            decoration: BoxDecoration(color: aktif ? kuning : Colors.transparent, shape: BoxShape.circle),
          ),
        ],
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  final IconData ikon; final IconData ikonAktif; final String label;
  final bool aktif; final VoidCallback onTap;
  const _NavItem(this.ikon, this.ikonAktif, this.label, this.aktif, this.onTap);
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(aktif ? ikonAktif : ikon, color: aktif ? hijau : Colors.grey, size: 24),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: aktif ? FontWeight.w800 : FontWeight.w500, color: aktif ? hijau : Colors.grey)),
          const SizedBox(height: 3),
          Container(
            width: 5, height: 5,
            decoration: BoxDecoration(color: aktif ? kuning : Colors.transparent, shape: BoxShape.circle),
          ),
        ],
      ),
    ),
  );
}
