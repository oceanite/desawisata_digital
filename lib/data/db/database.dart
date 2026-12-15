// UC-04 | WBS 3.3.2 — basis data lokal (SQLite via Drift). UI selalu
// membaca dari sini; Supabase hanya disentuh oleh mesin sinkronisasi.
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

class JumlahOutbox {
  const JumlahOutbox(this.menunggu, this.gagal);
  final int menunggu;
  final int gagal;
}

@DriftDatabase(tables: [
  ProfilesTbl,
  PendampingAssignmentTbl,
  HomestaysTbl,
  MusimTbl,
  PengaturanTbl,
  ReservasiTbl,
  PembayaranTbl,
  InspeksiTbl,
  OutboxTbl,
  SyncStateTbl,
  OkupansiTbl,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'desawisata'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, dari, ke) async {
          // v2 (CR-01): persetujuan agen tampil di direktori wisatawan
          if (dari < 2) await m.addColumn(profilesTbl, profilesTbl.tampilDirektori);
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = OFF');
        },
      );

  /// Kunci khusus di sync_state untuk mencatat pemilik data lokal.
  static const kunciPemilik = '_pemilik';

  /// Tabel yang ikut sinkronisasi dua arah, urut sesuai dependensi FK
  /// (penting untuk PUSH: homestay sebelum reservasi, dst.).
  late final Map<String, TableInfo<Table, dynamic>> tabelSinkron = {
    'profiles': profilesTbl,
    'pendamping_assignment': pendampingAssignmentTbl,
    'musim': musimTbl,
    'pengaturan': pengaturanTbl,
    'homestays': homestaysTbl,
    'reservasi': reservasiTbl,
    'pembayaran': pembayaranTbl,
    'inspeksi': inspeksiTbl,
  };

  Stream<JumlahOutbox> pantauJumlahOutbox() {
    final menunggu = outboxTbl.id.count(filter: outboxTbl.status.equals('menunggu'));
    final gagal = outboxTbl.id.count(filter: outboxTbl.status.equals('gagal'));
    final q = selectOnly(outboxTbl)..addColumns([menunggu, gagal]);
    return q.watchSingle().map(
          (r) => JumlahOutbox(r.read(menunggu) ?? 0, r.read(gagal) ?? 0),
        );
  }

  Stream<Profil?> pantauProfil(String id) =>
      (select(profilesTbl)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<String?> pemilikData() async {
    final r = await (select(syncStateTbl)..where((t) => t.tabel.equals(kunciPemilik)))
        .getSingleOrNull();
    return r?.lastSyncedAt;
  }

  Future<void> setPemilikData(String userId) => into(syncStateTbl).insertOnConflictUpdate(
        SyncStateTblCompanion.insert(tabel: kunciPemilik, lastSyncedAt: Value(userId)),
      );

  /// Hapus SEMUA data lokal (logout / ganti pengguna) — data milik
  /// organisasi tidak boleh tertinggal di perangkat pengguna lain.
  Future<void> kosongkan() => transaction(() async {
        for (final t in allTables) {
          await delete(t).go();
        }
      });
}
