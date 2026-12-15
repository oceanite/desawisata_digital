// UC-12 | WBS 3.3.3 — isi QR reservasi & pembacaan hasil pindai.
// QR berisi URL halaman verifikasi publik (web-verify) + token acak
// 128-bit, sehingga kamera HP wisatawan langsung membuka halaman
// verifikasi tanpa aplikasi. Tanpa VERIFY_URL, QR hanya berisi token.
// QR TIDAK memuat nama / no HP pemesan (BR-08).

/// Status yang dianggap reservasi sah (sama dengan RPC verifikasi_qr).
const statusTerverifikasi = {'dipesan', 'check_in', 'check_out'};

String isiQr(String token, String verifyUrl) {
  if (verifyUrl.isEmpty) return token;
  final dasar = Uri.parse(verifyUrl);
  return dasar.replace(queryParameters: {...dasar.queryParameters, 't': token}).toString();
}

final _polaToken = RegExp(r'^[0-9A-Za-z_-]{16,128}$');

/// Ambil token dari hasil pindai: URL `...?t=TOKEN` atau token mentah.
/// Mengembalikan null bila bukan QR DesaWisata.
String? ekstrakToken(String? mentah) {
  final s = mentah?.trim() ?? '';
  if (s.isEmpty) return null;
  final uri = Uri.tryParse(s);
  if (uri != null && uri.hasScheme) {
    final t = uri.queryParameters['t'] ?? uri.queryParameters['token'];
    return (t != null && _polaToken.hasMatch(t)) ? t : null;
  }
  return _polaToken.hasMatch(s) ? s : null;
}

class HasilVerifikasi {
  const HasilVerifikasi({
    required this.terverifikasi,
    required this.sumber,
    this.namaHomestay,
    this.desa,
    this.kecamatan,
    this.checkin,
    this.checkout,
    this.status,
    this.reservasiId,
    this.homestayId,
    this.jumlahTamuDipesan,
  });

  final bool terverifikasi;

  /// 'lokal' (data di perangkat) | 'server' (RPC) | 'tidak_ditemukan'
  final String sumber;
  final String? namaHomestay;
  final String? desa;
  final String? kecamatan;
  final DateTime? checkin;
  final DateTime? checkout;
  final String? status;
  final String? reservasiId;
  final String? homestayId;
  final int? jumlahTamuDipesan;

  /// Tamu seharusnya sedang menginap pada [hari] (checkin ≤ hari < checkout).
  bool berlakuPada(DateTime hari) {
    if (!terverifikasi || checkin == null || checkout == null) return false;
    final h = DateTime(hari.year, hari.month, hari.day);
    return !h.isBefore(checkin!) && h.isBefore(checkout!);
  }
}
