// WBS 3.3.1 — routing per peran (go_router).
//   belum login            → /login
//   login, profil belum ada → /memuat
//   akun nonaktif          → /memuat (pesan + keluar)
//   rute fitur di luar hak peran → kembali ke beranda
// Hak akses sesungguhnya tetap ditegakkan RLS di server.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/audit/audit_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/memuat_screen.dart';
import '../features/common/segera_hadir_screen.dart';
import '../features/home/beranda_screen.dart';
import '../features/homestay/homestay_form_screen.dart';
import '../features/homestay/homestay_list_screen.dart';
import '../features/inspeksi/inspeksi_detail_screen.dart';
import '../features/inspeksi/inspeksi_form_screen.dart';
import '../features/inspeksi/inspeksi_list_screen.dart';
import '../features/kapasitas/kapasitas_screen.dart';
import '../features/komisi/laporan_komisi_screen.dart';
import '../features/pembayaran/approval_screen.dart';
import '../features/pembayaran/pencairan_screen.dart';
import '../features/pembayaran/status_bayar_screen.dart';
import '../features/pengguna/pengguna_form_screen.dart';
import '../features/pengguna/pengguna_list_screen.dart';
import '../features/qr/hasil_verifikasi_screen.dart';
import '../features/qr/pindai_screen.dart';
import '../features/reservasi/reservasi_detail_screen.dart';
import '../features/reservasi/reservasi_form_screen.dart';
import '../features/reservasi/reservasi_list_screen.dart';
import '../features/sync/sinkron_screen.dart';
import '../features/tarif/kelola_tarif_screen.dart';
import '../features/tarif/rincian_tarif_screen.dart';
import '../providers.dart';
import 'fitur.dart';

/// Halaman yang sudah diimplementasikan, per path fitur. Fitur lain
/// memakai SegeraHadirScreen sampai tahapnya dikerjakan.
final Map<String, Widget Function(GoRouterState)> halamanFitur = {
  '/sinkron': (_) => const SinkronScreen(),
  '/reservasi/baru': (_) => const ReservasiFormScreen(), // UC-02 / UC-13
  '/reservasi': (_) => const ReservasiListScreen(), // UC-03
  '/homestay': (_) => const HomestayListScreen(), // UC-01
  '/homestay/baru': (_) => const HomestayFormScreen(), // UC-01
  '/pengguna': (_) => const PenggunaListScreen(), // UC-15
  '/pindai': (_) => const PindaiScreen(), // UC-12
  '/kapasitas': (_) => const KapasitasScreen(), // UC-10
  '/inspeksi': (_) => const InspeksiListScreen(), // UC-11
  '/tarif': (_) => const RincianTarifScreen(), // UC-06
  '/tarif/kelola': (_) => const KelolaTarifScreen(), // UC-05
  '/komisi': (_) => const LaporanKomisiScreen(), // UC-14
  '/pencairan': (_) => const PencairanScreen(), // UC-07
  '/approval': (_) => const ApprovalScreen(), // UC-08
  '/status-bayar': (_) => const StatusBayarScreen(), // UC-09
  '/dashboard': (_) => const DashboardScreen(), // UC-16
  '/audit': (_) => const AuditScreen(), // NFR WBS 3.3.8
};

final routerProvider = Provider<GoRouter>((ref) {
  final segarkan = ValueNotifier<int>(0);
  ref.listen(sesiProvider, (_, _) => segarkan.value++);
  ref.listen(profilSayaProvider, (_, _) => segarkan.value++);
  ref.onDispose(segarkan.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: segarkan,
    redirect: (context, state) {
      final lokasi = state.matchedLocation;
      final sesi = ref.read(sesiProvider);
      if (sesi.isLoading && !sesi.hasValue) return null;
      if (sesi.value == null) return lokasi == '/login' ? null : '/login';

      final profil = ref.read(profilSayaProvider).value;
      if (profil == null || !profil.aktif) return lokasi == '/memuat' ? null : '/memuat';
      if (lokasi == '/login' || lokasi == '/memuat') return '/';

      final fitur = fiturPemilik(lokasi);
      if (fitur != null && !fitur.peran.contains(profil.peran)) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const BerandaScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/memuat', builder: (_, _) => const MemuatScreen()),
      for (final f in daftarFitur)
        GoRoute(
          path: f.path,
          builder: (_, st) => halamanFitur[f.path]?.call(st) ?? SegeraHadirScreen(fitur: f),
        ),
      // rute detail (setelah rute statis seperti /reservasi/baru)
      GoRoute(path: '/pengguna/baru', builder: (_, _) => const PenggunaFormScreen()),
      GoRoute(
        path: '/inspeksi/baru',
        builder: (_, st) => InspeksiFormScreen(homestayId: st.uri.queryParameters['homestay']),
      ),
      GoRoute(path: '/inspeksi/:id', builder: (_, st) => InspeksiDetailScreen(id: st.pathParameters['id']!)),
      GoRoute(
        path: '/pindai/hasil',
        builder: (_, st) => HasilVerifikasiScreen(token: st.uri.queryParameters['t'] ?? ''),
      ),
      GoRoute(
        path: '/reservasi/:id',
        builder: (_, st) => ReservasiDetailScreen(
            id: st.pathParameters['id']!, baru: st.uri.queryParameters['baru'] == '1'),
      ),
      GoRoute(path: '/homestay/:id', builder: (_, st) => HomestayFormScreen(id: st.pathParameters['id'])),
      GoRoute(path: '/pengguna/:id', builder: (_, st) => PenggunaFormScreen(id: st.pathParameters['id'])),
    ],
  );
});
