// UC-12 | WBS 3.3.3 — uji isi QR, pembacaan hasil pindai, dan verifikasi
// (lokal tanpa sinyal, lalu lewat RPC server).
import 'dart:convert';

import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/repo/qr_repo.dart';
import 'package:desawisata_digital/domain/qr.dart';
import 'package:desawisata_digital/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const token = 'a1b2c3d4e5f60718293a4b5c6d7e8f90';

void main() {
  group('isi QR & ekstrak token', () {
    test('URL verifikasi + token; tanpa URL → token mentah', () {
      expect(isiQr(token, 'https://koperasi.github.io/verif/'),
          'https://koperasi.github.io/verif/?t=$token');
      expect(isiQr(token, ''), token);
      expect(isiQr(token, 'https://x.id/v?lang=id'), 'https://x.id/v?lang=id&t=$token');
    });

    test('ekstrakToken dari URL / token mentah; menolak QR lain', () {
      expect(ekstrakToken('https://koperasi.github.io/verif/?t=$token'), token);
      expect(ekstrakToken('  $token \n'), token);
      expect(ekstrakToken('https://tokopedia.com/promo'), isNull);
      expect(ekstrakToken('WIFI:S:rumah;T:WPA;P:rahasia;;'), isNull);
      expect(ekstrakToken("x'; drop table reservasi; --"), isNull);
      expect(ekstrakToken(''), isNull);
      expect(ekstrakToken(null), isNull);
    });

    test('berlakuPada: checkin ≤ hari < checkout', () {
      final h = HasilVerifikasi(
          terverifikasi: true, sumber: 'lokal', checkin: DateTime(2026, 12, 21), checkout: DateTime(2026, 12, 24));
      expect(h.berlakuPada(DateTime(2026, 12, 20)), isFalse);
      expect(h.berlakuPada(DateTime(2026, 12, 21, 23)), isTrue);
      expect(h.berlakuPada(DateTime(2026, 12, 24)), isFalse);
    });
  });

  group('verifikasi', () {
    late AppDatabase db;
    late ProviderContainer c;
    late List<http.Request> permintaan;
    late List<Map<String, dynamic>> balasan;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      permintaan = [];
      balasan = [];
      final klien = MockClient((req) async {
        permintaan.add(req);
        return http.Response(jsonEncode(balasan), 200,
            headers: {'content-type': 'application/json'}, request: req);
      });
      c = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        supabaseProvider.overrideWithValue(SupabaseClient('http://uji', 'k',
            httpClient: klien, authOptions: const AuthClientOptions(autoRefreshToken: false))),
      ]);
    });

    tearDown(() async {
      c.dispose();
      await db.close();
    });

    test('token ada di perangkat → diperiksa lokal tanpa memanggil server', () async {
      await db.into(db.homestaysTbl).insert(const Homestay(
          id: 'h1', kode: 'HS-BLI-0001', nama: 'Pondok Sawah Ubud', pengelolaId: 'p1', desa: 'Kelusa',
          kecamatan: 'Ubud', provinsi: 'Bali', jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000));
      Future<void> isi(String id, String tok, String status) => db.into(db.reservasiTbl).insert(Reservasi(
          id: id, kode: 'RSV-$id', homestayId: 'h1', tglCheckin: '2026-12-21', tglCheckout: '2026-12-24',
          jumlahTamuDipesan: 2, namaPemesan: 'Budi', total: 1, komisi: 0, bagianPengelola: 1,
          status: status, qrToken: tok, dibuatOleh: 'p1', atasNama: 'p1'));
      await isi('r1', token, 'dipesan');
      await isi('r2', 'b' * 32, 'dibatalkan');

      final h = await c.read(qrRepoProvider).verifikasi(token);
      expect(h.sumber, 'lokal');
      expect(h.terverifikasi, isTrue);
      expect(h.namaHomestay, 'Pondok Sawah Ubud');
      expect(h.homestayId, 'h1');
      expect(h.checkin, DateTime(2026, 12, 21));

      final batal = await c.read(qrRepoProvider).verifikasi('b' * 32);
      expect(batal.terverifikasi, isFalse);
      expect(batal.status, 'dibatalkan');
      expect(permintaan, isEmpty);
    });

    test('tidak ada di perangkat → RPC verifikasi_qr; token tak dikenal', () async {
      balasan = [
        {'nama_homestay': 'Griya Kaliurang', 'desa': 'Purwobinangun', 'kecamatan': 'Pakem',
         'tgl_checkin': '2026-12-17', 'tgl_checkout': '2026-12-19', 'status': 'check_in', 'terverifikasi': true}
      ];
      final h = await c.read(qrRepoProvider).verifikasi(token);
      expect(h.sumber, 'server');
      expect(h.terverifikasi, isTrue);
      expect(h.namaHomestay, 'Griya Kaliurang');
      expect(permintaan.single.url.path, endsWith('/rpc/verifikasi_qr'));
      expect(jsonDecode(permintaan.single.body), {'token': token});

      balasan = [
        {'nama_homestay': null, 'desa': null, 'kecamatan': null, 'tgl_checkin': null,
         'tgl_checkout': null, 'status': null, 'terverifikasi': false}
      ];
      final asing = await c.read(qrRepoProvider).verifikasi('c' * 32);
      expect(asing.sumber, 'tidak_ditemukan');
      expect(asing.terverifikasi, isFalse);
    });
  });
}
