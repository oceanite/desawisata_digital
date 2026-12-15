// UC-04 | WBS 3.3.2 — mesin sinkronisasi offline-first.
//
// Urutan satu putaran:
//   1. PUSH  outbox berurutan (id naik). insert → upsert id ON CONFLICT DO
//            NOTHING (idempoten: kirim ulang tidak menggandakan data);
//            update → PATCH kolom yang berubah saja; delete → DELETE id
//            (hanya tabel penugasan); upload → Storage.
//            • Ditolak server (aturan bisnis/RLS) → outbox 'gagal' + pesan,
//              rekam diambil ulang dari server (versi resmi), lanjut ke item
//              berikutnya.
//            • Gangguan jaringan → berhenti, item tetap 'menunggu'.
//   2. PULL  per tabel baris dengan updated_at > penanda terakhir (keyset
//            updated_at,id). RLS server otomatis membatasi data per peran.
//            Baris yang masih punya perubahan lokal 'menunggu' tidak ditimpa.
//            Master data: last-write-wins menurut updated_at server.
//            Tabel kecil yang barisnya bisa DIHAPUS (penugasan, musim)
//            direkonsiliasi: baris lokal yang tak ada lagi di server dibuang.
//   3. Okupansi anonim (BR-01 offline untuk agen).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../db/database.dart';

class HasilSinkron {
  int terkirim = 0;
  int diterima = 0;
  bool koneksiPutus = false;
  final List<String> ditolak = [];
}

class _Ditolak implements Exception {
  _Ditolak(this.pesan);
  final String pesan;
}

class MesinSinkron {
  MesinSinkron(this.db, this.client);

  final AppDatabase db;
  final SupabaseClient client;

  static const _ukuranHalaman = 500;

  /// Tabel yang barisnya boleh dihapus di server; pull inkremental tidak
  /// melihat penghapusan, jadi daftar id-nya dicocokkan penuh (kecil).
  static const tabelRekonsiliasi = {'pendamping_assignment', 'musim'};

  Future<HasilSinkron> jalankan() async {
    final hasil = HasilSinkron();
    await _push(hasil);
    if (hasil.koneksiPutus) return hasil;
    try {
      await _pull(hasil);
      await _pullOkupansi();
    } on PostgrestException catch (e) {
      if (_sementara(e)) {
        hasil.koneksiPutus = true;
      } else {
        rethrow;
      }
    } on Exception catch (e) {
      if (_galatJaringan(e)) {
        hasil.koneksiPutus = true;
      } else {
        rethrow;
      }
    }
    return hasil;
  }

