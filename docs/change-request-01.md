# Change Request 01: Portal Wisatawan

| | |
|---|---|
| **Nomor** | CR-01 |
| **Tanggal** | 16 Desember 2026 |
| **Diajukan oleh** | Pemilik produk (pengguna) |
| **Status** | Disetujui & dikerjakan |
| **Node WBS baru** | 3.3.9 Portal Wisatawan |
| **Use case baru** | UC-17, UC-18, UC-19, UC-20 |

## 1. Latar belakang
Spesifikasi awal menyebut wisatawan **tidak login** dan hanya membuka halaman
verifikasi QR. Pemilik produk menilai aplikasi kurang menarik bagi wisatawan.
Ia meminta akun wisatawan, ulasan terverifikasi, kartu kenangan, dan daftar
agen per kecamatan yang bisa dihubungi.

## 2. Perubahan ruang lingkup
| UC | Nama | Masalah latar belakang yang dijawab |
|---|---|---|
| UC-17 | Akun wisatawan & klaim reservasi lewat QR | Wisatawan punya alasan kembali ke koperasi; data tetap milik organisasi |
| UC-18 | Direktori agen per kecamatan (WhatsApp) | Agen takut kehilangan komisi → agen mendapat saluran calon tamu resmi |
| UC-19 | Ulasan terverifikasi + konfirmasi jumlah rombongan | Selisih catatan 17%: jumlah rombongan dari tamu menjadi data pembanding independen; ulasan pasti asli |
| UC-20 | Kartu kenangan | Promosi dari mulut ke mulut; transparansi belanja wisatawan di desa |

**Keputusan desain yang diambil bersama pemilik produk:**
- **Platform:** portal web (`web-verify/wisatawan.html`), bukan aplikasi
  Android, agar wisatawan tidak perlu memasang aplikasi.
- **Penautan reservasi:** klaim lewat token QR. Hanya pemegang QR yang bisa
  menautkan, dan nama/no HP pemesan tidak dipakai untuk pencocokan.

## 3. Dampak
**Keamanan (dampak terbesar).** Sebelumnya pendaftar mandiri menjadi pengelola
**nonaktif** yang tidak bisa melihat apa pun. Kini pendaftar mandiri menjadi
wisatawan **aktif**. Akibatnya, beberapa kebijakan lama yang hanya memeriksa
"pengguna aktif" ikut ditutup untuk wisatawan:
- RLS `musim` dan `pengaturan`, serta RPC `okupansi` → kini memakai `is_staf()`;
- RPC `hitung_tarif` dicabut dari `authenticated` (hanya dipakai trigger);
- profil wisatawan tidak terlihat oleh keuangan dan petugas mutu.

Wisatawan tidak mendapat akses tabel apa pun. Semua fitur portal berjalan lewat
RPC `SECURITY DEFINER` yang hanya mengembalikan kolom aman: tanpa nama/no HP
pemesan, komisi, jumlah tamu datang, atau reservasi yang tidak ia klaim.

**Basis data.** Ada dua migrasi baru: `20261216000001_peran_wisatawan.sql` dan
`20261216000002_portal_wisatawan.sql`. Keduanya menambah tabel `klaim_reservasi`
dan `ulasan` (keduanya diaudit), kolom `profiles.tampil_direktori`, serta 9 RPC.
Tabel `reservasi` dan sinkronisasi aplikasi **tidak berubah**.

**Aplikasi Android.** Perubahannya kecil:
- akun wisatawan ditolak saat login;
- label peran baru;
- sakelar persetujuan agen untuk tampil di direktori;
- skema Drift v2 (penambahan kolom).

**Jadwal.** Dikerjakan setelah Tahap 9, sehingga tidak menunda fitur inti.

## 4. Verifikasi
- **SQL:** 36 uji baru (bagian N) ditambah penyesuaian K1–K2, sehingga totalnya
  106/106 lulus. Ini termasuk uji regresi bahwa agen tetap mendapat data
  okupansi (BR-01).
- **Flutter:** 69/69 lulus dan `flutter analyze` bersih.
- **Portal di Chrome**, terhadap fungsi SQL asli lewat server uji yang meniru
  Supabase Auth. Yang dicoba:
  - pindai QR → masuk → klaim otomatis;
  - QR milik akun lain ditolak;
  - ulasan + rombongan;
  - kartu kenangan;
  - rating & ulasan tersamar;
  - teks `<script>` di ulasan tampil sebagai teks biasa;
  - direktori agen dengan tautan WhatsApp, yang tersembunyi bila belum login;
  - daftar akun baru.

## 5. Risiko & batasan yang tersisa
- Belum diuji terhadap Supabase Auth sungguhan (email konfirmasi, batas laju).
- Persetujuan agen dicatat oleh admin; agen belum bisa mengubahnya sendiri dari
  aplikasi.
- Ulasan dan selisih rombongan belum tampil di aplikasi Android (calon CR
  lanjutan: layar petugas mutu).
