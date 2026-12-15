// UC-02 | WBS 3.3.8 — uji alur UI nyata: agen mencatat reservasi saat
// OFFLINE dari beranda dalam ≤ 3 layar (Beranda → Form → Detail), BR-01
// menolak kelebihan kapasitas di aplikasi, data masuk Drift + outbox.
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
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const agen1 = '00000000-0000-0000-0000-00000000a004';
const hsUbud = '00000000-0000-0000-0000-00000000b001';

/// Pengendali sinkron tanpa plugin konektivitas (perangkat "offline").
class SinkronOffline extends SyncController {
  @override
  StatusSinkron build() => const StatusSinkron(online: false);
  @override
  void mintaSinkron() {}
}

Future<void> _isiData(AppDatabase db, DateTime ci, DateTime co) async {
  await db.into(db.profilesTbl).insert(const Profil(id: agen1, nama: 'Agen Nusantara Trip', peran: 'agen', aktif: true, tampilDirektori: false));
  await db.into(db.homestaysTbl).insert(const Homestay(
        id: hsUbud, kode: 'HS-BLI-0001', nama: 'Pondok Sawah Ubud', pengelolaId: 'p1',
        desa: 'Kelusa', kecamatan: 'Ubud', provinsi: 'Bali', jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000));
  await db.into(db.pengaturanTbl).insert(const Pengaturan(id: 's', persenKomisiDefault: 10, batasHariApproval: 2));
  // reservasi agen LAIN (tak terlihat oleh agen1) → hanya ada sebagai okupansi anonim
  await db.into(db.okupansiTbl).insert(Okupansi(
      id: 'lain', homestayId: hsUbud, tglCheckin: tglIso(ci), tglCheckout: tglIso(co),
      jumlahTamuDipesan: 4, status: 'dipesan'));
}

/// Tunggu future Drift di zona fake-async dengan memompa frame/timer.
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

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('agen mencatat reservasi offline ≤ 3 layar; BR-01 menolak kelebihan kapasitas', (tester) async {
    // layar tinggi (HP 2,5x) agar seluruh form muat tanpa scroll
    tester.view.devicePixelRatio = 2.5;
    tester.view.physicalSize = const Size(1080, 5000);
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final ci = hariIni().add(const Duration(days: 10));
    final co = ci.add(const Duration(days: 3));
    await tester.runAsync(() => _isiData(db, ci, co));

    final offline = MockClient((_) async => throw http.ClientException('offline'));
    final sesi = Session(
      accessToken: 'uji',
      tokenType: 'bearer',
      user: const User(id: agen1, appMetadata: {}, userMetadata: {}, aud: 'authenticated', createdAt: '2026-01-01'),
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

    // ---------- Layar 1: Beranda ----------
    expect(find.text('Halo, Agen Nusantara Trip'), findsOneWidget);
    await tester.tap(find.text('Catat Reservasi'));
    await tester.pumpAndSettle();

    // ---------- Layar 2: Form ----------
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Pondok Sawah Ubud').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pilih tanggal menginap'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    final fmt = DateFormat.yMd('id');
    await tester.enterText(find.widgetWithText(TextField, 'Check-in'), fmt.format(ci));
    await tester.enterText(find.widgetWithText(TextField, 'Check-out'), fmt.format(co));
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 malam'), findsOneWidget);

    // BR-01: 4 tamu agen lain + 3 > kapasitas 6 → ditolak di aplikasi
    await tester.tap(find.byTooltip('Tambah'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kapasitas tidak cukup: sisa 2'), findsOneWidget);
    final simpan = find.widgetWithText(FilledButton, 'Simpan Reservasi');
    expect(tester.widget<FilledButton>(simpan).onPressed, isNull);

    await tester.tap(find.byTooltip('Kurangi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kapasitas cukup'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Nama pemesan'), 'Emma Schmidt');
    await tester.pumpAndSettle();
    // rincian tarif offline: 450.000 × 3 malam (komisi agen tampil)
    expect(find.text('Rincian Tarif'), findsOneWidget);
    await tester.tap(simpan);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    // ---------- Layar 3: Detail ----------
    expect(find.textContaining('Reservasi tersimpan di perangkat'), findsOneWidget);
    expect(find.textContaining('RSV-'), findsWidgets);

    final rows = await _tunggu(tester, db.select(db.reservasiTbl).get());
    final outbox = await _tunggu(tester, db.select(db.outboxTbl).get());
    expect(rows, hasLength(1));
    expect(rows.single.agenId, agen1);
    expect(rows.single.jumlahTamuDipesan, 2);
    expect(rows.single.komisi, rows.single.total * 0.10);
    expect(outbox.single.operasi, 'insert');
    expect(outbox.single.status, 'menunggu');

    await tester.pumpWidget(const SizedBox());
    await _tunggu(tester, db.close());
  });
}
