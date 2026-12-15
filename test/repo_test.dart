// UC-01 / UC-03 / UC-13 / UC-15 | WBS 3.3.8 — uji repositori offline
// lalu sinkron ke PostgREST tiruan.
import 'dart:convert';

import 'package:desawisata_digital/core/format.dart';
import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/repo/homestay_repo.dart';
import 'package:desawisata_digital/data/repo/pengguna_repo.dart';
import 'package:desawisata_digital/data/repo/reservasi_repo.dart';
import 'package:desawisata_digital/data/sync/sync_controller.dart';
import 'package:desawisata_digital/data/sync/sync_engine.dart';
import 'package:desawisata_digital/providers.dart';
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
const agen1 = '00000000-0000-0000-0000-00000000a004';
const admin = '00000000-0000-0000-0000-00000000a001';

const hsPakem = Homestay(
  id: '00000000-0000-0000-0000-00000000b003', kode: 'HS-YOG-0001', nama: 'Omah Merapi',
  pengelolaId: pengelola2, desa: 'Hargobinangun', kecamatan: 'Pakem', provinsi: 'DI Yogyakarta',
  jumlahKamar: 4, kapasitasMaks: 8, tarifDasar: 350000);

Profil profil(String id, String peran) => Profil(id: id, nama: peran, peran: peran, aktif: true, tampilDirektori: false);

