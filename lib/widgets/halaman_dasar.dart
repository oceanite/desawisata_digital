// WBS 3.3.1 — kerangka layar standar: AppBar gelap + indikator sinkron.
import 'package:flutter/material.dart';

import 'indikator_sinkron.dart';

class HalamanDasar extends StatelessWidget {
  const HalamanDasar({
    super.key,
    required this.judul,
    required this.body,
    this.aksi = const [],
    this.fab,
    this.bawah,
  });

  final String judul;
  final Widget body;
  final List<Widget> aksi;
  final Widget? fab;
  final Widget? bawah;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(judul, overflow: TextOverflow.ellipsis),
        actions: [const IndikatorSinkron(), ...aksi],
      ),
      body: SafeArea(child: body),
      floatingActionButton: fab,
      bottomNavigationBar: bawah,
    );
  }
}

/// Tampilan kosong yang ramah (ikon besar + teks).
class KosongInfo extends StatelessWidget {
  const KosongInfo({super.key, required this.ikon, required this.teks, this.aksi});
  final IconData ikon;
  final String teks;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(ikon, size: 72, color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(teks, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
          if (aksi != null) ...[const SizedBox(height: 24), aksi!],
        ]),
      ),
    );
  }
}
