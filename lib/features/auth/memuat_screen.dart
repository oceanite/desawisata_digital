// UC-15 | WBS 3.3.1 — sesi ada tetapi profil lokal belum tersedia
// (mis. data lokal terhapus) atau akun dinonaktifkan admin.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import 'auth_service.dart';

class MemuatScreen extends ConsumerStatefulWidget {
  const MemuatScreen({super.key});

  @override
  ConsumerState<MemuatScreen> createState() => _MemuatScreenState();
}

class _MemuatScreenState extends ConsumerState<MemuatScreen> {
  String? _galat;
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _coba());
  }

  Future<void> _coba() async {
    final profil = ref.read(profilSayaProvider).value;
    if (profil != null && !profil.aktif) {
      setState(() => _galat = 'Akun Anda dinonaktifkan oleh admin koperasi.');
      return;
    }
    // Sambil menunggu stream profil lokal, coba ambil dari server.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted || ref.read(profilSayaProvider).value != null) return;
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      await ref.read(authServiceProvider).muatProfil();
    } on GalatMasuk catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _galat == null
          ? const Center(child: CircularProgressIndicator())
          : KosongInfo(
              ikon: Icons.person_off_rounded,
              teks: _galat!,
              aksi: Column(children: [
                FilledButton.icon(
                  onPressed: _memuat ? null : _coba,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => ref.read(authServiceProvider).keluar(),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Keluar'),
                ),
              ]),
            ),
    );
  }
}