  // ------------------------------------------------------------------ PUSH
  Future<void> _push(HasilSinkron hasil) async {
    final antre = await (db.select(db.outboxTbl)
          ..where((t) => t.status.equals('menunggu'))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();

    // rekam yang perubahan sebelumnya ditolak pada putaran ini: perubahan
    // berikutnya atas rekam yang sama pasti tidak berlaku lagi.
    final rekamGagal = <String>{};

    for (final op in antre) {
      if (rekamGagal.contains(op.recordId)) {
        await _tandaiGagal(op, 'Dibatalkan: perubahan sebelumnya untuk data ini ditolak server');
        continue;
      }
      try {
        await _kirim(op);
        await (db.delete(db.outboxTbl)..where((t) => t.id.equals(op.id))).go();
        hasil.terkirim++;
      } on PostgrestException catch (e) {
        if (_sementara(e)) {
          if ((e.code ?? '').startsWith('PGRST3')) {
            await _segarkanSesi();
          }
          hasil.koneksiPutus = true;
          return;
        }
        await _tolak(op, _pesanPostgrest(e), hasil, rekamGagal);
      } on StorageException catch (e) {
        final kode = int.tryParse(e.statusCode ?? '') ?? 0;
        if (kode == 0 || kode >= 500) {
          hasil.koneksiPutus = true;
          return;
        }
        await _tolak(op, 'Unggah ditolak: ${e.message}', hasil, rekamGagal);
      } on _Ditolak catch (e) {
        await _tolak(op, e.pesan, hasil, rekamGagal);
      } on Exception catch (e) {
        if (_galatJaringan(e)) {
          hasil.koneksiPutus = true;
          return;
        }
        await _tolak(op, e.toString(), hasil, rekamGagal);
      }
    }
  }

  Future<void> _kirim(OutboxItem op) async {
    final payload = jsonDecode(op.payload) as Map<String, dynamic>;
    switch (op.operasi) {
      case 'insert':
        await client.from(op.tabel).upsert(payload, onConflict: 'id', ignoreDuplicates: true);
      case 'update':
        final res = await client
            .from(op.tabel)
            .update(payload)
            .eq('id', op.recordId)
            .select('id');
        if (res.isEmpty) {
          throw _Ditolak('Tidak diizinkan, atau data tidak ditemukan di server');
        }
      case 'delete':
        // idempoten: menghapus yang sudah tidak ada tetap dianggap berhasil
        await client.from(op.tabel).delete().eq('id', op.recordId);
      case 'upload':
        final f = File(payload['file'] as String);
        if (!await f.exists()) throw _Ditolak('Berkas foto tidak ditemukan di perangkat');
        await client.storage.from(payload['bucket'] as String).uploadBinary(
              payload['path'] as String,
              await f.readAsBytes(),
              fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
            );
      default:
        throw _Ditolak('Operasi tidak dikenal: ${op.operasi}');
    }
  }

  Future<void> _tolak(
      OutboxItem op, String pesan, HasilSinkron hasil, Set<String> rekamGagal) async {
    await _tandaiGagal(op, pesan);
    rekamGagal.add(op.recordId);
    hasil.ditolak.add(pesan);
    await _ambilUlang(op.tabel, op.recordId);
  }

  Future<void> _tandaiGagal(OutboxItem op, String pesan) =>
      (db.update(db.outboxTbl)..where((t) => t.id.equals(op.id))).write(
        OutboxTblCompanion(status: const Value('gagal'), pesanError: Value(pesan)),
      );

  /// Ganti salinan lokal dengan versi resmi server (atau hapus bila
  /// server tidak pernah menerimanya).
  Future<void> _ambilUlang(String tabel, String id) async {
    final info = db.tabelSinkron[tabel];
    if (info == null) return;
    try {
      final row = await client.from(tabel).select().eq('id', id).maybeSingle();
      if (row == null) {
        await db.customStatement('DELETE FROM "$tabel" WHERE id = ?', [id]);
      } else {
        await _simpanLokal(info, row);
      }
    } on Exception {
      // gagal ambil ulang (mis. koneksi putus) → akan terkoreksi saat pull
    }
  }

  Future<void> _simpanLokal(TableInfo<Table, dynamic> info, Map<String, dynamic> row) async {
    final data = await info.map(row);
    await db.into(info).insertOnConflictUpdate(data as Insertable);
  }

  // ------------------------------------------------------------------ PULL
  Future<void> _pull(HasilSinkron hasil) async {
    for (final MapEntry(key: tabel, value: info) in db.tabelSinkron.entries) {
      final state = await (db.select(db.syncStateTbl)..where((t) => t.tabel.equals(tabel)))
          .getSingleOrNull();
      // penanda "updated_at|id"
      var penanda = state?.lastSyncedAt;
      final tertunda = await _idMenunggu(tabel);

      while (true) {
        var q = client.from(tabel).select();
        final p = penanda;
        if (p != null) {
          final [ts, id] = p.split('|');
          q = q.or('updated_at.gt."$ts",and(updated_at.eq."$ts",id.gt.$id)');
        }
        final rows = await q
            .order('updated_at', ascending: true)
            .order('id', ascending: true)
            .limit(_ukuranHalaman);
        if (rows.isEmpty) break;

        await db.transaction(() async {
          for (final row in rows) {
            if (tertunda.contains(row['id'])) continue;
            await _simpanLokal(info, row);
            hasil.diterima++;
          }
          final akhir = rows.last;
          penanda = '${akhir['updated_at']}|${akhir['id']}';
          await db.into(db.syncStateTbl).insertOnConflictUpdate(
                SyncStateTblCompanion.insert(tabel: tabel, lastSyncedAt: Value(penanda)),
              );
        });
        if (rows.length < _ukuranHalaman) break;
      }
      if (tabelRekonsiliasi.contains(tabel)) await _rekonsiliasi(tabel, tertunda);
    }
  }

  /// Buang baris lokal yang sudah dihapus di server (kecuali yang masih
  /// punya perubahan lokal belum terkirim).
  Future<void> _rekonsiliasi(String tabel, Set<String> tertunda) async {
    final rows = await client.from(tabel).select('id');
    final diServer = {for (final r in rows) r['id'] as String};
    final lokal = await db.customSelect('SELECT id FROM "$tabel"').get();
    for (final r in lokal) {
      final id = r.read<String>('id');
      if (!diServer.contains(id) && !tertunda.contains(id)) {
        await db.customStatement('DELETE FROM "$tabel" WHERE id = ?', [id]);
      }
    }
  }

  Future<Set<String>> _idMenunggu(String tabel) async {
    final rows = await (db.select(db.outboxTbl)
          ..where((t) => t.tabel.equals(tabel) & t.status.equals('menunggu')))
        .get();
    return rows.map((r) => r.recordId).toSet();
  }

  Future<void> _pullOkupansi() async {
    final rows = (await client.rpc('okupansi')) as List<dynamic>;
    await db.transaction(() async {
      await db.delete(db.okupansiTbl).go();
      for (final r in rows.cast<Map<String, dynamic>>()) {
        await db.into(db.okupansiTbl).insert(db.okupansiTbl.map(r));
      }
    });
  }

  // ------------------------------------------------------------------ util
  Future<void> _segarkanSesi() async {
    try {
      await client.auth.refreshSession();
    } on Exception {
      // abaikan; dicoba lagi pada putaran berikutnya
    }
  }

  /// Galat yang layak dicoba ulang nanti (bukan penolakan aturan bisnis).
  static bool _sementara(PostgrestException e) {
    final c = e.code ?? '';
    return c.isEmpty ||
        (c.length == 3 && c.startsWith('5')) || // HTTP 5xx
        c.startsWith('PGRST3') || // JWT kedaluwarsa / tidak valid
        c == '57014' || // statement timeout
        c.startsWith('08'); // koneksi DB
  }

  static bool _galatJaringan(Object e) =>
      e is SocketException ||
      e is TimeoutException ||
      e is HttpException ||
      e is AuthRetryableFetchException ||
      e.toString().contains('ClientException') ||
      e.toString().contains('SocketException') ||
      e.toString().contains('Failed host lookup');

  static String _pesanPostgrest(PostgrestException e) {
    final m = e.message;
    if (m.startsWith('BR-') || m.startsWith('UC-')) return m;
    return switch (e.code) {
      '42501' => 'Ditolak: Anda tidak berhak mengubah data ini',
      '23505' => 'Ditolak: data ganda ($m)',
      '23503' => 'Ditolak: data rujukan belum ada di server',
      '23514' => 'Ditolak: data tidak valid ($m)',
      _ => 'Ditolak server: $m',
    };
  }
}
