// UC-15 | WBS 3.3.1 — autentikasi email+password (Supabase Auth).
// Login pertama butuh internet; setelahnya sesi & profil tersimpan di
// perangkat sehingga aplikasi tetap bisa dipakai offline.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/fitur.dart';
import '../../data/db/database.dart';
import '../../data/foto_lokal.dart';
import '../../data/sync/sync_controller.dart';
import '../../providers.dart';

class GalatMasuk implements Exception {
  GalatMasuk(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

final authServiceProvider = Provider<AuthService>(AuthService.new);

class AuthService {
  AuthService(this.ref);
  final Ref ref;

  SupabaseClient get _client => ref.read(supabaseProvider);
  AppDatabase get _db => ref.read(databaseProvider);

  Future<void> masuk(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(email: email.trim(), password: password);
    } on AuthRetryableFetchException {
      throw GalatMasuk('Tidak ada koneksi internet. Login pertama kali membutuhkan internet.');
    } on AuthException catch (e) {
      throw GalatMasuk(e.code == 'invalid_credentials' || e.statusCode == '400'
          ? 'Email atau password salah.'
          : 'Gagal masuk: ${e.message}');
    } on Exception {
      throw GalatMasuk('Tidak ada koneksi internet. Login pertama kali membutuhkan internet.');
    }
    await muatProfil();
    ref.read(syncProvider.notifier).sinkronkan();
  }

  /// Ambil profil dari server dan simpan lokal. Data lokal milik pengguna
  /// lain (perangkat bergantian) dihapus lebih dulu.
  Future<void> muatProfil() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw GalatMasuk('Sesi berakhir, silakan masuk lagi.');

    final pemilik = await _db.pemilikData();
    if (pemilik != null && pemilik != uid) {
      await _db.kosongkan();
      await hapusFotoLokal(ref);
    }

    final Map<String, dynamic>? row;
    try {
      row = await _client.from('profiles').select().eq('id', uid).maybeSingle();
    } on Exception {
      throw GalatMasuk('Butuh koneksi internet untuk memuat profil pertama kali.');
    }
    if (row == null || row['aktif'] != true) {
      await keluar();
      throw GalatMasuk('Akun belum diaktifkan admin koperasi.');
    }
    // CR-01: akun wisatawan dipakai di portal web, bukan aplikasi staf
    if (row['peran'] == Peran.wisatawan) {
      await keluar();
      throw GalatMasuk('Ini akun wisatawan. Silakan gunakan Portal Wisatawan di web.');
    }
    await _db.setPemilikData(uid);
    await _db.into(_db.profilesTbl).insertOnConflictUpdate(_db.profilesTbl.map(row));
  }

  Future<int> jumlahBelumTerkirim() async {
    final rows = await _db.select(_db.outboxTbl).get();
    return rows.length;
  }

  /// Keluar & hapus semua data lokal (data milik organisasi).
  Future<void> keluar() async {
    try {
      await _client.auth.signOut(scope: SignOutScope.local);
    } on Exception {
      // offline: sesi lokal tetap dihapus oleh SDK
    }
    await _db.kosongkan();
    await hapusFotoLokal(ref);
  }
}
