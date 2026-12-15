// UC-01 | WBS 3.3.1 — daftar homestay (dibatasi RLS per peran).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';

class HomestayListScreen extends ConsumerWidget {
  const HomestayListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saya = ref.watch(profilSayaProvider).value;
    final list = ref.watch(homestaysProvider).value ?? const <Homestay>[];
    final profil = ref.watch(profilMapProvider);
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    final bolehDaftar = saya?.peran == 'admin' || saya?.peran == 'pendamping';

    return HalamanDasar(
      judul: 'Homestay',
      fab: bolehDaftar
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/homestay/baru'),
              icon: const Icon(Icons.add_home_rounded),
              label: const Text('Registrasi', style: TextStyle(fontSize: 17)),
            )
          : null,
      body: list.isEmpty
          ? const KosongInfo(ikon: Icons.cottage_outlined, teks: 'Belum ada homestay.')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final h = list[i];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: const CircleAvatar(
                      radius: 26,
                      backgroundColor: Warna.primary,
                      child: Icon(Icons.cottage_rounded, color: Colors.white),
                    ),
                    title: Text(h.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                    subtitle: Text(
                      '${h.kode} · ${h.desa}, ${h.kecamatan}\n'
                      'Kapasitas ${h.kapasitasMaks} tamu · ${h.jumlahKamar} kamar · ${rupiah(h.tarifDasar)}/malam'
                      '${profil[h.pengelolaId] != null && saya?.peran != 'pengelola' ? '\nPengelola: ${profil[h.pengelolaId]!.nama}' : ''}',
                      style: const TextStyle(fontSize: 15),
                    ),
                    isThreeLine: true,
                    trailing: tertunda.containsKey(h.id)
                        ? const Icon(Icons.cloud_upload_rounded, color: Warna.kuning)
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/homestay/${h.id}'),
                  ),
                );
              },
            ),
    );
  }
}
