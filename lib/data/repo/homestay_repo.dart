// UC-01 | WBS 3.3.1 — registrasi & ubah data homestay (offline penuh).
// Kolom kapasitas (UC-10) dan tarif (UC-05) hanya diubah oleh peran yang
// berhak; selebihnya dikembalikan trigger server bila dipaksa.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/kode.dart';
import '../../providers.dart';
import '../db/database.dart';
import 'reservasi_repo.dart' show GalatValidasi;

final homestayRepoProvider = Provider<HomestayRepo>(HomestayRepo.new);

typedef DataHomestay = ({
  String nama,
  String pengelolaId,
  String desa,
  String kecamatan,
  String provinsi,
  double? lat,
  double? lng,
  int jumlahKamar,
  int kapasitasMaks,
  double tarifDasar,
});

class HomestayRepo {
  HomestayRepo(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);

  void _validasi(DataHomestay d) {
    if (d.nama.trim().isEmpty) throw GalatValidasi('Nama homestay wajib diisi.');
    if (d.desa.trim().isEmpty || d.kecamatan.trim().isEmpty) {
      throw GalatValidasi('Desa dan kecamatan wajib diisi.');
    }
    if (d.jumlahKamar < 1) throw GalatValidasi('Jumlah kamar minimal 1.');
    if (d.kapasitasMaks < 1) throw GalatValidasi('Kapasitas maksimum minimal 1 tamu.');
    if (d.tarifDasar <= 0) throw GalatValidasi('Tarif dasar harus lebih dari 0.');
    if ((d.lat == null) != (d.lng == null)) {
      throw GalatValidasi('Isi lintang dan bujur sekaligus, atau kosongkan keduanya.');
    }
  }

  /// UC-01 — registrasi (admin / pendamping untuk pengelola dampingannya).
  Future<Homestay> daftarkan(DataHomestay d) async {
    _validasi(d);
    final kodeAda = (await _db.select(_db.homestaysTbl).get()).map((h) => h.kode);
    final h = Homestay(
      id: idBaru(),
      kode: kodeHomestay(d.provinsi, kodeAda),
      nama: d.nama.trim(),
      pengelolaId: d.pengelolaId,
      desa: d.desa.trim(),
      kecamatan: d.kecamatan.trim(),
      provinsi: d.provinsi,
      lat: d.lat,
      lng: d.lng,
      jumlahKamar: d.jumlahKamar,
      kapasitasMaks: d.kapasitasMaks,
      tarifDasar: d.tarifDasar,
      createdAt: DateTime.now(),
    );
    await ref.read(penulisProvider).sisipkan(_db.homestaysTbl, h);
    return h;
  }

  /// Ubah data umum. [peran] menentukan kolom yang ikut dikirim.
  Future<void> ubah(Homestay lama, DataHomestay d, String peran) async {
    _validasi(d);
    final admin = peran == 'admin';
    final baru = lama.copyWith(
      nama: d.nama.trim(),
      desa: d.desa.trim(),
      kecamatan: d.kecamatan.trim(),
      provinsi: d.provinsi,
      lat: Value(d.lat),
      lng: Value(d.lng),
      pengelolaId: admin ? d.pengelolaId : lama.pengelolaId,
      jumlahKamar: admin ? d.jumlahKamar : lama.jumlahKamar,
      kapasitasMaks: admin ? d.kapasitasMaks : lama.kapasitasMaks,
      tarifDasar: admin ? d.tarifDasar : lama.tarifDasar,
    );
    final kolom = ['nama', 'desa', 'kecamatan', 'provinsi', 'lat', 'lng'];
    if (admin) kolom.addAll(['pengelola_id', 'jumlah_kamar', 'kapasitas_maks', 'tarif_dasar']);
    await ref.read(penulisProvider).ubah(_db.homestaysTbl, baru, kolom);
  }

  /// UC-10 | WBS 3.3.4 — atur kapasitas maksimum & jumlah kamar (petugas
  /// mutu / admin). Hanya dua kolom itu yang dikirim; trigger server
  /// mengembalikan kolom lain bila dipaksa. Mengembalikan false bila tidak
  /// ada yang berubah (tidak ada yang diantrekan).
  Future<bool> aturKapasitas(Homestay lama, {required int kapasitas, required int kamar, required String peran}) async {
    if (peran != 'petugas_mutu' && peran != 'admin') {
      throw GalatValidasi('Hanya petugas mutu atau admin yang boleh mengatur kapasitas.');
    }
    if (kapasitas < 1) throw GalatValidasi('Kapasitas maksimum minimal 1 tamu.');
    if (kamar < 1) throw GalatValidasi('Jumlah kamar minimal 1.');
    if (kapasitas == lama.kapasitasMaks && kamar == lama.jumlahKamar) return false;
    await ref.read(penulisProvider).ubah(
          _db.homestaysTbl,
          lama.copyWith(kapasitasMaks: kapasitas, jumlahKamar: kamar),
          const ['kapasitas_maks', 'jumlah_kamar'],
        );
    return true;
  }
}
