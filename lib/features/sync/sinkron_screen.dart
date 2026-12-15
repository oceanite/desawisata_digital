// UC-04 | WBS 3.3.2 — detail sinkronisasi: data menunggu & ditolak server.
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/sync/sync_controller.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';

final _outboxProvider = StreamProvider<List<OutboxItem>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.outboxTbl)..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();
});

const _namaTabel = {
  'reservasi': 'Reservasi',
  'pembayaran': 'Pembayaran',
  'homestays': 'Homestay',
  'inspeksi': 'Inspeksi',
  'profiles': 'Pengguna',
  'pendamping_assignment': 'Penugasan',
  'musim': 'Musim',
  'pengaturan': 'Pengaturan',
};

const _namaOperasi = {'insert': 'Data baru', 'update': 'Perubahan', 'upload': 'Unggah foto'};

class SinkronScreen extends ConsumerWidget {
  const SinkronScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncProvider);
    final items = ref.watch(_outboxProvider).value ?? const <OutboxItem>[];
    final ctl = ref.read(syncProvider.notifier);

    return HalamanDasar(
      judul: 'Status Sinkronisasi',
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(status.online ? 'Perangkat online' : 'Perangkat offline',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text('Menunggu: ${status.menunggu}   ·   Gagal: ${status.gagal}'),
              if (status.terakhir != null) Text('Sinkron terakhir: ${waktu(status.terakhir!)}'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: status.berjalan ? null : () => ctl.sinkronkan(manual: true),
                icon: const Icon(Icons.sync_rounded),
                label: const Text('Sinkronkan sekarang'),
              ),
              if (status.gagal > 0) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: status.berjalan ? null : ctl.ulangiGagal,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Coba lagi yang gagal'),
                ),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const KosongInfo(ikon: Icons.cloud_done_rounded, teks: 'Semua data sudah terkirim.')
        else
          for (final it in items)
            Card(
              child: ListTile(
                leading: Icon(
                  it.status == 'gagal' ? Icons.error_rounded : Icons.schedule_rounded,
                  color: it.status == 'gagal' ? Warna.merah : Warna.kuning,
                  size: 32,
                ),
                title: Text('${_namaOperasi[it.operasi] ?? it.operasi} · '
                    '${_namaTabel[it.tabel] ?? it.tabel}'),
                subtitle: Text([
                  'Dibuat ${waktu(it.createdAt)}',
                  if (it.pesanError != null) it.pesanError!,
                ].join('\n')),
                isThreeLine: it.pesanError != null,
                trailing: it.status == 'gagal'
                    ? IconButton(
                        tooltip: 'Buang (data sudah diganti versi server)',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => ctl.buang(it.id),
                      )
                    : null,
              ),
            ),
      ]),
    );
  }
}