void main() {
  late AppDatabase db;
  late ProviderContainer c;
  late FakePostgrest server;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    server = FakePostgrest(aturan: aturanDesaWisata);
    server.seed('homestays', {
      'id': hsPakem.id, 'kode': hsPakem.kode, 'nama': hsPakem.nama, 'pengelola_id': pengelola2,
      'desa': hsPakem.desa, 'kecamatan': 'Pakem', 'provinsi': hsPakem.provinsi, 'lat': null, 'lng': null,
      'jumlah_kamar': 4, 'kapasitas_maks': 8, 'tarif_dasar': 350000,
    });
    c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      syncProvider.overrideWith(_TanpaSinkron.new),
    ]);
    await db.into(db.homestaysTbl).insert(hsPakem);
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<Reservasi> pesan(Profil saya, {int tamu = 3}) => c.read(reservasiRepoProvider).buat(
        saya: saya,
        homestay: hsPakem,
        checkin: hariIni().add(const Duration(days: 5)),
        checkout: hariIni().add(const Duration(days: 7)),
        tamu: tamu,
        namaPemesan: 'Tamu',
        pemakaian: const [],
        musim: const [],
        persenKomisi: 10,
      );

  MesinSinkron mesin() => MesinSinkron(
        db,
        SupabaseClient('http://uji', 'k',
            httpClient: server.client, authOptions: const AuthClientOptions(autoRefreshToken: false)),
      );

  test('UC-13: pendamping mencatat atas nama pengelola; komisi 0 tanpa agen', () async {
    final r = await pesan(profil(pendamping1, 'pendamping'));
    expect(r.dibuatOleh, pendamping1);
    expect(r.atasNama, pengelola2);
    expect(r.agenId, isNull);
    expect(r.total, 700000);
    expect(r.komisi, 0);
  });

  test('UC-02: agen → agen_id & komisi terisi; BR-02 tanggal lampau ditolak kecuali admin', () async {
    final r = await pesan(profil(agen1, 'agen'));
    expect(r.agenId, agen1);
    expect(r.komisi, 70000);

    Future<Reservasi> lampau(Profil p) => c.read(reservasiRepoProvider).buat(
          saya: p, homestay: hsPakem,
          checkin: hariIni().subtract(const Duration(days: 3)),
          checkout: hariIni().subtract(const Duration(days: 1)),
          tamu: 1, namaPemesan: 'x', pemakaian: const [], musim: const [], persenKomisi: 10);
    await expectLater(lampau(profil(pengelola2, 'pengelola')), throwsA(isA<GalatValidasi>()));
    expect((await lampau(profil(admin, 'admin'))).atasNama, pengelola2);
  });

  test('UC-03: check-in & check-out offline lalu tersinkron; transisi tidak sah ditolak di klien', () async {
    final saya = profil(pendamping1, 'pendamping');
    final repo = c.read(reservasiRepoProvider);
    var r = await pesan(saya);

    await expectLater(repo.checkOut(saya, r, 3), throwsA(isA<GalatValidasi>())); // belum check-in
    await expectLater(repo.checkIn(profil(agen1, 'agen'), r, 3), throwsA(isA<GalatValidasi>())); // agen

    await repo.checkIn(saya, r, 2);
    r = (await db.select(db.reservasiTbl).getSingle());
    expect(r.status, 'check_in');
    expect(r.jumlahTamuDatang, 2);
    await repo.checkOut(saya, r, 2);

    final ob = await db.select(db.outboxTbl).get();
    expect(ob.map((o) => o.operasi), ['insert', 'update', 'update']);
    expect(jsonDecode(ob[1].payload), {'status': 'check_in', 'jumlah_tamu_datang': 2});

    final h = await mesin().jalankan();
    expect(h.terkirim, 3);
    expect(server.t('reservasi')[r.id]!['status'], 'check_out');
    expect(server.t('reservasi')[r.id]!['jumlah_tamu_datang'], 2);
  });

  test('UC-01: registrasi homestay offline → kode berurutan, terkirim saat sinkron', () async {
    final h = await c.read(homestayRepoProvider).daftarkan((
      nama: 'Griya Baru', pengelolaId: pengelola2, desa: 'Pakembinangun', kecamatan: 'Pakem',
      provinsi: 'DI Yogyakarta', lat: null, lng: null, jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 300000,
    ));
    expect(h.kode, 'HS-YOG-0002');
    await expectLater(
      c.read(homestayRepoProvider).daftarkan((
        nama: '', pengelolaId: pengelola2, desa: 'x', kecamatan: 'x', provinsi: 'Bali',
        lat: null, lng: null, jumlahKamar: 1, kapasitasMaks: 1, tarifDasar: 1,
      )),
      throwsA(isA<GalatValidasi>()),
    );
    await mesin().jalankan();
    expect(server.t('homestays')[h.id]!['kode'], 'HS-YOG-0002');
  });

  test('UC-15: penugasan pendamping offline, dicabut sebelum terkirim → server tidak berubah', () async {
    final repo = c.read(penggunaRepoProvider);
    await repo.tugaskan(pendamping1, pengelola2);
    await repo.tugaskan(pendamping1, pengelola2); // ganda diabaikan
    final p = await db.select(db.pendampingAssignmentTbl).getSingle();
    await repo.cabut(p);
    expect(await db.select(db.pendampingAssignmentTbl).get(), isEmpty);
    final ob = await db.select(db.outboxTbl).get();
    expect(ob.single.operasi, 'delete'); // insert yang belum terkirim ikut dibuang
    await mesin().jalankan();
    expect(server.t('pendamping_assignment'), isEmpty);
  });

  test('CR-01 UC-18: persetujuan direktori agen tersimpan offline & ikut terkirim; non-agen selalu false', () async {
    final repo = c.read(penggunaRepoProvider);
    final agen = profil(agen1, 'agen');
    final mutu = profil('00000000-0000-0000-0000-00000000a003', 'petugas_mutu');
    await db.into(db.profilesTbl).insert(agen);
    await db.into(db.profilesTbl).insert(mutu);

    await repo.ubahProfil(agen, nama: agen.nama, peran: 'agen', aktif: true, tampilDirektori: true);
    await repo.ubahProfil(mutu, nama: mutu.nama, peran: 'petugas_mutu', aktif: true, tampilDirektori: true);

    final lokal = {for (final p in await db.select(db.profilesTbl).get()) p.id: p.tampilDirektori};
    expect(lokal[agen1], isTrue);
    expect(lokal[mutu.id], isFalse);
    final ob = await db.select(db.outboxTbl).get();
    expect(jsonDecode(ob.first.payload), containsPair('tampil_direktori', true));
  });
}
