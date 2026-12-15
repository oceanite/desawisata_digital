// UC-04 | WBS 3.3.2 — satu-satunya jalur TULIS aplikasi.
// Setiap perubahan disimpan ke Drift DAN dicatat di outbox dalam satu
// transaksi, sehingga data tidak pernah hilang walau perangkat offline
// atau aplikasi ditutup sebelum sinkron.
import 'dart:convert';

import 'package:drift/drift.dart';

import 'db/database.dart';
import 'sync/serial.dart';

/// Berkas yang diunggah ke Storage SETELAH rekamnya terkirim (UC-11).
typedef Unggahan = ({String bucket, String pathServer, String fileLokal});

class PenulisLokal {
  PenulisLokal(this.db, {required this.setelahTulis});

  final AppDatabase db;

  /// Dipanggil setelah transaksi selesai (memicu sinkron bila online).
  final void Function() setelahTulis;

  /// Rekam baru (id uuid dibuat di klien). [unggah] (mis. foto inspeksi)
  /// diantrekan dalam transaksi yang sama, tepat SETELAH insert-nya.
  Future<void> sisipkan<D extends DataClass>(TableInfo<Table, D> tabel, D row,
      {Unggahan? unggah}) async {
    final payload = keServer(row);
    final id = payload['id'] as String;
    await db.transaction(() async {
      await db.into(tabel).insert(row as Insertable<D>);
      await db.into(db.outboxTbl).insert(OutboxTblCompanion.insert(
            tabel: tabel.actualTableName,
            operasi: 'insert',
            recordId: id,
            payload: jsonEncode(payload),
          ));
      if (unggah != null) await _antreUnggah(tabel.actualTableName, id, unggah);
    });
    setelahTulis();
  }

  /// Ubah rekam yang ada. [rowBaru] menggantikan baris lokal; hanya
  /// kolom [kolomBerubah] (nama snake_case server) yang dikirim ke server
  /// agar kolom lain yang mungkin sudah diubah pihak lain tidak tertimpa
  /// (last-write-wins per kolom).
  Future<void> ubah<D extends DataClass>(
    TableInfo<Table, D> tabel,
    D rowBaru,
    Iterable<String> kolomBerubah,
  ) async {
    final lengkap = keServer(rowBaru);
    final payload = {
      for (final k in kolomBerubah) k: lengkap[k],
    };
    await db.transaction(() async {
      await db.into(tabel).insertOnConflictUpdate(rowBaru as Insertable<D>);
      await db.into(db.outboxTbl).insert(OutboxTblCompanion.insert(
            tabel: tabel.actualTableName,
            operasi: 'update',
            recordId: lengkap['id'] as String,
            payload: jsonEncode(payload),
          ));
    });
    setelahTulis();
  }

  /// Hapus rekam (hanya master data kecil: pendamping_assignment UC-15,
  /// musim UC-05; data operasional tidak pernah dihapus — jejak audit
  /// tetap utuh). Perangkat lain membuang baris ini lewat rekonsiliasi
  /// id saat pull (MesinSinkron._rekonsiliasi).
  Future<void> hapus(TableInfo<Table, dynamic> tabel, String id) async {
    await db.transaction(() async {
      await db.customStatement('DELETE FROM "${tabel.actualTableName}" WHERE id = ?', [id]);
      // perubahan tertunda atas rekam ini tidak relevan lagi
      await (db.delete(db.outboxTbl)
            ..where((t) => t.tabel.equals(tabel.actualTableName) & t.recordId.equals(id)))
          .go();
      await db.into(db.outboxTbl).insert(OutboxTblCompanion.insert(
            tabel: tabel.actualTableName,
            operasi: 'delete',
            recordId: id,
            payload: '{}',
          ));
    });
    setelahTulis();
  }

  /// Unggah berkas (mis. foto inspeksi UC-11) SETELAH datanya terkirim:
  /// karena outbox diproses berurutan, cukup didaftarkan setelah insert.
  Future<void> antreUnggah({required String tabel, required String recordId, required Unggahan unggah}) async {
    await _antreUnggah(tabel, recordId, unggah);
    setelahTulis();
  }

  Future<void> _antreUnggah(String tabel, String recordId, Unggahan u) =>
      db.into(db.outboxTbl).insert(OutboxTblCompanion.insert(
            tabel: tabel,
            operasi: 'upload',
            recordId: recordId,
            payload: jsonEncode({'bucket': u.bucket, 'path': u.pathServer, 'file': u.fileLokal}),
          ));
}
