// UC-05 | WBS 3.3.5 — kelola tarif dasar, musim, dan komisi (admin),
// offline penuh lewat PenulisLokal. Perubahan hanya berlaku untuk
// reservasi BARU: trigger server membekukan nilai uang reservasi lama
// (BR-03) kecuali tanggalnya berubah. RLS musim_admin / pengaturan_admin
// / trigger homestays tetap penentu akhir.
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../domain/kode.dart';
import '../../domain/tarif.dart';
import '../../providers.dart';
import '../db/database.dart';
import 'reservasi_repo.dart' show GalatValidasi;

final tarifRepoProvider = Provider<TarifRepo>(TarifRepo.new);

class TarifRepo {
  TarifRepo(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);

  void _wajibAdmin(Profil saya) {
    if (saya.peran != 'admin') throw GalatValidasi('Hanya admin koperasi yang boleh mengubah tarif, musim, dan komisi.');
  }

  /// Komisi default & batas hari approval (satu baris pengaturan).
  Future<void> simpanPengaturan(Profil saya, {required double? persenKomisi, required int batasHari}) async {
    _wajibAdmin(saya);
    final g = periksaPersenKomisi(persenKomisi);
    if (g != null) throw GalatValidasi(g);
    if (batasHari < 1) throw GalatValidasi('Batas hari approval minimal 1 hari.');

    // baris tertua = yang dipakai server (hitung_tarif: order by created_at)
    final lama = await (_db.select(_db.pengaturanTbl)
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(1))
        .getSingleOrNull();
    final penulis = ref.read(penulisProvider);
    if (lama == null) {
      await penulis.sisipkan(
        _db.pengaturanTbl,
        Pengaturan(
            id: idBaru(), persenKomisiDefault: persenKomisi!, batasHariApproval: batasHari, createdAt: DateTime.now()),
      );
      return;
    }
    if (lama.persenKomisiDefault == persenKomisi && lama.batasHariApproval == batasHari) return;
    await penulis.ubah(
      _db.pengaturanTbl,
      lama.copyWith(persenKomisiDefault: persenKomisi, batasHariApproval: batasHari),
      const ['persen_komisi_default', 'batas_hari_approval'],
    );
  }

  /// Tambah ([lama] null) atau ubah musim.
  Future<Musim> simpanMusim(
    Profil saya, {
    Musim? lama,
    required String nama,
    required DateTime? mulai,
    required DateTime? selesai,
    required double? faktor,
  }) async {
    _wajibAdmin(saya);
    final g = periksaMusim(nama: nama, mulai: mulai, selesai: selesai, faktor: faktor);
    if (g != null) throw GalatValidasi(g);
    final penulis = ref.read(penulisProvider);
    if (lama == null) {
      final m = Musim(
        id: idBaru(),
        nama: nama.trim(),
        tanggalMulai: tglIso(mulai!),
        tanggalSelesai: tglIso(selesai!),
        faktor: faktor!,
        createdAt: DateTime.now(),
      );
      await penulis.sisipkan(_db.musimTbl, m);
      return m;
    }
    final baru = lama.copyWith(
        nama: nama.trim(), tanggalMulai: tglIso(mulai!), tanggalSelesai: tglIso(selesai!), faktor: faktor!);
    await penulis.ubah(_db.musimTbl, baru, const ['nama', 'tanggal_mulai', 'tanggal_selesai', 'faktor']);
    return baru;
  }

  Future<void> hapusMusim(Profil saya, Musim m) async {
    _wajibAdmin(saya);
    await ref.read(penulisProvider).hapus(_db.musimTbl, m.id);
  }

  /// Tarif dasar per malam satu homestay.
  Future<bool> ubahTarifDasar(Profil saya, Homestay h, double? tarif) async {
    _wajibAdmin(saya);
    if (tarif == null || tarif <= 0) throw GalatValidasi('Tarif dasar harus lebih dari 0.');
    if (tarif == h.tarifDasar) return false;
    await ref.read(penulisProvider).ubah(_db.homestaysTbl, h.copyWith(tarifDasar: tarif), const ['tarif_dasar']);
    return true;
  }
}
