// UC-14 | WBS 3.3.5 — laporan komisi agen, dikelompokkan per bulan
// check-in. Komisi "diperoleh" = reservasi selesai (check_out); "berjalan"
// = dipesan / menginap / perlu ditinjau; reservasi batal tidak berkomisi.

typedef ItemKomisi = ({String id, String status, String tglCheckin, double komisi, double total});

class RingkasanBulan {
  RingkasanBulan(this.bulan);

  /// 'YYYY-MM'
  final String bulan;
  double diperoleh = 0;
  double berjalan = 0;
  double omzet = 0; // total reservasi tidak batal
  int reservasi = 0; // tidak batal
  int batal = 0;

  double get semua => diperoleh + berjalan;
}

const _berjalan = {'dipesan', 'check_in', 'perlu_tinjau'};

/// Ringkasan per bulan, terbaru dulu.
List<RingkasanBulan> ringkasKomisi(Iterable<ItemKomisi> items) {
  final per = <String, RingkasanBulan>{};
  for (final r in items) {
    final b = per.putIfAbsent(r.tglCheckin.substring(0, 7), () => RingkasanBulan(r.tglCheckin.substring(0, 7)));
    if (r.status == 'dibatalkan') {
      b.batal++;
      continue;
    }
    b.reservasi++;
    b.omzet += r.total;
    if (r.status == 'check_out') {
      b.diperoleh += r.komisi;
    } else if (_berjalan.contains(r.status)) {
      b.berjalan += r.komisi;
    }
  }
  return per.values.toList()..sort((a, b) => b.bulan.compareTo(a.bulan));
}
