// UC-15 | WBS 3.3.1 — daftar pengguna (admin).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/fitur.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../widgets/halaman_dasar.dart';

class PenggunaListScreen extends ConsumerStatefulWidget {
  const PenggunaListScreen({super.key});

  @override
  ConsumerState<PenggunaListScreen> createState() => _PenggunaListScreenState();
}

class _PenggunaListScreenState extends ConsumerState<PenggunaListScreen> {
  String? _peran;

  @override
  Widget build(BuildContext context) {
    final semua = ref.watch(profilesProvider).value ?? const <Profil>[];
    final list = semua.where((p) => _peran == null || p.peran == _peran).toList();

    return HalamanDasar(
      judul: 'Pengguna',
      fab: FloatingActionButton.extended(
        onPressed: () => context.push('/pengguna/baru'),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Tambah', style: TextStyle(fontSize: 17)),
      ),
      body: Column(children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final p in <String?>[null, ...Peran.label.keys])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(p == null ? 'Semua' : Peran.label[p]!),
                    selected: _peran == p,
                    onSelected: (_) => setState(() => _peran = p),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: p.aktif ? Warna.primary : Colors.grey,
                    child: Text(p.nama.characters.first.toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(p.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text([
                    Peran.label[p.peran] ?? p.peran,
                    ?p.kecamatan,
                    if (!p.aktif) 'NONAKTIF',
                  ].join(' · ')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/pengguna/${p.id}'),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
