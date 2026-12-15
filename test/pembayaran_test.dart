// UC-07 / UC-08 / UC-09 | WBS 3.3.6 + 3.3.8 — uji BR-05 di klien,
// umur antrean, lalu alur pencairan offline → sinkron ke PostgREST tiruan
// (trigger BR-05 diemulasikan), termasuk penolakan server & dua perangkat.
import 'dart:convert';

import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/repo/pembayaran_repo.dart';
import 'package:desawisata_digital/data/repo/reservasi_repo.dart';
import 'package:desawisata_digital/data/sync/sync_controller.dart';
import 'package:desawisata_digital/data/sync/sync_engine.dart';
import 'package:desawisata_digital/domain/pembayaran.dart';
import 'package:desawisata_digital/providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'fake_postgrest.dart';

class _TanpaSinkron extends SyncController {
  @override
  StatusSinkron build() => const StatusSinkron();
  @override
  void mintaSinkron() {}
}

const pengelola2 = '00000000-0000-0000-0000-00000000a012';
const pendamping1 = '00000000-0000-0000-0000-00000000a021';
const keuangan = '00000000-0000-0000-0000-00000000a002';
const hsPakem = '00000000-0000-0000-0000-00000000b003';

Profil profil(String id, String peran) => Profil(id: id, nama: peran, peran: peran, aktif: true, tampilDirektori: false);
final pengelola = profil(pengelola2, 'pengelola');
final keu = profil(keuangan, 'keuangan');

