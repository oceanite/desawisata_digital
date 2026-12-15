// UC-01 / UC-02 / UC-12 — pembuat id & kode di klien (offline).
// Kode bentrok antar-perangkat offline diberi sufiks oleh trigger server.
import 'dart:math';

import 'package:uuid/uuid.dart';

final _acak = Random.secure();
const _uuid = Uuid();
// tanpa huruf/angka yang mudah tertukar (0/O, 1/I/L)
const _alfabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';

String idBaru() => _uuid.v4();

String _acakTeks(int n) => List.generate(n, (_) => _alfabet[_acak.nextInt(_alfabet.length)]).join();

/// RSV-YYYYMMDD-XXXX (tanggal check-in + 4 karakter acak).
String kodeReservasi(DateTime checkin) {
  final t = '${checkin.year.toString().padLeft(4, '0')}'
      '${checkin.month.toString().padLeft(2, '0')}'
      '${checkin.day.toString().padLeft(2, '0')}';
  return 'RSV-$t-${_acakTeks(4)}';
}

/// Token QR 128-bit acak (32 heksadesimal) — tak bisa ditebak (UC-12).
String tokenQr() =>
    List.generate(16, (_) => _acak.nextInt(256).toRadixString(16).padLeft(2, '0')).join();

const singkatanProvinsi = {
  'Bali': 'BLI',
  'DI Yogyakarta': 'YOG',
  'Nusa Tenggara Barat': 'LTB',
  'Jawa Tengah': 'JTG',
  'Jawa Timur': 'JTM',
  'Nusa Tenggara Timur': 'NTT',
};

/// `HS-{PROV}-NNNN`, nomor urut berikutnya dari kode lokal yang sudah ada.
String kodeHomestay(String provinsi, Iterable<String> kodeAda) {
  final p = singkatanProvinsi[provinsi] ??
      provinsi.replaceAll(RegExp('[^A-Za-z]'), '').toUpperCase().padRight(3, 'X').substring(0, 3);
  final pola = RegExp('^HS-$p-(\\d{4})');
  var maks = 0;
  for (final k in kodeAda) {
    final m = pola.firstMatch(k);
    if (m != null) maks = max(maks, int.parse(m[1]!));
  }
  return 'HS-$p-${(maks + 1).toString().padLeft(4, '0')}';
}
