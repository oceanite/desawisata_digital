// UC-04 | WBS 3.3.2 — indikator global sinkronisasi di AppBar.
//   hijau  "Tersinkron"         → ketuk: sinkronkan sekarang
//   kuning "n data menunggu"    → ketuk: sinkronkan sekarang
//   merah  "Gagal – coba lagi"  → ketuk: buka detail (coba lagi / buang)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../data/sync/sync_controller.dart';

class IndikatorSinkron extends ConsumerWidget {
  const IndikatorSinkron({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(syncProvider);
    final (warna, ikon, teks) = switch (s.kondisi) {
      KondisiSinkron.berjalan => (Colors.white24, Icons.sync_rounded, 'Menyinkron…'),
      KondisiSinkron.gagal => (Warna.merah, Icons.error_rounded, 'Gagal – coba lagi'),
      KondisiSinkron.menunggu => (Warna.kuning, Icons.cloud_upload_rounded, '${s.menunggu} data menunggu'),
      KondisiSinkron.tersinkron => (Warna.hijau, Icons.cloud_done_rounded, 'Tersinkron'),
    };
    final teksGelap = s.kondisi == KondisiSinkron.menunggu;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        label: 'Status sinkronisasi: $teks',
        child: Material(
          color: warna,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              if (s.kondisi == KondisiSinkron.gagal) {
                context.push('/sinkron');
              } else {
                ref.read(syncProvider.notifier).sinkronkan(manual: true);
              }
            },
            onLongPress: () => context.push('/sinkron'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (!s.online) ...[
                  Icon(Icons.wifi_off_rounded, size: 18, color: teksGelap ? Colors.black87 : Colors.white),
                  const SizedBox(width: 4),
                ],
                s.berjalan
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(ikon, size: 18, color: teksGelap ? Colors.black87 : Colors.white),
                const SizedBox(width: 6),
                Text(teks,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: teksGelap ? Colors.black87 : Colors.white)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
