// UC-11 | WBS 3.3.4 — ambil foto bukti inspeksi (kamera / galeri) lalu
// kompres bertahap sampai < 200 KB SEBELUM disimpan, agar unggah ringan
// di sinyal lemah. Disuntikkan lewat provider supaya bisa ditiru di tes.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/inspeksi.dart';

typedef PengambilFoto = Future<Uint8List?> Function(ImageSource sumber);

final pengambilFotoProvider = Provider<PengambilFoto>((_) => ambilFotoTerkompres);

Future<Uint8List?> ambilFotoTerkompres(ImageSource sumber) async {
  final XFile? x;
  try {
    x = await ImagePicker().pickImage(
      source: sumber,
      // batasi di sumbernya: hemat memori pada HP RAM 2 GB
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 90,
      requestFullMetadata: false,
    );
  } on Exception {
    throw GalatFoto(sumber == ImageSource.camera
        ? 'Kamera tidak bisa dibuka. Periksa izin kamera di pengaturan HP.'
        : 'Galeri tidak bisa dibuka.');
  }
  if (x == null) return null; // dibatalkan pengguna
  final path = x.path;
  try {
    return await kompresBertahap((sisi, mutu) => FlutterImageCompress.compressWithFile(
          path,
          minWidth: sisi,
          minHeight: sisi,
          quality: mutu,
          keepExif: false, // buang lokasi GPS & data perangkat
        ));
  } finally {
    // salinan sementara dari image_picker tidak dibutuhkan lagi
    try {
      await File(path).delete();
    } on Exception {
      // berkas galeri asli / sudah terhapus
    }
  }
}
