// UC-10 / UC-11 | WBS 3.3.4 + 3.3.8 — uji logika kapasitas & inspeksi,
// repositori offline, lalu sinkron (data dulu, foto sesudahnya) ke
// PostgREST + Storage tiruan.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:desawisata_digital/core/format.dart';
import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/foto_lokal.dart';
import 'package:desawisata_digital/data/repo/homestay_repo.dart';
import 'package:desawisata_digital/data/repo/inspeksi_repo.dart';
import 'package:desawisata_digital/data/repo/reservasi_repo.dart' show GalatValidasi;
import 'package:desawisata_digital/data/sync/sync_controller.dart';
import 'package:desawisata_digital/data/sync/sync_engine.dart';
import 'package:desawisata_digital/domain/inspeksi.dart';
import 'package:desawisata_digital/domain/kapasitas.dart';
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

const mutu = '00000000-0000-0000-0000-00000000a003';
const pengelola1 = '00000000-0000-0000-0000-00000000a011';
const agen1 = '00000000-0000-0000-0000-00000000a004';
const admin = '00000000-0000-0000-0000-00000000a001';

const hsUbud = Homestay(
  id: '00000000-0000-0000-0000-00000000b001', kode: 'HS-BLI-0001', nama: 'Pondok Sawah Ubud',
  pengelolaId: pengelola1, desa: 'Kelusa', kecamatan: 'Ubud', provinsi: 'Bali',
  jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000);

Profil profil(String id, String peran) => Profil(id: id, nama: peran, peran: peran, aktif: true, tampilDirektori: false);

Pemakaian pakai(String id, String ci, String co, int tamu, {String status = 'dipesan', String hs = 'H'}) => (
      id: id, homestayId: hs, checkin: DateTime.parse(ci), checkout: DateTime.parse(co), tamu: tamu, status: status);

