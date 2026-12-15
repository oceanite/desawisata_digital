// UC-06 | WBS 3.3.5 — BR-03 perhitungan tarif di klien (tampilan offline).
// Rumus SAMA dengan fungsi server public.hitung_tarif; nilai resmi tetap
// dihitung ulang trigger server saat sinkron.
//   total  = tarif_dasar × jumlah_malam × faktor_musim
//            (faktor TERTINGGI musim yang beririsan dg malam inap, default 1.0)
//   komisi = total × persen_komisi / 100 bila ada agen, selain itu 0
//   bagian_pengelola = total − komisi

typedef PeriodeMusim = ({String nama, DateTime mulai, DateTime selesai, double faktor});

class RincianTarif {
  const RincianTarif({
    required this.tarifDasar,
    required this.malam,
    required this.faktor,
    required this.namaMusim,
    required this.persenKomisi,
    required this.total,
    required this.komisi,
    required this.bagianPengelola,
  });

  final double tarifDasar;
  final int malam;
  final double faktor;
  final String? namaMusim;
  final double persenKomisi;
  final double total;
  final double komisi;
  final double bagianPengelola;
}

double _bulat2(double x) => (x * 100).roundToDouble() / 100;

DateTime _tgl(DateTime d) => DateTime(d.year, d.month, d.day);

RincianTarif hitungTarif({
  required double tarifDasar,
  required DateTime checkin,
  required DateTime checkout,
  required Iterable<PeriodeMusim> musim,
  required double persenKomisi,
  required bool adaAgen,
}) {
  final ci = _tgl(checkin), co = _tgl(checkout);
  final malam = co.difference(ci).inDays;
  final malamTerakhir = co.subtract(const Duration(days: 1));

  var faktor = 1.0;
  String? nama;
  for (final m in musim) {
    final beririsan = !_tgl(m.mulai).isAfter(malamTerakhir) && !_tgl(m.selesai).isBefore(ci);
    if (beririsan && (nama == null || m.faktor > faktor)) {
      faktor = m.faktor;
      nama = m.nama;
    }
  }

  final total = _bulat2(tarifDasar * (malam < 0 ? 0 : malam) * faktor);
  final komisi = adaAgen ? _bulat2(total * persenKomisi / 100) : 0.0;
  return RincianTarif(
    tarifDasar: tarifDasar,
    malam: malam,
    faktor: faktor,
    namaMusim: nama,
    persenKomisi: adaAgen ? persenKomisi : 0,
    total: total,
    komisi: komisi,
    bagianPengelola: _bulat2(total - komisi),
  );
}

// ---------------------------------------------------------------------
// UC-05 | WBS 3.3.5 — validasi musim (cermin CHECK tabel musim).
// ---------------------------------------------------------------------

/// Batas wajar faktor musim di aplikasi (server hanya mensyaratkan > 0).
const faktorMin = 0.5;
const faktorMaks = 3.0;

/// Pesan galat, atau null bila sah.
String? periksaMusim({required String nama, required DateTime? mulai, required DateTime? selesai, required double? faktor}) {
  if (nama.trim().isEmpty) return 'Nama musim wajib diisi.';
  if (mulai == null || selesai == null) return 'Pilih tanggal mulai dan selesai musim.';
  if (_tgl(selesai).isBefore(_tgl(mulai))) return 'Tanggal selesai tidak boleh sebelum tanggal mulai.';
  if (faktor == null || faktor < faktorMin || faktor > faktorMaks) {
    return 'Faktor musim harus antara ${faktorMin.toString().replaceAll('.', ',')} '
        'dan ${faktorMaks.toString().replaceAll('.', ',')}.';
  }
  return null;
}

/// Musim lain yang tanggalnya beririsan (boleh; faktor tertinggi yang dipakai).
List<PeriodeMusim> musimBeririsan(DateTime mulai, DateTime selesai, Iterable<PeriodeMusim> lain) => [
      for (final m in lain)
        if (!_tgl(m.mulai).isAfter(_tgl(selesai)) && !_tgl(m.selesai).isBefore(_tgl(mulai))) m,
    ];

/// Persen komisi 0–100 (cermin CHECK pengaturan.persen_komisi_default).
String? periksaPersenKomisi(double? p) =>
    p == null || p < 0 || p > 100 ? 'Persen komisi harus antara 0 dan 100.' : null;
