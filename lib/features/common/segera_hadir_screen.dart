// Penampung sementara untuk fitur yang dikerjakan di tahap berikutnya.
import 'package:flutter/material.dart';

import '../../core/fitur.dart';
import '../../widgets/halaman_dasar.dart';

class SegeraHadirScreen extends StatelessWidget {
  const SegeraHadirScreen({super.key, required this.fitur});
  final Fitur fitur;

  @override
  Widget build(BuildContext context) {
    return HalamanDasar(
      judul: fitur.judul,
      body: KosongInfo(
        ikon: fitur.ikon,
        teks: '${fitur.judul}\n${fitur.uc} · WBS ${fitur.wbs}\n\n'
            'Fitur ini dikerjakan pada Tahap ${fitur.tahap}.',
      ),
    );
  }
}
