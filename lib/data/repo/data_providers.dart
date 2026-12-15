// WBS 3.3.1–3.3.2 — stream data lokal untuk UI. Isi DB lokal sudah
// dibatasi RLS server saat pull, jadi tiap peran hanya melihat datanya.
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/kapasitas.dart';
import '../../domain/tarif.dart';
import '../../providers.dart';
import '../db/database.dart';

final homestaysProvider = StreamProvider<List<Homestay>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.homestaysTbl)..orderBy([(t) => OrderingTerm.asc(t.kode)])).watch();
});

final homestayMapProvider = Provider<Map<String, Homestay>>((ref) {
  final list = ref.watch(homestaysProvider).value ?? const [];
  return {for (final h in list) h.id: h};
});

final profilesProvider = StreamProvider<List<Profil>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.profilesTbl)..orderBy([(t) => OrderingTerm.asc(t.nama)])).watch();
});

final profilMapProvider = Provider<Map<String, Profil>>((ref) {
  final list = ref.watch(profilesProvider).value ?? const [];
  return {for (final p in list) p.id: p};
});

final penugasanProvider = StreamProvider<List<Penugasan>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.pendampingAssignmentTbl).watch();
});

final reservasiProvider = StreamProvider<List<Reservasi>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.reservasiTbl)
        ..orderBy([(t) => OrderingTerm.desc(t.tglCheckin), (t) => OrderingTerm.asc(t.kode)]))
      .watch();
});

final reservasiByIdProvider = StreamProvider.family<Reservasi?, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.reservasiTbl)..where((t) => t.id.equals(id))).watchSingleOrNull();
});

final musimProvider = StreamProvider<List<Musim>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.musimTbl)..orderBy([(t) => OrderingTerm.asc(t.tanggalMulai)])).watch();
});

final periodeMusimProvider = Provider<List<PeriodeMusim>>((ref) {
  final list = ref.watch(musimProvider).value ?? const [];
  return [
    for (final m in list)
      (
        nama: m.nama,
        mulai: DateTime.parse(m.tanggalMulai),
        selesai: DateTime.parse(m.tanggalSelesai),
        faktor: m.faktor,
      ),
  ];
});

final pengaturanProvider = StreamProvider<Pengaturan?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.pengaturanTbl)
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
        ..limit(1))
      .watchSingleOrNull();
});

double persenKomisi(Pengaturan? p) => p?.persenKomisiDefault ?? 10;

/// BR-01 — pemakaian kamar dari reservasi lokal + okupansi anonim.
final pemakaianProvider = StreamProvider<List<Pemakaian>>((ref) {
  final db = ref.watch(databaseProvider);
  final q = db.customSelect(
    'SELECT id, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, status FROM reservasi '
    'UNION SELECT id, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, status FROM okupansi '
    'WHERE id NOT IN (SELECT id FROM reservasi)',
    readsFrom: {db.reservasiTbl, db.okupansiTbl},
  );
  return q.watch().map((rows) => [
        for (final r in rows)
          (
            id: r.read<String>('id'),
            homestayId: r.read<String>('homestay_id'),
            checkin: DateTime.parse(r.read<String>('tgl_checkin')),
            checkout: DateTime.parse(r.read<String>('tgl_checkout')),
            tamu: r.read<int>('jumlah_tamu_dipesan'),
            status: r.read<String>('status'),
          ),
      ]);
});

/// UC-04 — id rekam yang masih punya perubahan belum terkirim / gagal.
final idTertundaProvider = StreamProvider<Map<String, String>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.outboxTbl).watch().map((rows) => {
        for (final r in rows)
          // 'gagal' mengalahkan 'menunggu' untuk rekam yang sama
          if (r.status == 'gagal' || !rows.any((x) => x.recordId == r.recordId && x.status == 'gagal'))
            r.recordId: r.status,
      });
});

/// UC-11 — riwayat inspeksi (terbaru dulu). Isi sudah dibatasi RLS.
final inspeksiProvider = StreamProvider<List<Inspeksi>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.inspeksiTbl)
        ..orderBy([(t) => OrderingTerm.desc(t.tanggal), (t) => OrderingTerm.desc(t.createdAt)]))
      .watch();
});

final inspeksiByIdProvider = StreamProvider.family<Inspeksi?, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.inspeksiTbl)..where((t) => t.id.equals(id))).watchSingleOrNull();
});

/// UC-10 — inspeksi terakhir per homestay (ringkasan di layar kapasitas).
final inspeksiTerakhirProvider = Provider<Map<String, Inspeksi>>((ref) {
  final list = ref.watch(inspeksiProvider).value ?? const [];
  final hasil = <String, Inspeksi>{};
  for (final i in list) {
    hasil.putIfAbsent(i.homestayId, () => i); // list sudah urut terbaru dulu
  }
  return hasil;
});

/// UC-07 / UC-08 / UC-09 — pembayaran (dibatasi RLS per peran).
final pembayaranProvider = StreamProvider<List<Pembayaran>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.pembayaranTbl)..orderBy([(t) => OrderingTerm.desc(t.diajukanAt)])).watch();
});

/// reservasi_id → pembayaran (unik per reservasi).
final pembayaranPerReservasiProvider = Provider<Map<String, Pembayaran>>((ref) {
  final list = ref.watch(pembayaranProvider).value ?? const [];
  return {for (final p in list) p.reservasiId: p};
});

final reservasiMapProvider = Provider<Map<String, Reservasi>>((ref) {
  final list = ref.watch(reservasiProvider).value ?? const [];
  return {for (final r in list) r.id: r};
});

int batasHariApproval(Pengaturan? p) => p?.batasHariApproval ?? 2;
