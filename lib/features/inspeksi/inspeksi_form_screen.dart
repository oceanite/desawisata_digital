// UC-11 | WBS 3.3.4 — catat inspeksi homestay (+ foto), offline penuh.
// Bisa dibuka dari daftar inspeksi atau langsung dari hasil pindai QR
// (UC-12) dengan ?homestay=<id>. Jumlah tamu diisi awal dari reservasi
// terdaftar malam itu; bila tamu ditemukan > kapasitas, hasil otomatis
// disarankan "Tidak sesuai" (petugas tetap bisa mengubahnya).
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/format.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/inspeksi_repo.dart';
import '../../data/repo/reservasi_repo.dart' show GalatValidasi;
import '../../domain/inspeksi.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import 'ambil_foto.dart';

class InspeksiFormScreen extends ConsumerStatefulWidget {
  const InspeksiFormScreen({super.key, this.homestayId});
  final String? homestayId;

  @override
  ConsumerState<InspeksiFormScreen> createState() => _InspeksiFormScreenState();
}

class _InspeksiFormScreenState extends ConsumerState<InspeksiFormScreen> {
  final _catatan = TextEditingController();
  String? _homestayId;
  DateTime _tanggal = hariIni();
  int? _tamu; // null = belum diisi → ikut reservasi terdaftar
  String? _hasil;
  bool _hasilManual = false;
  Uint8List? _foto;
  bool _memotret = false;
  bool _menyimpan = false;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _homestayId = widget.homestayId;
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  void _aturTamu(int v, Homestay hs) => setState(() {
        _tamu = v;
        if (!_hasilManual) {
          // saran otomatis hanya untuk pelanggaran; "Sesuai" dipilih sadar
          _hasil = saranHasil(tamuDitemukan: v, kapasitasMaks: hs.kapasitasMaks) == 'tidak_sesuai'
              ? 'tidak_sesuai'
              : null;
        }
      });

  Future<void> _pilihTanggal() async {
    final r = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: hariIni().subtract(const Duration(days: 365)),
      lastDate: hariIni(),
      helpText: 'Tanggal inspeksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (r != null) setState(() => _tanggal = r);
  }

