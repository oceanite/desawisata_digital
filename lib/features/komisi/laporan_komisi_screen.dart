// UC-14 | WBS 3.3.5 — laporan komisi agen per bulan check-in. Agen hanya
// melihat reservasinya sendiri (RLS); admin bisa memilih agen. Nilai dari
// reservasi yang belum tersinkron adalah perkiraan klien (BR-03) sampai
// server menghitung ulang.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../domain/komisi.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

String namaBulan(String yyyymm) => DateFormat('MMMM yyyy', 'id_ID').format(DateTime.parse('$yyyymm-01'));

class LaporanKomisiScreen extends ConsumerStatefulWidget {
  const LaporanKomisiScreen({super.key});
  @override
  ConsumerState<LaporanKomisiScreen> createState() => _LaporanKomisiScreenState();
}

class _LaporanKomisiScreenState extends ConsumerState<LaporanKomisiScreen> {
  String? _agenId; // admin: null = semua agen
  String? _bulan;

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final semua = ref.watch(reservasiProvider).value ?? const <Reservasi>[];
    final profil = ref.watch(profilesProvider).value ?? const <Profil>[];
    final hs = ref.watch(homestayMapProvider);
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    if (saya == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final admin = saya.peran == 'admin';
    final agenId = admin ? _agenId : saya.id;
    final milik = semua.where((r) => r.agenId != null && (agenId == null || r.agenId == agenId)).toList();
    final ringkasan = ringkasKomisi(milik.map((r) =>
        (id: r.id, status: r.status, tglCheckin: r.tglCheckin, komisi: r.komisi, total: r.total)));
    final bulanIni = tglIso(hariIni()).substring(0, 7);
    final bulan = ringkasan.any((b) => b.bulan == _bulan)
        ? _bulan!
        : ringkasan.any((b) => b.bulan == bulanIni)
            ? bulanIni
            : ringkasan.firstOrNull?.bulan;
    final b = ringkasan.where((x) => x.bulan == bulan).firstOrNull;
    final rincian = milik.where((r) => r.tglCheckin.startsWith(bulan ?? '-')).toList()
      ..sort((a, c) => a.tglCheckin.compareTo(c.tglCheckin));
    final totalDiperoleh = ringkasan.fold<double>(0, (a, x) => a + x.diperoleh);
    final totalBerjalan = ringkasan.fold<double>(0, (a, x) => a + x.berjalan);
    final daftarAgen = profil.where((p) => p.peran == 'agen').toList();

    return HalamanDasar(
      judul: 'Laporan Komisi',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (admin)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<String?>(
              initialValue: _agenId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Agen', prefixIcon: Icon(Icons.badge_rounded)),
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua agen')),
                for (final a in daftarAgen) DropdownMenuItem(value: a.id, child: Text(a.nama)),
              ],
              onChanged: (v) => setState(() {
                _agenId = v;
                _bulan = null;
              }),
            ),
          ),
        Row(children: [
          Expanded(child: _Angka('Komisi diperoleh', totalDiperoleh, Warna.hijau, 'reservasi selesai')),
          const SizedBox(width: 12),
          Expanded(child: _Angka('Komisi berjalan', totalBerjalan, Warna.primary, 'belum check-out')),
        ]),
        if (ringkasan.isEmpty)
          const KosongInfo(ikon: Icons.payments_outlined, teks: 'Belum ada reservasi lewat agen.')
        else ...[
          const JudulBagian('Per bulan check-in'),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final x in ringkasan)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(namaBulan(x.bulan), style: const TextStyle(fontSize: 16)),
                    selected: x.bulan == bulan,
                    onSelected: (_) => setState(() => _bulan = x.bulan),
                  ),
                ),
            ]),
          ),
          if (b != null)
            Card(
              margin: const EdgeInsets.only(top: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  BarisInfo('Komisi diperoleh', rupiah(b.diperoleh), tebal: true, ikon: Icons.check_circle_rounded),
                  BarisInfo('Komisi berjalan', rupiah(b.berjalan), ikon: Icons.hourglass_top_rounded),
                  BarisInfo('Nilai reservasi', rupiah(b.omzet), ikon: Icons.receipt_long_rounded),
                  BarisInfo('Reservasi', '${b.reservasi}${b.batal > 0 ? ' (+${b.batal} batal)' : ''}',
                      ikon: Icons.event_note_rounded),
                ]),
              ),
            ),
          const JudulBagian('Rincian reservasi'),
          for (final r in rincian)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                title: Text(hs[r.homestayId]?.nama ?? r.kode,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${r.kode} · ${tglPendek(dariIso(r.tglCheckin))}'
                      '${admin && agenId == null ? ' · ${profil.where((p) => p.id == r.agenId).firstOrNull?.nama ?? 'agen'}' : ''}'),
                  const SizedBox(height: 4),
                  ChipStatus(r.status),
                ]),
                trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(rupiah(r.komisi),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        decoration: r.status == 'dibatalkan' ? TextDecoration.lineThrough : null,
                        color: r.status == 'dibatalkan' ? Colors.grey : Warna.gelap,
                      )),
                  if (tertunda.containsKey(r.id))
                    const Text('perkiraan', style: TextStyle(fontSize: 13, color: Colors.brown)),
                ]),
                onTap: () => context.push('/reservasi/${r.id}'),
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            'Komisi diperoleh saat tamu check-out. Reservasi batal tidak berkomisi. '
            '"Perkiraan" = belum tersinkron; nilai resmi dihitung server.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ]),
    );
  }
}

class _Angka extends StatelessWidget {
  const _Angka(this.label, this.nilai, this.warna, this.ket);
  final String label;
  final double nilai;
  final Color warna;
  final String ket;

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
            Text(ket, style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ]),
        ),
      );
}
