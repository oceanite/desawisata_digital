// UC-16 | WBS 3.3.7 + NFR | WBS 3.3.8 — uji CSV (escape, injeksi rumus),
// ringkasan perubahan audit, parsing dashboard, dan LaporanRepo terhadap
// server tiruan (hak admin, parameter RPC, halaman audit, ekspor tabel).
import 'dart:convert';
import 'dart:io';

import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/repo/laporan_repo.dart';
import 'package:desawisata_digital/domain/audit.dart';
import 'package:desawisata_digital/domain/csv.dart';
import 'package:desawisata_digital/domain/dashboard.dart';
import 'package:desawisata_digital/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'fake_postgrest.dart';

const adminId = '00000000-0000-0000-0000-00000000a001';
/// Isi berkas CSV: wajib diawali byte BOM UTF-8 (EF BB BF); dekoder utf8
/// Dart membuang BOM itu.
Future<String> isiCsv(File f) async {
  final b = await f.readAsBytes();
  expect(b.take(3), [0xEF, 0xBB, 0xBF]);
  return utf8.decode(b);
}

Profil profil(String peran) => Profil(id: adminId, nama: peran, peran: peran, aktif: true, tampilDirektori: false);

void main() {
  group('domain', () {
    test('CSV: BOM, CRLF, kutip, koma, baris baru, dan penjaga rumus', () {
      final csv = keCsv(['kode', 'catatan', 'angka', 'aktif', 'kosong'], [
        ['RSV-1', 'kamar "depan", lantai 2', -5, true, null],
        ['=SUM(A1:A9)', 'baris\nbaru', 12.5, false, ''],
        ['+62812', '@cmd', 0, null, '-x'],
      ]);
      expect(csv.startsWith(bomUtf8), isTrue);
      final baris = csv.substring(1).split('\r\n');
      expect(baris[0], 'kode,catatan,angka,aktif,kosong');
      expect(baris[1], 'RSV-1,"kamar ""depan"", lantai 2",-5,true,');
      expect(baris[2], '\'=SUM(A1:A9),"baris\nbaru",12.5,false,');
      expect(baris[3], "'+62812,'@cmd,0,,'-x");
      expect(baris.last, ''); // diakhiri CRLF
      expect(selCsv({'a': 1}), '"{""a"":1}"');
      expect(selCsv(DateTime.utc(2027, 1, 2, 3)), '2027-01-02T03:00:00.000Z');
    });

    test('petaKeCsv: kolom gabungan urut kemunculan; nama berkas aman', () {
      final csv = petaKeCsv([
        {'id': 'a', 'x': 1},
        {'id': 'b', 'y': 2},
      ]);
      expect(csv.substring(1).split('\r\n').take(3), ['id,x,y', 'a,1,', 'b,,2']);
      expect(namaBerkasCsv('audit log/../x', DateTime(2027, 3, 4, 5, 6, 7)),
          'desawisata_audit_log____x_20270304-050607.csv');
    });

    test('perubahanAudit: hanya kolom berubah, tanpa updated_at; INSERT/DELETE', () {
      final lama = {'id': 'r', 'status': 'dipesan', 'total': 900000, 'updated_at': 't1', 'catatan': null};
      final baru = {'id': 'r', 'status': 'check_in', 'total': 900000.0, 'updated_at': 't2', 'catatan': null};
      final u = perubahanAudit(lama, baru);
      expect(u.map((x) => (x.kolom, x.lama, x.baru)), [('status', 'dipesan', 'check_in')]);
      expect(perubahanAudit(null, baru).map((x) => x.kolom), ['id', 'status', 'total']);
      expect(perubahanAudit(lama, null).map((x) => x.kolom), ['id', 'status', 'total']);
      expect(teksNilaiAudit(null), '—');
    });

    test('dashboard: parsing RPC, format angka, rentang bulan lintas tahun', () {
      final b = BarisDashboard.dariJson({
        'kecamatan': 'Ubud', 'bulan': '2026-12-01', 'jumlah_reservasi': 4, 'selisih_pct': 12.5,
        'median_hari_bayar': '3.0', 'pct_pelanggaran': null, 'pct_mandiri': 50, 'pct_agen_aktif': 33.3,
      });
      expect((b.kecamatan, b.bulan, b.jumlahReservasi, b.medianHariBayar), ('Ubud', '2026-12-01', 4, 3.0));
      expect(teksIndikator(b.selisihPct, '%'), '12,5%');
      expect(teksIndikator(b.medianHariBayar, ' hari'), '3 hari');
      expect(teksIndikator(b.pctPelanggaran, '%'), '–');
      expect(b.keCsv()['bulan'], '2026-12');
      final r = rentangBulan(DateTime(2027, 1, 15), 3);
      expect((r.dari, r.sampai), (DateTime(2026, 11, 1), DateTime(2027, 1, 1)));
    });
  });

  group('LaporanRepo', () {
    late AppDatabase db;
    late ProviderContainer c;
    late FakePostgrest server;
    late Directory tmp;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      server = FakePostgrest();
      tmp = await Directory.systemTemp.createTemp('ekspor_uji');
      c = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        supabaseProvider.overrideWithValue(SupabaseClient('http://uji', 'k',
            httpClient: server.client, authOptions: const AuthClientOptions(autoRefreshToken: false))),
        direktoriEksporProvider.overrideWith((ref) async => tmp),
      ]);
    });

    tearDown(() async {
      c.dispose();
      await db.close();
      await tmp.delete(recursive: true);
    });

    LaporanRepo repo() => c.read(laporanRepoProvider);

    test('semua operasi hanya untuk admin (tanpa menghubungi server)', () async {
      for (final p in ['pengelola', 'pendamping', 'agen', 'keuangan', 'petugas_mutu']) {
        final saya = profil(p);
        await expectLater(repo().dashboard(saya, dari: DateTime(2026), sampai: DateTime(2026)),
            throwsA(isA<GalatLaporan>()));
        await expectLater(repo().audit(saya), throwsA(isA<GalatLaporan>()));
        await expectLater(repo().eksporTabel(saya, 'reservasi'), throwsA(isA<GalatLaporan>()));
      }
      expect(server.jumlahPermintaan, 0);
      expect(tmp.listSync(), isEmpty);
    });

    test('UC-16: dashboard memanggil dashboard_mov dengan rentang tanggal; 42501 diteruskan', () async {
      server.rpc['dashboard_mov'] = (p) => [
            {'kecamatan': 'Ubud', 'bulan': '2026-12-01', 'jumlah_reservasi': 3, 'selisih_pct': 10.0,
             'median_hari_bayar': 2.5, 'pct_pelanggaran': 50.0, 'pct_mandiri': 66.7, 'pct_agen_aktif': 50.0},
          ];
      final rows = await repo().dashboard(profil('admin'), dari: DateTime(2026, 7, 1), sampai: DateTime(2026, 12, 1));
      expect(server.parameterRpc['dashboard_mov'], {'p_dari': '2026-07-01', 'p_sampai': '2026-12-01'});
      expect(rows.single.pctMandiri, 66.7);

      server.rpc['dashboard_mov'] = (_) => throw GalatServer('42501', 'UC-16: dashboard hanya untuk admin');
      await expectLater(repo().dashboard(profil('admin'), dari: DateTime(2026), sampai: DateTime(2026)),
          throwsA(isA<PostgrestException>().having((e) => e.code, 'code', '42501')));
    });

    test('audit: terbaru dulu, per halaman 30, filter tabel & id rekam; ekspor CSV', () async {
      for (var i = 1; i <= 35; i++) {
        server.t('audit_log')['$i'] = {
          'id': i,
          'tabel': i.isEven ? 'reservasi' : 'pembayaran',
          'record_id': i == 7 ? 'rek-7' : 'rek-x',
          'aksi': 'UPDATE',
          'oleh': adminId,
          'waktu': DateTime.utc(2027, 1, 1).add(Duration(minutes: i)).toIso8601String(),
          'nilai_lama': {'status': 'a'},
          'nilai_baru': {'status': 'b'},
        };
      }
      final saya = profil('admin');
      final h0 = await repo().audit(saya);
      expect(h0.length, ukuranHalamanAudit);
      expect(h0.first.id, 35);
      expect(server.kueriTerakhir['audit_log']!['order'], contains('waktu.desc'));
      final h1 = await repo().audit(saya, halaman: 1);
      expect(h1.map((e) => e.id), [5, 4, 3, 2, 1]);

      final rsv = await repo().audit(saya, tabel: 'reservasi');
      expect(rsv.every((e) => e.tabel == 'reservasi'), isTrue);
      expect(rsv.length, 17);
      final satu = await repo().audit(saya, recordId: 'rek-7');
      expect(satu.single.id, 7);
      expect(perubahanAudit(satu.single.lama, satu.single.baru).single.kolom, 'status');

      final f = await repo().eksporAudit(saya, h1);
      final isi = await isiCsv(f);
      expect(isi.split('\r\n').first, 'id,waktu,tabel,record_id,aksi,oleh,nilai_lama,nilai_baru');
      expect(isi, contains('"{""status"":""a""}"'));
      await expectLater(repo().eksporAudit(saya, const []), throwsA(isA<GalatLaporan>()));
    });

    test('ekspor tabel lokal: kolom snake_case seperti server, termasuk data belum terkirim', () async {
      await db.into(db.homestaysTbl).insert(const Homestay(
          id: 'h1', kode: 'HS-BLI-0001', nama: 'Pondok "Sawah", Ubud', pengelolaId: 'p1', desa: 'Kelusa',
          kecamatan: 'Ubud', provinsi: 'Bali', jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000));
      final saya = profil('admin');
      final f = await repo().eksporTabel(saya, 'homestays');
      expect(f.parent.path, tmp.path);
      expect(f.path, endsWith('.csv'));
      final baris = (await isiCsv(f)).split('\r\n');
      expect(baris[0].split(','), containsAll(['id', 'kode', 'pengelola_id', 'kapasitas_maks', 'tarif_dasar']));
      expect(baris[1], contains('"Pondok ""Sawah"", Ubud"'));

      await expectLater(repo().eksporTabel(saya, 'reservasi'), throwsA(isA<GalatLaporan>())); // kosong
      await expectLater(repo().eksporTabel(saya, 'outbox'), throwsA(isA<GalatLaporan>()));
      expect(server.jumlahPermintaan, 0); // ekspor tabel tidak butuh koneksi
    });
  });
}
