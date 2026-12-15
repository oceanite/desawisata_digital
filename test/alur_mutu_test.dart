// UC-10 / UC-11 | WBS 3.3.4 + 3.3.8 — uji alur UI petugas mutu saat
// OFFLINE dari beranda: atur kapasitas (peringatan reservasi mendatang)
// dan catat inspeksi (≤ 3 layar; pelanggaran kapasitas disarankan
// "Tidak sesuai"); data masuk Drift + outbox.
import 'dart:convert';

import 'package:desawisata_digital/core/format.dart';
import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/sync/sync_controller.dart';
import 'package:desawisata_digital/main.dart';
import 'package:desawisata_digital/providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const mutu = '00000000-0000-0000-0000-00000000a003';
const hsUbud = '00000000-0000-0000-0000-00000000b001';

class SinkronOffline extends SyncController {
  @override
  StatusSinkron build() => const StatusSinkron(online: false);
  @override
  void mintaSinkron() {}
}

Future<void> _isiData(AppDatabase db) async {
  await db.into(db.profilesTbl).insert(const Profil(id: mutu, nama: 'Petugas Mutu', peran: 'petugas_mutu', aktif: true, tampilDirektori: false));
  await db.into(db.homestaysTbl).insert(const Homestay(
        id: hsUbud, kode: 'HS-BLI-0001', nama: 'Pondok Sawah Ubud', pengelolaId: 'p1',
        desa: 'Kelusa', kecamatan: 'Ubud', provinsi: 'Bali', jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000));
  // 5 tamu sedang menginap (malam ini & besok)
  await db.into(db.reservasiTbl).insert(Reservasi(
        id: 'r1', kode: 'RSV-1', homestayId: hsUbud,
        tglCheckin: tglIso(hariIni()), tglCheckout: tglIso(hariIni().add(const Duration(days: 2))),
        jumlahTamuDipesan: 5, namaPemesan: 'Tamu', status: 'check_in', qrToken: 't',
        total: 900000, komisi: 0, bagianPengelola: 900000));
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
  expect(selesai, isTrue, reason: 'query Drift tidak selesai');
  return hasil;
}

Future<AppDatabase> _mulai(WidgetTester tester) async {
  tester.view.devicePixelRatio = 2.5;
  tester.view.physicalSize = const Size(1080, 5000);
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  await tester.runAsync(() => _isiData(db));

  final offline = MockClient((_) async => throw http.ClientException('offline'));
  final sesi = Session(
    accessToken: 'uji',
    tokenType: 'bearer',
    user: const User(id: mutu, appMetadata: {}, userMetadata: {}, aud: 'authenticated', createdAt: '2026-01-01'),
  );
  await tester.pumpWidget(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      supabaseProvider.overrideWithValue(SupabaseClient('http://uji', 'kunci',
          httpClient: offline, authOptions: const AuthClientOptions(autoRefreshToken: false))),
      sesiProvider.overrideWith((ref) => Stream.value(sesi)),
      syncProvider.overrideWith(SinkronOffline.new),
    ],
    child: const DesaWisataApp(),
  ));
  await tester.pumpAndSettle();
  expect(find.text('Halo, Petugas Mutu'), findsOneWidget);
  return db;
}

Future<void> _selesai(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await _tunggu(tester, db.close());
}

Future<void> _pompa(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('UC-10: turunkan kapasitas di bawah reservasi mendatang → diperingatkan, tetap tersimpan offline',
      (tester) async {
    final db = await _mulai(tester);

    await tester.tap(find.text('Atur Kapasitas'));
    await tester.pumpAndSettle();
    expect(find.text('Kapasitas 6 tamu · 3 kamar'), findsOneWidget);
    expect(find.text('Terisi tertinggi mendatang: 5 tamu'), findsOneWidget);

    await tester.tap(find.text('Pondok Sawah Ubud'));
    await tester.pumpAndSettle();
    expect(find.textContaining('melebihi kapasitas baru'), findsNothing);
    await tester.tap(find.byTooltip('Kurangi').first); // 6 → 5: masih cukup
    await tester.pumpAndSettle();
    expect(find.textContaining('melebihi kapasitas baru'), findsNothing);
    await tester.tap(find.byTooltip('Kurangi').first); // 5 → 4
    await tester.pumpAndSettle();
    expect(find.textContaining('5 tamu pada malam yang sama'), findsOneWidget);

    await tester.tap(find.text('Simpan Kapasitas'));
    await _pompa(tester);
    await tester.pumpAndSettle();
    expect(find.text('Kapasitas 4 tamu · 3 kamar'), findsOneWidget);

    final hs = await _tunggu(tester, db.select(db.homestaysTbl).getSingle());
    final ob = await _tunggu(tester, db.select(db.outboxTbl).getSingle());
    expect(hs.kapasitasMaks, 4);
    expect(jsonDecode(ob.payload), {'kapasitas_maks': 4, 'jumlah_kamar': 3});
    await _selesai(tester, db);
  });

  testWidgets('UC-11: catat inspeksi ≤ 3 layar; tamu > kapasitas → saran Tidak sesuai, catatan wajib',
      (tester) async {
    final db = await _mulai(tester);

    // Layar 1 → 2: Beranda → riwayat inspeksi
    await tester.tap(find.text('Catat Inspeksi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada inspeksi tercatat.'), findsOneWidget);
    // Layar 3: formulir
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Catat Inspeksi'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Pondok Sawah Ubud').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Terdaftar di reservasi malam itu: 5 tamu'), findsOneWidget);

    // tanpa memilih hasil → ditolak
    await tester.tap(find.text('Simpan Inspeksi'));
    await _pompa(tester);
    expect(find.textContaining('Pilih hasil inspeksi'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah'));
    await tester.pumpAndSettle(); // 6 tamu = kapasitas → belum pelanggaran
    expect(find.textContaining('Melebihi kapasitas'), findsNothing);
    await tester.tap(find.byTooltip('Tambah'));
    await tester.pumpAndSettle(); // 7 tamu > 6
    expect(find.textContaining('Melebihi kapasitas (6)'), findsOneWidget);
    expect(find.text('Catatan pelanggaran (wajib)'), findsOneWidget);

    await tester.tap(find.text('Simpan Inspeksi'));
    await _pompa(tester);
    expect(find.textContaining('Tuliskan catatan pelanggaran'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Catatan pelanggaran (wajib)'), 'Kasur tambahan di teras');
    await tester.tap(find.text('Simpan Inspeksi'));
    await _pompa(tester);
    await tester.pumpAndSettle();

    // detail
    expect(find.text('TIDAK SESUAI'), findsOneWidget);
    expect(find.textContaining('dikirim otomatis saat ada sinyal'), findsOneWidget);
    final ins = await _tunggu(tester, db.select(db.inspeksiTbl).getSingle());
    final ob = await _tunggu(tester, db.select(db.outboxTbl).get());
    expect((ins.hasil, ins.jumlahTamuSaatInspeksi, ins.catatan, ins.petugasId),
        ('tidak_sesuai', 7, 'Kasur tambahan di teras', mutu));
    expect(ins.tanggal, tglIso(hariIni()));
    expect(ob.map((o) => o.operasi), ['insert']);
    await _selesai(tester, db);
  });
}
