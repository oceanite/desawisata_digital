// UC-03 / UC-13 (+ UC-07 kartu pencairan) | WBS 3.3.2 — detail reservasi + check-in / check-out
// (dengan jumlah tamu datang), pembatalan, dan keputusan admin untuk
// reservasi 'perlu_tinjau' (BR-07). Semua aksi bekerja offline.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/reservasi_repo.dart';
import '../../domain/status.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import '../pembayaran/komponen_bayar.dart';
import '../qr/qr_reservasi_card.dart';

class ReservasiDetailScreen extends ConsumerWidget {
  const ReservasiDetailScreen({super.key, required this.id, this.baru = false});

  final String id;
  final bool baru;

  Future<void> _jalankan(BuildContext context, Future<void> Function() aksi, String berhasil) async {
    try {
      await aksi();
      tampilkanPesan(berhasil);
    } on GalatValidasi catch (e) {
      tampilkanPesan(e.pesan, galat: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saya = ref.watch(profilSayaProvider).value;
    final rAsync = ref.watch(reservasiByIdProvider(id));
    final r = rAsync.value;
    if (saya == null || rAsync.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (r == null) {
      return const HalamanDasar(
        judul: 'Reservasi',
        body: KosongInfo(ikon: Icons.search_off_rounded, teks: 'Reservasi tidak ditemukan di perangkat ini.'),
      );
    }

    final hs = ref.watch(homestayMapProvider)[r.homestayId];
    final profil = ref.watch(profilMapProvider);
    final tertunda = ref.watch(idTertundaProvider).value?[r.id];
    final repo = ref.read(reservasiRepoProvider);
    final bolehUbah = peranPengubahReservasi.contains(saya.peran);
    final ci = DateTime.parse(r.tglCheckin), co = DateTime.parse(r.tglCheckout);

    return HalamanDasar(
      judul: r.kode,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (baru) ...[
          const KotakPesan(
            'Reservasi tersimpan di perangkat. Data terkirim otomatis ke server saat ada sinyal.',
            warna: Warna.hijau,
            ikon: Icons.check_circle_rounded,
          ),
          const SizedBox(height: 12),
        ],
        if (tertunda == 'menunggu')
          const KotakPesan('Belum terkirim ke server (menunggu sinyal).',
              warna: Warna.kuning, ikon: Icons.cloud_upload_rounded),
        if (tertunda == 'gagal')
          const KotakPesan('Perubahan terakhir ditolak server. Lihat Status Sinkronisasi.',
              warna: Warna.merah, ikon: Icons.error_rounded),
        if (r.status == 'perlu_tinjau') ...[
          const SizedBox(height: 8),
          KotakPesan(
            saya.peran == 'admin'
                ? 'Reservasi ini melebihi kapasitas setelah sinkron (bentrok dengan perangkat lain). '
                    'Putuskan: terima atau batalkan.'
                : 'Reservasi ini melebihi kapasitas setelah sinkron (bentrok dengan perangkat lain) '
                    'dan menunggu keputusan admin koperasi.',
            warna: Warna.kuning,
            ikon: Icons.warning_rounded,
          ),
        ],
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Text(hs?.nama ?? 'Homestay',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ),
                ChipStatus(r.status),
              ]),
              if (hs != null) Text('${hs.desa}, ${hs.kecamatan} · ${hs.kode}', style: const TextStyle(color: Colors.black54)),
              const Divider(height: 24),
              BarisInfo('Check-in', tglPanjang(ci), ikon: Icons.login_rounded),
              BarisInfo('Check-out', tglPanjang(co), ikon: Icons.logout_rounded),
              BarisInfo('Lama menginap', '${co.difference(ci).inDays} malam', ikon: Icons.nights_stay_rounded),
              BarisInfo('Tamu dipesan', '${r.jumlahTamuDipesan} orang', ikon: Icons.groups_rounded),
              BarisInfo('Tamu datang', r.jumlahTamuDatang == null ? '–' : '${r.jumlahTamuDatang} orang',
                  ikon: Icons.how_to_reg_rounded),
              const Divider(height: 24),
              BarisInfo('Pemesan', r.namaPemesan, ikon: Icons.person_rounded),
              if (r.hpPemesan != null) BarisInfo('No. HP', r.hpPemesan!, ikon: Icons.phone_rounded),
              if (r.agenId != null)
                BarisInfo('Agen', profil[r.agenId]?.nama ?? (r.agenId == saya.id ? saya.nama : 'Agen'),
                    ikon: Icons.storefront_rounded),
              if (r.dibuatOleh != null && r.dibuatOleh != r.atasNama)
                BarisInfo('Dicatat oleh',
                    '${profil[r.dibuatOleh]?.nama ?? '-'}\natas nama ${profil[r.atasNama]?.nama ?? '-'}',
                    ikon: Icons.badge_rounded),
            ]),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Biaya', style: Theme.of(context).textTheme.titleMedium),
              const Divider(),
              BarisInfo('Total', rupiah(r.total), tebal: true),
              if (r.komisi > 0) BarisInfo('Komisi agen', rupiah(r.komisi)),
              BarisInfo('Bagian pengelola', rupiah(r.bagianPengelola)),
              if (tertunda != null)
                const Text('Perkiraan offline; nilai resmi dihitung server saat sinkron.',
                    style: TextStyle(color: Colors.black54, fontSize: 14)),
            ]),
          ),
        ),
        // UC-07 / UC-09: pencairan setelah check-out
        KartuPencairan(r: r),
        // UC-12: QR hanya untuk reservasi yang masih berlaku/selesai
        if (r.status != 'dibatalkan') QrReservasiCard(token: r.qrToken, kode: r.kode),
        const SizedBox(height: 12),

        // ---------------- AKSI (UC-03) ----------------
        if (bolehUbah && r.status == 'dipesan') ...[
          FilledButton.icon(
            icon: const Icon(Icons.login_rounded),
            label: const Text('Check-in'),
            onPressed: () async {
              final n = await mintaAngka(context,
                  judul: 'Check-in',
                  label: 'Tamu yang datang',
                  awal: r.jumlahTamuDipesan,
                  catatan: 'Hitung tamu yang benar-benar datang (dipesan: ${r.jumlahTamuDipesan}).');
              if (n != null && context.mounted) {
                await _jalankan(context, () => repo.checkIn(saya, r, n), 'Check-in tercatat');
              }
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.cancel_rounded),
            style: OutlinedButton.styleFrom(foregroundColor: Warna.merah),
            label: const Text('Batalkan reservasi'),
            onPressed: () async {
              if (await konfirmasi(context,
                  judul: 'Batalkan reservasi?',
                  isi: 'Reservasi ${r.kode} akan dibatalkan dan tidak bisa diaktifkan lagi.',
                  ya: 'Batalkan',
                  bahaya: true)) {
                if (context.mounted) await _jalankan(context, () => repo.batalkan(saya, r), 'Reservasi dibatalkan');
              }
            },
          ),
        ],
        if (bolehUbah && r.status == 'check_in')
          FilledButton.icon(
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Check-out'),
            onPressed: () async {
              final n = await mintaAngka(context,
                  judul: 'Check-out',
                  label: 'Tamu yang datang',
                  awal: r.jumlahTamuDatang ?? r.jumlahTamuDipesan,
                  catatan: 'Pastikan jumlah tamu yang menginap sudah benar.');
              if (n != null && context.mounted) {
                await _jalankan(context, () => repo.checkOut(saya, r, n), 'Check-out tercatat');
              }
            },
          ),
        if (saya.peran == 'admin' && r.status == 'perlu_tinjau') ...[
          FilledButton.icon(
            icon: const Icon(Icons.check_rounded),
            label: const Text('Terima (jadi Dipesan)'),
            onPressed: () => _jalankan(
                context, () => repo.putuskanTinjau(saya, r, terima: true), 'Reservasi diterima'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.cancel_rounded),
            style: OutlinedButton.styleFrom(foregroundColor: Warna.merah),
            label: const Text('Batalkan'),
            onPressed: () => _jalankan(
                context, () => repo.putuskanTinjau(saya, r, terima: false), 'Reservasi dibatalkan'),
          ),
        ],
      ]),
    );
  }
}
