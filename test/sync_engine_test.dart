// UC-04 | WBS 3.3.8 — uji mesin sinkronisasi offline-first.
// Drift in-memory + SupabaseClient asli + PostgREST tiruan.
import 'dart:convert';

import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/local_writer.dart';
import 'package:desawisata_digital/data/sync/serial.dart';
import 'package:desawisata_digital/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'fake_postgrest.dart';

const _uuid = Uuid();
const hsUbud = '00000000-0000-0000-0000-00000000b001'; // kapasitas 6

class Perangkat {
  Perangkat(FakePostgrest server)
      : db = AppDatabase(NativeDatabase.memory()),
        client = SupabaseClient(
          'http://server.uji',
          'kunci-uji',
          httpClient: server.client,
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ) {
    mesin = MesinSinkron(db, client);
    penulis = PenulisLokal(db, setelahTulis: () {});
  }

  final AppDatabase db;
  final SupabaseClient client;
  late final MesinSinkron mesin;
  late final PenulisLokal penulis;

  Future<Reservasi> pesan({int tamu = 2, String ci = '2027-02-10', String co = '2027-02-12'}) async {
    final r = Reservasi(
      id: _uuid.v4(),
      kode: 'RSV-${ci.replaceAll('-', '')}-${_uuid.v4().substring(0, 4).toUpperCase()}',
      homestayId: hsUbud,
      tglCheckin: ci,
      tglCheckout: co,
      jumlahTamuDipesan: tamu,
      namaPemesan: 'Tamu Uji',
      total: 900000,
      komisi: 0,
      bagianPengelola: 900000,
      status: 'dipesan',
      qrToken: _uuid.v4().replaceAll('-', ''),
      createdAt: DateTime.now(),
    );
    await penulis.sisipkan(db.reservasiTbl, r);
    return r;
  }

  Future<void> ubahStatus(Reservasi r, String status, {int? datang}) => penulis.ubah(
        db.reservasiTbl,
        r.copyWith(status: status, jumlahTamuDatang: Value(datang ?? r.jumlahTamuDatang)),
        ['status', 'jumlah_tamu_datang'],
      );

