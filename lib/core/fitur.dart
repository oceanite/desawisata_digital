// WBS 3.3.1 — registri fitur: satu sumber kebenaran untuk menu beranda,
// rute, hak akses per peran, dan traceability UC → layar → WBS.
// Fitur yang halamannya belum dipasang di router (halamanFitur) tampil
// sebagai "segera hadir" dan diisi pada tahap pengerjaan yang tercantum.
import 'package:flutter/material.dart';

class Peran {
  static const pengelola = 'pengelola';
  static const pendamping = 'pendamping';
  static const agen = 'agen';
  static const keuangan = 'keuangan';
  static const petugasMutu = 'petugas_mutu';
  static const admin = 'admin';

  /// CR-01 | WBS 3.3.9 — wisatawan hanya memakai portal web, tidak bisa
  /// masuk ke aplikasi staf ini.
  static const wisatawan = 'wisatawan';

  static const label = {
    pengelola: 'Pengelola Homestay',
    pendamping: 'Pendamping',
    agen: 'Agen Wisata',
    keuangan: 'Keuangan',
    petugasMutu: 'Petugas Mutu',
    admin: 'Admin Koperasi',
    wisatawan: 'Wisatawan',
  };
}

class Fitur {
  const Fitur({
    required this.path,
    required this.judul,
    required this.uc,
    required this.wbs,
    required this.ikon,
    required this.peran,
    required this.tahap,
    this.keterangan,
  });

  final String path;
  final String judul;
  final String uc;
  final String wbs;
  final IconData ikon;
  final Set<String> peran;
  final int tahap;
  final String? keterangan;
}

const _semuaPeran = {
  Peran.pengelola, Peran.pendamping, Peran.agen,
  Peran.keuangan, Peran.petugasMutu, Peran.admin,
};

