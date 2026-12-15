// UC-01 | WBS 3.3.1 — registrasi homestay (admin / pendamping) dan
// ubah data umum. Kapasitas (UC-10, petugas mutu) dan tarif (UC-05, admin)
// hanya bisa diisi saat registrasi atau oleh admin.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/homestay_repo.dart';
import '../../data/repo/reservasi_repo.dart' show GalatValidasi;
import '../../domain/kode.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

class HomestayFormScreen extends ConsumerStatefulWidget {
  /// [id] null = registrasi baru.
  const HomestayFormScreen({super.key, this.id});
  final String? id;

  @override
  ConsumerState<HomestayFormScreen> createState() => _HomestayFormScreenState();
}

class _HomestayFormScreenState extends ConsumerState<HomestayFormScreen> {
  final _nama = TextEditingController();
  final _desa = TextEditingController();
  final _kecamatan = TextEditingController();
  final _tarif = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();
  String _provinsi = 'Bali';
  String? _pengelolaId;
  int _kamar = 2;
  int _kapasitas = 4;
  bool _terisi = false;
  bool _menyimpan = false;
  String? _galat;

  @override
  void dispose() {
    for (final c in [_nama, _desa, _kecamatan, _tarif, _lat, _lng]) {
      c.dispose();
    }
    super.dispose();
  }

  void _isiDari(Homestay h) {
    _nama.text = h.nama;
    _desa.text = h.desa;
    _kecamatan.text = h.kecamatan;
    _tarif.text = h.tarifDasar.toStringAsFixed(0);
    _lat.text = h.lat?.toString() ?? '';
    _lng.text = h.lng?.toString() ?? '';
    _provinsi = h.provinsi;
    _pengelolaId = h.pengelolaId;
    _kamar = h.jumlahKamar;
    _kapasitas = h.kapasitasMaks;
  }

