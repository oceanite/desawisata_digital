// UC-09 | WBS 3.3.6 — pantau status pencairan (pengelola, pendamping,
// keuangan, admin; isi dibatasi RLS). Lini waktu tiap pembayaran, alasan
// bila ditolak (+ ajukan ulang), dan lama dibayar sejak check-out.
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

class StatusBayarScreen extends ConsumerStatefulWidget {
  const StatusBayarScreen({super.key});
  @override
  ConsumerState<StatusBayarScreen> createState() => _StatusBayarScreenState();
}

class _StatusBayarScreenState extends ConsumerState<StatusBayarScreen> {
  String? _filter; // null = semua

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final semua = ref.watch(pembayaranProvider).value ?? const <Pembayaran>[];
    final rMap = ref.watch(reservasiMapProvider);
    final hs = ref.watch(homestayMapProvider);
    final profil = ref.watch(profilMapProvider);
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    if (saya == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final proses = semua.where((p) => p.status == 'diajukan' || p.status == 'disetujui');
    final dibayar = semua.where((p) => p.status == 'dibayar');
    final list = _filter == null ? semua : semua.where((p) => p.status == _filter).toList();

    return HalamanDasar(
      judul: 'Status Pembayaran',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(
            child: _Ringkas('Sedang diproses', proses.fold(0, (a, p) => a + p.jumlah), proses.length, Warna.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Ringkas('Sudah dibayar', dibayar.fold(0, (a, p) => a + p.jumlah), dibayar.length, Warna.hijau),
          ),
        ]),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final f in <String?>[null, ...labelStatusBayar.keys])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(f == null ? 'Semua' : labelStatusBayar[f]!, style: const TextStyle(fontSize: 16)),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 8),
        if (list.isEmpty) const KosongInfo(ikon: Icons.account_balance_wallet_outlined, teks: 'Belum ada pencairan.'),
        for (final p in list)
          Builder(builder: (context) {
            final r = rMap[p.reservasiId];
            final h = r == null ? null : hs[r.homestayId];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(
                      child: Text(h?.nama ?? 'Homestay',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    ),
                    if (tertunda.containsKey(p.id))
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Icon(
                            tertunda[p.id] == 'gagal' ? Icons.error_rounded : Icons.cloud_upload_rounded,
                            color: tertunda[p.id] == 'gagal' ? Warna.merah : Warna.kuning,
                            semanticLabel: tertunda[p.id] == 'gagal' ? 'Gagal terkirim' : 'Belum terkirim'),
                      ),
                    ChipStatus(p.status, label: labelStatusBayar[p.status]),
                  ]),
                  if (r != null)
                    InkWell(
                      onTap: () => context.push('/reservasi/${r.id}'),
                      child: Text('${r.kode} · check-out ${tglPendek(dariIso(r.tglCheckout))}',
                          style: const TextStyle(color: Warna.primary, decoration: TextDecoration.underline)),
                    ),
                  if (saya.peran != 'pengelola' && h != null)
                    Text('Pengelola: ${profil[h.pengelolaId]?.nama ?? '-'}',
                        style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 4),
                  BarisInfo('Jumlah', rupiah(p.jumlah), tebal: true),
                  const Divider(),
                  LiniWaktuBayar(p: p, checkout: r == null ? null : dariIso(r.tglCheckout)),
                  if (p.status == 'ditolak' && r != null && peranPengaju.contains(saya.peran)) ...[
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: () => ajukanPencairan(context, ref, saya, r, p),
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Ajukan Ulang'),
                    ),
                  ],
                ]),
              ),
            );
          }),
      ]),
    );
  }
}

class _Ringkas extends StatelessWidget {
  const _Ringkas(this.label, this.nilai, this.jumlah, this.warna);
  final String label;
  final double nilai;
  final int jumlah;
  final Color warna;

  @override
  Widget build(BuildContext context) => Card(
        color: warna,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
            FittedBox(
              child: Text(rupiah(nilai),
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            Text('$jumlah pencairan', style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ]),
        ),
      );
}
