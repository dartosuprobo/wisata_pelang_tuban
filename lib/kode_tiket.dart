import 'package:supabase_flutter/supabase_flutter.dart';

/// WP-20270102-0001, nomor urut per hari supaya mudah dilacak.
Future<String> buatKodeTiket() async {
  final n = DateTime.now();
  final prefix = 'WP-${n.year}${n.month.toString().padLeft(2, '0')}'
      '${n.day.toString().padLeft(2, '0')}-';
  final rows = await Supabase.instance.client
      .from('pemesanan').select('kode').like('kode', '$prefix%');
  final urut = (rows.length + 1).toString().padLeft(4, '0');
  return '$prefix$urut';
}
