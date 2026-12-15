// UC-16 | WBS 3.3.7 + NFR | WBS 3.3.8 — uji alur UI admin dari beranda:
// dashboard dari RPC (filter kecamatan, ekspor CSV, pesan saat offline),
// audit log dari server (rincian perubahan), dan ekspor tabel lokal.
import 'dart:io';

import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/repo/laporan_repo.dart';
import 'package:desawisata_digital/data/sync/sync_controller.dart';
import 'package:desawisata_digital/main.dart';
import 'package:desawisata_digital/providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'fake_postgrest.dart';

const admin = '00000000-0000-0000-0000-00000000a001';
const pengelola1 = '00000000-0000-0000-0000-00000000a011';
const hsUbud = '00000000-0000-0000-0000-00000000b001';

class SinkronDiam extends SyncController {
  @override
  StatusSinkron build() => const StatusSinkron(online: true);
  @override
  void mintaSinkron() {}
}

Future<T> _tunggu<T>(WidgetTester t, Future<T> f) async {
  late T hasil;
  var selesai = false;
  f.then((v) {
    hasil = v;
    selesai = true;
  });
  for (var i = 0; i < 100 && !selesai; i++) {
    await t.pump(const Duration(milliseconds: 20));
  }
  expect(selesai, isTrue, reason: 'future tidak selesai');
  return hasil;
}

/// Pump sampai [f] muncul (I/O berkas & HTTP tiruan butuh beberapa putaran).
Future<void> _sampai(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 400 && f.evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
  expect(f, findsWidgets);
}

Map<String, dynamic> baris(String kec, String bulan, int n, double? selisih, double? pelanggaran) => {
      'kecamatan': kec, 'bulan': bulan, 'jumlah_reservasi': n, 'selisih_pct': selisih,
      'median_hari_bayar': 2.5, 'pct_pelanggaran': pelanggaran, 'pct_mandiri': 50.0, 'pct_agen_aktif': 100.0,
    };

Future<(AppDatabase, FakePostgrest, Directory)> _mulai(WidgetTester tester) async {
  tester.view.devicePixelRatio = 2.5;
  tester.view.physicalSize = const Size(1080, 5000);
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  final tmp = (await tester.runAsync(() => Directory.systemTemp.createTemp('ekspor_ui')))!;
  addTearDown(() => tmp.deleteSync(recursive: true));
  await tester.runAsync(() => db.batch((b) {
        b.insertAll(db.profilesTbl, const [
          Profil(id: admin, nama: 'Admin Koperasi', peran: 'admin', aktif: true, tampilDirektori: false),
          Profil(id: pengelola1, nama: 'Made Pengelola', peran: 'pengelola', aktif: true, tampilDirektori: false),
        ]);
        b.insert(db.homestaysTbl, const Homestay(
            id: hsUbud, kode: 'HS-BLI-0001', nama: 'Pondok Sawah Ubud', pengelolaId: pengelola1,
            desa: 'Kelusa', kecamatan: 'Ubud', provinsi: 'Bali', jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000));
      }));
  final server = FakePostgrest();
  server.rpc['dashboard_mov'] = (_) => [
        baris('Kintamani', '2026-12-01', 2, null, 50.0),
        baris('Ubud', '2026-12-01', 4, 12.5, null),
        baris('Ubud', '2026-11-01', 1, 0, 0),
      ];
  server.t('audit_log')['1'] = {
    'id': 1, 'tabel': 'reservasi', 'record_id': 'r1', 'aksi': 'INSERT', 'oleh': pengelola1,
    'waktu': '2026-12-01T02:00:00+00:00', 'nilai_lama': null,
    'nilai_baru': {'id': 'r1', 'kode': 'RSV-2612-AB12', 'status': 'dipesan'},
  };
  server.t('audit_log')['2'] = {
    'id': 2, 'tabel': 'reservasi', 'record_id': 'r1', 'aksi': 'UPDATE', 'oleh': pengelola1,
    'waktu': '2026-12-02T02:00:00+00:00',
    'nilai_lama': {'id': 'r1', 'kode': 'RSV-2612-AB12', 'status': 'dipesan', 'updated_at': 'a'},
    'nilai_baru': {'id': 'r1', 'kode': 'RSV-2612-AB12', 'status': 'check_in', 'updated_at': 'b'},
  };
  final sesi = Session(
    accessToken: 'uji',
    tokenType: 'bearer',
    user: User(id: admin, appMetadata: const {}, userMetadata: const {}, aud: 'authenticated', createdAt: '2026-01-01'),
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      supabaseProvider.overrideWithValue(SupabaseClient('http://uji', 'kunci',
          httpClient: server.client, authOptions: const AuthClientOptions(autoRefreshToken: false))),
      sesiProvider.overrideWith((ref) => Stream.value(sesi)),
      syncProvider.overrideWith(SinkronDiam.new),
      direktoriEksporProvider.overrideWith((ref) async => tmp),
    ],
    child: const DesaWisataApp(),
  ));
  await tester.pumpAndSettle();
  return (db, server, tmp);
}

