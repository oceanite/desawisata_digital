// UC-02 / UC-03 / UC-13 | WBS 3.3.2 — operasi reservasi, offline penuh.
// Validasi BR-01 (kapasitas) & BR-02 (tanggal) dilakukan di sini SEBELUM
// menyimpan; nilai tarif BR-03 dihitung untuk tampilan offline.
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../domain/kapasitas.dart';
import '../../domain/kode.dart';
import '../../domain/status.dart';
import '../../domain/tarif.dart';
import '../../providers.dart';
import '../db/database.dart';

class GalatValidasi implements Exception {
  GalatValidasi(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

final reservasiRepoProvider = Provider<ReservasiRepo>(ReservasiRepo.new);

class ReservasiRepo {
  ReservasiRepo(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);

  /// UC-02 / UC-13 — catat reservasi baru. Mengembalikan rekam lokal.
  Future<Reservasi> buat({
    required Profil saya,
    required Homestay homestay,
    required DateTime checkin,
    required DateTime checkout,
    required int tamu,
    required String namaPemesan,
    String? hpPemesan,
    required Iterable<Pemakaian> pemakaian,
    required Iterable<PeriodeMusim> musim,
    required double persenKomisi,
  }) async {
    // BR-02
    if (!checkout.isAfter(checkin)) {
      throw GalatValidasi('Tanggal check-out harus setelah tanggal check-in.');
    }
    if (checkin.isBefore(hariIni()) && saya.peran != 'admin') {
      throw GalatValidasi('Tanggal check-in sudah lewat. Hanya admin yang boleh mencatat tanggal lampau.');
    }
    if (tamu < 1) throw GalatValidasi('Jumlah tamu minimal 1.');
    if (namaPemesan.trim().isEmpty) throw GalatValidasi('Nama pemesan wajib diisi.');

    // BR-01
    final kap = cekKapasitas(
      kapasitasMaks: homestay.kapasitasMaks,
      homestayId: homestay.id,
      checkin: checkin,
      checkout: checkout,
      tamuBaru: tamu,
      pemakaian: pemakaian,
    );
    if (!kap.cukup) throw GalatValidasi(kap.pesan);

    final agen = saya.peran == 'agen';
    final tarif = hitungTarif(
      tarifDasar: homestay.tarifDasar,
      checkin: checkin,
      checkout: checkout,
      musim: musim,
      persenKomisi: persenKomisi,
      adaAgen: agen,
    );

    // UC-13: pendamping & admin mencatat ATAS NAMA pengelola homestay
    final atasNama = switch (saya.peran) {
      'pendamping' || 'admin' => homestay.pengelolaId,
      _ => saya.id,
    };

    final r = Reservasi(
      id: idBaru(),
      kode: kodeReservasi(checkin),
      homestayId: homestay.id,
      agenId: agen ? saya.id : null,
      tglCheckin: tglIso(checkin),
      tglCheckout: tglIso(checkout),
      jumlahTamuDipesan: tamu,
      namaPemesan: namaPemesan.trim(),
      hpPemesan: (hpPemesan?.trim().isEmpty ?? true) ? null : hpPemesan!.trim(),
      total: tarif.total,
      komisi: tarif.komisi,
      bagianPengelola: tarif.bagianPengelola,
      status: 'dipesan',
      qrToken: tokenQr(),
      dibuatOleh: saya.id,
      atasNama: atasNama,
      createdAt: DateTime.now(),
    );
    await ref.read(penulisProvider).sisipkan(_db.reservasiTbl, r);
    return r;
  }

  Future<void> _ubahStatus(Profil saya, Reservasi r, String ke, {int? datang}) async {
    if (!peranPengubahReservasi.contains(saya.peran)) {
      throw GalatValidasi('Peran Anda tidak boleh mengubah status reservasi.');
    }
    if (!transisiSah(r.status, ke, saya.peran)) {
      throw GalatValidasi('Status "${labelStatusReservasi[r.status]}" tidak bisa diubah menjadi '
          '"${labelStatusReservasi[ke]}".');
    }
    final kolom = ['status'];
    var baru = r.copyWith(status: ke);
    if (datang != null) {
      if (datang < 0) throw GalatValidasi('Jumlah tamu datang tidak valid.');
      baru = baru.copyWith(jumlahTamuDatang: Value(datang));
      kolom.add('jumlah_tamu_datang');
    }
    await ref.read(penulisProvider).ubah(_db.reservasiTbl, baru, kolom);
  }

  /// UC-03 — check-in wajib mencatat jumlah tamu yang benar-benar datang.
  Future<void> checkIn(Profil saya, Reservasi r, int datang) =>
      _ubahStatus(saya, r, 'check_in', datang: datang);

  /// UC-03 — check-out; jumlah tamu datang boleh dikoreksi.
  Future<void> checkOut(Profil saya, Reservasi r, int datang) =>
      _ubahStatus(saya, r, 'check_out', datang: datang);

  Future<void> batalkan(Profil saya, Reservasi r) => _ubahStatus(saya, r, 'dibatalkan');

  /// Admin memutuskan reservasi 'perlu_tinjau' (BR-07).
  Future<void> putuskanTinjau(Profil saya, Reservasi r, {required bool terima}) =>
      _ubahStatus(saya, r, terima ? 'dipesan' : 'dibatalkan');
}
