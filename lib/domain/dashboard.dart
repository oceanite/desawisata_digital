// UC-16 | WBS 3.3.7 — baris hasil RPC dashboard_mov (dihitung server,
// hanya admin). Nilai null = belum ada data untuk indikator itu.

class BarisDashboard {
  const BarisDashboard({
    required this.kecamatan,
    required this.bulan,
    required this.jumlahReservasi,
    this.selisihPct,
    this.medianHariBayar,
    this.pctPelanggaran,
    this.pctMandiri,
    this.pctAgenAktif,
  });

  final String kecamatan;
  final String bulan; // YYYY-MM-01
  final int jumlahReservasi;
  final double? selisihPct;
  final double? medianHariBayar;
  final double? pctPelanggaran;
  final double? pctMandiri;
  final double? pctAgenAktif;

  factory BarisDashboard.dariJson(Map<String, dynamic> m) {
    double? d(Object? v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
    return BarisDashboard(
      kecamatan: '${m['kecamatan']}',
      bulan: '${m['bulan']}'.substring(0, 10),
      jumlahReservasi: (d(m['jumlah_reservasi']) ?? 0).round(),
      selisihPct: d(m['selisih_pct']),
      medianHariBayar: d(m['median_hari_bayar']),
      pctPelanggaran: d(m['pct_pelanggaran']),
      pctMandiri: d(m['pct_mandiri']),
      pctAgenAktif: d(m['pct_agen_aktif']),
    );
  }

  Map<String, Object?> keCsv() => {
        'kecamatan': kecamatan,
        'bulan': bulan.substring(0, 7),
        'jumlah_reservasi': jumlahReservasi,
        'selisih_tamu_pct': selisihPct,
        'median_hari_bayar': medianHariBayar,
        'pct_pelanggaran': pctPelanggaran,
        'pct_mandiri': pctMandiri,
        'pct_agen_aktif': pctAgenAktif,
      };
}

/// Definisi indikator untuk tampilan (label, satuan, penjelasan rumus).
typedef Indikator = ({String label, String satuan, String rumus, double? Function(BarisDashboard) nilai});

final daftarIndikator = <Indikator>[
  (
    label: 'Selisih tamu',
    satuan: '%',
    rumus: 'Σ|dipesan − datang| ÷ Σ dipesan (reservasi selesai, bulan check-out)',
    nilai: (b) => b.selisihPct,
  ),
  (
    label: 'Median waktu bayar',
    satuan: ' hari',
    rumus: 'median(dibayar − tanggal check-out), bulan check-out',
    nilai: (b) => b.medianHariBayar,
  ),
  (
    label: 'Pelanggaran inspeksi',
    satuan: '%',
    rumus: 'inspeksi tidak sesuai ÷ total inspeksi',
    nilai: (b) => b.pctPelanggaran,
  ),
  (
    label: 'Reservasi mandiri',
    satuan: '%',
    rumus: 'reservasi yang dicatat sendiri (bukan diwakilkan pendamping) ÷ total reservasi',
    nilai: (b) => b.pctMandiri,
  ),
  (
    label: 'Agen aktif',
    satuan: '%',
    rumus: 'agen dengan ≥1 reservasi bulan itu ÷ total agen aktif',
    nilai: (b) => b.pctAgenAktif,
  ),
];

String teksIndikator(double? v, String satuan) {
  if (v == null) return '–';
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  return '${s.replaceAll('.', ',')}$satuan';
}

/// Rentang bulan untuk parameter RPC: [n] bulan terakhir s.d. bulan [kini].
({DateTime dari, DateTime sampai}) rentangBulan(DateTime kini, int n) {
  final sampai = DateTime(kini.year, kini.month, 1);
  final dari = DateTime(kini.year, kini.month - (n - 1), 1);
  return (dari: dari, sampai: sampai);
}
