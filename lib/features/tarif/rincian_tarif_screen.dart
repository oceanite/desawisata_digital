// UC-06 | WBS 3.3.5 — rincian tarif transparan untuk semua peran:
// simulasi harga (homestay + tanggal + lewat agen atau tidak) dengan rumus
// BR-03 yang sama dengan server, daftar musim & faktornya, persen komisi
// agen, dan tarif dasar tiap homestay. Bekerja offline dari data lokal.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../domain/tarif.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import '../reservasi/rincian_tarif_card.dart';

String angkaFaktor(double f) => f.toStringAsFixed(f.truncateToDouble() == f ? 1 : 2).replaceAll('.', ',');
String angkaPersen(double p) =>
    (p.truncateToDouble() == p ? p.toStringAsFixed(0) : p.toStringAsFixed(2)).replaceAll('.', ',');

class RincianTarifScreen extends ConsumerStatefulWidget {
  const RincianTarifScreen({super.key});

  @override
  ConsumerState<RincianTarifScreen> createState() => _RincianTarifScreenState();
}

class _RincianTarifScreenState extends ConsumerState<RincianTarifScreen> {
  String? _homestayId;
  DateTimeRange? _tanggal;
  bool? _lewatAgen;

  Future<void> _pilihTanggal() async {
    final awal = hariIni();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(awal.year - 1),
      lastDate: DateTime(awal.year + 2, 12, 31),
      initialDateRange: _tanggal,
      helpText: 'Pilih tanggal menginap',
      saveText: 'Pilih',
      confirmText: 'Pilih',
      cancelText: 'Batal',
      fieldStartLabelText: 'Check-in',
      fieldEndLabelText: 'Check-out',
    );
    if (r != null) setState(() => _tanggal = r);
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final semuaHs = ref.watch(homestaysProvider).value ?? const <Homestay>[];
    final musim = ref.watch(musimProvider).value ?? const <Musim>[];
    final persen = persenKomisi(ref.watch(pengaturanProvider).value);
    if (saya == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final daftarHs =
        saya.peran == 'pengelola' ? semuaHs.where((h) => h.pengelolaId == saya.id).toList() : semuaHs;
    if (_homestayId == null && daftarHs.isNotEmpty) _homestayId = daftarHs.first.id;
    final hs = daftarHs.where((h) => h.id == _homestayId).firstOrNull;
    final lewatAgen = _lewatAgen ?? saya.peran == 'agen';
    final hariIniTgl = hariIni();
    final musimAktif = musim.where((m) => !dariIso(m.tanggalSelesai).isBefore(hariIniTgl)).toList();

    RincianTarif? tarif;
    if (hs != null && _tanggal != null && _tanggal!.duration.inDays >= 1) {
      tarif = hitungTarif(
        tarifDasar: hs.tarifDasar,
        checkin: _tanggal!.start,
        checkout: _tanggal!.end,
        musim: ref.watch(periodeMusimProvider),
        persenKomisi: persen,
        adaAgen: lewatAgen,
      );
    }

    return HalamanDasar(
      judul: 'Rincian Tarif',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        KotakPesan(
          'Total = tarif dasar × jumlah malam × faktor musim.\n'
          'Lewat agen: komisi ${angkaPersen(persen)}% dari total; sisanya bagian pengelola.',
          ikon: Icons.calculate_rounded,
        ),
        const JudulBagian('Hitung tarif'),
        if (daftarHs.isEmpty)
          const Text('Belum ada homestay di perangkat. Sinkronkan data saat ada sinyal.')
        else ...[
          DropdownButtonFormField<String>(
            initialValue: _homestayId,
            isExpanded: true,
            itemHeight: 64,
            decoration: const InputDecoration(labelText: 'Homestay', prefixIcon: Icon(Icons.cottage_rounded)),
            items: [
              for (final h in daftarHs)
                DropdownMenuItem(
                  value: h.id,
                  child: Text('${h.nama}\n${rupiah(h.tarifDasar)}/malam · ${h.kecamatan}', maxLines: 2),
                ),
            ],
            onChanged: (v) => setState(() => _homestayId = v),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pilihTanggal,
            icon: const Icon(Icons.date_range_rounded),
            label: Text(_tanggal == null
                ? 'Pilih tanggal menginap'
                : '${tglPendek(_tanggal!.start)} – ${tglPendek(_tanggal!.end)} (${_tanggal!.duration.inDays} malam)'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dipesan lewat agen'),
            subtitle: Text('Komisi agen ${angkaPersen(persen)}%'),
            value: lewatAgen,
            onChanged: (v) => setState(() => _lewatAgen = v),
          ),
          if (tarif != null)
            RincianTarifCard(
              tarif: tarif,
              catatan: 'Perkiraan dari data di perangkat. Nilai resmi dihitung server saat reservasi tersinkron.',
            ),
        ],
        const JudulBagian('Musim & faktor harga'),
        Card(
          child: Column(children: [
            const ListTile(
              leading: Icon(Icons.wb_sunny_outlined, color: Warna.primary),
              title: Text('Hari biasa'),
              trailing: Text('× 1,0', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            for (final m in musimAktif)
              ListTile(
                leading: const Icon(Icons.celebration_rounded, color: Warna.kuning),
                title: Text(m.nama),
                subtitle: Text('${tglPendek(dariIso(m.tanggalMulai))} – ${tglPendek(dariIso(m.tanggalSelesai))}'),
                trailing: Text('× ${angkaFaktor(m.faktor)}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
          ]),
        ),
        if (musim.length > musimAktif.length)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text('${musim.length - musimAktif.length} musim yang sudah lewat tidak ditampilkan.',
                style: const TextStyle(color: Colors.black54)),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text('Bila beberapa musim beririsan, faktor tertinggi yang dipakai.',
              style: TextStyle(color: Colors.black54)),
        ),
        const JudulBagian('Tarif dasar per malam'),
        Card(
          child: Column(children: [
            for (final h in daftarHs)
              ListTile(
                dense: true,
                title: Text(h.nama, style: const TextStyle(fontSize: 16)),
                subtitle: Text('${h.kode} · ${h.kecamatan}'),
                trailing: Text(rupiah(h.tarifDasar), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
          ]),
        ),
      ]),
    );
  }
}