  Future<void> _ambilFoto(ImageSource sumber) async {
    setState(() {
      _memotret = true;
      _galat = null;
    });
    try {
      final f = await ref.read(pengambilFotoProvider)(sumber);
      if (f != null && mounted) setState(() => _foto = f);
    } on GalatFoto catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _memotret = false);
    }
  }

  Future<void> _simpan(Profil saya, Homestay hs, int tamu) async {
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    try {
      final ins = await ref.read(inspeksiRepoProvider).catat(
            saya: saya,
            homestay: hs,
            tanggal: _tanggal,
            hasil: _hasil,
            tamu: tamu,
            catatan: _catatan.text,
            foto: _foto,
          );
      tampilkanPesan('Inspeksi tersimpan di perangkat');
      if (mounted) context.pushReplacement('/inspeksi/${ins.id}');
    } on GalatValidasi catch (e) {
      setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final daftarHs = ref.watch(homestaysProvider).value ?? const <Homestay>[];
    final pemakaian = ref.watch(pemakaianProvider).value ?? const [];
    if (saya == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final hs = daftarHs.where((h) => h.id == _homestayId).firstOrNull;
    final terdaftar =
        hs == null ? 0 : terdaftarPada(homestayId: hs.id, tanggal: _tanggal, pemakaian: pemakaian);
    final tamu = _tamu ?? terdaftar;
    final lebih = hs != null && tamu > hs.kapasitasMaks;
    // saran awal (sebelum petugas mengubah apa pun)
    final hasil = _hasil ?? (!_hasilManual && lebih ? 'tidak_sesuai' : null);

    return HalamanDasar(
      judul: 'Catat Inspeksi',
      body: daftarHs.isEmpty
          ? const KosongInfo(
              ikon: Icons.cottage_outlined,
              teks: 'Belum ada homestay di perangkat.\nSinkronkan data saat ada sinyal.')
          : ListView(padding: const EdgeInsets.all(16), children: [
              DropdownButtonFormField<String>(
                initialValue: hs?.id,
                isExpanded: true,
                itemHeight: 64,
                decoration: const InputDecoration(labelText: 'Homestay', prefixIcon: Icon(Icons.cottage_rounded)),
                items: [
                  for (final h in daftarHs)
                    DropdownMenuItem(
                      value: h.id,
                      child: Text('${h.nama}\n${h.kode} · ${h.kecamatan}', maxLines: 2),
                    ),
                ],
                onChanged: (v) => setState(() {
                  _homestayId = v;
                  _tamu = null;
                  if (!_hasilManual) _hasil = null;
                }),
              ),
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.event_rounded, color: Warna.primary, size: 30),
                  title: const Text('Tanggal inspeksi'),
                  subtitle: Text(tglPanjang(_tanggal), style: const TextStyle(fontSize: 17)),
                  trailing: const Icon(Icons.edit_calendar_rounded),
                  onTap: _pilihTanggal,
                ),
              ),
              if (hs != null) ...[
                const SizedBox(height: 12),
                KotakPesan(
                  'Kapasitas maksimum ${hs.kapasitasMaks} tamu · ${hs.jumlahKamar} kamar.\n'
                  'Terdaftar di reservasi malam itu: $terdaftar tamu.',
                  ikon: Icons.groups_rounded,
                ),
                const SizedBox(height: 12),
                Penghitung(
                  label: 'Tamu ditemukan di lokasi',
                  ikon: Icons.person_search_rounded,
                  nilai: tamu,
                  min: 0,
                  max: 200,
                  onUbah: (v) => _aturTamu(v, hs),
                ),
                if (lebih) ...[
                  const SizedBox(height: 8),
                  KotakPesan(
                    'Melebihi kapasitas (${hs.kapasitasMaks}). Hasil disarankan: Tidak sesuai.',
                    warna: Warna.merah,
                    ikon: Icons.warning_rounded,
                  ),
                ],
                const JudulBagian('Hasil inspeksi'),
                Row(children: [
                  Expanded(
                    child: _TombolHasil(
                      label: 'Sesuai',
                      ikon: Icons.check_circle_rounded,
                      warna: Warna.hijau,
                      dipilih: hasil == 'sesuai',
                      onTap: () => setState(() {
                        _hasil = 'sesuai';
                        _hasilManual = true;
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TombolHasil(
                      label: 'Tidak sesuai',
                      ikon: Icons.cancel_rounded,
                      warna: Warna.merah,
                      dipilih: hasil == 'tidak_sesuai',
                      onTap: () => setState(() {
                        _hasil = 'tidak_sesuai';
                        _hasilManual = true;
                      }),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextField(
                  controller: _catatan,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: hasil == 'tidak_sesuai' ? 'Catatan pelanggaran (wajib)' : 'Catatan (opsional)',
                    prefixIcon: const Icon(Icons.notes_rounded),
                    alignLabelWithHint: true,
                  ),
                ),
                const JudulBagian('Foto bukti (opsional)'),
                if (_foto != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(_foto!, height: 220, fit: BoxFit.cover, gaplessPlayback: true),
                  ),
                  Row(children: [
                    Expanded(
                      child: Text('Ukuran ${(_foto!.lengthInBytes / 1024).ceil()} KB (maks. 200 KB)',
                          style: const TextStyle(color: Colors.black54)),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _foto = null),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Hapus foto'),
                    ),
                  ]),
                ],
                if (_memotret)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _ambilFoto(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: Text(_foto == null ? 'Kamera' : 'Ulangi'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _ambilFoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_rounded),
                        label: const Text('Galeri'),
                      ),
                    ),
                  ]),
              ],
              if (_galat != null) ...[
                const SizedBox(height: 12),
                KotakPesan(_galat!, warna: Warna.merah, ikon: Icons.error_rounded),
              ],
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: hs == null || _menyimpan || _memotret
                    ? null
                    : () {
                        _hasil ??= hasil; // saran otomatis ikut tersimpan
                        _simpan(saya, hs, tamu);
                      },
                icon: const Icon(Icons.save_rounded),
                label: const Text('Simpan Inspeksi'),
              ),
            ]),
    );
  }
}

class _TombolHasil extends StatelessWidget {
  const _TombolHasil({
    required this.label,
    required this.ikon,
    required this.warna,
    required this.dipilih,
    required this.onTap,
  });

  final String label;
  final IconData ikon;
  final Color warna;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: dipilih,
      button: true,
      child: Material(
        color: dipilih ? warna : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: warna, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(children: [
              Icon(ikon, size: 40, color: dipilih ? Colors.white : warna),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: dipilih ? Colors.white : warna)),
            ]),
          ),
        ),
      ),
    );
  }
}
