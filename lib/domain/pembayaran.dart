// UC-07 / UC-08 / UC-09 | WBS 3.3.6 — BR-05 mesin status pembayaran di
// klien (cermin trigger pembayaran_sebelum_update; server penentu akhir).
//   diajukan → disetujui → dibayar        (keuangan / admin)
//   diajukan → ditolak (alasan wajib)     (keuangan / admin)
//   ditolak  → diajukan (ajukan ulang)    (pengelola / pendamping / admin)
// Pengajuan baru hanya untuk reservasi yang sudah check_out.

const labelStatusBayar = {
  'diajukan': 'Diajukan',
  'disetujui': 'Disetujui',
  'ditolak': 'Ditolak',
  'dibayar': 'Dibayar',
};

const peranKeuangan = {'keuangan', 'admin'};
const peranPengaju = {'pengelola', 'pendamping', 'admin'};

bool transisiBayarSah(String dari, String ke, String peran) => switch ((dari, ke)) {
      ('diajukan', 'disetujui') || ('disetujui', 'dibayar') || ('diajukan', 'ditolak') =>
        peranKeuangan.contains(peran),
      ('ditolak', 'diajukan') => peranPengaju.contains(peran),
      _ => false,
    };

/// Sudah berapa lama menunggu di antrean (sejak diajukan / disetujui).
Duration umurAntrean(DateTime sejak, DateTime sekarang) => sekarang.difference(sejak);

/// "Merah" bila menunggu LEBIH dari [batasHari] hari (pengaturan, default 2).
bool terlambat(DateTime sejak, DateTime sekarang, int batasHari) =>
    umurAntrean(sejak, sekarang) > Duration(days: batasHari);

/// Teks umur yang mudah dibaca: "baru saja", "5 jam", "3 hari".
String teksUmur(Duration d) {
  if (d.inHours < 1) return 'baru saja';
  if (d.inHours < 24) return '${d.inHours} jam';
  return '${d.inDays} hari';
}

/// Lama pembayaran = tanggal dibayar − tanggal check-out (hari kalender),
/// indikator "median_hari_bayar" dashboard UC-16.
int hariSampaiDibayar(DateTime checkout, DateTime dibayarAt) {
  final b = dibayarAt.toLocal();
  return DateTime(b.year, b.month, b.day).difference(DateTime(checkout.year, checkout.month, checkout.day)).inDays;
}

/// Urutan antrean: tertua dulu (yang paling lama menunggu di atas).
List<T> urutkanTertua<T>(Iterable<T> items, DateTime? Function(T) sejak) {
  final l = items.toList();
  l.sort((a, b) {
    final x = sejak(a), y = sejak(b);
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return x.compareTo(y);
  });
  return l;
}
