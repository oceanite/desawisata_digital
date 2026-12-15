// UC-04 | WBS 3.3.2 — pengendali sinkronisasi & status untuk indikator.
// Pemicu: koneksi kembali (connectivity_plus), tombol "Sinkronkan
// sekarang", setelah login, setelah setiap penulisan lokal (debounce),
// dan berkala tiap 5 menit selama aplikasi terbuka.
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifikasi.dart';
import '../../providers.dart';
import 'sync_engine.dart';

enum KondisiSinkron { tersinkron, menunggu, gagal, berjalan }

class StatusSinkron {
  const StatusSinkron({
    this.menunggu = 0,
    this.gagal = 0,
    this.berjalan = false,
    this.online = true,
    this.terakhir,
  });

  final int menunggu;
  final int gagal;
  final bool berjalan;
  final bool online;
  final DateTime? terakhir;

  KondisiSinkron get kondisi {
    if (berjalan) return KondisiSinkron.berjalan;
    if (gagal > 0) return KondisiSinkron.gagal;
    if (menunggu > 0) return KondisiSinkron.menunggu;
    return KondisiSinkron.tersinkron;
  }

  StatusSinkron salin({int? menunggu, int? gagal, bool? berjalan, bool? online, DateTime? terakhir}) =>
      StatusSinkron(
        menunggu: menunggu ?? this.menunggu,
        gagal: gagal ?? this.gagal,
        berjalan: berjalan ?? this.berjalan,
        online: online ?? this.online,
        terakhir: terakhir ?? this.terakhir,
      );
}

final syncProvider = NotifierProvider<SyncController, StatusSinkron>(SyncController.new);

class SyncController extends Notifier<StatusSinkron> {
  bool _ulangiSetelahSelesai = false;
  Timer? _debounce;

  @override
  StatusSinkron build() {
    final db = ref.watch(databaseProvider);

    final subOutbox = db.pantauJumlahOutbox().listen((j) {
      state = state.salin(menunggu: j.menunggu, gagal: j.gagal);
    });

    final conn = Connectivity();
    final subConn = conn.onConnectivityChanged.listen(_koneksiBerubah);
    conn.checkConnectivity().then(_koneksiBerubah);

    final berkala = Timer.periodic(const Duration(minutes: 5), (_) => sinkronkan());

    ref.onDispose(() {
      subOutbox.cancel();
      subConn.cancel();
      berkala.cancel();
      _debounce?.cancel();
    });
    return const StatusSinkron();
  }

  void _koneksiBerubah(List<ConnectivityResult> r) {
    final online = r.any((c) => c != ConnectivityResult.none);
    final sebelumnya = state.online;
    state = state.salin(online: online);
    if (online && (!sebelumnya || state.terakhir == null)) {
      sinkronkan();
    }
  }

  /// Dipanggil setelah penulisan lokal: tunggu sebentar agar beberapa
  /// perubahan beruntun terkirim dalam satu putaran.
  void mintaSinkron() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), sinkronkan);
  }

  Future<void> sinkronkan({bool manual = false}) async {
    final client = ref.read(supabaseProvider);
    if (client.auth.currentSession == null) return;
    if (state.berjalan) {
      _ulangiSetelahSelesai = true;
      return;
    }
    state = state.salin(berjalan: true);
    try {
      final hasil = await MesinSinkron(ref.read(databaseProvider), client).jalankan();
      if (hasil.ditolak.isNotEmpty) {
        tampilkanPesan(
          '${hasil.ditolak.length} perubahan ditolak server: ${hasil.ditolak.first}',
          galat: true,
        );
      }
      if (hasil.koneksiPutus) {
        if (manual) {
          tampilkanPesan('Tidak ada koneksi. Data tetap aman tersimpan di perangkat.');
        }
      } else {
        state = state.salin(terakhir: DateTime.now(), online: true);
        if (manual && hasil.ditolak.isEmpty) tampilkanPesan('Sinkronisasi selesai');
      }
    } on Exception catch (e) {
      if (manual) tampilkanPesan('Sinkronisasi gagal: $e', galat: true);
    } finally {
      state = state.salin(berjalan: false);
    }
    if (_ulangiSetelahSelesai) {
      _ulangiSetelahSelesai = false;
      await sinkronkan();
    }
  }

  /// Kirim ulang item yang gagal (mis. setelah admin memperbaiki data).
  Future<void> ulangiGagal() async {
    final db = ref.read(databaseProvider);
    await db.customStatement(
        "UPDATE outbox SET status = 'menunggu', pesan_error = NULL WHERE status = 'gagal'");
    await sinkronkan(manual: true);
  }

  /// Buang item gagal (data lokal sudah diganti versi server).
  Future<void> buang(int outboxId) async {
    final db = ref.read(databaseProvider);
    await (db.delete(db.outboxTbl)..where((t) => t.id.equals(outboxId))).go();
  }
}
