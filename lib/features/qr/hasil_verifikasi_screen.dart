// UC-12 | WBS 3.3.3 — hasil verifikasi QR untuk petugas mutu.
// Tampilan besar: ✓ hijau / ✗ merah, lalu ringkasan tanpa data pribadi.
// Dari sini petugas bisa langsung mencatat inspeksi (UC-11).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/repo/qr_repo.dart';
import '../../domain/qr.dart';
import '../../domain/status.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

class HasilVerifikasiScreen extends ConsumerWidget {
  const HasilVerifikasiScreen({super.key, required this.token});
  final String token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasil = ref.watch(verifikasiProvider(token));
    final peran = ref.watch(profilSayaProvider).value?.peran;

    return HalamanDasar(
      judul: 'Hasil Verifikasi',
      body: hasil.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => KosongInfo(
          ikon: Icons.wifi_off_rounded,
          teks: 'Reservasi tidak ada di perangkat ini dan server tidak bisa dihubungi.\n'
              'Sinkronkan data saat ada sinyal, lalu pindai lagi.',
          aksi: FilledButton.icon(
            onPressed: () => ref.invalidate(verifikasiProvider(token)),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Coba lagi'),
          ),
        ),
        data: (h) => _Isi(h: h, bolehInspeksi: peran == 'petugas_mutu' || peran == 'admin'),
      ),
    );
  }
}

class _Isi extends StatelessWidget {
  const _Isi({required this.h, required this.bolehInspeksi});
  final HasilVerifikasi h;
  final bool bolehInspeksi;

  @override
  Widget build(BuildContext context) {
    final sah = h.terverifikasi;
    final warna = sah ? Warna.hijau : Warna.merah;
    final berlaku = h.berlakuPada(hariIni());
    final judul = switch (h) {
      _ when h.sumber == 'tidak_ditemukan' => 'QR TIDAK DIKENAL',
      _ when sah => 'TERVERIFIKASI',
      _ => 'TIDAK BERLAKU',
    };

    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        color: warna,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(children: [
            Icon(sah ? Icons.verified_rounded : Icons.gpp_bad_rounded, size: 96, color: Colors.white),
            const SizedBox(height: 8),
            Text(judul,
                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
            if (h.status != null)
              Text('Status: ${labelStatusReservasi[h.status] ?? h.status}',
                  style: const TextStyle(color: Colors.white, fontSize: 18)),
          ]),
        ),
      ),
      if (h.sumber != 'tidak_ditemukan')
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              BarisInfo('Homestay', h.namaHomestay ?? '-', ikon: Icons.cottage_rounded, tebal: true),
              BarisInfo('Lokasi', '${h.desa ?? '-'}, ${h.kecamatan ?? '-'}', ikon: Icons.place_rounded),
              if (h.checkin != null) BarisInfo('Check-in', tglPanjang(h.checkin!), ikon: Icons.login_rounded),
              if (h.checkout != null) BarisInfo('Check-out', tglPanjang(h.checkout!), ikon: Icons.logout_rounded),
              if (h.jumlahTamuDipesan != null)
                BarisInfo('Tamu dipesan', '${h.jumlahTamuDipesan} orang', ikon: Icons.groups_rounded),
            ]),
          ),
        ),
      if (sah)
        KotakPesan(
          berlaku
              ? 'Tamu seharusnya sedang menginap hari ini.'
              : 'Tanggal menginap BUKAN hari ini — periksa kembali.',
          warna: berlaku ? Warna.hijau : Warna.kuning,
          ikon: berlaku ? Icons.event_available_rounded : Icons.event_busy_rounded,
        ),
      const SizedBox(height: 8),
      Text(
        h.sumber == 'lokal'
            ? 'Diperiksa dari data di perangkat (berfungsi tanpa sinyal).'
            : h.sumber == 'server'
                ? 'Diperiksa langsung ke server koperasi.'
                : 'Token tidak terdaftar di server koperasi.',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.black54),
      ),
      const SizedBox(height: 16),
      if (bolehInspeksi && h.homestayId != null)
        FilledButton.icon(
          onPressed: () => context.push('/inspeksi/baru?homestay=${h.homestayId}'),
          icon: const Icon(Icons.fact_check_rounded),
          label: const Text('Catat inspeksi homestay ini'),
        ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: () => context.pop(),
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Pindai lagi'),
      ),
    ]);
  }
}
