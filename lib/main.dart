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
