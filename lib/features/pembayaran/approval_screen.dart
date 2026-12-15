// UC-08 | WBS 3.3.6 — antrean approval keuangan. Diurutkan umur (paling
// lama menunggu di atas); MERAH bila menunggu lebih dari batas hari
// approval (pengaturan, default 2). Setujui / tolak (alasan wajib) /
// tandai dibayar — offline penuh, server menegakkan BR-05.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/pembayaran_repo.dart';
import '../../data/repo/reservasi_repo.dart' show GalatValidasi;
import '../../domain/pembayaran.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

class ApprovalScreen extends ConsumerWidget {
  const ApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semua = ref.watch(pembayaranProvider).value ?? const <Pembayaran>[];
    final batas = batasHariApproval(ref.watch(pengaturanProvider).value);
    final sekarang = DateTime.now();
    final menunggu = urutkanTertua(semua.where((p) => p.status == 'diajukan'), (p) => p.diajukanAt);
    final siapBayar = urutkanTertua(semua.where((p) => p.status == 'disetujui'), (p) => p.disetujuiAt);
    final telat = menunggu.where((p) => p.diajukanAt != null && terlambat(p.diajukanAt!, sekarang, batas)).length;

    return DefaultTabController(
      length: 2,
      child: HalamanDasar(
        judul: 'Antrean Approval',
        body: Column(children: [
          Material(
            color: Colors.white,
            child: TabBar(
              labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: 'Perlu disetujui (${menunggu.length})'),
                Tab(text: 'Siap dibayar (${siapBayar.length})'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(children: [
              _Daftar(
                items: menunggu,
                batas: batas,
                sekarang: sekarang,
                sejak: (p) => p.diajukanAt,
                kosong: 'Tidak ada pengajuan yang menunggu.',
                kepala: telat == 0
                    ? null
                    : KotakPesan('$telat pengajuan menunggu lebih dari $batas hari.',
                        warna: Warna.merah, ikon: Icons.alarm_rounded),
              ),
              _Daftar(
                items: siapBayar,
                batas: batas,
                sekarang: sekarang,
                sejak: (p) => p.disetujuiAt,
                kosong: 'Tidak ada pencairan yang menunggu dibayar.',
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Daftar extends StatelessWidget {
  const _Daftar({
    required this.items,
    required this.batas,
    required this.sekarang,
    required this.sejak,
    required this.kosong,
    this.kepala,
  });

  final List<Pembayaran> items;
  final int batas;
  final DateTime sekarang;
  final DateTime? Function(Pembayaran) sejak;
  final String kosong;
  final Widget? kepala;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return KosongInfo(ikon: Icons.inbox_rounded, teks: kosong);
    return ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 24), children: [
      ?kepala,
      for (final p in items) _KartuAntrean(p: p, batas: batas, sekarang: sekarang, sejak: sejak(p)),
    ]);
  }
}

class _KartuAntrean extends ConsumerWidget {
  const _KartuAntrean({required this.p, required this.batas, required this.sekarang, required this.sejak});
  final Pembayaran p;
  final int batas;
  final DateTime sekarang;
  final DateTime? sejak;

  Future<void> _jalankan(Future<void> Function() aksi, String berhasil) async {
    try {
      await aksi();
      tampilkanPesan(berhasil);
    } on GalatValidasi catch (e) {
      tampilkanPesan(e.pesan, galat: true);
    }
  }

  Future<String?> _mintaAlasan(BuildContext context) {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dc) => StatefulBuilder(
        builder: (dc, setState) => AlertDialog(
          title: const Text('Tolak pengajuan'),
          content: TextField(
            controller: c,
            autofocus: true,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Alasan penolakan (wajib)',
              hintText: 'mis. jumlah tamu datang tidak sesuai bukti',
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dc), child: const Text('Batal')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Warna.merah),
              onPressed: c.text.trim().isEmpty ? null : () => Navigator.pop(dc, c.text),
              child: const Text('Tolak'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saya = ref.watch(profilSayaProvider).value;
    final r = ref.watch(reservasiMapProvider)[p.reservasiId];
    final h = r == null ? null : ref.watch(homestayMapProvider)[r.homestayId];
    final pengelola = h == null ? null : ref.watch(profilMapProvider)[h.pengelolaId];
    final tertunda = (ref.watch(idTertundaProvider).value ?? const {})[p.id];
    final merah = sejak != null && terlambat(sejak!, sekarang, batas);
    final repo = ref.read(pembayaranRepoProvider);
    if (saya == null) return const SizedBox.shrink();

    return Card(
      shape: merah
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Warna.merah, width: 2))
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: merah ? Warna.merah : Warna.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(merah ? Icons.alarm_rounded : Icons.schedule_rounded,
                    size: 18, color: merah ? Colors.white : Warna.primary),
                const SizedBox(width: 4),
                Text(sejak == null ? 'Menunggu' : 'Menunggu ${teksUmur(umurAntrean(sejak!, sekarang))}',
                    style: TextStyle(color: merah ? Colors.white : Warna.primary, fontWeight: FontWeight.w700)),
              ]),
            ),
            const Spacer(),
            if (tertunda != null)
              Icon(tertunda == 'gagal' ? Icons.error_rounded : Icons.cloud_upload_rounded,
                  color: tertunda == 'gagal' ? Warna.merah : Warna.kuning,
                  semanticLabel: tertunda == 'gagal' ? 'Gagal terkirim' : 'Belum terkirim'),
          ]),
          const SizedBox(height: 8),
          Text(h?.nama ?? 'Homestay', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          Text('${pengelola?.nama ?? '-'} · ${h?.kecamatan ?? '-'}', style: const TextStyle(color: Colors.black54)),
          if (r != null) ...[
            InkWell(
              onTap: () => context.push('/reservasi/${r.id}'),
              child: Text('${r.kode} · check-out ${tglPendek(dariIso(r.tglCheckout))} · '
                  'tamu ${r.jumlahTamuDatang ?? '-'}/${r.jumlahTamuDipesan}',
                  style: const TextStyle(color: Warna.primary, decoration: TextDecoration.underline)),
            ),
            const Divider(),
            BarisInfo('Total reservasi', rupiah(r.total)),
            if (r.komisi > 0) BarisInfo('Komisi agen', '− ${rupiah(r.komisi)}'),
          ],
          BarisInfo('Dibayar ke pengelola', rupiah(p.jumlah), tebal: true),
          const SizedBox(height: 8),
          if (p.status == 'diajukan')
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: Warna.merah),
                  onPressed: () async {
                    final alasan = await _mintaAlasan(context);
                    if (alasan != null) await _jalankan(() => repo.tolak(saya, p, alasan), 'Pengajuan ditolak');
                  },
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Tolak'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Warna.hijau),
                  onPressed: () async {
                    final ok = await konfirmasi(context,
                        judul: 'Setujui pencairan?', isi: '${h?.nama ?? ''}\n${rupiah(p.jumlah)}', ya: 'Setujui');
                    if (ok) await _jalankan(() => repo.setujui(saya, p), 'Pengajuan disetujui');
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Setujui'),
                ),
              ),
            ])
          else if (p.status == 'disetujui')
            FilledButton.icon(
              onPressed: () async {
                final ok = await konfirmasi(context,
                    judul: 'Tandai sudah dibayar?',
                    isi: 'Pastikan ${rupiah(p.jumlah)} sudah ditransfer ke ${pengelola?.nama ?? 'pengelola'}.',
                    ya: 'Sudah dibayar');
                if (ok) await _jalankan(() => repo.tandaiDibayar(saya, p), 'Ditandai sudah dibayar');
              },
              icon: const Icon(Icons.payments_rounded),
              label: const Text('Tandai Sudah Dibayar'),
            ),
        ]),
      ),
    );
  }
}