  Future<List<OutboxItem>> outbox() => db.select(db.outboxTbl).get();
  Future<Reservasi?> lokal(String id) =>
      (db.select(db.reservasiTbl)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> tutup() => db.close();
}

void main() {
  late FakePostgrest server;
  // beberapa "perangkat" in-memory sengaja dibuat dalam satu uji
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  setUp(() {
    server = FakePostgrest(aturan: aturanDesaWisata);
    server.seed('homestays', {
      'id': hsUbud,
      'kode': 'HS-BLI-0001',
      'nama': 'Pondok Sawah Ubud',
      'pengelola_id': '00000000-0000-0000-0000-00000000a011',
      'desa': 'Kelusa',
      'kecamatan': 'Ubud',
      'provinsi': 'Bali',
      'lat': -8.46,
      'lng': 115.24,
      'jumlah_kamar': 3,
      'kapasitas_maks': 6,
      'tarif_dasar': 450000,
    });
  });

  test('mode pesawat: data offline terkirim 100% setelah online, tanpa duplikat', () async {
    final hp = Perangkat(server);
    server.online = false;

    final dibuat = <Reservasi>[];
    for (var i = 0; i < 5; i++) {
      dibuat.add(await hp.pesan(tamu: 1, ci: '2027-03-0${i + 1}', co: '2027-03-0${i + 2}'));
    }
    await hp.ubahStatus(dibuat.first, 'check_in', datang: 1);

    var hasil = await hp.mesin.jalankan();
    expect(hasil.koneksiPutus, isTrue);
    expect((await hp.outbox()).where((o) => o.status == 'menunggu'), hasLength(6));
    expect(server.t('reservasi'), isEmpty);
    // UI tetap membaca data lokal
    expect(await hp.db.select(hp.db.reservasiTbl).get(), hasLength(5));

    server.online = true;
    hasil = await hp.mesin.jalankan();
    expect(hasil.koneksiPutus, isFalse);
    expect(hasil.terkirim, 6);
    expect(await hp.outbox(), isEmpty);
    expect(server.t('reservasi'), hasLength(5));
    expect(server.t('reservasi')[dibuat.first.id]!['status'], 'check_in');

    // sinkron ulang tidak menggandakan apa pun
    await hp.mesin.jalankan();
    expect(server.t('reservasi'), hasLength(5));
    expect(await hp.db.select(hp.db.reservasiTbl).get(), hasLength(5));
    // salinan lokal kini membawa updated_at resmi server
    expect((await hp.lokal(dibuat.last.id))!.updatedAt, isNotNull);
    await hp.tutup();
  });

  test('respons hilang setelah server menerima → kirim ulang idempoten', () async {
    final hp = Perangkat(server);
    server.online = false;
    final r = await hp.pesan();
    server.online = true;

    server.hilangkanResponsBerikutnya = true;
    final hasil = await hp.mesin.jalankan();
    expect(hasil.koneksiPutus, isTrue);
    expect(server.t('reservasi'), hasLength(1)); // server sudah menyimpan
    expect(await hp.outbox(), hasLength(1)); // klien belum tahu

    await hp.mesin.jalankan(); // kirim ulang
    expect(server.t('reservasi'), hasLength(1));
    expect(server.t('reservasi').keys.single, r.id);
    expect(await hp.outbox(), isEmpty);
    await hp.tutup();
  });

  test('konflik dua perangkat offline → yang kedua menjadi perlu_tinjau setelah sinkron', () async {
    final a = Perangkat(server), b = Perangkat(server);
    server.online = false;
    final ra = await a.pesan(tamu: 4); // kapasitas 6
    final rb = await b.pesan(tamu: 3); // masing-masing lolos BR-01 lokal
    server.online = true;

    await a.mesin.jalankan();
    await b.mesin.jalankan();
    expect(server.t('reservasi')[ra.id]!['status'], 'dipesan');
    expect(server.t('reservasi')[rb.id]!['status'], 'perlu_tinjau');
    // perangkat B melihat status resmi setelah pull
    expect((await b.lokal(rb.id))!.status, 'perlu_tinjau');
    // okupansi anonim ikut tersinkron untuk validasi BR-01 offline
    expect(await b.db.select(b.db.okupansiTbl).get(), hasLength(2));
    await a.tutup();
    await b.tutup();
  });

  test('transisi ditolak server → outbox gagal + pesan, rekam dikembalikan ke versi server', () async {
    final hp = Perangkat(server);
    final r = await hp.pesan();
    final lain = await hp.pesan(ci: '2027-04-01', co: '2027-04-02');
    await hp.mesin.jalankan();

    server.online = false;
    await hp.ubahStatus(r, 'check_out', datang: 2); // dipesan → check_out (tidak sah)
    await hp.ubahStatus(r.copyWith(status: 'check_out'), 'dibatalkan'); // ikut batal
    await hp.ubahStatus(lain, 'check_in', datang: 1); // sah, rekam lain
    expect((await hp.lokal(r.id))!.status, 'dibatalkan'); // optimistis di lokal
    server.online = true;

    final hasil = await hp.mesin.jalankan();
    expect(hasil.ditolak.first, startsWith('BR-04'));
    final ob = await hp.outbox();
    expect(ob, hasLength(2));
    expect(ob.every((o) => o.status == 'gagal'), isTrue);
    expect(ob.first.pesanError, contains('BR-04: transisi status dipesan → check_out tidak sah'));
    expect((await hp.lokal(r.id))!.status, 'dipesan'); // diambil ulang dari server
    expect(server.t('reservasi')[lain.id]!['status'], 'check_in'); // yang sah tetap terkirim
    await hp.tutup();
  });

  test('pull bertahap (keyset) tidak melewatkan baris dengan updated_at sama', () async {
    const ts = '2026-12-31T00:00:00.000001+00:00';
    for (var i = 0; i < 1203; i++) {
      server.seed('musim', {
        'id': _uuid.v4(),
        'nama': 'M$i',
        'tanggal_mulai': '2027-01-01',
        'tanggal_selesai': '2027-01-02',
        'faktor': 1.0,
      }, updatedAt: ts);
    }
    final hp = Perangkat(server);
    var hasil = await hp.mesin.jalankan();
    expect(await hp.db.select(hp.db.musimTbl).get(), hasLength(1203));
    expect(hasil.diterima, 1203 + 1); // + 1 homestay

    // perubahan berikutnya: hanya baris yang berubah yang ditarik
    final id = server.t('musim').keys.first;
    server.t('musim')[id] = {...server.t('musim')[id]!, 'faktor': 1.3, 'updated_at': server.sekarang()};
    hasil = await hp.mesin.jalankan();
    expect(hasil.diterima, 1);
    final m = await (hp.db.select(hp.db.musimTbl)..where((t) => t.id.equals(id))).getSingle();
    expect(m.faktor, 1.3);
    await hp.tutup();
  });

  test('payload outbox: snake_case, tanpa updated_at, waktu UTC ISO-8601', () async {
    final hp = Perangkat(server);
    final r = await hp.pesan();
    final p = jsonDecode((await hp.outbox()).single.payload) as Map<String, dynamic>;
    expect(p['id'], r.id);
    expect(p['homestay_id'], hsUbud);
    expect(p['jumlah_tamu_dipesan'], 2);
    expect(p.containsKey('updated_at'), isFalse);
    expect(p['created_at'] as String, endsWith('Z'));
    expect(keServer(r).keys.every((k) => k == k.toLowerCase()), isTrue);
    await hp.tutup();
  });
}