void main() {
  group('domain BR-05', () {
    test('transisi sah per peran', () {
      for (final k in ['keuangan', 'admin']) {
        expect(transisiBayarSah('diajukan', 'disetujui', k), isTrue);
        expect(transisiBayarSah('disetujui', 'dibayar', k), isTrue);
        expect(transisiBayarSah('diajukan', 'ditolak', k), isTrue);
      }
      expect(transisiBayarSah('diajukan', 'disetujui', 'pengelola'), isFalse); // setujui sendiri
      expect(transisiBayarSah('diajukan', 'dibayar', 'keuangan'), isFalse); // lompat approval
      expect(transisiBayarSah('dibayar', 'diajukan', 'admin'), isFalse);
      expect(transisiBayarSah('ditolak', 'diajukan', 'pendamping'), isTrue);
      expect(transisiBayarSah('ditolak', 'diajukan', 'keuangan'), isFalse);
      expect(transisiBayarSah('disetujui', 'ditolak', 'keuangan'), isFalse);
    });

    test('umur antrean: merah bila LEBIH dari batas hari; urut tertua, null terakhir', () {
      final t0 = DateTime(2027, 1, 1, 9);
      expect(terlambat(t0, t0.add(const Duration(days: 2)), 2), isFalse);
      expect(terlambat(t0, t0.add(const Duration(days: 2, minutes: 1)), 2), isTrue);
      expect(teksUmur(const Duration(minutes: 20)), 'baru saja');
      expect(teksUmur(const Duration(hours: 5)), '5 jam');
      expect(teksUmur(const Duration(days: 3, hours: 2)), '3 hari');
      final urut = urutkanTertua<(String, DateTime?)>(
          [('b', DateTime(2027, 1, 3)), ('x', null), ('a', DateTime(2027, 1, 1))], (e) => e.$2);
      expect(urut.map((e) => e.$1), ['a', 'b', 'x']);
      expect(hariSampaiDibayar(DateTime(2027, 1, 10), DateTime(2027, 1, 13, 23, 0)), 3);
    });
  });

  group('repo + sinkron', () {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    late AppDatabase db;
    late ProviderContainer c;
    late FakePostgrest server;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      server = FakePostgrest(aturan: aturanDesaWisata);
      server.seed('homestays', {
        'id': hsPakem, 'kode': 'HS-YOG-0001', 'nama': 'Omah Merapi', 'pengelola_id': pengelola2,
        'desa': 'Hargobinangun', 'kecamatan': 'Pakem', 'provinsi': 'DI Yogyakarta', 'lat': null, 'lng': null,
        'jumlah_kamar': 4, 'kapasitas_maks': 8, 'tarif_dasar': 350000,
      });
      c = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        syncProvider.overrideWith(_TanpaSinkron.new),
      ]);
    });

    tearDown(() async {
      c.dispose();
      await db.close();
    });

    MesinSinkron mesin([AppDatabase? d]) => MesinSinkron(
          d ?? db,
          SupabaseClient('http://uji', 'k',
              httpClient: server.client, authOptions: const AuthClientOptions(autoRefreshToken: false)),
        );

    /// Reservasi selesai yang sudah ada di server & perangkat.
    Future<Reservasi> reservasiSelesai({String id = '00000000-0000-0000-0000-0000000ff201'}) async {
      server.seed('reservasi', {
        'id': id, 'kode': 'RSV-20270104-AB12', 'homestay_id': hsPakem, 'agen_id': null,
        'tgl_checkin': '2027-01-04', 'tgl_checkout': '2027-01-06', 'jumlah_tamu_dipesan': 3,
        'jumlah_tamu_datang': 3, 'nama_pemesan': 'Tamu', 'hp_pemesan': null, 'total': 700000.0,
        'komisi': 0.0, 'bagian_pengelola': 700000.0, 'status': 'check_out', 'qr_token': 'q',
        'dibuat_oleh': pengelola2, 'atas_nama': pengelola2,
      });
      await mesin().jalankan();
      return (db.select(db.reservasiTbl)..where((r) => r.id.equals(id))).getSingle();
    }

    Future<Pembayaran> lokal(String id) =>
        (db.select(db.pembayaranTbl)..where((p) => p.id.equals(id))).getSingle();

    test('UC-07: validasi peran, status check-out, & pengajuan ganda', () async {
      final repo = c.read(pembayaranRepoProvider);
      final r = await reservasiSelesai();
      for (final p in [profil('a', 'agen'), keu, profil('m', 'petugas_mutu')]) {
        await expectLater(repo.ajukan(p, r), throwsA(isA<GalatValidasi>()));
      }
      await expectLater(repo.ajukan(pengelola, r.copyWith(status: 'check_in')), throwsA(isA<GalatValidasi>()));

      final p = await repo.ajukan(pengelola, r);
      expect((p.jumlah, p.status), (700000, 'diajukan'));
      await expectLater(repo.ajukan(pengelola, r, ada: p), throwsA(isA<GalatValidasi>()));
      await expectLater(repo.setujui(pengelola, p), throwsA(isA<GalatValidasi>())); // menyetujui sendiri
      await expectLater(repo.tandaiDibayar(keu, p), throwsA(isA<GalatValidasi>())); // lompat approval
      await expectLater(repo.tolak(keu, p, '  '), throwsA(isA<GalatValidasi>()));
      expect((await db.select(db.outboxTbl).get()).map((o) => o.operasi), ['insert']);
    });

    test('UC-07→08→09: ajukan, tolak, ajukan ulang, setujui, dibayar — offline lalu tersinkron', () async {
      final repo = c.read(pembayaranRepoProvider);
      final r = await reservasiSelesai();
      var p = await repo.ajukan(pengelola, r);
      await repo.tolak(keu, await lokal(p.id), 'Bukti transfer tamu belum ada');
      p = await lokal(p.id);
      expect((p.status, p.alasanTolak), ('ditolak', 'Bukti transfer tamu belum ada'));
      await repo.ajukan(profil(pendamping1, 'pendamping'), r, ada: p); // ajukan ulang
      await repo.setujui(keu, await lokal(p.id));
      await repo.tandaiDibayar(keu, await lokal(p.id));

      final ob = await db.select(db.outboxTbl).get();
      expect(ob.map((o) => jsonDecode(o.payload)).skip(1).toList(), [
        {'status': 'ditolak', 'alasan_tolak': 'Bukti transfer tamu belum ada'},
        {'status': 'diajukan'},
        {'status': 'disetujui'},
        {'status': 'dibayar'},
      ]);

      final h = await mesin().jalankan();
      expect(h.ditolak, isEmpty);
      expect(h.terkirim, 5);
      final s = server.t('pembayaran')[p.id]!;
      expect((s['status'], s['jumlah'], s['alasan_tolak']), ('dibayar', 700000.0, null));
      expect(s['dibayar_at'], isNotNull);
      final akhir = await lokal(p.id);
      expect(akhir.status, 'dibayar');
      expect(akhir.dibayarAt, isNotNull); // versi server ditarik kembali
    });

    test('Kriteria: check-in, check-out, ajukan dalam mode pesawat → urutan outbox dipertahankan', () async {
      final r0 = await reservasiSelesai();
      // reservasi lain yang masih "dipesan" di server
      server.seed('reservasi', {
        ...server.t('reservasi')[r0.id]!, 'id': '00000000-0000-0000-0000-0000000ff202',
        'kode': 'RSV-20270110-CD34', 'status': 'dipesan', 'jumlah_tamu_datang': null, 'qr_token': 'q2',
      });
      await mesin().jalankan();
      var r = await (db.select(db.reservasiTbl)..where((x) => x.kode.equals('RSV-20270110-CD34'))).getSingle();

      server.online = false;
      final res = c.read(reservasiRepoProvider);
      await res.checkIn(pengelola, r, 3);
      r = await (db.select(db.reservasiTbl)..where((x) => x.id.equals(r.id))).getSingle();
      await res.checkOut(pengelola, r, 3);
      r = await (db.select(db.reservasiTbl)..where((x) => x.id.equals(r.id))).getSingle();
      final p = await c.read(pembayaranRepoProvider).ajukan(pengelola, r);
      expect((await mesin().jalankan()).koneksiPutus, isTrue);

      server.online = true;
      final h = await mesin().jalankan();
      expect(h.ditolak, isEmpty);
      expect(server.t('pembayaran')[p.id]!['status'], 'diajukan');
    });

    test('Server menolak (reservasi belum check-out di server) → gagal + data lokal dikoreksi', () async {
      final r = await reservasiSelesai();
      server.t('reservasi')[r.id]!['status'] = 'check_in'; // mis. dikoreksi perangkat lain
      final p = await c.read(pembayaranRepoProvider).ajukan(pengelola, r);
      final h = await mesin().jalankan();
      expect(h.ditolak.single, startsWith('BR-05'));
      expect((await db.select(db.outboxTbl).getSingle()).status, 'gagal');
      expect(await (db.select(db.pembayaranTbl)..where((x) => x.id.equals(p.id))).get(), isEmpty);
    });

    test('Dua perangkat mengajukan reservasi yang sama offline → satu diterima, yang lain gagal & diganti', () async {
      final r = await reservasiSelesai();
      final hpLain = AppDatabase(NativeDatabase.memory());
      addTearDown(hpLain.close);
      await mesin(hpLain).jalankan();
      final c2 = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(hpLain),
        syncProvider.overrideWith(_TanpaSinkron.new),
      ]);
      addTearDown(c2.dispose);

      final pA = await c.read(pembayaranRepoProvider).ajukan(pengelola, r);
      final pB = await c2.read(pembayaranRepoProvider).ajukan(profil(pendamping1, 'pendamping'), r);
      await mesin().jalankan();
      final h = await mesin(hpLain).jalankan();

      expect(server.t('pembayaran').keys, [pA.id]);
      expect(h.ditolak.single, contains('data ganda'));
      final diB = await hpLain.select(hpLain.pembayaranTbl).get();
      expect(diB.map((p) => p.id), [pA.id]); // milik perangkat lain ditarik, milik sendiri dibuang
      expect(diB.map((p) => p.id), isNot(contains(pB.id)));
    });
  });
}
