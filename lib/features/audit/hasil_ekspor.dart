// NFR | WBS 3.3.8 — jalankan ekspor CSV lalu tampilkan lokasi berkasnya.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database.dart';
import '../../data/repo/laporan_repo.dart';
import '../../providers.dart';

Future<File?> eksporDanTampilkan(
  BuildContext context,
  WidgetRef ref,
  Future<File> Function(LaporanRepo repo, Profil saya) kerja,
) async {
  final saya = ref.read(profilSayaProvider).value;
  if (saya == null) return null;
  final pesan = ScaffoldMessenger.of(context);
  try {
    final f = await kerja(ref.read(laporanRepoProvider), saya);
    if (!context.mounted) return f;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded, size: 48),
        title: const Text('Berkas CSV tersimpan'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Buka lewat aplikasi File / Pengelola Berkas di folder:', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          SelectableText(f.path, style: const TextStyle(fontSize: 14, fontFamily: 'monospace')),
          const SizedBox(height: 8),
          const Text('Berkas berisi data pribadi tamu & pengguna; bagikan hanya ke pihak yang berwenang.',
              style: TextStyle(fontSize: 14, color: Colors.black54)),
        ]),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: f.path)),
            child: const Text('Salin lokasi'),
          ),
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup')),
        ],
      ),
    );
    return f;
  } on GalatLaporan catch (e) {
    pesan.showSnackBar(SnackBar(content: Text(e.pesan)));
  } on FileSystemException catch (e) {
    pesan.showSnackBar(SnackBar(content: Text('Gagal menyimpan berkas: ${e.message}')));
  }
  return null;
}
