// UC-06 | WBS 3.3.5 — rincian tarif transparan (BR-03).
import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/tarif.dart';
import '../../widgets/komponen.dart';

class RincianTarifCard extends StatelessWidget {
  const RincianTarifCard({super.key, required this.tarif, this.tampilkanKomisi = true, this.catatan});

  final RincianTarif tarif;
  final bool tampilkanKomisi;
  final String? catatan;

  @override
  Widget build(BuildContext context) {
    String angka(double f) => f.toStringAsFixed(f.truncateToDouble() == f ? 1 : 2).replaceAll('.', ',');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Rincian Tarif', style: Theme.of(context).textTheme.titleMedium),
          const Divider(),
          BarisInfo('Tarif dasar / malam', rupiah(tarif.tarifDasar)),
          BarisInfo('Jumlah malam', '× ${tarif.malam}'),
          BarisInfo(
            'Faktor musim',
            tarif.namaMusim == null ? '× 1,0 (biasa)' : '× ${angka(tarif.faktor)} (${tarif.namaMusim})',
          ),
          const Divider(),
          BarisInfo('Total', rupiah(tarif.total), tebal: true),
          if (tampilkanKomisi && tarif.komisi > 0) ...[
            BarisInfo('Komisi agen (${angka(tarif.persenKomisi)}%)', '− ${rupiah(tarif.komisi)}'),
            BarisInfo('Bagian pengelola', rupiah(tarif.bagianPengelola)),
          ],
          if (catatan != null) ...[
            const SizedBox(height: 6),
            Text(catatan!, style: const TextStyle(color: Colors.black54, fontSize: 14)),
          ],
        ]),
      ),
    );
  }
}
