// UC-11 | WBS 3.3.4 — foto inspeksi disimpan di direktori privat aplikasi
// sampai terunggah (dan sesudahnya, agar tetap bisa dilihat offline).
// Ikut dihapus saat keluar / ganti pengguna, seperti data lokal lainnya.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

final direktoriFotoProvider = FutureProvider<Directory>((ref) async {
  final dasar = await getApplicationSupportDirectory();
  final d = Directory('${dasar.path}${Platform.pathSeparator}foto_inspeksi');
  await d.create(recursive: true);
  return d;
});

File berkasFoto(Directory dir, String inspeksiId) =>
    File('${dir.path}${Platform.pathSeparator}$inspeksiId.jpg');

/// Hapus semua foto lokal (dipanggil bersama AppDatabase.kosongkan).
Future<void> hapusFotoLokal(Ref ref) async {
  try {
    final d = await ref.read(direktoriFotoProvider.future);
    if (await d.exists()) await d.delete(recursive: true);
    ref.invalidate(direktoriFotoProvider);
  } on Exception {
    // tidak ada direktori / plugin tidak tersedia → tidak ada yang dihapus
  }
}