Future<void> _selesai(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await _tunggu(tester, db.close());
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('UC-16: dashboard per bulan & kecamatan, filter, ekspor CSV, pesan offline', (tester) async {
    final (db, server, tmp) = await _mulai(tester);

    await tester.tap(find.text('Dashboard'));
    await _sampai(tester, find.text('Kec. Kintamani'));
    expect(server.parameterRpc['dashboard_mov']!.keys, containsAll(['p_dari', 'p_sampai']));
    expect(find.text('Desember 2026'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Kec. Ubud'), findsNWidgets(2));
    expect(find.text('12,5%'), findsOneWidget); // selisih Ubud Desember
    expect(find.text('–'), findsNWidgets(2)); // selisih Kintamani & pelanggaran Ubud belum ada data
    expect(find.text('4 reservasi'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Kintamani'));
    await tester.pumpAndSettle();
    expect(find.text('Kec. Ubud'), findsNothing);
    expect(find.text('November 2026'), findsNothing);

    await tester.tap(find.byTooltip('Ekspor CSV'));
    await _sampai(tester, find.text('Berkas CSV tersimpan'));
    final berkas = (await tester.runAsync(() => tmp.list().toList()))!.cast<File>();
    final isi = (await tester.runAsync(() => berkas.single.readAsString()))!;
    expect(berkas.single.path, contains('dashboard_mov'));
    expect(isi.split('\r\n')[1], startsWith('Kintamani,2026-12,2,,2.5,50.0'));
    expect(isi.split('\r\n').where((b) => b.isNotEmpty), hasLength(2)); // hanya yang tampil
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    server.online = false;
    await tester.tap(find.byTooltip('Muat ulang'));
    await _sampai(tester, find.textContaining('butuh koneksi internet'));
    expect(find.textContaining('hasil sebelumnya'), findsOneWidget); // data lama diberi tanda
    expect(find.text('Kec. Kintamani'), findsOneWidget);

    // periode lain belum pernah dimuat → tidak ada data lama, hanya pesan + Coba lagi
    await tester.tap(find.text('3 bulan'));
    await _sampai(tester, find.text('Coba lagi'));
    expect(find.text('Kec. Kintamani'), findsNothing);
    server.online = true;
    await tester.tap(find.text('Coba lagi'));
    await _sampai(tester, find.text('Kec. Kintamani'));

    await _selesai(tester, db);
  });

  testWidgets('NFR: audit log dari server (rincian perubahan) dan ekspor tabel lokal', (tester) async {
    final (db, server, tmp) = await _mulai(tester);

    await tester.tap(find.text('Audit Log & Ekspor'));
    await _sampai(tester, find.text('Diubah · Reservasi RSV-2612-AB12'));
    expect(find.text('Dibuat · Reservasi RSV-2612-AB12'), findsOneWidget);
    expect(find.textContaining('Made Pengelola'), findsNWidgets(2));
    // terbaru di atas
    expect(tester.getTopLeft(find.textContaining('Diubah ·')).dy,
        lessThan(tester.getTopLeft(find.textContaining('Dibuat ·')).dy));

    await tester.tap(find.text('Diubah · Reservasi RSV-2612-AB12'));
    await tester.pumpAndSettle();
    expect(find.textContaining('dipesan  →  check_in', findRichText: true), findsOneWidget);
    expect(find.textContaining('updated_at', findRichText: true), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Pembayaran'));
    await _sampai(tester, find.text('Belum ada catatan audit.'));
    expect(server.kueriTerakhir['audit_log']!['tabel'], 'eq.pembayaran');

    await tester.tap(find.text('Ekspor CSV').first); // tab
    await tester.pumpAndSettle();
    await _sampai(tester, find.text('1 baris · homestays'));
    expect(find.text('0 baris · reservasi'), findsOneWidget);
    final n = server.jumlahPermintaan;
    await tester.tap(find.widgetWithText(FilledButton, 'Ekspor').at(2)); // Homestay
    await _sampai(tester, find.text('Berkas CSV tersimpan'));
    expect(server.jumlahPermintaan, n); // dari data lokal, tanpa server
    final berkas = (await tester.runAsync(() => tmp.list().toList()))!.cast<File>();
    expect(berkas.single.path, contains('homestays'));
    final isi = (await tester.runAsync(() => berkas.single.readAsString()))!;
    expect(isi, contains('Pondok Sawah Ubud'));

    await _selesai(tester, db);
  });
}
