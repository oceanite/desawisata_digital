// UC-03 | WBS 3.3.2 — daftar reservasi dengan filter cepat & pencarian.
// Isi sudah dibatasi RLS: pengelola = homestay-nya, pendamping = dampingan,
// agen = reservasi miliknya, admin = semua.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/repo/data_providers.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

enum _Filter { tugasHariIni, aktif, akanDatang, menginap, perluTinjau, selesai, batal, semua }

const _labelFilter = {
  _Filter.tugasHariIni: 'Tugas hari ini',
  _Filter.aktif: 'Aktif',
  _Filter.akanDatang: 'Akan datang',
  _Filter.menginap: 'Menginap',
  _Filter.perluTinjau: 'Perlu tinjau',
  _Filter.selesai: 'Selesai',
  _Filter.batal: 'Batal',
  _Filter.semua: 'Semua',
};

class ReservasiListScreen extends ConsumerStatefulWidget {
  const ReservasiListScreen({super.key});

  @override
  ConsumerState<ReservasiListScreen> createState() => _ReservasiListScreenState();
}

class _ReservasiListScreenState extends ConsumerState<ReservasiListScreen> {
  _Filter _filter = _Filter.aktif;
  String _cari = '';

  bool _cocok(Reservasi r) {
    final hari = tglIso(hariIni());
    final lolosFilter = switch (_filter) {
      _Filter.tugasHariIni => (r.status == 'dipesan' && r.tglCheckin.compareTo(hari) <= 0) ||
          (r.status == 'check_in' && r.tglCheckout.compareTo(hari) <= 0),
      _Filter.aktif => const {'dipesan', 'check_in', 'perlu_tinjau'}.contains(r.status),
      _Filter.akanDatang => r.status == 'dipesan',
      _Filter.menginap => r.status == 'check_in',
      _Filter.perluTinjau => r.status == 'perlu_tinjau',
      _Filter.selesai => r.status == 'check_out',
      _Filter.batal => r.status == 'dibatalkan',
      _Filter.semua => true,
    };
    if (!lolosFilter) return false;
    if (_cari.isEmpty) return true;
    final q = _cari.toLowerCase();
    return r.kode.toLowerCase().contains(q) || r.namaPemesan.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final saya = ref.watch(profilSayaProvider).value;
    final semua = ref.watch(reservasiProvider).value ?? const <Reservasi>[];
    final hsMap = ref.watch(homestayMapProvider);
    final tertunda = ref.watch(idTertundaProvider).value ?? const {};
    final list = semua.where(_cocok).toList();
    // aktif: urut tanggal terdekat dulu
    if (_filter != _Filter.semua && _filter != _Filter.selesai && _filter != _Filter.batal) {
      list.sort((a, b) => a.tglCheckin.compareTo(b.tglCheckin));
    }
    final bolehCatat = const {'pengelola', 'pendamping', 'agen', 'admin'}.contains(saya?.peran);

    return HalamanDasar(
      judul: 'Reservasi',
      fab: bolehCatat
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/reservasi/baru'),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Catat', style: TextStyle(fontSize: 17)),
            )
          : null,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Cari kode atau nama pemesan',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (v) => setState(() => _cari = v.trim()),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final f in _Filter.values)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(_labelFilter[f]!, style: const TextStyle(fontSize: 15)),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const KosongInfo(ikon: Icons.event_busy_rounded, teks: 'Tidak ada reservasi.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final r = list[i];
                    final hs = hsMap[r.homestayId];
                    final st = tertunda[r.id];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        onTap: () => context.push('/reservasi/${r.id}'),
                        title: Row(children: [
                          Expanded(
                            child: Text(r.namaPemesan,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                          ),
                          if (st != null)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Icon(
                                st == 'gagal' ? Icons.error_rounded : Icons.cloud_upload_rounded,
                                size: 20,
                                color: st == 'gagal' ? Warna.merah : Warna.kuning,
                              ),
                            ),
                          ChipStatus(r.status),
                        ]),
                        subtitle: Text(
                          '${hs?.nama ?? '-'}\n'
                          '${tglPendek(DateTime.parse(r.tglCheckin))} → ${tglPendek(DateTime.parse(r.tglCheckout))}'
                          ' · ${r.jumlahTamuDipesan} tamu\n${r.kode}',
                          style: const TextStyle(fontSize: 15),
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
