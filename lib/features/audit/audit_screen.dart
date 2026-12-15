// NFR | WBS 3.3.8 (BR-06) — jejak audit dan ekspor CSV, khusus admin.
// Tab "Audit Log": dibaca langsung dari server (audit_log hanya ada di
// server, append-only; RLS hanya mengizinkan admin) → butuh koneksi.
// Tab "Ekspor CSV": per tabel dari data lokal di HP ini (bisa offline).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../data/repo/laporan_repo.dart';
import '../../domain/audit.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';
import '../dashboard/dashboard_screen.dart' show pesanGalatServer;
import 'hasil_ekspor.dart';

const labelTabelAudit = {
  'reservasi': 'Reservasi',
  'pembayaran': 'Pembayaran',
  'homestays': 'Homestay',
  'musim': 'Musim',
  'pengaturan': 'Pengaturan',
};

class AuditScreen extends StatelessWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 2,
        child: HalamanDasar(
          judul: 'Audit Log & Ekspor',
          body: const Column(children: [
            TabBar(tabs: [
              Tab(icon: Icon(Icons.history_edu_rounded), text: 'Audit Log'),
              Tab(icon: Icon(Icons.table_view_rounded), text: 'Ekspor CSV'),
            ]),
            Expanded(child: TabBarView(children: [_TabAudit(), _TabEkspor()])),
          ]),
        ),
      );
}

// ------------------------------------------------------------------ audit

class _TabAudit extends ConsumerStatefulWidget {
  const _TabAudit();
  @override
  ConsumerState<_TabAudit> createState() => _TabAuditState();
}

class _TabAuditState extends ConsumerState<_TabAudit> {
  String? _tabel;
  String _cari = '';
  final _entri = <EntriAudit>[];
  int _halaman = 0;
  bool _habis = false;
  bool _memuat = false;
  Object? _galat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat(ulang: true));
  }

  /// Kode reservasi / homestay yang diketik → id rekam (dicari di data lokal).
  String? _recordId() {
    final c = _cari.trim();
    if (c.isEmpty) return null;
    final kode = c.toUpperCase();
    for (final r in ref.read(reservasiProvider).value ?? const <Reservasi>[]) {
      if (r.kode.toUpperCase() == kode) return r.id;
    }
    for (final h in ref.read(homestaysProvider).value ?? const <Homestay>[]) {
      if (h.kode.toUpperCase() == kode) return h.id;
    }
    return c; // dianggap id
  }

  Future<void> _muat({bool ulang = false}) async {
    final saya = ref.read(profilSayaProvider).value;
    if (saya == null || _memuat) return;
    setState(() {
      _memuat = true;
      _galat = null;
      if (ulang) {
        _entri.clear();
        _halaman = 0;
        _habis = false;
      }
    });
    try {
      final rows = await ref
          .read(laporanRepoProvider)
          .audit(saya, tabel: _tabel, recordId: _recordId(), halaman: _halaman);
      if (!mounted) return;
      setState(() {
        _entri.addAll(rows);
        _halaman++;
        _habis = rows.length < ukuranHalamanAudit;
      });
    } catch (e) {
      if (mounted) setState(() => _galat = e);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profil = ref.watch(profilMapProvider);
    final rsv = ref.watch(reservasiMapProvider);
    final hs = ref.watch(homestayMapProvider);
    return RefreshIndicator(
      onRefresh: () => _muat(ulang: true),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(spacing: 8, runSpacing: 4, children: [
          ChoiceChip(
            label: const Text('Semua'),
            selected: _tabel == null,
            onSelected: (_) {
              setState(() => _tabel = null);
              _muat(ulang: true);
            },
          ),
          for (final t in tabelTeraudit)
            ChoiceChip(
              label: Text(labelTabelAudit[t] ?? t),
              selected: _tabel == t,
              onSelected: (_) {
                setState(() => _tabel = t);
                _muat(ulang: true);
              },
            ),
        ]),
        const SizedBox(height: 12),
        TextField(
          decoration: const InputDecoration(
            labelText: 'Kode reservasi / homestay (opsional)',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          textInputAction: TextInputAction.search,
          onChanged: (v) => _cari = v,
          onSubmitted: (_) => _muat(ulang: true),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: Text('${_entri.length} entri dimuat · terbaru di atas',
                style: const TextStyle(color: Colors.black54)),
          ),
          TextButton.icon(
            onPressed: _entri.isEmpty
                ? null
                : () => eksporDanTampilkan(context, ref, (repo, saya) => repo.eksporAudit(saya, _entri)),
            icon: const Icon(Icons.download_rounded),
            label: const Text('Ekspor CSV'),
          ),
        ]),
        for (final e in _entri)
          _KartuAudit(
            e: e,
            judul: _judulRekam(e, rsv, hs),
            oleh: e.oleh == null ? 'sistem' : (profil[e.oleh]?.nama ?? 'pengguna ${e.oleh!.substring(0, 8)}…'),
          ),
        if (_galat != null)
          KosongInfo(
            ikon: Icons.cloud_off_rounded,
            teks: pesanGalatServer(_galat!),
            aksi: FilledButton.icon(
              onPressed: () => _muat(ulang: _entri.isEmpty),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          )
        else if (_memuat)
          const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
        else if (_entri.isEmpty)
          const KosongInfo(ikon: Icons.history_edu_rounded, teks: 'Belum ada catatan audit.')
        else if (!_habis)
          OutlinedButton(onPressed: _muat, child: const Text('Muat lebih lama'))
        else
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: Text('Sudah semua', style: TextStyle(color: Colors.black54))),
          ),
      ]),
    );
  }
}

