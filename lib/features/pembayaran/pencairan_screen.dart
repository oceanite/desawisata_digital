// UC-07 | WBS 3.3.6 — ajukan pencairan bagian pengelola untuk reservasi
// yang sudah check-out (pengelola, pendamping atas nama pengelola, admin).
// Dua layar dari beranda: daftar → konfirmasi. Offline penuh.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../domain/pembayaran.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import 'komponen_bayar.dart';

class PencairanScreen extends ConsumerWidget {
  const PencairanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saya = ref.watch(profilSayaProvider).value;
    final reservasi = ref.watch(reservasiProvider).value ?? const <Reservasi>[];
    final bayar = ref.watch(pembayaranPerReservasiProvider);
    final hs = ref.watch(homestayMapProvider);
    final profil = ref.watch(profilMapProvider);
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    if (saya == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // check-out & (belum diajukan | ditolak), tertua dulu
    final siap = reservasi
        .where((r) => r.status == 'check_out' && (bayar[r.id] == null || bayar[r.id]!.status == 'ditolak'))
        .toList()
      ..sort((a, b) {
        final c = a.tglCheckout.compareTo(b.tglCheckout);
        return c != 0 ? c : a.kode.compareTo(b.kode);
      });
    final total = siap.fold<double>(0, (a, r) => a + r.bagianPengelola);
    final diproses = bayar.values.where((p) => p.status == 'diajukan' || p.status == 'disetujui').length;

    return HalamanDasar(
      judul: 'Ajukan Pencairan',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        KotakPesan(
          siap.isEmpty
              ? 'Tidak ada reservasi selesai yang belum diajukan.'
              : '${siap.length} reservasi siap diajukan · total ${rupiah(total)}',
          ikon: Icons.request_quote_rounded,
        ),
        if (diproses > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              onPressed: () => context.push('/status-bayar'),
              icon: const Icon(Icons.account_balance_wallet_rounded),
              label: Text('$diproses pencairan sedang diproses'),
            ),
          ),
        const SizedBox(height: 8),
        for (final r in siap)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(
                    child: Text(hs[r.homestayId]?.nama ?? r.kode,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  ),
                  if (tertunda.containsKey(r.id) || tertunda.containsKey(bayar[r.id]?.id))
                    const Icon(Icons.cloud_upload_rounded, color: Warna.kuning, semanticLabel: 'Belum terkirim'),
                ]),
                Text('${r.kode} · check-out ${tglPendek(dariIso(r.tglCheckout))}',
                    style: const TextStyle(color: Colors.black54)),
                if (saya.peran != 'pengelola' && hs[r.homestayId] != null)
                  Text('Pengelola: ${profil[hs[r.homestayId]!.pengelolaId]?.nama ?? '-'}',
                      style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 8),
                BarisInfo('Bagian pengelola', rupiah(r.bagianPengelola), tebal: true),
                if (bayar[r.id]?.status == 'ditolak') ...[
                  const SizedBox(height: 4),
                  KotakPesan('Ditolak: ${bayar[r.id]!.alasanTolak ?? '-'}',
                      warna: Warna.merah, ikon: Icons.report_rounded),
                ],
                const SizedBox(height: 8),
                if (peranPengaju.contains(saya.peran))
                  FilledButton.icon(
                    onPressed: () => ajukanPencairan(context, ref, saya, r, bayar[r.id]),
                    icon: const Icon(Icons.send_rounded),
                    label: Text(bayar[r.id] == null ? 'Ajukan Pencairan' : 'Ajukan Ulang'),
                  ),
              ]),
            ),
          ),
      ]),
    );
  }
}
