// UC-05 / UC-06 / UC-14 | WBS 3.3.5 + 3.3.8 — uji alur UI saat OFFLINE
// dari beranda: admin mengubah komisi, menambah musim, mengubah tarif
// dasar; agen melihat laporan komisi dan rincian tarif.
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

const admin = '00000000-0000-0000-0000-00000000a001';
const agen1 = '00000000-0000-0000-0000-00000000a004';
const agen2 = '00000000-0000-0000-0000-00000000a005';
const hsUbud = '00000000-0000-0000-0000-00000000b001';

class SinkronOffline extends SyncController {
  @override
  StatusSinkron build() => const StatusSinkron(online: false);
  @override
  void mintaSinkron() {}
}

Reservasi rsv(String id, String agen, String status, DateTime ci, double total) => Reservasi(
      id: id, kode: 'RSV-$id', homestayId: hsUbud, agenId: agen,
      tglCheckin: tglIso(ci), tglCheckout: tglIso(ci.add(const Duration(days: 2))),
      jumlahTamuDipesan: 2, jumlahTamuDatang: status == 'check_out' ? 2 : null,
      namaPemesan: 'Tamu', total: total, komisi: total * 0.1, bagianPengelola: total * 0.9,
      status: status, qrToken: 'q$id');

Future<void> _isiData(AppDatabase db) async {
  await db.batch((b) {
    b.insertAll(db.profilesTbl, const [
      Profil(id: admin, nama: 'Admin Koperasi', peran: 'admin', aktif: true, tampilDirektori: false),
      Profil(id: agen1, nama: 'Agen Nusantara Trip', peran: 'agen', aktif: true, tampilDirektori: false),
      Profil(id: agen2, nama: 'Agen Dua', peran: 'agen', aktif: true, tampilDirektori: false),
    ]);
    b.insert(db.homestaysTbl, const Homestay(
        id: hsUbud, kode: 'HS-BLI-0001', nama: 'Pondok Sawah Ubud', pengelolaId: 'p1',
        desa: 'Kelusa', kecamatan: 'Ubud', provinsi: 'Bali', jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000));
    b.insert(db.pengaturanTbl, const Pengaturan(id: 's', persenKomisiDefault: 10, batasHariApproval: 2));
    final awalBulan = DateTime(hariIni().year, hariIni().month, 1);
    b.insertAll(db.reservasiTbl, [
      rsv('1', agen1, 'check_out', awalBulan, 900000), // komisi 90.000 diperoleh
      rsv('2', agen1, 'dipesan', awalBulan.add(const Duration(days: 10)), 500000), // 50.000 berjalan
      rsv('3', agen1, 'dibatalkan', awalBulan.add(const Duration(days: 12)), 700000),
      rsv('4', agen2, 'check_out', awalBulan, 3000000), // milik agen lain
    ]);
  });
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

Future<AppDatabase> _mulai(WidgetTester tester, String uid) async {
  tester.view.devicePixelRatio = 2.5;
  tester.view.physicalSize = const Size(1080, 5000);
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  await tester.runAsync(() => _isiData(db));
  final offline = MockClient((_) async => throw http.ClientException('offline'));
  final sesi = Session(
    accessToken: 'uji',
    tokenType: 'bearer',
    user: User(id: uid, appMetadata: const {}, userMetadata: const {}, aud: 'authenticated', createdAt: '2026-01-01'),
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
  return db;
}

Future<void> _pompa(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pumpAndSettle();
}

Future<void> _isiRentang(WidgetTester tester, String labelMulai, String labelSelesai, DateTime a, DateTime b) async {
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await tester.pumpAndSettle();
  final fmt = DateFormat.yMd('id');
  await tester.enterText(find.widgetWithText(TextField, labelMulai), fmt.format(a));
  await tester.enterText(find.widgetWithText(TextField, labelSelesai), fmt.format(b));
  await tester.tap(find.text('Pilih'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('UC-05: admin ubah komisi, tambah musim, ubah tarif dasar — offline', (tester) async {
    final db = await _mulai(tester, admin);
    await tester.tap(find.text('Kelola Tarif & Musim'));
    await tester.pumpAndSettle();

    // --- Komisi
    final persen = find.widgetWithText(TextField, 'Komisi agen (% dari total)');
    expect(tester.widget<TextField>(persen).controller!.text, '10');
    await tester.enterText(persen, '12,5');
    await tester.tap(find.byTooltip('Tambah')); // batas approval 2 → 3
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Pengaturan'));
    await _pompa(tester);
    final p = await _tunggu(tester, db.select(db.pengaturanTbl).getSingle());
    expect((p.persenKomisiDefault, p.batasHariApproval), (12.5, 3));

    // --- Musim
    await tester.tap(find.text('Musim'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Belum ada musim'), findsOneWidget);
    await tester.tap(find.text('Tambah Musim'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nama musim'), 'Lebaran');
    await tester.tap(find.text('Simpan Musim'));
    await _pompa(tester);
    expect(find.textContaining('Pilih tanggal mulai'), findsOneWidget); // validasi

    await tester.tap(find.text('Pilih rentang tanggal'));
    await tester.pumpAndSettle();
    final mulai = hariIni().add(const Duration(days: 60));
    await _isiRentang(tester, 'Mulai', 'Selesai', mulai, mulai.add(const Duration(days: 7)));
    await tester.enterText(find.widgetWithText(TextField, 'Faktor harga'), '1,5');
    await tester.tap(find.text('Simpan Musim'));
    await _pompa(tester);
    expect(find.text('Lebaran'), findsOneWidget);
    final m = await _tunggu(tester, db.select(db.musimTbl).getSingle());
    expect((m.nama, m.tanggalMulai, m.faktor), ('Lebaran', tglIso(mulai), 1.5));

    // --- Tarif dasar
    await tester.tap(find.text('Tarif Dasar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pondok Sawah Ubud'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Tarif dasar per malam (Rp)'), '500.000');
    await tester.tap(find.text('Simpan'));
    await _pompa(tester);
    final h = await _tunggu(tester, db.select(db.homestaysTbl).getSingle());
    expect(h.tarifDasar, 500000);

    final ob = await _tunggu(tester, db.select(db.outboxTbl).get());
    expect(ob.map((o) => (o.tabel, o.operasi)),
        [('pengaturan', 'update'), ('musim', 'insert'), ('homestays', 'update')]);

    await tester.pumpWidget(const SizedBox());
    await _tunggu(tester, db.close());
  });

  testWidgets('UC-14 + UC-06: agen melihat komisinya sendiri per bulan dan rincian tarif', (tester) async {
    final db = await _mulai(tester, agen1);

    await tester.tap(find.text('Laporan Komisi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('90.000'), findsWidgets); // diperoleh
    expect(find.textContaining('50.000'), findsWidgets); // berjalan
    expect(find.text('2 (+1 batal)'), findsOneWidget);
    expect(find.textContaining('300.000'), findsNothing); // komisi agen2 tidak ikut
    expect(find.byType(DropdownButtonFormField<String?>), findsNothing); // filter agen khusus admin

    await tester.binding.handlePopRoute(); // tombol kembali Android
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rincian Tarif'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih tanggal menginap'));
    await tester.pumpAndSettle();
    final ci = hariIni().add(const Duration(days: 30));
    await _isiRentang(tester, 'Check-in', 'Check-out', ci, ci.add(const Duration(days: 2)));
    // lewat agen aktif otomatis untuk agen → komisi tampil
    expect(find.textContaining('Komisi agen (10'), findsOneWidget);
    expect(find.textContaining('× 2'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _tunggu(tester, db.close());
  });
}