String _judulRekam(EntriAudit e, Map<String, Reservasi> rsv, Map<String, Homestay> hs) {
  final n = e.baru ?? e.lama ?? const {};
  final label = labelTabelAudit[e.tabel] ?? e.tabel;
  final nama = switch (e.tabel) {
    'reservasi' => n['kode'],
    'homestays' => n['nama'] ?? n['kode'],
    'musim' => n['nama'],
    'pembayaran' => rsv[n['reservasi_id']]?.kode,
    _ => null,
  } ?? (e.tabel == 'homestays' ? hs[e.recordId]?.nama : null);
  return nama == null ? label : '$label $nama';
}

class _KartuAudit extends StatelessWidget {
  const _KartuAudit({required this.e, required this.judul, required this.oleh});
  final EntriAudit e;
  final String judul;
  final String oleh;

  @override
  Widget build(BuildContext context) {
    final ubah = perubahanAudit(e.lama, e.baru);
    final warna = switch (e.aksi) {
      'INSERT' => Warna.hijau,
      'DELETE' => Warna.merah,
      _ => Warna.primary,
    };
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ExpansionTile(
        leading: Icon(
          switch (e.aksi) {
            'INSERT' => Icons.add_circle_outline_rounded,
            'DELETE' => Icons.delete_outline_rounded,
            _ => Icons.edit_note_rounded,
          },
          color: warna,
        ),
        title: Text('${labelAksiAudit[e.aksi] ?? e.aksi} · $judul',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('$oleh · ${waktu(e.waktu)}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ubah.isEmpty) const Text('Tidak ada kolom yang berubah.'),
          for (final u in ubah)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '${u.kolom}: ', style: const TextStyle(fontWeight: FontWeight.w600)),
                if (e.aksi == 'UPDATE') ...[
                  TextSpan(text: teksNilaiAudit(u.lama), style: const TextStyle(color: Colors.black54)),
                  const TextSpan(text: '  →  '),
                ],
                TextSpan(text: teksNilaiAudit(e.aksi == 'DELETE' ? u.lama : u.baru)),
              ])),
            ),
          const SizedBox(height: 4),
          SelectableText('ID rekam: ${e.recordId ?? '-'}',
              style: const TextStyle(fontSize: 13, color: Colors.black54)),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ ekspor

final jumlahBarisLokalProvider = FutureProvider.autoDispose<Map<String, int>>((ref) async {
  final db = ref.watch(databaseProvider);
  // ikut diperbarui saat data lokal berubah
  ref.watch(reservasiProvider);
  ref.watch(pembayaranProvider);
  return {
    for (final t in db.allTables)
      if (tabelEksporLokal.contains(t.actualTableName))
        t.actualTableName: await db.select(t).get().then((r) => r.length),
  };
});

class _TabEkspor extends ConsumerWidget {
  const _TabEkspor();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jumlah = ref.watch(jumlahBarisLokalProvider).value ?? const <String, int>{};
    final tertunda = ref.watch(idTertundaProvider).value ?? const <String, String>{};
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text(
        'Ekspor data yang ada di HP ini ke berkas CSV (bisa dibuka di Excel / Google Sheets). '
        'Bisa dilakukan tanpa sinyal.',
        style: TextStyle(fontSize: 16),
      ),
      const SizedBox(height: 12),
      if (tertunda.isNotEmpty)
        KotakPesan(
          '${tertunda.length} data belum terkirim ke server. Berkas ekspor tetap memuatnya, '
          'tetapi nilai uangnya bisa berubah setelah dihitung ulang server. Sinkronkan dulu bila bisa.',
          ikon: Icons.sync_problem_rounded,
          warna: Warna.kuning,
        ),
      const SizedBox(height: 8),
      for (final t in tabelEksporLokal)
        Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.table_chart_rounded, color: Warna.primary),
            title: Text(labelTabelEkspor[t] ?? t, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${jumlah[t] ?? 0} baris · $t'),
            trailing: FilledButton.tonalIcon(
              onPressed: (jumlah[t] ?? 0) == 0
                  ? null
                  : () => eksporDanTampilkan(context, ref, (repo, saya) => repo.eksporTabel(saya, t)),
              icon: const Icon(Icons.download_rounded),
              label: const Text('Ekspor'),
            ),
          ),
        ),
      const SizedBox(height: 8),
      const Text(
        'Jejak audit diekspor dari tab Audit Log, hasil dashboard dari layar Dashboard.',
        style: TextStyle(color: Colors.black54),
      ),
    ]);
  }
}