  Future<void> _simpan(Profil saya, Homestay? lama) async {
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    final DataHomestay d = (
      nama: _nama.text,
      pengelolaId: _pengelolaId ?? '',
      desa: _desa.text,
      kecamatan: _kecamatan.text,
      provinsi: _provinsi,
      lat: double.tryParse(_lat.text.replaceAll(',', '.')),
      lng: double.tryParse(_lng.text.replaceAll(',', '.')),
      jumlahKamar: _kamar,
      kapasitasMaks: _kapasitas,
      tarifDasar: double.tryParse(_tarif.text) ?? 0,
    );
    try {
      final repo = ref.read(homestayRepoProvider);
      if (lama == null) {
        if (_pengelolaId == null) throw GalatValidasi('Pilih pengelola homestay.');
        final h = await repo.daftarkan(d);
        tampilkanPesan('Homestay ${h.kode} terdaftar');
      } else {
        await repo.ubah(lama, d, saya.peran);
        tampilkanPesan('Perubahan disimpan');
      }
      if (mounted) context.pop();
    } on GalatValidasi catch (e) {
      setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final hsMap = ref.watch(homestayMapProvider);
    final profiles = ref.watch(profilesProvider).value ?? const <Profil>[];
    final penugasan = ref.watch(penugasanProvider).value ?? const <Penugasan>[];
    if (saya == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final lama = widget.id == null ? null : hsMap[widget.id];
    if (widget.id != null && lama == null) {
      return const HalamanDasar(
          judul: 'Homestay', body: KosongInfo(ikon: Icons.search_off_rounded, teks: 'Homestay tidak ditemukan.'));
    }
    if (!_terisi && lama != null) {
      _isiDari(lama);
      _terisi = true;
    }

    final baru = lama == null;
    final admin = saya.peran == 'admin';
    final bolehUbahUmum = admin ||
        (saya.peran == 'pendamping') ||
        (saya.peran == 'pengelola' && lama?.pengelolaId == saya.id);
    final bolehUbahKhusus = baru || admin; // kapasitas, kamar, tarif, pengelola

    // pengelola yang boleh dipilih
    final idDampingan = penugasan.where((p) => p.pendampingId == saya.id).map((p) => p.pengelolaId).toSet();
    final pilihanPengelola = profiles
        .where((p) => p.peran == 'pengelola' && p.aktif && (admin || idDampingan.contains(p.id)))
        .toList();

    return HalamanDasar(
      judul: baru ? 'Registrasi Homestay' : (lama.kode),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (!bolehUbahUmum)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: KotakPesan('Hanya-baca. Kapasitas diatur lewat menu Atur Kapasitas (UC-10).'),
          ),
        DropdownButtonFormField<String>(
          initialValue: _pengelolaId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Pengelola', prefixIcon: Icon(Icons.person_rounded)),
          items: [
            for (final p in pilihanPengelola)
              DropdownMenuItem(value: p.id, child: Text('${p.nama}${p.kecamatan != null ? ' · ${p.kecamatan}' : ''}')),
            if (_pengelolaId != null && !pilihanPengelola.any((p) => p.id == _pengelolaId))
              DropdownMenuItem(
                  value: _pengelolaId,
                  child: Text(profiles.where((p) => p.id == _pengelolaId).firstOrNull?.nama ?? 'Pengelola')),
          ],
          onChanged: bolehUbahKhusus
              ? (v) => setState(() {
                    _pengelolaId = v;
                    final p = profiles.where((x) => x.id == v).firstOrNull;
                    if (_kecamatan.text.isEmpty && p?.kecamatan != null) _kecamatan.text = p!.kecamatan!;
                  })
              : null,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _nama,
          enabled: bolehUbahUmum,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama homestay', prefixIcon: Icon(Icons.cottage_rounded)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _desa,
          enabled: bolehUbahUmum,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Desa', prefixIcon: Icon(Icons.holiday_village_rounded)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _kecamatan,
          enabled: bolehUbahUmum,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Kecamatan', prefixIcon: Icon(Icons.map_rounded)),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _provinsi,
          decoration: const InputDecoration(labelText: 'Provinsi', prefixIcon: Icon(Icons.public_rounded)),
          items: [
            for (final p in {...singkatanProvinsi.keys, _provinsi}) DropdownMenuItem(value: p, child: Text(p)),
          ],
          onChanged: bolehUbahUmum ? (v) => setState(() => _provinsi = v!) : null,
        ),
        const JudulBagian('Kamar, kapasitas & tarif'),
        if (!bolehUbahKhusus)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: KotakPesan('Kapasitas diubah petugas mutu (UC-10); tarif diubah admin (UC-05).'),
          ),
        IgnorePointer(
          ignoring: !bolehUbahKhusus,
          child: Opacity(
            opacity: bolehUbahKhusus ? 1 : 0.6,
            child: Column(children: [
              Penghitung(
                  label: 'Jumlah kamar', ikon: Icons.bed_rounded, nilai: _kamar, min: 1, max: 50,
                  onUbah: (v) => setState(() => _kamar = v)),
              const SizedBox(height: 12),
              Penghitung(
                  label: 'Kapasitas maksimum (tamu)', ikon: Icons.groups_rounded, nilai: _kapasitas, min: 1, max: 100,
                  onUbah: (v) => setState(() => _kapasitas = v)),
              const SizedBox(height: 12),
              TextField(
                controller: _tarif,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Tarif dasar per malam (Rp)', prefixIcon: Icon(Icons.payments_rounded)),
              ),
            ]),
          ),
        ),
        const JudulBagian('Lokasi (opsional)'),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _lat,
              enabled: bolehUbahUmum,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Lintang', hintText: '-8.46'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _lng,
              enabled: bolehUbahUmum,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Bujur', hintText: '115.24'),
            ),
          ),
        ]),
        if (_galat != null) ...[
          const SizedBox(height: 12),
          KotakPesan(_galat!, warna: Warna.merah, ikon: Icons.error_rounded),
        ],
        const SizedBox(height: 20),
        if (bolehUbahUmum)
          FilledButton.icon(
            onPressed: _menyimpan ? null : () => _simpan(saya, lama),
            icon: const Icon(Icons.save_rounded),
            label: Text(baru ? 'Daftarkan Homestay' : 'Simpan Perubahan'),
          ),
      ]),
    );
  }
}
