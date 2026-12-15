// UC-02 | WBS 3.3.2 — BR-01 validasi kapasitas di klien SEBELUM menyimpan.
// Jumlah tamu semua reservasi aktif (dipesan / check_in / perlu_tinjau)
// yang tanggalnya beririsan + tamu baru tidak boleh > kapasitas_maks.
// Sumber data: reservasi lokal + okupansi anonim (untuk agen), digabung
// per id. Rumus sama dengan trigger server BR-07.

const statusAktif = {'dipesan', 'check_in', 'perlu_tinjau'};

typedef Pemakaian = ({
  String id,
  String homestayId,
  DateTime checkin,
  DateTime checkout,
  int tamu,
  String status,
});

class HasilKapasitas {
  const HasilKapasitas({required this.kapasitas, required this.terisi, required this.tamuBaru});

  final int kapasitas;
  final int terisi;
  final int tamuBaru;

  int get sisa => (kapasitas - terisi).clamp(0, kapasitas);
  bool get cukup => terisi + tamuBaru <= kapasitas;

  String get pesan => cukup
      ? 'Kapasitas cukup: sisa $sisa dari $kapasitas tamu'
      : 'Kapasitas tidak cukup: sisa $sisa tamu pada tanggal tersebut (maks. $kapasitas). '
          'Kurangi jumlah tamu atau pilih tanggal lain.';
}

HasilKapasitas cekKapasitas({
  required int kapasitasMaks,
  required String homestayId,
  required DateTime checkin,
  required DateTime checkout,
  required int tamuBaru,
  required Iterable<Pemakaian> pemakaian,
  String? kecualiId,
}) {
  final terpakai = <String, int>{};
  for (final p in pemakaian) {
    if (p.homestayId != homestayId || p.id == kecualiId) continue;
    if (!statusAktif.contains(p.status)) continue;
    final beririsan = p.checkin.isBefore(checkout) && p.checkout.isAfter(checkin);
    if (beririsan) terpakai[p.id] = p.tamu; // per id → tidak terhitung ganda
  }
  return HasilKapasitas(
    kapasitas: kapasitasMaks,
    terisi: terpakai.values.fold(0, (a, b) => a + b),
    tamuBaru: tamuBaru,
  );
}
