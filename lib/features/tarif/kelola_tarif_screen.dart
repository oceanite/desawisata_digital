// UC-05 | WBS 3.3.5 — admin mengelola komisi & batas approval, musim
// (faktor harga), dan tarif dasar homestay. Offline penuh; perubahan
// berlaku untuk reservasi BARU (nilai reservasi lama dibekukan server).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/reservasi_repo.dart' show GalatValidasi;
import '../../data/repo/tarif_repo.dart';
import '../../domain/tarif.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import 'rincian_tarif_screen.dart' show angkaFaktor, angkaPersen;

double? bacaAngka(String s) => double.tryParse(s.trim().replaceAll('.', '').replaceAll(',', '.'));
double? bacaDesimal(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

const _catatanBerlaku = 'Perubahan berlaku untuk reservasi BARU. Nilai reservasi yang sudah tercatat tidak berubah.';

class KelolaTarifScreen extends StatelessWidget {
  const KelolaTarifScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: HalamanDasar(
        judul: 'Kelola Tarif & Musim',
        body: Column(children: [
          const Material(
            color: Colors.white,
            child: TabBar(
              labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              tabs: [
                Tab(icon: Icon(Icons.percent_rounded), text: 'Komisi'),
                Tab(icon: Icon(Icons.celebration_rounded), text: 'Musim'),
                Tab(icon: Icon(Icons.payments_rounded), text: 'Tarif Dasar'),
              ],
            ),
          ),
          const Expanded(child: TabBarView(children: [_TabKomisi(), _TabMusim(), _TabTarifDasar()])),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Komisi
class _TabKomisi extends ConsumerStatefulWidget {
  const _TabKomisi();
  @override
  ConsumerState<_TabKomisi> createState() => _TabKomisiState();
}

class _TabKomisiState extends ConsumerState<_TabKomisi> {
  final _persen = TextEditingController();
  int? _batasHari;
  bool _terisi = false;
  String? _galat;

  @override
  void dispose() {
    _persen.dispose();
    super.dispose();
  }

  Future<void> _simpan(Profil saya) async {
    setState(() => _galat = null);
    try {
      await ref
          .read(tarifRepoProvider)
          .simpanPengaturan(saya, persenKomisi: bacaDesimal(_persen.text), batasHari: _batasHari!);
      tampilkanPesan('Pengaturan komisi disimpan');
    } on GalatValidasi catch (e) {
      setState(() => _galat = e.pesan);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final p = ref.watch(pengaturanProvider);
    if (saya == null || p.isLoading) return const Center(child: CircularProgressIndicator());
    if (!_terisi) {
      _persen.text = angkaPersen(persenKomisi(p.value));
      _batasHari = p.value?.batasHariApproval ?? 2;
      _terisi = true;
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      TextField(
        controller: _persen,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          labelText: 'Komisi agen (% dari total)',
          prefixIcon: Icon(Icons.percent_rounded),
          helperText: 'Hanya untuk reservasi yang dicatat agen. 0–100.',
        ),
      ),
      const SizedBox(height: 16),
      Penghitung(
        label: 'Batas hari approval pencairan',
        ikon: Icons.timer_rounded,
        nilai: _batasHari!,
        min: 1,
        max: 30,
        onUbah: (v) => setState(() => _batasHari = v),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 6, 4, 0),
        child: Text('Pengajuan lebih lama dari batas ini ditandai merah di antrean keuangan (UC-08).',
            style: TextStyle(color: Colors.black54)),
      ),
      const SizedBox(height: 16),
      const KotakPesan(_catatanBerlaku, warna: Warna.kuning, ikon: Icons.info_outline_rounded),
      if (_galat != null) ...[
        const SizedBox(height: 12),
        KotakPesan(_galat!, warna: Warna.merah, ikon: Icons.error_rounded),
      ],
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: () => _simpan(saya),
        icon: const Icon(Icons.save_rounded),
        label: const Text('Simpan Pengaturan'),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- Musim
class _TabMusim extends ConsumerWidget {
  const _TabMusim();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final musim = ref.watch(musimProvider).value ?? const <Musim>[];
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    final hari = hariIni();

    Future<void> buka([Musim? m]) => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => _LembarMusim(lama: m),
        );

    return ListView(padding: const EdgeInsets.fromLTRB(12, 16, 12, 24), children: [
      FilledButton.icon(
        onPressed: buka,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Musim'),
      ),
      const SizedBox(height: 8),
      if (musim.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('Belum ada musim. Semua tanggal memakai faktor × 1,0.', textAlign: TextAlign.center),
        ),
      for (final m in musim)
        Opacity(
          opacity: dariIso(m.tanggalSelesai).isBefore(hari) ? 0.55 : 1,
          child: Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: Warna.kuning,
                child: Text('×${angkaFaktor(m.faktor)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black)),
              ),
              title: Text(m.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              subtitle: Text('${tglPendek(dariIso(m.tanggalMulai))} – ${tglPendek(dariIso(m.tanggalSelesai))}'
                  '${dariIso(m.tanggalSelesai).isBefore(hari) ? ' · sudah lewat' : ''}'),
              trailing: tertunda.containsKey(m.id)
                  ? const Icon(Icons.cloud_upload_rounded, color: Warna.kuning, semanticLabel: 'Belum terkirim')
                  : const Icon(Icons.edit_rounded),
              onTap: () => buka(m),
            ),
          ),
        ),
    ]);
  }
}

class _LembarMusim extends ConsumerStatefulWidget {
  const _LembarMusim({this.lama});
  final Musim? lama;
  @override
  ConsumerState<_LembarMusim> createState() => _LembarMusimState();
}

class _LembarMusimState extends ConsumerState<_LembarMusim> {
  late final _nama = TextEditingController(text: widget.lama?.nama ?? '');
  late final _faktor = TextEditingController(text: widget.lama == null ? '1,3' : angkaFaktor(widget.lama!.faktor));
  late DateTimeRange? _rentang = widget.lama == null
      ? null
      : DateTimeRange(start: dariIso(widget.lama!.tanggalMulai), end: dariIso(widget.lama!.tanggalSelesai));
  String? _galat;

  @override
  void dispose() {
    _nama.dispose();
    _faktor.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final awal = hariIni();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(awal.year - 2),
      lastDate: DateTime(awal.year + 3, 12, 31),
      initialDateRange: _rentang,
      helpText: 'Rentang tanggal musim',
      saveText: 'Pilih',
      confirmText: 'Pilih',
      cancelText: 'Batal',
      fieldStartLabelText: 'Mulai',
      fieldEndLabelText: 'Selesai',
    );
    if (r != null) setState(() => _rentang = r);
  }

  Future<void> _simpan(Profil saya) async {
    setState(() => _galat = null);
    try {
      await ref.read(tarifRepoProvider).simpanMusim(
            saya,
            lama: widget.lama,
            nama: _nama.text,
            mulai: _rentang?.start,
            selesai: _rentang?.end,
            faktor: bacaDesimal(_faktor.text),
          );
      tampilkanPesan('Musim disimpan');
      if (mounted) Navigator.pop(context);
    } on GalatValidasi catch (e) {
      setState(() => _galat = e.pesan);
    }
  }

  Future<void> _hapus(Profil saya) async {
    final ok = await konfirmasi(context,
        judul: 'Hapus musim?',
        isi: 'Musim "${widget.lama!.nama}" dihapus. Reservasi yang sudah tercatat tidak berubah.',
        ya: 'Hapus',
        bahaya: true);
    if (!ok) return;
    await ref.read(tarifRepoProvider).hapusMusim(saya, widget.lama!);
    tampilkanPesan('Musim dihapus');
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final lain = (ref.watch(musimProvider).value ?? const <Musim>[])
        .where((m) => m.id != widget.lama?.id)
        .map((m) => (
              nama: m.nama,
              mulai: dariIso(m.tanggalMulai),
              selesai: dariIso(m.tanggalSelesai),
              faktor: m.faktor,
            ));
    final irisan = _rentang == null ? const <PeriodeMusim>[] : musimBeririsan(_rentang!.start, _rentang!.end, lain);
    if (saya == null) return const SizedBox(height: 200);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.lama == null ? 'Musim baru' : 'Ubah musim', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _nama,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nama musim', prefixIcon: Icon(Icons.label_rounded)),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pilihTanggal,
            icon: const Icon(Icons.date_range_rounded),
            label: Text(_rentang == null
                ? 'Pilih rentang tanggal'
                : '${tglPendek(_rentang!.start)} – ${tglPendek(_rentang!.end)}'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _faktor,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Faktor harga',
              prefixIcon: Icon(Icons.close_rounded),
              helperText: 'Contoh: 1,3 = tarif naik 30%. Antara 0,5 dan 3.',
            ),
          ),
          if (irisan.isNotEmpty) ...[
            const SizedBox(height: 12),
            KotakPesan(
              'Beririsan dengan: ${irisan.map((m) => '${m.nama} (×${angkaFaktor(m.faktor)})').join(', ')}. '
              'Pada tanggal yang sama dipakai faktor tertinggi.',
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
            onPressed: () => _simpan(saya),
            icon: const Icon(Icons.save_rounded),
            label: const Text('Simpan Musim'),
          ),
          if (widget.lama != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Warna.merah),
              onPressed: () => _hapus(saya),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Hapus musim'),
            ),
          ],
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Tarif dasar
class _TabTarifDasar extends ConsumerWidget {
  const _TabTarifDasar();

  Future<void> _ubah(BuildContext context, WidgetRef ref, Profil saya, Homestay h) async {
    final c = TextEditingController(text: h.tarifDasar.toStringAsFixed(0));
    String? galat;
    await showDialog<void>(
      context: context,
      builder: (dc) => StatefulBuilder(
        builder: (dc, setState) => AlertDialog(
          title: Text(h.nama),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: c,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Tarif dasar per malam (Rp)',
                prefixIcon: const Icon(Icons.payments_rounded),
                errorText: galat,
              ),
            ),
            const SizedBox(height: 8),
            const Text(_catatanBerlaku, style: TextStyle(color: Colors.black54, fontSize: 14)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dc), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                try {
                  final berubah = await ref.read(tarifRepoProvider).ubahTarifDasar(saya, h, bacaAngka(c.text));
                  if (berubah) tampilkanPesan('Tarif ${h.nama} menjadi ${rupiah(bacaAngka(c.text)!)}');
                  if (dc.mounted) Navigator.pop(dc);
                } on GalatValidasi catch (e) {
                  setState(() => galat = e.pesan);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    // controller tidak di-dispose di sini: dialog masih beranimasi keluar
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saya = ref.watch(profilSayaProvider).value;
    final list = ref.watch(homestaysProvider).value ?? const <Homestay>[];
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    if (saya == null) return const Center(child: CircularProgressIndicator());
    return ListView(padding: const EdgeInsets.fromLTRB(12, 16, 12, 24), children: [
      for (final h in list)
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            title: Text(h.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            subtitle: Text('${h.kode} · ${h.kecamatan}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(rupiah(h.tarifDasar), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(width: 8),
              tertunda.containsKey(h.id)
                  ? const Icon(Icons.cloud_upload_rounded, color: Warna.kuning, semanticLabel: 'Belum terkirim')
                  : const Icon(Icons.edit_rounded),
            ]),
            onTap: () => _ubah(context, ref, saya, h),
          ),
        ),
    ]);
  }
}
