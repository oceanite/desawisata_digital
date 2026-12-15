// WBS 3.3.1 — beranda berbeda per peran: ubin besar berikon, tugas inti
// di posisi pertama (catat reservasi = 1 ketukan dari beranda).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/fitur.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/sync/sync_controller.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../auth/auth_service.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  Future<void> _keluar(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authServiceProvider);
    final tertunda = await auth.jumlahBelumTerkirim();
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        content: Text(tertunda > 0
            ? 'PERHATIAN: masih ada $tertunda data yang BELUM terkirim ke server. '
                'Jika keluar sekarang, data itu akan hilang. Sinkronkan dulu saat ada sinyal.'
            : 'Data di perangkat ini akan dihapus. Data Anda tetap aman di server.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: tertunda > 0 ? Warna.merah : null),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true) await auth.keluar();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(profilSayaProvider).value;
    if (profil == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final menu = (menuPeran[profil.peran] ?? const [])
        .map(fiturDariPath)
        .whereType<Fitur>()
        .toList();
    final terakhir = ref.watch(syncProvider.select((s) => s.terakhir));

    return HalamanDasar(
      judul: 'Beranda',
      aksi: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.account_circle_rounded),
          onSelected: (v) {
            if (v == 'sinkron') context.push('/sinkron');
            if (v == 'keluar') _keluar(context, ref);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'sinkron', child: Text('Status sinkronisasi')),
            PopupMenuItem(value: 'keluar', child: Text('Keluar')),
          ],
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider.notifier).sinkronkan(manual: true),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Warna.primary,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Halo, ${profil.nama}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(
                        [Peran.label[profil.peran] ?? profil.peran, ?profil.kecamatan].join(' · '),
                        style: const TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                      if (terakhir != null)
                        Text('Sinkron terakhir: ${waktu(terakhir)}',
                            style: const TextStyle(color: Colors.white60, fontSize: 13)),
                    ]),
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: menu.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (_, i) => _UbinMenu(fitur: menu[i], utama: i == 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _UbinMenu extends StatelessWidget {
  const _UbinMenu({required this.fitur, required this.utama});
  final Fitur fitur;
  final bool utama;

  @override
  Widget build(BuildContext context) {
    final fg = utama ? Colors.white : Warna.gelap;
    return Material(
      color: utama ? Warna.secondary : Colors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push(fitur.path),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(fitur.ikon, size: 44, color: utama ? Colors.white : Warna.primary),
              const Spacer(),
              Text(fitur.judul,
                  maxLines: 2,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: fg)),
              if (fitur.keterangan != null)
                Text(fitur.keterangan!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: fg.withValues(alpha: 0.75))),
            ],
          ),
        ),
      ),
    );
  }
}
