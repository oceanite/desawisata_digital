// UC-04 | WBS 3.3.2 — skema lokal Drift (cermin tabel Supabase + outbox).
// Nama kolom Dart camelCase → kolom SQL snake_case, sama dengan server,
// sehingga konversi JSON cukup mengganti gaya penulisan kunci.
// Tanggal tanpa jam (tgl_checkin, tanggal, dll.) disimpan sebagai teks
// 'YYYY-MM-DD' persis seperti dikirim PostgREST.
import 'package:drift/drift.dart';

mixin Stempel on Table {
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

mixin IdUuid on Table {
  TextColumn get id => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

// UC-15
@DataClassName('Profil')
class ProfilesTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'profiles';
  TextColumn get nama => text()();
  TextColumn get noHp => text().nullable()();
  TextColumn get peran => text()();
  TextColumn get kecamatan => text().nullable()();
  BoolColumn get aktif => boolean().withDefault(const Constant(false))();
  // CR-01 UC-18 | WBS 3.3.9 — agen setuju tampil di direktori portal wisatawan
  BoolColumn get tampilDirektori => boolean().withDefault(const Constant(false))();
}

// UC-13 / UC-15
@DataClassName('Penugasan')
class PendampingAssignmentTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'pendamping_assignment';
  TextColumn get pendampingId => text()();
  TextColumn get pengelolaId => text()();
}

// UC-01 / UC-10
@DataClassName('Homestay')
class HomestaysTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'homestays';
  TextColumn get kode => text()();
  TextColumn get nama => text()();
  TextColumn get pengelolaId => text()();
  TextColumn get desa => text()();
  TextColumn get kecamatan => text()();
  TextColumn get provinsi => text()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  IntColumn get jumlahKamar => integer()();
  IntColumn get kapasitasMaks => integer()();
  RealColumn get tarifDasar => real()();
}

// UC-05
@DataClassName('Musim')
class MusimTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'musim';
  TextColumn get nama => text()();
  TextColumn get tanggalMulai => text()();
  TextColumn get tanggalSelesai => text()();
  RealColumn get faktor => real()();
}

// UC-05
@DataClassName('Pengaturan')
class PengaturanTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'pengaturan';
  RealColumn get persenKomisiDefault => real().withDefault(const Constant(10))();
  IntColumn get batasHariApproval => integer().withDefault(const Constant(2))();
}

// UC-02 / UC-03 / UC-12 / UC-13
@DataClassName('Reservasi')
class ReservasiTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'reservasi';
  TextColumn get kode => text()();
  TextColumn get homestayId => text()();
  TextColumn get agenId => text().nullable()();
  TextColumn get tglCheckin => text()();
  TextColumn get tglCheckout => text()();
  IntColumn get jumlahTamuDipesan => integer()();
  IntColumn get jumlahTamuDatang => integer().nullable()();
  TextColumn get namaPemesan => text()();
  TextColumn get hpPemesan => text().nullable()();
  RealColumn get total => real().withDefault(const Constant(0))();
  RealColumn get komisi => real().withDefault(const Constant(0))();
  RealColumn get bagianPengelola => real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('dipesan'))();
  TextColumn get qrToken => text()();
  TextColumn get dibuatOleh => text().nullable()();
  TextColumn get atasNama => text().nullable()();
}

// UC-07 / UC-08 / UC-09
@DataClassName('Pembayaran')
class PembayaranTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'pembayaran';
  TextColumn get reservasiId => text().unique()();
  RealColumn get jumlah => real().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('diajukan'))();
  DateTimeColumn get diajukanAt => dateTime().nullable()();
  DateTimeColumn get disetujuiAt => dateTime().nullable()();
  DateTimeColumn get dibayarAt => dateTime().nullable()();
  TextColumn get disetujuiOleh => text().nullable()();
  TextColumn get alasanTolak => text().nullable()();
}

// UC-11
@DataClassName('Inspeksi')
class InspeksiTbl extends Table with IdUuid, Stempel {
  @override
  String get tableName => 'inspeksi';
  TextColumn get homestayId => text()();
  TextColumn get petugasId => text()();
  TextColumn get tanggal => text()();
  TextColumn get hasil => text()();
  IntColumn get jumlahTamuSaatInspeksi => integer().nullable()();
  TextColumn get catatan => text().nullable()();
  TextColumn get fotoPath => text().nullable()();
}

// ---------------------------------------------------------------------
// LOKAL SAJA
// ---------------------------------------------------------------------

/// UC-04 — antrean perubahan yang belum terkirim, diproses berurutan (id).
@DataClassName('OutboxItem')
class OutboxTbl extends Table {
  @override
  String get tableName => 'outbox';
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tabel => text()();

  /// 'insert' | 'update' | 'delete' | 'upload'
  TextColumn get operasi => text()();
  TextColumn get recordId => text()();

  /// JSON snake_case persis seperti dikirim ke Supabase.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// 'menunggu' | 'gagal'
  TextColumn get status => text().withDefault(const Constant('menunggu'))();
  TextColumn get pesanError => text().nullable()();
}

/// UC-04 — penanda pull inkremental per tabel. lastSyncedAt = nilai
/// updated_at server terbesar yang pernah diterima (string apa adanya
/// agar presisi mikrodetik tidak hilang).
@DataClassName('SyncStateRow')
class SyncStateTbl extends Table {
  @override
  String get tableName => 'sync_state';
  TextColumn get tabel => text()();
  TextColumn get lastSyncedAt => text().nullable()();
  @override
  Set<Column<Object>> get primaryKey => {tabel};
}

/// BR-01 — okupansi anonim (RPC okupansi) agar agen bisa memvalidasi
/// kapasitas saat offline tanpa melihat data pemesan lain.
@DataClassName('Okupansi')
class OkupansiTbl extends Table {
  @override
  String get tableName => 'okupansi';
  TextColumn get id => text()();
  TextColumn get homestayId => text()();
  TextColumn get tglCheckin => text()();
  TextColumn get tglCheckout => text()();
  IntColumn get jumlahTamuDipesan => integer()();
  TextColumn get status => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}
