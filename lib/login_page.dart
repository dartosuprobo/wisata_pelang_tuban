import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _hijau = Color(0xFF047857);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final sandi = TextEditingController();
  bool daftar = false;
  bool sibuk = false;
  String? pesan;

  Future<void> _kirim() async {
    setState(() { sibuk = true; pesan = null; });
    try {
      final auth = Supabase.instance.client.auth;
      if (daftar) {
        await auth.signUp(email: email.text.trim(), password: sandi.text);
        setState(() => pesan = 'Akun dibuat, sekarang masuk');
        daftar = false;
      } else {
        await auth.signInWithPassword(email: email.text.trim(), password: sandi.text);
        if (mounted) Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => pesan = 'Gagal: $e');
    } finally {
      if (mounted) setState(() => sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(daftar ? 'Daftar Akun' : 'Masuk'),
          backgroundColor: _hijau, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const Icon(Icons.park, size: 72, color: _hijau),
        const SizedBox(height: 24),
        TextField(controller: email, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        TextField(controller: sandi, obscureText: true,
            decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
        if (pesan != null) ...[
          const SizedBox(height: 16),
          Text(pesan!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
        ],
        const SizedBox(height: 24),
        FilledButton(
          onPressed: sibuk ? null : _kirim,
          style: FilledButton.styleFrom(backgroundColor: _hijau,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
          child: Text(sibuk ? 'Memproses...' : (daftar ? 'Daftar' : 'Masuk'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        ),
        TextButton(
          onPressed: () => setState(() => daftar = !daftar),
          child: Text(daftar ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar',
              style: const TextStyle(color: _hijau, fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  }
}
