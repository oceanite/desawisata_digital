// UC-11 | WBS 3.3.4 — riwayat inspeksi mutu (terbaru dulu) + tombol
// catat inspeksi. Beranda → daftar → formulir = 3 layar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../domain/inspeksi.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

class InspeksiListScreen extends ConsumerWidget {
  const InspeksiListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(inspeksiProvider).value ?? const <Inspeksi>[];
    final hs = ref.watch(homestayMapProvider);
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    final tidakSesuai = list.where((i) => i.hasil == 'tidak_sesuai').length;

    return HalamanDasar(
      judul: 'Inspeksi Mutu',
      fab: FloatingActionButton.extended(
        onPressed: () => context.push('/inspeksi/baru'),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Catat Inspeksi', style: TextStyle(fontSize: 17)),
      ),
      body: list.isEmpty
          ? const KosongInfo(ikon: Icons.fact_check_outlined, teks: 'Belum ada inspeksi tercatat.')
          : ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 96), children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text('${list.length} inspeksi · $tidakSesuai tidak sesuai',
                    style: const TextStyle(fontSize: 16, color: Colors.black54)),
              ),
              for (final i in list)
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      radius: 26,
                      backgroundColor: warnaStatus(i.hasil),
                      child: Icon(i.hasil == 'sesuai' ? Icons.check_rounded : Icons.close_rounded,
                          color: Colors.white, size: 30),
                    ),
                    title: Text(hs[i.homestayId]?.nama ?? 'Homestay',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    subtitle: Text(
                      '${tglPendek(dariIso(i.tanggal))} · ${labelHasilInspeksi[i.hasil] ?? i.hasil}\n'
                      'Tamu ditemukan ${i.jumlahTamuSaatInspeksi ?? '-'}'
                      '${hs[i.homestayId] != null ? ' / kapasitas ${hs[i.homestayId]!.kapasitasMaks}' : ''}'
                      '${i.fotoPath != null ? ' · 📷' : ''}',
                      style: const TextStyle(fontSize: 15),
                    ),
                    isThreeLine: true,
                    trailing: switch (tertunda[i.id]) {
                      'gagal' => const Icon(Icons.error_rounded, color: Warna.merah, semanticLabel: 'Gagal terkirim'),
                      'menunggu' =>
                        const Icon(Icons.cloud_upload_rounded, color: Warna.kuning, semanticLabel: 'Belum terkirim'),
                      _ => const Icon(Icons.chevron_right_rounded),
                    },
                    onTap: () => context.push('/inspeksi/${i.id}'),
                  ),
                ),
            ]),
    );
  }
}
