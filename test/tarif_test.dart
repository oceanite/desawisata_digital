// UC-05 / UC-06 / UC-14 | WBS 3.3.5 + 3.3.8 — uji validasi musim &
// komisi, ringkasan komisi, repositori admin offline lalu sinkron, dan
// rekonsiliasi baris yang dihapus di server.
import 'dart:convert';

import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/repo/reservasi_repo.dart' show GalatValidasi;
import 'package:desawisata_digital/data/repo/tarif_repo.dart';
import 'package:desawisata_digital/data/sync/sync_controller.dart';
import 'package:desawisata_digital/data/sync/sync_engine.dart';
import 'package:desawisata_digital/domain/komisi.dart';
import 'package:desawisata_digital/domain/tarif.dart';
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

const admin = '00000000-0000-0000-0000-00000000a001';
const hsId = '00000000-0000-0000-0000-00000000b001';
const pengaturanId = '00000000-0000-0000-0000-00000000d001';
const musimLama = '00000000-0000-0000-0000-00000000e003';

Profil profil(String peran) => Profil(id: admin, nama: peran, peran: peran, aktif: true, tampilDirektori: false);
DateTime t(String s) => DateTime.parse(s);

void main() {
  group('domain', () {
    test('periksaMusim & periksaPersenKomisi', () {
      expect(periksaMusim(nama: 'Lebaran', mulai: t('2027-03-20'), selesai: t('2027-03-28'), faktor: 1.5), isNull);
      expect(periksaMusim(nama: 'Satu hari', mulai: t('2027-03-20'), selesai: t('2027-03-20'), faktor: 1.2), isNull);
      expect(periksaMusim(nama: ' ', mulai: t('2027-03-20'), selesai: t('2027-03-28'), faktor: 1.5), contains('Nama'));
      expect(periksaMusim(nama: 'x', mulai: null, selesai: null, faktor: 1.5), contains('tanggal'));
      expect(periksaMusim(nama: 'x', mulai: t('2027-03-28'), selesai: t('2027-03-20'), faktor: 1.5),
          contains('sebelum'));
      expect(periksaMusim(nama: 'x', mulai: t('2027-03-20'), selesai: t('2027-03-28'), faktor: 0), contains('Faktor'));
      expect(periksaMusim(nama: 'x', mulai: t('2027-03-20'), selesai: t('2027-03-28'), faktor: null), contains('Faktor'));
      expect(periksaMusim(nama: 'x', mulai: t('2027-03-20'), selesai: t('2027-03-28'), faktor: 3.5), contains('Faktor'));
      expect(periksaPersenKomisi(0), isNull);
      expect(periksaPersenKomisi(12.5), isNull);
      expect(periksaPersenKomisi(101), isNotNull);
      expect(periksaPersenKomisi(null), isNotNull);
    });

    test('musimBeririsan: tepi tanggal dihitung beririsan (inklusif)', () {
      final lain = [
        (nama: 'A', mulai: t('2027-12-20'), selesai: t('2028-01-05'), faktor: 1.3),
        (nama: 'B', mulai: t('2028-01-06'), selesai: t('2028-01-10'), faktor: 1.1),
      ];
      expect(musimBeririsan(t('2028-01-05'), t('2028-01-05'), lain).map((m) => m.nama), ['A']);
      expect(musimBeririsan(t('2028-01-01'), t('2028-01-07'), lain).map((m) => m.nama), ['A', 'B']);
      expect(musimBeririsan(t('2028-02-01'), t('2028-02-07'), lain), isEmpty);
    });

    test('UC-14 ringkasKomisi: diperoleh = check_out, berjalan = aktif, batal tidak berkomisi', () {
      final r = ringkasKomisi([
        (id: '1', status: 'check_out', tglCheckin: '2027-01-03', komisi: 90000, total: 900000),
        (id: '2', status: 'dipesan', tglCheckin: '2027-01-20', komisi: 50000, total: 500000),
        (id: '3', status: 'dibatalkan', tglCheckin: '2027-01-21', komisi: 70000, total: 700000),
        (id: '4', status: 'check_in', tglCheckin: '2027-02-01', komisi: 30000, total: 300000),
        (id: '5', status: 'perlu_tinjau', tglCheckin: '2027-02-02', komisi: 10000, total: 100000),
      ]);
      expect(r.map((b) => b.bulan), ['2027-02', '2027-01']); // terbaru dulu
      final jan = r[1];
      expect((jan.diperoleh, jan.berjalan, jan.reservasi, jan.batal, jan.omzet), (90000, 50000, 2, 1, 1400000));
      expect((r[0].diperoleh, r[0].berjalan, r[0].semua), (0, 40000, 40000));
    });
  });

  group('repo + sinkron', () {
    // uji rekonsiliasi sengaja memakai dua "perangkat" in-memory
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    late AppDatabase db;
    late ProviderContainer c;
    late FakePostgrest server;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      server = FakePostgrest();
      server.seed('homestays', {
        'id': hsId, 'kode': 'HS-BLI-0001', 'nama': 'Pondok Sawah Ubud', 'pengelola_id': 'p1',
        'desa': 'Kelusa', 'kecamatan': 'Ubud', 'provinsi': 'Bali', 'lat': null, 'lng': null,
        'jumlah_kamar': 3, 'kapasitas_maks': 6, 'tarif_dasar': 450000,
      });
      server.seed('pengaturan', {'id': pengaturanId, 'persen_komisi_default': 10, 'batas_hari_approval': 2});
      server.seed('musim', {
        'id': musimLama, 'nama': 'Libur akhir tahun', 'tanggal_mulai': '2026-12-20',
        'tanggal_selesai': '2027-01-05', 'faktor': 1.3,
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

    MesinSinkron mesin() => MesinSinkron(
          db,
          SupabaseClient('http://uji', 'k',
              httpClient: server.client, authOptions: const AuthClientOptions(autoRefreshToken: false)),
        );

    Future<List<Map<String, dynamic>>> payloads() async =>
        [for (final o in await db.select(db.outboxTbl).get()) {'op': o.operasi, ...jsonDecode(o.payload)}];

    test('UC-05: semua operasi hanya untuk admin', () async {
      await mesin().jalankan();
      final repo = c.read(tarifRepoProvider);
      final h = await db.select(db.homestaysTbl).getSingle();
      for (final peran in ['pengelola', 'agen', 'keuangan', 'petugas_mutu', 'pendamping']) {
        final p = profil(peran);
        await expectLater(repo.simpanPengaturan(p, persenKomisi: 12, batasHari: 3), throwsA(isA<GalatValidasi>()));
        await expectLater(
            repo.simpanMusim(p, nama: 'x', mulai: t('2027-03-01'), selesai: t('2027-03-02'), faktor: 1.2),
            throwsA(isA<GalatValidasi>()));
        await expectLater(repo.ubahTarifDasar(p, h, 500000), throwsA(isA<GalatValidasi>()));
      }
      expect(await db.select(db.outboxTbl).get(), isEmpty);
    });

    test('UC-05: komisi, musim, tarif dasar diubah offline → hanya kolom terkait yang dikirim → server', () async {
      await mesin().jalankan(); // tarik data awal
      final repo = c.read(tarifRepoProvider);
      final saya = profil('admin');

      await expectLater(repo.simpanPengaturan(saya, persenKomisi: 150, batasHari: 2), throwsA(isA<GalatValidasi>()));
      await repo.simpanPengaturan(saya, persenKomisi: 10, batasHari: 2); // tidak berubah → tidak antre
      expect(await db.select(db.outboxTbl).get(), isEmpty);
      await repo.simpanPengaturan(saya, persenKomisi: 12.5, batasHari: 3);

      final baru = await repo.simpanMusim(saya,
          nama: ' Lebaran ', mulai: t('2027-03-20'), selesai: t('2027-03-28'), faktor: 1.5);
      expect(baru.nama, 'Lebaran');
      final lama = await (db.select(db.musimTbl)..where((m) => m.id.equals(musimLama))).getSingle();
      await repo.simpanMusim(saya,
          lama: lama, nama: lama.nama, mulai: t('2026-12-18'), selesai: t('2027-01-05'), faktor: 1.4);

      final h = await db.select(db.homestaysTbl).getSingle();
      expect(await repo.ubahTarifDasar(saya, h, 450000), isFalse);
      await expectLater(repo.ubahTarifDasar(saya, h, 0), throwsA(isA<GalatValidasi>()));
      expect(await repo.ubahTarifDasar(saya, h, 500000), isTrue);

      final p = await payloads();
      expect(p[0], {'op': 'update', 'persen_komisi_default': 12.5, 'batas_hari_approval': 3});
      expect(p[1]['op'], 'insert');
      expect(p[1]['tanggal_mulai'], '2027-03-20');
      expect(p[2], {
        'op': 'update', 'nama': 'Libur akhir tahun', 'tanggal_mulai': '2026-12-18',
        'tanggal_selesai': '2027-01-05', 'faktor': 1.4,
      });
      expect(p[3], {'op': 'update', 'tarif_dasar': 500000.0});

      final hasil = await mesin().jalankan();
      expect(hasil.terkirim, 4);
      expect(server.t('pengaturan')[pengaturanId]!['persen_komisi_default'], 12.5);
      expect(server.t('musim'), hasLength(2));
      expect(server.t('musim')[musimLama]!['faktor'], 1.4);
      expect(server.t('homestays')[hsId]!['tarif_dasar'], 500000.0);
      expect(server.t('homestays')[hsId]!['kapasitas_maks'], 6);
    });

    test('UC-05: pengaturan belum ada di perangkat → baris baru disisipkan', () async {
      await c.read(tarifRepoProvider).simpanPengaturan(profil('admin'), persenKomisi: 8, batasHari: 2);
      final p = await payloads();
      expect(p.single['op'], 'insert');
      expect(p.single['persen_komisi_default'], 8);
    });

    test('UC-04/05: musim dihapus admin → terhapus di server dan di perangkat LAIN saat pull', () async {
      final repo = c.read(tarifRepoProvider);
      await mesin().jalankan();
      await repo.simpanMusim(profil('admin'),
          nama: 'Lebaran', mulai: t('2027-03-20'), selesai: t('2027-03-28'), faktor: 1.5);
      await mesin().jalankan();

      // perangkat lain (mis. HP agen) sudah memegang kedua musim
      final lain = AppDatabase(NativeDatabase.memory());
      addTearDown(lain.close);
      final mesinLain = MesinSinkron(lain, SupabaseClient('http://uji', 'k',
          httpClient: server.client, authOptions: const AuthClientOptions(autoRefreshToken: false)));
      await mesinLain.jalankan();
      expect(await lain.select(lain.musimTbl).get(), hasLength(2));

      final m = await (db.select(db.musimTbl)..where((x) => x.id.equals(musimLama))).getSingle();
      await repo.hapusMusim(profil('admin'), m);
      expect((await payloads()).single['op'], 'delete');
      await mesin().jalankan();
      expect(server.t('musim').keys, isNot(contains(musimLama)));

      await mesinLain.jalankan();
      final sisa = await lain.select(lain.musimTbl).get();
      expect(sisa.map((x) => x.nama), ['Lebaran']);
      // tabel lain tidak ikut dibersihkan
      expect(await lain.select(lain.homestaysTbl).get(), hasLength(1));
    });
  });
}
