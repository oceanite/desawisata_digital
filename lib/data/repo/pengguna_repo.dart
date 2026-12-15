// UC-15 | WBS 3.3.1 — kelola pengguna & penugasan pendamping (admin).
// Pembuatan akun butuh koneksi (RPC admin_buat_pengguna membuat akun
// Supabase Auth). Ubah profil & penugasan bekerja offline lewat outbox.
import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/kode.dart';
import '../../providers.dart';
import '../db/database.dart';
import 'reservasi_repo.dart' show GalatValidasi;

final penggunaRepoProvider = Provider<PenggunaRepo>(PenggunaRepo.new);

class PenggunaRepo {
  PenggunaRepo(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);

  Future<Profil> buatAkun({
    required String email,
    required String password,
    required String nama,
    required String peran,
    String? noHp,
    String? kecamatan,
  }) async {
    if (!email.contains('@')) throw GalatValidasi('Email tidak valid.');
    if (password.length < 8) throw GalatValidasi('Password minimal 8 karakter.');
    if (nama.trim().isEmpty) throw GalatValidasi('Nama wajib diisi.');
    final client = ref.read(supabaseProvider);
    try {
      final id = await client.rpc('admin_buat_pengguna', params: {
        'p_email': email.trim(),
        'p_password': password,
        'p_nama': nama.trim(),
        'p_peran': peran,
        'p_no_hp': (noHp?.trim().isEmpty ?? true) ? null : noHp!.trim(),
        'p_kecamatan': (kecamatan?.trim().isEmpty ?? true) ? null : kecamatan!.trim(),
      }) as String;
      final row = await client.from('profiles').select().eq('id', id).single();
      final p = _db.profilesTbl.map(row);
      await _db.into(_db.profilesTbl).insertOnConflictUpdate(p);
      return p;
    } on PostgrestException catch (e) {
      throw GalatValidasi('Gagal membuat akun: ${e.message}');
    } on Exception {
      throw GalatValidasi('Membuat akun baru membutuhkan koneksi internet.');
    }
  }

  Future<void> ubahProfil(Profil lama,
      {required String nama,
      String? noHp,
      required String peran,
      String? kecamatan,
      required bool aktif,
      bool? tampilDirektori}) async {
    if (nama.trim().isEmpty) throw GalatValidasi('Nama wajib diisi.');
    final baru = lama.copyWith(
      nama: nama.trim(),
      noHp: Value((noHp?.trim().isEmpty ?? true) ? null : noHp!.trim()),
      peran: peran,
      kecamatan: Value((kecamatan?.trim().isEmpty ?? true) ? null : kecamatan!.trim()),
      aktif: aktif,
      // CR-01 UC-18: persetujuan hanya bermakna untuk agen
      tampilDirektori: peran == 'agen' && (tampilDirektori ?? lama.tampilDirektori),
    );
    await ref
        .read(penulisProvider)
        .ubah(_db.profilesTbl, baru, ['nama', 'no_hp', 'peran', 'kecamatan', 'aktif', 'tampil_direktori']);
  }

  Future<void> tugaskan(String pendampingId, String pengelolaId) async {
    final ada = await (_db.select(_db.pendampingAssignmentTbl)
          ..where((t) => t.pendampingId.equals(pendampingId) & t.pengelolaId.equals(pengelolaId)))
        .getSingleOrNull();
    if (ada != null) return;
    await ref.read(penulisProvider).sisipkan(
          _db.pendampingAssignmentTbl,
          Penugasan(
            id: idBaru(),
            pendampingId: pendampingId,
            pengelolaId: pengelolaId,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> cabut(Penugasan p) =>
      ref.read(penulisProvider).hapus(_db.pendampingAssignmentTbl, p.id);
}
