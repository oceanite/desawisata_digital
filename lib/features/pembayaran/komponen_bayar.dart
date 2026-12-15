// UC-07 / UC-09 | WBS 3.3.6 — komponen bersama pembayaran: lini waktu
// status (diajukan → disetujui → dibayar / ditolak) dan kartu pencairan
// di detail reservasi (ajukan langsung setelah check-out).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/pembayaran_repo.dart';
import '../../data/repo/reservasi_repo.dart' show GalatValidasi;
import '../../domain/pembayaran.dart';
import '../../providers.dart';
import '../../widgets/komponen.dart';

/// Lini waktu status pembayaran.
class LiniWaktuBayar extends StatelessWidget {
  const LiniWaktuBayar({super.key, required this.p, this.checkout});
  final Pembayaran p;
  final DateTime? checkout;

  @override
  Widget build(BuildContext context) {
    Widget langkah(String label, DateTime? t, bool selesai, {Color? warna}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Icon(selesai ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                color: selesai ? (warna ?? Warna.hijau) : Colors.black26, size: 22),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: TextStyle(fontSize: 16, color: selesai ? null : Colors.black45))),
            if (t != null) Text(waktu(t), style: const TextStyle(color: Colors.black54)),
          ]),
        );

    final ditolak = p.status == 'ditolak';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      langkah('Diajukan', p.diajukanAt, true),
      if (ditolak)
        langkah('Ditolak', null, true, warna: Warna.merah)
      else ...[
        langkah('Disetujui keuangan', p.disetujuiAt, p.status == 'disetujui' || p.status == 'dibayar'),
        langkah('Dibayar', p.dibayarAt, p.status == 'dibayar'),
      ],
      if (ditolak && p.alasanTolak != null) ...[
        const SizedBox(height: 6),
        KotakPesan('Alasan ditolak: ${p.alasanTolak}', warna: Warna.merah, ikon: Icons.report_rounded),
      ],
      if (p.status == 'dibayar' && p.dibayarAt != null && checkout != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('Dibayar ${hariSampaiDibayar(checkout!, p.dibayarAt!)} hari setelah check-out.',
              style: const TextStyle(color: Colors.black54)),
        ),
    ]);
  }
}

/// Tombol ajukan / ajukan ulang dengan konfirmasi jumlah.
Future<void> ajukanPencairan(BuildContext context, WidgetRef ref, Profil saya, Reservasi r, Pembayaran? ada) async {
  final ok = await konfirmasi(
    context,
    judul: ada == null ? 'Ajukan pencairan?' : 'Ajukan ulang?',
    isi: '${r.kode}\nBagian pengelola: ${rupiah(r.bagianPengelola)}\n\n'
        'Jumlah resmi dihitung server dari data reservasi.',
    ya: 'Ajukan',
  );
  if (!ok) return;
  try {
    await ref.read(pembayaranRepoProvider).ajukan(saya, r, ada: ada);
    tampilkanPesan('Pencairan ${r.kode} diajukan');
  } on GalatValidasi catch (e) {
    tampilkanPesan(e.pesan, galat: true);
  }
}

/// UC-07 / UC-09 — kartu pencairan di detail reservasi yang sudah check-out.
class KartuPencairan extends ConsumerWidget {
  const KartuPencairan({super.key, required this.r});
  final Reservasi r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saya = ref.watch(profilSayaProvider).value;
    final p = ref.watch(pembayaranPerReservasiProvider)[r.id];
    if (saya == null || r.status != 'check_out') return const SizedBox.shrink();
    final bolehAjukan = peranPengaju.contains(saya.peran);
    if (p == null && !bolehAjukan) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('Pencairan', style: Theme.of(context).textTheme.titleMedium)),
            if (p != null) ChipStatus(p.status, label: labelStatusBayar[p.status]),
          ]),
          const Divider(),
          if (p == null)
            const Text('Belum diajukan. Bagian pengelola bisa dicairkan setelah check-out.',
                style: TextStyle(fontSize: 16))
          else
            LiniWaktuBayar(p: p, checkout: dariIso(r.tglCheckout)),
          if (bolehAjukan && (p == null || p.status == 'ditolak')) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => ajukanPencairan(context, ref, saya, r, p),
              icon: const Icon(Icons.request_quote_rounded),
              label: Text(p == null ? 'Ajukan Pencairan' : 'Ajukan Ulang'),
            ),
          ],
        ]),
      ),
    );
  }
}
