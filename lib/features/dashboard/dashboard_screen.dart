// UC-16 | WBS 3.3.7 — dashboard admin per kecamatan & bulan. Angka dihitung
// server (RPC dashboard_mov, hanya admin) dari data yang sudah tersinkron,
// jadi layar ini butuh koneksi. Hasil bisa diekspor ke CSV.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/repo/laporan_repo.dart';
import '../../domain/dashboard.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import '../audit/hasil_ekspor.dart';

/// Hasil RPC untuk n bulan terakhir (sampai bulan ini).
final dashboardProvider = FutureProvider.autoDispose.family<List<BarisDashboard>, int>((ref, n) async {
  final saya = await ref.watch(profilSayaProvider.future);
  if (saya == null) return const [];
  final r = rentangBulan(hariIni(), n);
  return ref.read(laporanRepoProvider).dashboard(saya, dari: r.dari, sampai: r.sampai);
});

String pesanGalatServer(Object e) {
  if (e is GalatLaporan) return e.pesan;
  if (e is PostgrestException && e.code == '42501') return 'Hanya admin yang boleh membuka data ini.';
  return 'Tidak bisa mengambil data dari server. Fitur ini butuh koneksi internet; '
      'periksa sinyal lalu coba lagi.';
}

String namaBulanPanjang(String yyyyMmDd) => DateFormat('MMMM yyyy', 'id_ID').format(DateTime.parse(yyyyMmDd));

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _bulan = 6;
  String? _kecamatan;

  @override
  Widget build(BuildContext context) {
    final hasil = ref.watch(dashboardProvider(_bulan));
    final data = hasil.value ?? const <BarisDashboard>[];
    final kecamatan = {for (final b in data) b.kecamatan}.toList()..sort();
    final kec = kecamatan.contains(_kecamatan) ? _kecamatan : null;
    final tampil = data.where((b) => kec == null || b.kecamatan == kec).toList();
    final perBulan = <String, List<BarisDashboard>>{};
    for (final b in tampil) {
      perBulan.putIfAbsent(b.bulan, () => []).add(b);
    }
    final bulanUrut = perBulan.keys.toList()..sort((a, b) => b.compareTo(a));

    return HalamanDasar(
      judul: 'Dashboard',
      aksi: [
        IconButton(
          tooltip: 'Muat ulang',
          icon: const Icon(Icons.refresh_rounded),
          onPressed: () => ref.invalidate(dashboardProvider(_bulan)),
        ),
        IconButton(
          tooltip: 'Ekspor CSV',
          icon: const Icon(Icons.download_rounded),
          onPressed: tampil.isEmpty
              ? null
              : () => eksporDanTampilkan(context, ref,
                  (repo, saya) => repo.eksporDashboard(saya, tampil)),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(dashboardProvider(_bulan).future),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 3, label: Text('3 bulan')),
              ButtonSegment(value: 6, label: Text('6 bulan')),
              ButtonSegment(value: 12, label: Text('12 bulan')),
            ],
            selected: {_bulan},
            onSelectionChanged: (s) => setState(() => _bulan = s.first),
          ),
          const SizedBox(height: 12),
          if (kecamatan.length > 1)
            Wrap(spacing: 8, runSpacing: 4, children: [
              ChoiceChip(
                label: const Text('Semua kecamatan'),
                selected: kec == null,
                onSelected: (_) => setState(() => _kecamatan = null),
              ),
              for (final k in kecamatan)
                ChoiceChip(label: Text(k), selected: kec == k, onSelected: (_) => setState(() => _kecamatan = k)),
            ]),
          const _CaraMembaca(),
          const SizedBox(height: 8),
          if (hasil.hasError && hasil.hasValue)
            KotakPesan(
              '${pesanGalatServer(hasil.error!)} Angka di bawah adalah hasil sebelumnya.',
              ikon: Icons.cloud_off_rounded,
              warna: Warna.kuning,
            ),
          if (hasil.isLoading && !hasil.hasValue)
            const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
          else if (hasil.hasError && !hasil.hasValue)
            KosongInfo(
              ikon: Icons.cloud_off_rounded,
              teks: pesanGalatServer(hasil.error!),
              aksi: FilledButton.icon(
                onPressed: () => ref.invalidate(dashboardProvider(_bulan)),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            )
          else if (bulanUrut.isEmpty)
            const KosongInfo(ikon: Icons.insights_rounded, teks: 'Belum ada data pada periode ini.')
          else
            for (final bln in bulanUrut) ...[
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Text(namaBulanPanjang(bln), style: Theme.of(context).textTheme.titleLarge),
              ),
              for (final b in perBulan[bln]!) _KartuKecamatan(b: b),
            ],
        ]),
      ),
    );
  }
}

class _CaraMembaca extends StatelessWidget {
  const _CaraMembaca();
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(top: 12),
        child: ExpansionTile(
          leading: const Icon(Icons.help_outline_rounded),
          title: const Text('Cara membaca angka'),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            for (final i in daftarIndikator)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• ${i.label}: ${i.rumus}', style: const TextStyle(fontSize: 15)),
              ),
            const Text('“–” berarti belum ada data untuk indikator itu. '
                'Angka dihitung dari data yang sudah terkirim ke server.',
                style: TextStyle(fontSize: 15, color: Colors.black54)),
          ],
        ),
      );
}

class _KartuKecamatan extends StatelessWidget {
  const _KartuKecamatan({required this.b});
  final BarisDashboard b;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.location_on_rounded, color: Warna.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Kec. ${b.kecamatan}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
            Text('${b.jumlahReservasi} reservasi', style: const TextStyle(fontSize: 15)),
          ]),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, c) {
            final lebar = (c.maxWidth - 8) / 2;
            return Wrap(spacing: 8, runSpacing: 8, children: [
              for (final i in daftarIndikator)
                SizedBox(width: lebar, child: _Ubin(label: i.label, nilai: teksIndikator(i.nilai(b), i.satuan))),
            ]);
          }),
        ]),
      ),
    );
  }
}

class _Ubin extends StatelessWidget {
  const _Ubin({required this.label, required this.nilai});
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label $nilai',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Warna.latar, borderRadius: BorderRadius.circular(10)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
            const SizedBox(height: 4),
            Text(nilai, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ]),
        ),
      );
}
