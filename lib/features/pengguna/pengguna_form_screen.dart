// UC-15 | WBS 3.3.1 — tambah akun baru (butuh internet) atau ubah profil
// & penugasan pendamping (offline lewat outbox).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/fitur.dart';
import '../../core/notifikasi.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/pengguna_repo.dart';
import '../../data/repo/reservasi_repo.dart' show GalatValidasi;
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

class PenggunaFormScreen extends ConsumerStatefulWidget {
  /// [id] null = akun baru.
  const PenggunaFormScreen({super.key, this.id});
  final String? id;

  @override
  ConsumerState<PenggunaFormScreen> createState() => _PenggunaFormScreenState();
}

class _PenggunaFormScreenState extends ConsumerState<PenggunaFormScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _nama = TextEditingController();
  final _hp = TextEditingController();
  final _kecamatan = TextEditingController();
  String _peran = Peran.pengelola;
  bool _aktif = true;
  bool _tampilDirektori = false;
  bool _terisi = false;
  bool _menyimpan = false;
  String? _galat;

  @override
  void dispose() {
    for (final c in [_email, _password, _nama, _hp, _kecamatan]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan(Profil? lama) async {
    setState(() {
      _menyimpan = true;
      _galat = null;
    });
    final repo = ref.read(penggunaRepoProvider);
    try {
      if (lama == null) {
        final p = await repo.buatAkun(
          email: _email.text,
          password: _password.text,
          nama: _nama.text,
          peran: _peran,
          noHp: _hp.text,
          kecamatan: _kecamatan.text,
        );
        tampilkanPesan('Akun ${p.nama} dibuat');
        if (mounted) context.pushReplacement('/pengguna/${p.id}');
      } else {
        await repo.ubahProfil(lama,
            nama: _nama.text,
            noHp: _hp.text,
            peran: _peran,
            kecamatan: _kecamatan.text,
            aktif: _aktif,
            tampilDirektori: _tampilDirektori);
        tampilkanPesan('Perubahan disimpan');
        if (mounted) context.pop();
      }
    } on GalatValidasi catch (e) {
      setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final profiles = ref.watch(profilesProvider).value ?? const <Profil>[];
    final penugasan = ref.watch(penugasanProvider).value ?? const <Penugasan>[];
    final lama = widget.id == null ? null : profiles.where((p) => p.id == widget.id).firstOrNull;
    if (widget.id != null && lama == null) {
      return const HalamanDasar(
          judul: 'Pengguna', body: KosongInfo(ikon: Icons.search_off_rounded, teks: 'Pengguna tidak ditemukan.'));
    }
    if (!_terisi && lama != null) {
      _nama.text = lama.nama;
      _hp.text = lama.noHp ?? '';
      _kecamatan.text = lama.kecamatan ?? '';
      _peran = lama.peran;
      _aktif = lama.aktif;
      _tampilDirektori = lama.tampilDirektori;
      _terisi = true;
    }
    final diriSendiri = lama?.id == saya?.id;

    return HalamanDasar(
      judul: lama == null ? 'Tambah Pengguna' : lama.nama,
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (lama == null) ...[
          const KotakPesan('Membuat akun baru membutuhkan koneksi internet.', ikon: Icons.wifi_rounded),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_rounded)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            decoration: const InputDecoration(
                labelText: 'Password awal (min. 8 karakter)', prefixIcon: Icon(Icons.lock_rounded)),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: _nama,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama', prefixIcon: Icon(Icons.person_rounded)),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _hp,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'No. HP', prefixIcon: Icon(Icons.phone_rounded)),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _peran,
          decoration: const InputDecoration(labelText: 'Peran', prefixIcon: Icon(Icons.badge_rounded)),
          items: [
            for (final e in Peran.label.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
          ],
          onChanged: diriSendiri ? null : (v) => setState(() => _peran = v!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _kecamatan,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Kecamatan (opsional)', prefixIcon: Icon(Icons.map_rounded)),
        ),
        if (lama != null)
          SwitchListTile(
            value: _aktif,
            onChanged: diriSendiri ? null : (v) => setState(() => _aktif = v),
            title: const Text('Akun aktif', style: TextStyle(fontSize: 17)),
            subtitle: const Text('Akun nonaktif tidak bisa melihat data apa pun.'),
          ),
        // CR-01 UC-18 | WBS 3.3.9
        if (lama != null && _peran == 'agen')
          SwitchListTile(
            value: _tampilDirektori,
            onChanged: (v) => setState(() => _tampilDirektori = v),
            title: const Text('Tampil di direktori wisatawan', style: TextStyle(fontSize: 17)),
            subtitle: const Text('Nama & no. HP agen terlihat oleh wisatawan yang login di portal. '
                'Aktifkan hanya dengan persetujuan agen.'),
          ),
        if (_galat != null) ...[
          const SizedBox(height: 12),
          KotakPesan(_galat!, warna: Warna.merah, ikon: Icons.error_rounded),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _menyimpan ? null : () => _simpan(lama),
          icon: const Icon(Icons.save_rounded),
          label: Text(_menyimpan ? 'Menyimpan…' : (lama == null ? 'Buat Akun' : 'Simpan Perubahan')),
        ),

        // ---------------- Penugasan pendamping (UC-13 / UC-15) ----------------
        if (lama != null && lama.peran == Peran.pendamping) ...[
          const JudulBagian('Pengelola dampingan'),
          const Text('Pendamping bisa mencatat data atas nama pengelola yang dicentang.',
              style: TextStyle(color: Colors.black54)),
          for (final p in profiles.where((p) => p.peran == Peran.pengelola))
            Builder(builder: (_) {
              final tugas = penugasan
                  .where((t) => t.pendampingId == lama.id && t.pengelolaId == p.id)
                  .firstOrNull;
              return CheckboxListTile(
                value: tugas != null,
                title: Text(p.nama, style: const TextStyle(fontSize: 17)),
                subtitle: p.kecamatan == null ? null : Text(p.kecamatan!),
                onChanged: (v) async {
                  final repo = ref.read(penggunaRepoProvider);
                  if (v == true) {
                    await repo.tugaskan(lama.id, p.id);
                  } else if (tugas != null) {
                    await repo.cabut(tugas);
                  }
                },
              );
            }),
        ],
      ]),
    );
  }
}
