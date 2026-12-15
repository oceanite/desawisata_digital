// UC-11 | WBS 3.3.4 — catat inspeksi mutu homestay (offline penuh).
// Data inspeksi masuk Drift + outbox; foto (sudah dikompres < 200 KB)
// disimpan di perangkat lalu diantrekan unggah ke bucket "inspeksi"
// SETELAH data inspeksinya terkirim (outbox diproses berurutan).
// petugas_id ditetapkan ulang oleh trigger server (= auth.uid()).
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../domain/inspeksi.dart';
import '../../domain/kode.dart';
import '../../providers.dart';
import '../db/database.dart';
import '../foto_lokal.dart';
import 'reservasi_repo.dart' show GalatValidasi;

final inspeksiRepoProvider = Provider<InspeksiRepo>(InspeksiRepo.new);

/// Peran yang boleh mencatat inspeksi (RLS inspeksi_tulis).
const peranInspeksi = {'petugas_mutu', 'admin'};

class InspeksiRepo {
  InspeksiRepo(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);

  Future<Inspeksi> catat({
    required Profil saya,
    required Homestay homestay,
    required DateTime tanggal,
    required String? hasil,
    required int tamu,
    String? catatan,
    Uint8List? foto,
  }) async {
    if (!peranInspeksi.contains(saya.peran)) {
      throw GalatValidasi('Hanya petugas mutu atau admin yang boleh mencatat inspeksi.');
    }
    if (hasil == null || !labelHasilInspeksi.containsKey(hasil)) {
      throw GalatValidasi('Pilih hasil inspeksi: Sesuai atau Tidak sesuai.');
    }
    if (tanggal.isAfter(hariIni())) throw GalatValidasi('Tanggal inspeksi tidak boleh di masa depan.');
    if (tamu < 0) throw GalatValidasi('Jumlah tamu tidak boleh negatif.');
    final teks = catatan?.trim() ?? '';
    if (hasil == 'tidak_sesuai' && teks.isEmpty) {
      throw GalatValidasi('Tuliskan catatan pelanggaran yang ditemukan.');
    }
    if (foto != null && foto.lengthInBytes >= batasFotoByte) {
      throw GalatValidasi('Ukuran foto harus di bawah 200 KB.');
    }

    final id = idBaru();
    final pathServer = foto == null ? null : pathFotoServer(homestay.id, id);
    final ins = Inspeksi(
      id: id,
      homestayId: homestay.id,
      petugasId: saya.id,
      tanggal: tglIso(tanggal),
      hasil: hasil,
      jumlahTamuSaatInspeksi: tamu,
      catatan: teks.isEmpty ? null : teks,
      fotoPath: pathServer,
      createdAt: DateTime.now(),
    );

    if (foto == null) {
      await ref.read(penulisProvider).sisipkan(_db.inspeksiTbl, ins);
      return ins;
    }

    // foto ditulis lebih dulu: bila penyimpanan data gagal, berkas dibuang
    final berkas = berkasFoto(await ref.read(direktoriFotoProvider.future), id);
    await berkas.writeAsBytes(foto, flush: true);
    try {
      await ref.read(penulisProvider).sisipkan(
            _db.inspeksiTbl,
            ins,
            unggah: (bucket: 'inspeksi', pathServer: pathServer!, fileLokal: berkas.path),
          );
    } catch (_) {
      if (await berkas.exists()) await berkas.delete();
      rethrow;
    }
    return ins;
  }
}
