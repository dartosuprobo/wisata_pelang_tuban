import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _hijau = Color(0xFF047857);
const _kuning = Color(0xFFF59E0B);

class VideoPage extends StatefulWidget {
  final VoidCallback onBeli;
  const VideoPage({super.key, required this.onBeli});
  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  List<List<String>> data = [
    ['Sungai Ikan Warna-Warni', 'Ribuan ikan di air sejernih kaca, cuma di Pelang Tuban',
     'https://videos.pexels.com/video-files/10496570/10496570-hd_1920_1080_25fps.mp4', '12,4 rb', '318'],
    ['Sejuknya Kebun Sagu', 'Teduh, asri, cocok buat healing bareng keluarga',
     'https://videos.pexels.com/video-files/3571264/3571264-hd_1920_1080_30fps.mp4', '8,1 rb', '204'],
    ['Sungai Jernih Pelang', 'Airnya bening, ikannya kelihatan dari jembatan',
     'https://videos.pexels.com/video-files/6512893/6512893-hd_1920_1080_30fps.mp4', '21 rb', '512'],
  ];

  List<VideoPlayerController> controllers = [];
  final Set<int> disukai = {};
  int aktif = 0;

  @override
  void initState() {
    super.initState();
    _siapkan();
    _muatVideo();
  }

  Future<void> _muatVideo() async {
    try {
      final rows = await Supabase.instance.client
          .from('video').select().order('urutan');
      if (rows.isEmpty || !mounted) return;
      for (final c in controllers) { c.dispose(); }
      setState(() {
        data = rows.map((r) => [r['judul'].toString(),
            (r['keterangan'] ?? '').toString(), r['url'].toString(),
            '', '']).toList();
        aktif = 0;
      });
      _siapkan();
    } catch (_) {}
  }

  void _siapkan() {
    controllers = data.map((d) {
      final c = VideoPlayerController.networkUrl(Uri.parse(d[2]));
      c.initialize().then((_) {
        c.setLooping(true);
        if (mounted) setState(() {});
        if (controllers.indexOf(c) == aktif) c.play();
      });
      return c;
    }).toList();
  }

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _pindah(int i) {
    controllers[aktif].pause();
    setState(() => aktif = i);
    controllers[i].play();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: data.length,
        onPageChanged: _pindah,
        itemBuilder: (context, i) {
          final c = controllers[i];
          return Stack(fit: StackFit.expand, children: [
            Container(color: Colors.black),
            if (c.value.isInitialized)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: c.value.size.width,
                  height: c.value.size.height,
                  child: VideoPlayer(c),
                ),
              )
            else
              const Center(child: CircularProgressIndicator(color: _kuning)),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black45, Colors.transparent, Colors.black87],
                ),
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => c.value.isPlaying ? c.pause() : c.play()),
              child: Container(
                color: Colors.transparent,
                child: c.value.isInitialized && !c.value.isPlaying
                    ? const Center(
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.play_arrow, size: 42, color: _hijau),
                        ),
                      )
                    : null,
              ),
            ),
            Positioned(
              left: 20, right: 92, bottom: 30,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  CircleAvatar(radius: 16, backgroundColor: _kuning,
                      child: Icon(Icons.park, size: 18, color: Colors.black)),
                  SizedBox(width: 8),
                  Text('@wisatapelangtuban',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 10),
                Text(data[i][0],
                    style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900)),
                Text(data[i][1], style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: widget.onBeli,
                  style: FilledButton.styleFrom(
                    backgroundColor: _kuning, foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Beli Tiket Rp5.000', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ]),
            ),
            Positioned(
              right: 16, bottom: 30,
              child: Column(children: [
                _aksi(
                  disukai.contains(i) ? Icons.favorite : Icons.favorite_border,
                  data[i][3],
                  warna: disukai.contains(i) ? Colors.red : Colors.white,
                  onTap: () => setState(() =>
                      disukai.contains(i) ? disukai.remove(i) : disukai.add(i)),
                ),
                const SizedBox(height: 20),
                _aksi(Icons.mode_comment_outlined, data[i][4], onTap: () {}),
                const SizedBox(height: 20),
                _aksi(Icons.share_outlined, 'Bagikan', onTap: () {}),
              ]),
            ),
            Positioned(
              left: 0, right: 0, bottom: 0,
              child: VideoProgressIndicator(c, allowScrubbing: true,
                  colors: const VideoProgressColors(playedColor: _kuning)),
            ),
          ]);
        },
      ),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Mengikuti', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
            const SizedBox(width: 22),
            Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Untuk Anda',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
              Container(margin: const EdgeInsets.only(top: 4), width: 34, height: 3, color: _kuning),
            ]),
            const SizedBox(width: 22),
            const Icon(Icons.search, color: Colors.white),
          ]),
        ),
      ),
    ]);
  }

  Widget _aksi(IconData icon, String label,
      {Color warna = Colors.white, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Icon(icon, color: warna, size: 36),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