void main() {
  group('domain', () {
    test('puncakTerisi: malam beririsan dijumlah, check-out = check-in tidak, lampau & batal diabaikan', () {
      final dari = DateTime(2027, 1, 10);
      final p = [
        pakai('a', '2027-01-10', '2027-01-13', 2),
        pakai('b', '2027-01-12', '2027-01-14', 3), // irisan dengan a pada malam 12 → 5
        pakai('c', '2027-01-14', '2027-01-16', 4), // mulai tepat saat b keluar → 4
        pakai('d', '2027-01-01', '2027-01-10', 9), // sudah selesai
        pakai('e', '2027-01-11', '2027-01-12', 9, status: 'dibatalkan'),
        pakai('f', '2027-01-11', '2027-01-12', 9, hs: 'LAIN'),
        pakai('g', '2027-01-08', '2027-01-11', 1, status: 'check_in'), // sedang menginap
      ];
      expect(puncakTerisi(homestayId: 'H', dari: dari, pemakaian: p), 5);
      expect(puncakTerisi(homestayId: 'H', dari: DateTime(2027, 1, 13), pemakaian: p), 4);
      expect(puncakTerisi(homestayId: 'KOSONG', dari: dari, pemakaian: p), 0);
      // malam 10: a(2) + g(1)
      expect(terdaftarPada(homestayId: 'H', tanggal: dari, pemakaian: p), 3);
      expect(terdaftarPada(homestayId: 'H', tanggal: DateTime(2027, 1, 13), pemakaian: p), 3);
    });

    test('saranHasil: tamu > kapasitas → tidak_sesuai', () {
      expect(saranHasil(tamuDitemukan: 7, kapasitasMaks: 6), 'tidak_sesuai');
      expect(saranHasil(tamuDitemukan: 6, kapasitasMaks: 6), 'sesuai');
    });

    test('kompresBertahap: berhenti di tahap pertama yang < 200 KB; gagal bila tidak pernah', () async {
      final dicoba = <(int, int)>[];
      final hasil = await kompresBertahap((sisi, mutu) async {
        dicoba.add((sisi, mutu));
        return Uint8List(dicoba.length < 3 ? 300 * 1024 : 150 * 1024);
      });
      expect(hasil.lengthInBytes, lessThan(batasFotoByte));
      expect(dicoba, [(1280, 80), (1280, 65), (1080, 55)]);

      await expectLater(
          kompresBertahap((_, _) async => Uint8List(batasFotoByte)), throwsA(isA<GalatFoto>()));
      await expectLater(kompresBertahap((_, _) async => null), throwsA(isA<GalatFoto>()));
    });
  });

  group('repo + sinkron', () {
    late AppDatabase db;
    late ProviderContainer c;
    late FakePostgrest server;
    late Directory dirFoto;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dirFoto = await Directory.systemTemp.createTemp('foto_uji');
      server = FakePostgrest(aturan: aturanDesaWisata);
      server.seed('homestays', {
        'id': hsUbud.id, 'kode': hsUbud.kode, 'nama': hsUbud.nama, 'pengelola_id': pengelola1,
        'desa': 'Kelusa', 'kecamatan': 'Ubud', 'provinsi': 'Bali', 'lat': null, 'lng': null,
        'jumlah_kamar': 3, 'kapasitas_maks': 6, 'tarif_dasar': 450000,
      });
      c = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        syncProvider.overrideWith(_TanpaSinkron.new),
        direktoriFotoProvider.overrideWith((_) async => dirFoto),
      ]);
      await db.into(db.homestaysTbl).insert(hsUbud);
    });

    tearDown(() async {
      c.dispose();
      await db.close();
      if (await dirFoto.exists()) await dirFoto.delete(recursive: true);
    });

    MesinSinkron mesin() => MesinSinkron(
          db,
          SupabaseClient('http://uji', 'k',
              httpClient: server.client, authOptions: const AuthClientOptions(autoRefreshToken: false)),
        );

    Future<Inspeksi> catat(Profil saya,
            {String? hasil = 'sesuai', int tamu = 4, String? catatan, Uint8List? foto, DateTime? tanggal}) =>
        c.read(inspeksiRepoProvider).catat(
              saya: saya,
              homestay: hsUbud,
              tanggal: tanggal ?? hariIni(),
              hasil: hasil,
              tamu: tamu,
              catatan: catatan,
              foto: foto,
            );

    test('UC-10: hanya petugas mutu/admin; yang dikirim hanya kapasitas & kamar; tanpa perubahan → tidak antre',
        () async {
      final repo = c.read(homestayRepoProvider);
      await expectLater(repo.aturKapasitas(hsUbud, kapasitas: 4, kamar: 2, peran: 'pengelola'),
          throwsA(isA<GalatValidasi>()));
      await expectLater(repo.aturKapasitas(hsUbud, kapasitas: 0, kamar: 2, peran: 'petugas_mutu'),
          throwsA(isA<GalatValidasi>()));
      expect(await repo.aturKapasitas(hsUbud, kapasitas: 6, kamar: 3, peran: 'petugas_mutu'), isFalse);
      expect(await db.select(db.outboxTbl).get(), isEmpty);

      expect(await repo.aturKapasitas(hsUbud, kapasitas: 4, kamar: 2, peran: 'petugas_mutu'), isTrue);
      final lokal = await db.select(db.homestaysTbl).getSingle();
      expect((lokal.kapasitasMaks, lokal.jumlahKamar, lokal.nama), (4, 2, hsUbud.nama));
      final ob = await db.select(db.outboxTbl).getSingle();
      expect(jsonDecode(ob.payload), {'kapasitas_maks': 4, 'jumlah_kamar': 2});

      await mesin().jalankan();
      expect(server.t('homestays')[hsUbud.id]!['kapasitas_maks'], 4);
      expect(server.t('homestays')[hsUbud.id]!['tarif_dasar'], 450000);
    });

    test('UC-11: validasi peran, hasil, catatan pelanggaran, tanggal, ukuran foto', () async {
      final petugas = profil(mutu, 'petugas_mutu');
      Future<void> tolak(Future<Object?> f) => expectLater(f, throwsA(isA<GalatValidasi>()));
      await tolak(catat(profil(agen1, 'agen')));
      await tolak(catat(profil(pengelola1, 'pengelola')));
      await tolak(catat(petugas, hasil: null));
      await tolak(catat(petugas, hasil: 'tidak_sesuai', catatan: '  '));
      await tolak(catat(petugas, tanggal: hariIni().add(const Duration(days: 1))));
      await tolak(catat(petugas, foto: Uint8List(batasFotoByte)));
      expect(await db.select(db.inspeksiTbl).get(), isEmpty);
      expect(dirFoto.listSync(), isEmpty);

      final adm = await catat(profil(admin, 'admin'), hasil: 'tidak_sesuai', tamu: 8, catatan: 'Tamu 8 > kapasitas 6');
      expect(adm.petugasId, admin);
      expect(adm.fotoPath, isNull);
      expect((await db.select(db.outboxTbl).get()).map((o) => o.operasi), ['insert']);
    });

    test('UC-11: offline → data + foto antre berurutan; online → data dulu, lalu foto ke bucket inspeksi',
        () async {
      final foto = Uint8List.fromList(List.generate(50 * 1024, (i) => i % 251));
      final ins = await catat(profil(mutu, 'petugas_mutu'), hasil: 'tidak_sesuai', tamu: 8,
          catatan: 'Kasur tambahan di ruang tamu', foto: foto);

      expect(ins.fotoPath, '${hsUbud.id}/${ins.id}.jpg');
      final berkas = berkasFoto(dirFoto, ins.id);
      expect(await berkas.readAsBytes(), foto);
      final ob = await db.select(db.outboxTbl).get();
      expect(ob.map((o) => o.operasi), ['insert', 'upload']);
      expect(jsonDecode(ob[1].payload),
          {'bucket': 'inspeksi', 'path': ins.fotoPath, 'file': berkas.path});

      // mode pesawat: tidak ada yang hilang
      server.online = false;
      final h1 = await mesin().jalankan();
      expect(h1.koneksiPutus, isTrue);
      expect(await db.select(db.outboxTbl).get(), hasLength(2));

      server.online = true;
      final h2 = await mesin().jalankan();
      expect(h2.terkirim, 2);
      expect(h2.ditolak, isEmpty);
      final row = server.t('inspeksi')[ins.id]!;
      expect(row['hasil'], 'tidak_sesuai');
      expect(row['jumlah_tamu_saat_inspeksi'], 8);
      expect(row['foto_path'], ins.fotoPath);
      final obj = server.objek['inspeksi/${ins.fotoPath}']!;
      expect(obj.length, greaterThan(foto.length)); // multipart berisi foto
      expect(await db.select(db.outboxTbl).get(), isEmpty);
      expect(await berkas.exists(), isTrue, reason: 'foto tetap bisa dilihat offline');

      // kirim ulang tidak menggandakan
      await mesin().jalankan();
      expect(server.t('inspeksi'), hasLength(1));
    });

    test('UC-11: insert ditolak server → unggah foto ikut dibatalkan; unggah ditolak → gagal, data tetap',
        () async {
      final petugas = profil(mutu, 'petugas_mutu');
      final foto = Uint8List(10 * 1024);

      server.aturan = (s, tabel, lama, baru) {
        if (tabel == 'inspeksi') throw GalatServer('42501', 'new row violates row-level security policy');
        return aturanDesaWisata(s, tabel, lama, baru);
      };
      final a = await catat(petugas, foto: foto);
      var h = await mesin().jalankan();
      expect(h.ditolak, hasLength(1)); // unggah ikut batal tanpa notifikasi ganda
      var ob = await db.select(db.outboxTbl).get();
      expect(ob.map((o) => (o.operasi, o.status)), [('insert', 'gagal'), ('upload', 'gagal')]);
      expect(ob[1].pesanError, startsWith('Dibatalkan'));
      expect(server.objek, isEmpty);
      // server tidak pernah menerimanya → salinan lokal dibuang
      expect(await (db.select(db.inspeksiTbl)..where((t) => t.id.equals(a.id))).get(), isEmpty);

      await db.delete(db.outboxTbl).go();
      server.aturan = aturanDesaWisata;
      server.tolakStorage = true;
      final b = await catat(petugas, foto: foto);
      h = await mesin().jalankan();
      expect(server.t('inspeksi').containsKey(b.id), isTrue);
      ob = await db.select(db.outboxTbl).get();
      expect(ob.single.operasi, 'upload');
      expect(ob.single.status, 'gagal');
      expect(ob.single.pesanError, contains('Unggah ditolak'));
    });
  });
}
