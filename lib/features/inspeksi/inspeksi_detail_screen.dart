// UC-11 | WBS 3.3.4 — detail inspeksi + foto bukti. Foto dibaca dari
// perangkat bila ada (offline); selain itu dari bucket privat "inspeksi"
// lewat URL bertanda tangan berumur pendek (butuh sinyal).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/db/database.dart';
import '../../data/foto_lokal.dart';
import '../../data/repo/data_providers.dart';
import '../../domain/inspeksi.dart';
import '../../providers.dart';
import '../../widgets/halaman_dasar.dart';
import '../../widgets/komponen.dart';

final _urlFotoProvider = FutureProvider.autoDispose.family<String, String>((ref, path) {
  return ref.watch(supabaseProvider).storage.from('inspeksi').createSignedUrl(path, 600);
});

class InspeksiDetailScreen extends ConsumerWidget {
  const InspeksiDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ins = ref.watch(inspeksiByIdProvider(id));
    final hs = ref.watch(homestayMapProvider);
    final profil = ref.watch(profilMapProvider);
    final tertunda = (ref.watch(idTertundaProvider).value ?? const {})[id];

    return HalamanDasar(
      judul: 'Detail Inspeksi',
      body: ins.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => KosongInfo(ikon: Icons.error_outline_rounded, teks: '$e'),
        data: (i) {
          if (i == null) {
            return const KosongInfo(ikon: Icons.search_off_rounded, teks: 'Inspeksi tidak ditemukan.');
          }
          final h = hs[i.homestayId];
          final sesuai = i.hasil == 'sesuai';
          final warna = warnaStatus(i.hasil);
          return ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              color: warna,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Column(children: [
                  Icon(sesuai ? Icons.check_circle_rounded : Icons.cancel_rounded, size: 72, color: Colors.white),
                  Text((labelHasilInspeksi[i.hasil] ?? i.hasil).toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
            if (tertunda != null)
              KotakPesan(
                tertunda == 'gagal'
                    ? 'Gagal dikirim ke server. Lihat menu Status Sinkronisasi.'
                    : 'Tersimpan di perangkat; dikirim otomatis saat ada sinyal.',
                warna: tertunda == 'gagal' ? Warna.merah : Warna.kuning,
                ikon: tertunda == 'gagal' ? Icons.error_rounded : Icons.cloud_upload_rounded,
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  BarisInfo('Homestay', h?.nama ?? '-', ikon: Icons.cottage_rounded, tebal: true),
                  if (h != null) BarisInfo('Lokasi', '${h.desa}, ${h.kecamatan}', ikon: Icons.place_rounded),
                  BarisInfo('Tanggal', tglPanjang(dariIso(i.tanggal)), ikon: Icons.event_rounded),
                  BarisInfo('Petugas', profil[i.petugasId]?.nama ?? '-', ikon: Icons.badge_rounded),
                  BarisInfo(
                    'Tamu ditemukan',
                    '${i.jumlahTamuSaatInspeksi ?? '-'}${h != null ? ' (kapasitas ${h.kapasitasMaks})' : ''}',
                    ikon: Icons.groups_rounded,
                  ),
                  if (i.catatan != null) BarisInfo('Catatan', i.catatan!, ikon: Icons.notes_rounded),
                ]),
              ),
            ),
            if (i.fotoPath != null) ...[
              const JudulBagian('Foto bukti'),
              _FotoInspeksi(inspeksi: i),
            ],
          ]);
        },
      ),
    );
  }
}

class _FotoInspeksi extends ConsumerWidget {
  const _FotoInspeksi({required this.inspeksi});
  final Inspeksi inspeksi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget bingkai(Widget w) => ClipRRect(borderRadius: BorderRadius.circular(12), child: w);
    const kosong = KosongInfo(
      ikon: Icons.cloud_off_rounded,
      teks: 'Foto tersimpan di server. Buka lagi saat ada sinyal untuk melihatnya.',
    );

    final dir = ref.watch(direktoriFotoProvider).value;
    final lokal = dir == null ? null : berkasFoto(dir, inspeksi.id);
    if (lokal != null && lokal.existsSync()) {
      return bingkai(Image.file(lokal, fit: BoxFit.cover));
    }
    return ref.watch(_urlFotoProvider(inspeksi.fotoPath!)).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => kosong,
          data: (url) => bingkai(Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => kosong,
          )),
        );
  }
}
