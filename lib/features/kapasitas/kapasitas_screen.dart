// UC-10 | WBS 3.3.4 — atur kapasitas maksimum & jumlah kamar homestay
// (petugas mutu / admin), offline penuh. Dua layar dari beranda:
// Beranda → daftar → lembar ubah. Bila kapasitas diturunkan di bawah
// jumlah tamu reservasi mendatang, petugas diperingatkan (tidak diblokir:
// reservasi yang sudah ada tidak dibatalkan otomatis, sama seperti server).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/homestay_repo.dart';
import '../../data/repo/reservasi_repo.dart' show GalatValidasi;
import '../../domain/inspeksi.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

class KapasitasScreen extends ConsumerStatefulWidget {
  const KapasitasScreen({super.key});

  @override
  ConsumerState<KapasitasScreen> createState() => _KapasitasScreenState();
}

class _KapasitasScreenState extends ConsumerState<KapasitasScreen> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    final semua = ref.watch(homestaysProvider).value ?? const <Homestay>[];
    final pemakaian = ref.watch(pemakaianProvider).value ?? const [];
    final terakhir = ref.watch(inspeksiTerakhirProvider);
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    final q = _cari.trim().toLowerCase();
    final list = q.isEmpty
        ? semua
        : semua
            .where((h) => '${h.nama} ${h.kode} ${h.desa} ${h.kecamatan}'.toLowerCase().contains(q))
            .toList();

    return HalamanDasar(
      judul: 'Atur Kapasitas',
      body: semua.isEmpty
          ? const KosongInfo(
              ikon: Icons.cottage_outlined,
              teks: 'Belum ada homestay di perangkat.\nSinkronkan data saat ada sinyal.')
          : ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 24), children: [
              TextField(
                decoration: const InputDecoration(
                    labelText: 'Cari homestay / kecamatan', prefixIcon: Icon(Icons.search_rounded)),
                onChanged: (v) => setState(() => _cari = v),
              ),
              const SizedBox(height: 8),
              for (final h in list)
                _KartuKapasitas(
                  h: h,
                  puncak: puncakTerisi(homestayId: h.id, dari: hariIni(), pemakaian: pemakaian),
                  inspeksi: terakhir[h.id],
                  tertunda: tertunda.containsKey(h.id),
                  onTap: () => _ubah(h),
                ),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Tidak ada homestay yang cocok.', textAlign: TextAlign.center),
                ),
            ]),
    );
  }

  Future<void> _ubah(Homestay h) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _LembarKapasitas(homestayId: h.id),
      );
}

class _KartuKapasitas extends StatelessWidget {
  const _KartuKapasitas({
    required this.h,
    required this.puncak,
    required this.inspeksi,
    required this.tertunda,
    required this.onTap,
  });

  final Homestay h;
  final int puncak;
  final Inspeksi? inspeksi;
  final bool tertunda;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lebih = puncak > h.kapasitasMaks;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(h.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                Text('${h.kode} · ${h.desa}, ${h.kecamatan}', style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 8),
                Text('Kapasitas ${h.kapasitasMaks} tamu · ${h.jumlahKamar} kamar',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Warna.primary)),
                const SizedBox(height: 4),
                Text(
                  puncak == 0 ? 'Belum ada reservasi mendatang' : 'Terisi tertinggi mendatang: $puncak tamu',
                  style: TextStyle(color: lebih ? Warna.merah : Colors.black87, fontWeight: lebih ? FontWeight.bold : null),
                ),
                if (inspeksi != null) ...[
                  const SizedBox(height: 6),
                  Row(children: [
                    Text('Inspeksi ${tglPendek(dariIso(inspeksi!.tanggal))}  '),
                    ChipStatus(inspeksi!.hasil, label: labelHasilInspeksi[inspeksi!.hasil]),
                  ]),
                ],
              ]),
            ),
            tertunda
                ? const Icon(Icons.cloud_upload_rounded, color: Warna.kuning, semanticLabel: 'Belum terkirim')
                : const Icon(Icons.edit_rounded, color: Warna.primary),
          ]),
        ),
      ),
    );
  }
}

class _LembarKapasitas extends ConsumerStatefulWidget {
  const _LembarKapasitas({required this.homestayId});
  final String homestayId;

  @override
  ConsumerState<_LembarKapasitas> createState() => _LembarKapasitasState();
}

class _LembarKapasitasState extends ConsumerState<_LembarKapasitas> {
  int? _kapasitas;
  int? _kamar;
  bool _menyimpan = false;
  String? _galat;

  Future<void> _simpan(Homestay h, String peran) async {
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    try {
      final berubah = await ref
          .read(homestayRepoProvider)
          .aturKapasitas(h, kapasitas: _kapasitas!, kamar: _kamar!, peran: peran);
      tampilkanPesan(berubah
          ? 'Kapasitas ${h.nama} menjadi $_kapasitas tamu (tersimpan, dikirim saat ada sinyal)'
          : 'Tidak ada perubahan');
      if (mounted) Navigator.pop(context);
    } on GalatValidasi catch (e) {
      setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = ref.watch(homestayMapProvider)[widget.homestayId];
    final peran = ref.watch(profilSayaProvider).value?.peran;
    if (h == null || peran == null) return const SizedBox(height: 200);
    _kapasitas ??= h.kapasitasMaks;
    _kamar ??= h.jumlahKamar;
    final puncak = puncakTerisi(
        homestayId: h.id, dari: hariIni(), pemakaian: ref.watch(pemakaianProvider).value ?? const []);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(h.nama, style: Theme.of(context).textTheme.titleLarge),
          Text('${h.kode} · sekarang ${h.kapasitasMaks} tamu, ${h.jumlahKamar} kamar',
              style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 16),
          Penghitung(
            label: 'Kapasitas maksimum (tamu)',
            ikon: Icons.groups_rounded,
            nilai: _kapasitas!,
            min: 1,
            max: 100,
            onUbah: (v) => setState(() => _kapasitas = v),
          ),
          const SizedBox(height: 12),
          Penghitung(
            label: 'Jumlah kamar',
            ikon: Icons.bed_rounded,
            nilai: _kamar!,
            min: 1,
            max: 50,
            onUbah: (v) => setState(() => _kamar = v),
          ),
          if (puncak > _kapasitas!) ...[
            const SizedBox(height: 12),
            KotakPesan(
              'Sudah ada reservasi mendatang dengan $puncak tamu pada malam yang sama — melebihi '
              'kapasitas baru. Reservasi itu TIDAK dibatalkan otomatis; koordinasikan dengan pengelola.',
              warna: Warna.kuning,
              ikon: Icons.warning_amber_rounded,
            ),
          ],
          if (_galat != null) ...[
            const SizedBox(height: 12),
            KotakPesan(_galat!, warna: Warna.merah, ikon: Icons.error_rounded),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _menyimpan ? null : () => _simpan(h, peran),
            icon: const Icon(Icons.save_rounded),
            label: const Text('Simpan Kapasitas'),
          ),
        ]),
      ),
    );
  }
}