/// Semua fitur aplikasi (halamannya dipasang di lib/core/router.dart).
const daftarFitur = <Fitur>[
  Fitur(path: '/reservasi/baru', judul: 'Catat Reservasi', uc: 'UC-02 / UC-13', wbs: '3.3.2',
      ikon: Icons.add_home_work_rounded, tahap: 3,
      peran: {Peran.pengelola, Peran.pendamping, Peran.agen, Peran.admin},
      keterangan: 'Pesan kamar untuk tamu'),
  Fitur(path: '/reservasi', judul: 'Reservasi & Check-in', uc: 'UC-03', wbs: '3.3.2',
      ikon: Icons.event_available_rounded, tahap: 3,
      peran: {Peran.pengelola, Peran.pendamping, Peran.agen, Peran.admin},
      keterangan: 'Check-in, check-out, tamu datang'),
  Fitur(path: '/homestay', judul: 'Homestay', uc: 'UC-01', wbs: '3.3.1',
      ikon: Icons.cottage_rounded, tahap: 3,
      peran: {Peran.pengelola, Peran.pendamping, Peran.admin, Peran.petugasMutu},
      keterangan: 'Data & registrasi homestay'),
  Fitur(path: '/homestay/baru', judul: 'Registrasi Homestay', uc: 'UC-01', wbs: '3.3.1',
      ikon: Icons.add_home_rounded, tahap: 3, peran: {Peran.pendamping, Peran.admin},
      keterangan: 'Daftarkan homestay baru'),
  Fitur(path: '/pengguna', judul: 'Pengguna & Penugasan', uc: 'UC-15', wbs: '3.3.1',
      ikon: Icons.manage_accounts_rounded, tahap: 3, peran: {Peran.admin},
      keterangan: 'Akun & pendamping'),
  Fitur(path: '/pindai', judul: 'Pindai QR', uc: 'UC-12', wbs: '3.3.3',
      ikon: Icons.qr_code_scanner_rounded, tahap: 4, peran: {Peran.petugasMutu, Peran.admin},
      keterangan: 'Verifikasi reservasi tamu'),
  Fitur(path: '/kapasitas', judul: 'Atur Kapasitas', uc: 'UC-10', wbs: '3.3.4',
      ikon: Icons.groups_rounded, tahap: 5, peran: {Peran.petugasMutu, Peran.admin},
      keterangan: 'Kapasitas maksimum homestay'),
  Fitur(path: '/inspeksi', judul: 'Catat Inspeksi', uc: 'UC-11', wbs: '3.3.4',
      ikon: Icons.fact_check_rounded, tahap: 5, peran: {Peran.petugasMutu, Peran.admin},
      keterangan: 'Hasil inspeksi + foto'),
  Fitur(path: '/tarif', judul: 'Rincian Tarif', uc: 'UC-06', wbs: '3.3.5',
      ikon: Icons.receipt_long_rounded, tahap: 6, peran: _semuaPeran,
      keterangan: 'Tarif, musim, komisi'),
  Fitur(path: '/tarif/kelola', judul: 'Kelola Tarif & Musim', uc: 'UC-05', wbs: '3.3.5',
      ikon: Icons.tune_rounded, tahap: 6, peran: {Peran.admin},
      keterangan: 'Tarif dasar, musim, komisi'),
  Fitur(path: '/komisi', judul: 'Laporan Komisi', uc: 'UC-14', wbs: '3.3.5',
      ikon: Icons.payments_rounded, tahap: 6, peran: {Peran.agen, Peran.admin},
      keterangan: 'Komisi per reservasi'),
  Fitur(path: '/pencairan', judul: 'Ajukan Pencairan', uc: 'UC-07', wbs: '3.3.6',
      ikon: Icons.request_quote_rounded, tahap: 7,
      peran: {Peran.pengelola, Peran.pendamping, Peran.admin},
      keterangan: 'Minta pembayaran setelah check-out'),
  Fitur(path: '/approval', judul: 'Antrean Approval', uc: 'UC-08', wbs: '3.3.6',
      ikon: Icons.approval_rounded, tahap: 7, peran: {Peran.keuangan, Peran.admin},
      keterangan: 'Setujui / tolak / tandai dibayar'),
  Fitur(path: '/status-bayar', judul: 'Status Pembayaran', uc: 'UC-09', wbs: '3.3.6',
      ikon: Icons.account_balance_wallet_rounded, tahap: 7,
      peran: {Peran.pengelola, Peran.pendamping, Peran.keuangan, Peran.admin},
      keterangan: 'Pantau pencairan'),
  Fitur(path: '/dashboard', judul: 'Dashboard', uc: 'UC-16', wbs: '3.3.7',
      ikon: Icons.insights_rounded, tahap: 8, peran: {Peran.admin},
      keterangan: 'Indikator per kecamatan & bulan'),
  Fitur(path: '/audit', judul: 'Audit Log & Ekspor', uc: 'NFR', wbs: '3.3.8',
      ikon: Icons.history_edu_rounded, tahap: 8, peran: {Peran.admin},
      keterangan: 'Jejak perubahan, ekspor CSV'),
  Fitur(path: '/sinkron', judul: 'Status Sinkronisasi', uc: 'UC-04', wbs: '3.3.2',
      ikon: Icons.sync_rounded, tahap: 2, peran: _semuaPeran,
      keterangan: 'Data menunggu / gagal'),
];

/// Urutan menu beranda per peran (tugas inti di posisi pertama).
const menuPeran = <String, List<String>>{
  Peran.pengelola: ['/reservasi/baru', '/reservasi', '/pencairan', '/status-bayar', '/homestay', '/tarif'],
  Peran.pendamping: ['/reservasi/baru', '/reservasi', '/homestay', '/pencairan', '/status-bayar', '/tarif'],
  Peran.agen: ['/reservasi/baru', '/reservasi', '/komisi', '/tarif'],
  Peran.keuangan: ['/approval', '/status-bayar', '/tarif'],
  Peran.petugasMutu: ['/pindai', '/inspeksi', '/kapasitas', '/homestay', '/tarif'],
  Peran.admin: ['/dashboard', '/reservasi', '/homestay', '/pengguna', '/tarif/kelola', '/approval',
                '/audit', '/reservasi/baru', '/inspeksi', '/komisi'],
};

Fitur? fiturDariPath(String path) {
  for (final f in daftarFitur) {
    if (f.path == path) return f;
  }
  return null;
}

/// Fitur pemilik sebuah lokasi (cocok persis, atau awalan terpanjang:
/// `/reservasi/{id}` → `/reservasi`). Dipakai penjaga rute per peran.
Fitur? fiturPemilik(String lokasi) {
  Fitur? hasil;
  for (final f in daftarFitur) {
    if (lokasi == f.path || lokasi.startsWith('${f.path}/')) {
      if (hasil == null || f.path.length > hasil.path.length) hasil = f;
    }
  }
  return hasil;
}
