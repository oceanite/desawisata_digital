// UC-10 / UC-11 | WBS 3.3.4 — logika murni kapasitas & inspeksi mutu.
//   • puncakTerisi: jumlah tamu tertinggi yang menginap bersamaan pada
//     satu malam mulai hari ini (peringatan saat kapasitas diturunkan).
//   • terdaftarPada: tamu terdaftar pada satu malam (patokan inspeksi).
//   • kompresBertahap: turunkan mutu/ukuran JPEG sampai < 200 KB.
import 'dart:typed_data';

import 'kapasitas.dart';

const labelHasilInspeksi = {
  'sesuai': 'Sesuai',
  'tidak_sesuai': 'Tidak sesuai',
};

/// Batas ukuran foto inspeksi (spesifikasi: dikompres < 200 KB).
const batasFotoByte = 200 * 1024;

/// Path objek di bucket Storage "inspeksi".
String pathFotoServer(String homestayId, String inspeksiId) => '$homestayId/$inspeksiId.jpg';

/// Jumlah tamu reservasi aktif yang menginap pada malam [tanggal].
int terdaftarPada({
  required String homestayId,
  required DateTime tanggal,
  required Iterable<Pemakaian> pemakaian,
}) {
  final besok = tanggal.add(const Duration(days: 1));
  final perId = <String, int>{};
  for (final p in pemakaian) {
    if (p.homestayId != homestayId || !statusAktif.contains(p.status)) continue;
    if (p.checkin.isBefore(besok) && p.checkout.isAfter(tanggal)) perId[p.id] = p.tamu;
  }
  return perId.values.fold(0, (a, b) => a + b);
}

/// Jumlah tamu tertinggi yang menginap bersamaan pada satu malam, untuk
/// reservasi aktif yang belum selesai per [dari]. Sapuan peristiwa:
/// check-out (−) diproses sebelum check-in (+) pada tanggal yang sama.
int puncakTerisi({
  required String homestayId,
  required DateTime dari,
  required Iterable<Pemakaian> pemakaian,
}) {
  final perId = <String, Pemakaian>{};
  for (final p in pemakaian) {
    if (p.homestayId != homestayId || !statusAktif.contains(p.status)) continue;
    if (!p.checkout.isAfter(dari)) continue;
    perId[p.id] = p;
  }
  final peristiwa = <(DateTime, int)>[];
  for (final p in perId.values) {
    peristiwa.add((p.checkin.isBefore(dari) ? dari : p.checkin, p.tamu));
    peristiwa.add((p.checkout, -p.tamu));
  }
  peristiwa.sort((a, b) {
    final c = a.$1.compareTo(b.$1);
    return c != 0 ? c : a.$2.compareTo(b.$2); // negatif (keluar) dulu
  });
  var kini = 0, puncak = 0;
  for (final (_, d) in peristiwa) {
    kini += d;
    if (kini > puncak) puncak = kini;
  }
  return puncak;
}

/// Saran hasil inspeksi dari jumlah tamu yang ditemukan di lokasi.
String saranHasil({required int tamuDitemukan, required int kapasitasMaks}) =>
    tamuDitemukan > kapasitasMaks ? 'tidak_sesuai' : 'sesuai';

class GalatFoto implements Exception {
  GalatFoto(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

/// Fungsi kompresi: sisi terpendek target (px) & mutu JPEG (0–100).
typedef Kompresor = Future<Uint8List?> Function(int sisi, int mutu);

/// Urutan percobaan: mutu turun dulu, lalu resolusi. Foto bukti cukup
/// terbaca pada 480 px; RAM 2 GB tetap aman karena sekali satu gambar.
const tahapKompresi = <(int, int)>[
  (1280, 80), (1280, 65), (1080, 55), (960, 50), (800, 45), (640, 40), (480, 35),
];

/// Kompres bertahap sampai ukurannya < [batas]. Gagal → [GalatFoto].
Future<Uint8List> kompresBertahap(Kompresor kompres, {int batas = batasFotoByte}) async {
  for (final (sisi, mutu) in tahapKompresi) {
    final hasil = await kompres(sisi, mutu);
    if (hasil == null || hasil.isEmpty) {
      throw GalatFoto('Foto tidak bisa dibaca. Coba ambil ulang.');
    }
    if (hasil.lengthInBytes < batas) return hasil;
  }
  throw GalatFoto('Foto terlalu besar meski sudah dikompres. Coba ambil ulang dari jarak lebih dekat.');
}
