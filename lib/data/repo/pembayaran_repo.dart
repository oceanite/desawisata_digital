// UC-07 / UC-08 | WBS 3.3.6 — pengajuan pencairan & approval keuangan,
// offline penuh. Jumlah, stempel waktu, dan penyetuju diisi di perangkat
// hanya untuk tampilan; trigger server menetapkan nilai resminya
// (jumlah = bagian_pengelola reservasi, *_at = now(), disetujui_oleh =
// auth.uid()). Yang dikirim pada perubahan hanya status (+ alasan tolak).
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/kode.dart';
import '../../domain/pembayaran.dart';
import '../../providers.dart';
import '../db/database.dart';
import 'reservasi_repo.dart' show GalatValidasi;

final pembayaranRepoProvider = Provider<PembayaranRepo>(PembayaranRepo.new);

class PembayaranRepo {
  PembayaranRepo(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);

  /// UC-07 — ajukan pencairan bagian pengelola untuk reservasi yang sudah
  /// check-out. Bila pengajuan sebelumnya ditolak, diajukan ulang.
  Future<Pembayaran> ajukan(Profil saya, Reservasi r, {Pembayaran? ada}) async {
    if (!peranPengaju.contains(saya.peran)) {
      throw GalatValidasi('Hanya pengelola, pendamping, atau admin yang boleh mengajukan pencairan.');
    }
    if (r.status != 'check_out') {
      throw GalatValidasi('Pencairan hanya bisa diajukan setelah tamu check-out.');
    }
    final sekarang = DateTime.now();
    if (ada != null) {
      if (ada.status != 'ditolak') {
        throw GalatValidasi('Pencairan untuk ${r.kode} sudah ${labelStatusBayar[ada.status]?.toLowerCase()}.');
      }
      final baru = ada.copyWith(
        status: 'diajukan',
        jumlah: r.bagianPengelola,
        diajukanAt: Value(sekarang),
        disetujuiAt: const Value(null),
        disetujuiOleh: const Value(null),
        alasanTolak: const Value(null),
      );
      await ref.read(penulisProvider).ubah(_db.pembayaranTbl, baru, const ['status']);
      return baru;
    }
    final p = Pembayaran(
      id: idBaru(),
      reservasiId: r.id,
      jumlah: r.bagianPengelola,
      status: 'diajukan',
      diajukanAt: sekarang,
      createdAt: sekarang,
    );
    await ref.read(penulisProvider).sisipkan(_db.pembayaranTbl, p);
    return p;
  }

  Future<void> _ubah(Profil saya, Pembayaran p, String ke, Pembayaran Function(Pembayaran) isi,
      List<String> kolom) async {
    if (!transisiBayarSah(p.status, ke, saya.peran)) {
      throw GalatValidasi(peranKeuangan.contains(saya.peran)
          ? 'Pembayaran berstatus "${labelStatusBayar[p.status]}" tidak bisa diubah menjadi "${labelStatusBayar[ke]}".'
          : 'Hanya bagian keuangan atau admin yang boleh memproses pencairan.');
    }
    await ref.read(penulisProvider).ubah(_db.pembayaranTbl, isi(p.copyWith(status: ke)), kolom);
  }

  /// UC-08 — setujui pengajuan.
  Future<void> setujui(Profil saya, Pembayaran p) => _ubah(saya, p, 'disetujui',
      (b) => b.copyWith(disetujuiAt: Value(DateTime.now()), disetujuiOleh: Value(saya.id)), const ['status']);

  /// UC-08 — tolak pengajuan; alasan wajib (BR-05).
  Future<void> tolak(Profil saya, Pembayaran p, String alasan) async {
    final a = alasan.trim();
    if (a.isEmpty) throw GalatValidasi('Alasan penolakan wajib diisi.');
    await _ubah(saya, p, 'ditolak', (b) => b.copyWith(alasanTolak: Value(a), disetujuiOleh: Value(saya.id)),
        const ['status', 'alasan_tolak']);
  }

  /// UC-08 — tandai sudah ditransfer ke pengelola.
  Future<void> tandaiDibayar(Profil saya, Pembayaran p) =>
      _ubah(saya, p, 'dibayar', (b) => b.copyWith(dibayarAt: Value(DateTime.now())), const ['status']);
}
