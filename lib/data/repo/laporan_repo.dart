// UC-16 | WBS 3.3.7 + NFR | WBS 3.3.8 — dashboard (RPC dashboard_mov),
// jejak audit (tabel audit_log), dan ekspor CSV per tabel. Semuanya hanya
// untuk admin. Dashboard & audit dibaca langsung dari server (butuh
// koneksi; RLS/RPC menolak non-admin). Ekspor tabel operasional diambil
// dari salinan lokal (bisa offline) — admin menyinkron semua baris.
import 'dart:io';

import 'package:drift/drift.dart' show DataClass, TableInfo, Table;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/csv.dart';
import '../../domain/dashboard.dart';
import '../../providers.dart';
import '../db/database.dart';
import '../sync/serial.dart';

class GalatLaporan implements Exception {
  const GalatLaporan(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

/// Tabel yang bisa diekspor dari data lokal (tanpa tabel teknis outbox,
/// sync_state, okupansi).
const tabelEksporLokal = [
  'reservasi', 'pembayaran', 'homestays', 'inspeksi',
  'musim', 'pengaturan', 'profiles', 'pendamping_assignment',
];

const labelTabelEkspor = {
  'reservasi': 'Reservasi',
  'pembayaran': 'Pembayaran',
  'homestays': 'Homestay',
  'inspeksi': 'Inspeksi',
  'musim': 'Musim',
  'pengaturan': 'Pengaturan komisi',
  'profiles': 'Pengguna',
  'pendamping_assignment': 'Penugasan pendamping',
};

typedef EntriAudit = ({
  int id,
  String tabel,
  String? recordId,
  String aksi,
  String? oleh,
  DateTime waktu,
  Map<String, dynamic>? lama,
  Map<String, dynamic>? baru,
});

const ukuranHalamanAudit = 30;

/// Folder tujuan ekspor: penyimpanan khusus aplikasi yang bisa dibuka dari
/// pengelola berkas (`Android/data/<paket>/files/ekspor`); di platform lain
/// folder dokumen aplikasi.
final direktoriEksporProvider = FutureProvider<Directory>((ref) async {
  Directory? dasar;
  try {
    dasar = await getExternalStorageDirectory();
  } on UnsupportedError {
    dasar = null;
  }
  dasar ??= await getApplicationDocumentsDirectory();
  final d = Directory('${dasar.path}${Platform.pathSeparator}ekspor');
  await d.create(recursive: true);
  return d;
});

final laporanRepoProvider = Provider((ref) => LaporanRepo(ref));

class LaporanRepo {
  LaporanRepo(this.ref);
  final Ref ref;

  void _wajibAdmin(Profil saya) {
    if (saya.peran != 'admin') throw const GalatLaporan('Hanya admin yang boleh membuka data ini.');
  }

  /// UC-16 — indikator per kecamatan & bulan dari server.
  Future<List<BarisDashboard>> dashboard(Profil saya, {required DateTime dari, required DateTime sampai}) async {
    _wajibAdmin(saya);
    final rows = await ref.read(supabaseProvider).rpc('dashboard_mov', params: {
      'p_dari': _iso(dari),
      'p_sampai': _iso(sampai),
    }) as List<dynamic>;
    return [for (final r in rows) BarisDashboard.dariJson(r as Map<String, dynamic>)];
  }

  /// NFR — satu halaman audit_log, terbaru dulu.
  Future<List<EntriAudit>> audit(Profil saya, {String? tabel, String? recordId, int halaman = 0}) async {
    _wajibAdmin(saya);
    var q = ref.read(supabaseProvider).from('audit_log').select();
    if (tabel != null) q = q.eq('tabel', tabel);
    if (recordId != null && recordId.isNotEmpty) q = q.eq('record_id', recordId);
    final dari = halaman * ukuranHalamanAudit;
    final rows = await q
        .order('waktu', ascending: false)
        .order('id', ascending: false)
        .range(dari, dari + ukuranHalamanAudit - 1);
    return [
      for (final m in rows)
        (
          id: (m['id'] as num).toInt(),
          tabel: m['tabel'] as String,
          recordId: m['record_id'] as String?,
          aksi: m['aksi'] as String,
          oleh: m['oleh'] as String?,
          waktu: DateTime.parse(m['waktu'] as String),
          lama: m['nilai_lama'] as Map<String, dynamic>?,
          baru: m['nilai_baru'] as Map<String, dynamic>?,
        )
    ];
  }

  /// Baris lokal sebuah tabel, kolom snake_case seperti di server.
  Future<List<Map<String, Object?>>> barisLokal(Profil saya, String tabel) async {
    _wajibAdmin(saya);
    if (!tabelEksporLokal.contains(tabel)) throw GalatLaporan('Tabel $tabel tidak bisa diekspor.');
    final db = ref.read(databaseProvider);
    final t = db.allTables.firstWhere((x) => x.actualTableName == tabel) as TableInfo<Table, DataClass>;
    final rows = await db.select(t).get();
    return [for (final r in rows) keServer(r, denganUpdatedAt: true)]
      ..sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));
  }

  /// Simpan CSV ke folder ekspor; kembalikan berkasnya.
  Future<File> simpanCsv(Profil saya, String nama, String isi, {DateTime? waktu}) async {
    _wajibAdmin(saya);
    final dir = await ref.read(direktoriEksporProvider.future);
    final f = File('${dir.path}${Platform.pathSeparator}${namaBerkasCsv(nama, waktu ?? DateTime.now())}');
    await f.writeAsString(isi, flush: true);
    return f;
  }

  Future<File> eksporTabel(Profil saya, String tabel) async {
    final rows = await barisLokal(saya, tabel);
    if (rows.isEmpty) throw GalatLaporan('Tabel ${labelTabelEkspor[tabel] ?? tabel} masih kosong.');
    return simpanCsv(saya, tabel, petaKeCsv(rows));
  }

  Future<File> eksporAudit(Profil saya, List<EntriAudit> entri) async {
    _wajibAdmin(saya);
    if (entri.isEmpty) throw const GalatLaporan('Belum ada entri audit yang dimuat.');
    return simpanCsv(
      saya,
      'audit_log',
      petaKeCsv([
        for (final e in entri)
          {
            'id': e.id,
            'waktu': e.waktu,
            'tabel': e.tabel,
            'record_id': e.recordId,
            'aksi': e.aksi,
            'oleh': e.oleh,
            'nilai_lama': e.lama,
            'nilai_baru': e.baru,
          }
      ]),
    );
  }

  Future<File> eksporDashboard(Profil saya, List<BarisDashboard> baris) async {
    _wajibAdmin(saya);
    if (baris.isEmpty) throw const GalatLaporan('Belum ada data dashboard untuk diekspor.');
    return simpanCsv(saya, 'dashboard_mov', petaKeCsv([for (final b in baris) b.keCsv()]));
  }
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
