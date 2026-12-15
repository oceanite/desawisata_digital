// UC-12 | WBS 3.3.3 — verifikasi QR oleh petugas mutu.
// Offline-first: cari token di data lokal (petugas mutu boleh membaca
// semua reservasi lewat RLS, jadi sudah tersinkron ke perangkat). Bila
// tidak ada di perangkat, tanya server lewat RPC verifikasi_qr.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/qr.dart';
import '../../providers.dart';

final qrRepoProvider = Provider<QrRepo>(QrRepo.new);

final verifikasiProvider = FutureProvider.family<HasilVerifikasi, String>(
  (ref, token) => ref.read(qrRepoProvider).verifikasi(token),
);

class QrRepo {
  QrRepo(this.ref);
  final Ref ref;

  Future<HasilVerifikasi> verifikasi(String token) async {
    final db = ref.read(databaseProvider);
    final r = await (db.select(db.reservasiTbl)..where((t) => t.qrToken.equals(token))).getSingleOrNull();
    if (r != null) {
      final hs = await (db.select(db.homestaysTbl)..where((t) => t.id.equals(r.homestayId))).getSingleOrNull();
      return HasilVerifikasi(
        terverifikasi: statusTerverifikasi.contains(r.status),
        sumber: 'lokal',
        namaHomestay: hs?.nama,
        desa: hs?.desa,
        kecamatan: hs?.kecamatan,
        checkin: DateTime.parse(r.tglCheckin),
        checkout: DateTime.parse(r.tglCheckout),
        status: r.status,
        reservasiId: r.id,
        homestayId: r.homestayId,
        jumlahTamuDipesan: r.jumlahTamuDipesan,
      );
    }

    final rows = (await ref.read(supabaseProvider).rpc('verifikasi_qr', params: {'token': token}))
        as List<dynamic>;
    final m = rows.isEmpty ? null : rows.first as Map<String, dynamic>;
    if (m == null || (m['terverifikasi'] != true && m['nama_homestay'] == null)) {
      return const HasilVerifikasi(terverifikasi: false, sumber: 'tidak_ditemukan');
    }
    return HasilVerifikasi(
      terverifikasi: m['terverifikasi'] == true,
      sumber: 'server',
      namaHomestay: m['nama_homestay'] as String?,
      desa: m['desa'] as String?,
      kecamatan: m['kecamatan'] as String?,
      checkin: DateTime.tryParse('${m['tgl_checkin']}'),
      checkout: DateTime.tryParse('${m['tgl_checkout']}'),
      status: m['status'] as String?,
    );
  }
}
