// UC-07 / UC-08 / UC-09 | WBS 3.3.6 + 3.3.8 — uji alur UI OFFLINE dari
// beranda: pengelola mengajukan pencairan lalu memantau statusnya;
// keuangan memproses antrean (tertua di atas, merah > 2 hari, tolak wajib
// alasan, setujui, tandai dibayar).
import 'package:desawisata_digital/data/db/database.dart';
import 'package:desawisata_digital/data/sync/sync_controller.dart';
import 'package:desawisata_digital/main.dart';
import 'package:desawisata_digital/providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const keuangan = '00000000-0000-0000-0000-00000000a002';
const pengelola1 = '00000000-0000-0000-0000-00000000a011';
const hsUbud = '00000000-0000-0000-0000-00000000b001';

class SinkronOffline extends SyncController {
  @override
  StatusSinkron build() => const StatusSinkron(online: false);
  @override
  void mintaSinkron() {}
}

Reservasi rsv(String id, String kode, double bagian, String checkout) => Reservasi(
      id: id, kode: kode, homestayId: hsUbud, tglCheckin: '2026-12-01', tglCheckout: checkout,
      jumlahTamuDipesan: 2, jumlahTamuDatang: 2, namaPemesan: 'Tamu', total: bagian, komisi: 0,
      bagianPengelola: bagian, status: 'check_out', qrToken: 'q$id');

Future<void> _isiData(AppDatabase db, {required bool denganPengajuan}) async {
  final sekarang = DateTime.now();
  await db.batch((b) {
    b.insertAll(db.profilesTbl, const [
      Profil(id: keuangan, nama: 'Bagian Keuangan', peran: 'keuangan', aktif: true, tampilDirektori: false),
      Profil(id: pengelola1, nama: 'Made Pengelola', peran: 'pengelola', aktif: true, tampilDirektori: false),
    ]);
    b.insert(db.homestaysTbl, const Homestay(
        id: hsUbud, kode: 'HS-BLI-0001', nama: 'Pondok Sawah Ubud', pengelolaId: pengelola1,
        desa: 'Kelusa', kecamatan: 'Ubud', provinsi: 'Bali', jumlahKamar: 3, kapasitasMaks: 6, tarifDasar: 450000));
    b.insert(db.pengaturanTbl, const Pengaturan(id: 's', persenKomisiDefault: 10, batasHariApproval: 2));
    b.insertAll(db.reservasiTbl, [rsv('r2', 'RSV-BARU', 450000, '2026-12-08'), rsv('r1', 'RSV-LAMA', 900000, '2026-12-03')]);
    if (denganPengajuan) {
      b.insertAll(db.pembayaranTbl, [
        // sengaja disisipkan "baru" lebih dulu: urutan harus menurut umur
        Pembayaran(id: 'p2', reservasiId: 'r2', jumlah: 450000, status: 'diajukan',
            diajukanAt: sekarang.subtract(const Duration(hours: 1))),
        Pembayaran(id: 'p1', reservasiId: 'r1', jumlah: 900000, status: 'diajukan',
            diajukanAt: sekarang.subtract(const Duration(days: 3))),
      ]);
    }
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

Future<AppDatabase> _mulai(WidgetTester tester, String uid, {required bool denganPengajuan}) async {
  tester.view.devicePixelRatio = 2.5;
  tester.view.physicalSize = const Size(1080, 5000);
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  await tester.runAsync(() => _isiData(db, denganPengajuan: denganPengajuan));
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

Future<Pembayaran> _bayar(WidgetTester t, AppDatabase db, String id) =>
    _tunggu(t, (db.select(db.pembayaranTbl)..where((p) => p.id.equals(id))).getSingle());

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true; // satu DB per tes widget

  testWidgets('UC-07 + UC-09: pengelola mengajukan pencairan offline lalu memantau statusnya', (tester) async {
    final db = await _mulai(tester, pengelola1, denganPengajuan: false);

    await tester.tap(find.text('Ajukan Pencairan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 reservasi siap diajukan'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Ajukan Pencairan').first); // RSV-LAMA (tertua)
    await tester.pumpAndSettle();
    expect(find.textContaining('Bagian pengelola: Rp'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Ajukan'));
    await _pompa(tester);

    expect(find.textContaining('1 reservasi siap diajukan'), findsOneWidget);
    final ps = await _tunggu(tester, db.select(db.pembayaranTbl).get());
    expect(ps.single.reservasiId, 'r1');
    expect((ps.single.status, ps.single.jumlah), ('diajukan', 900000));
    final ob = await _tunggu(tester, db.select(db.outboxTbl).get());
    expect((ob.single.tabel, ob.single.operasi), ('pembayaran', 'insert'));

    await tester.tap(find.text('1 pencairan sedang diproses'));
    await tester.pumpAndSettle();
    expect(find.text('Status Pembayaran'), findsOneWidget);
    expect(find.text('RSV-LAMA · check-out 3 Des 2026'), findsOneWidget);
    expect(find.text('Disetujui keuangan'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _tunggu(tester, db.close());
  });

  testWidgets('UC-08: antrean tertua di atas & merah; tolak wajib alasan; setujui; tandai dibayar', (tester) async {
    final db = await _mulai(tester, keuangan, denganPengajuan: true);

    await tester.tap(find.text('Antrean Approval'));
    await tester.pumpAndSettle();
    expect(find.text('Perlu disetujui (2)'), findsOneWidget);
    expect(find.textContaining('1 pengajuan menunggu lebih dari 2 hari'), findsOneWidget);
    final lama = find.text('Menunggu 3 hari'), baru = find.text('Menunggu 1 jam');
    expect(lama, findsOneWidget);
    expect(baru, findsOneWidget);
    expect(tester.getTopLeft(lama).dy, lessThan(tester.getTopLeft(baru).dy));

    // Tolak yang tertua — tombol Tolak di dialog nonaktif sampai alasan diisi
    await tester.tap(find.widgetWithText(OutlinedButton, 'Tolak').first);
    await tester.pumpAndSettle();
    final tolakDialog = find.widgetWithText(FilledButton, 'Tolak');
    expect(tester.widget<FilledButton>(tolakDialog).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Jumlah tamu tidak sesuai bukti');
    await tester.pumpAndSettle();
    await tester.tap(tolakDialog);
    await _pompa(tester);
    var p1 = await _bayar(tester, db, 'p1');
    expect((p1.status, p1.alasanTolak), ('ditolak', 'Jumlah tamu tidak sesuai bukti'));
    expect(find.text('Perlu disetujui (1)'), findsOneWidget);

    // Setujui sisanya
    await tester.tap(find.widgetWithText(FilledButton, 'Setujui'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Setujui').last); // tombol konfirmasi
    await _pompa(tester);
    expect((await _bayar(tester, db, 'p2')).status, 'disetujui');

    // Tandai dibayar
    await tester.tap(find.text('Siap dibayar (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tandai Sudah Dibayar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Made Pengelola'), findsWidgets);
    await tester.tap(find.text('Sudah dibayar'));
    await _pompa(tester);
    expect((await _bayar(tester, db, 'p2')).status, 'dibayar');

    final ob = await _tunggu(tester, db.select(db.outboxTbl).get());
    expect(ob.map((o) => o.payload), [
      '{"status":"ditolak","alasan_tolak":"Jumlah tamu tidak sesuai bukti"}',
      '{"status":"disetujui"}',
      '{"status":"dibayar"}',
    ]);

    await tester.pumpWidget(const SizedBox());
    await _tunggu(tester, db.close());
  });
}
