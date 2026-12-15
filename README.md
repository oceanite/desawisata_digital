# DesaWisata Digital

Prototipe aplikasi Android **offline-first** untuk koperasi desa wisata
(Bali, Yogyakarta, Lombok): reservasi homestay, check-in/check-out, QR
verifikasi tamu, inspeksi mutu + foto, tarif musiman & komisi agen,
pencairan pembayaran ke pengelola, dashboard indikator, audit log, dan
ekspor CSV. Tugas mata kuliah Manajemen Proyek Perangkat Lunak.

- **Aplikasi:** Flutter 3 (Material 3, Riverpod, go_router), penyimpanan
  lokal Drift (SQLite). Semua penulisan masuk ke HP dulu (Drift + antrean
  *outbox*), lalu dikirim ke server saat ada sinyal.
- **Server:** Supabase (PostgreSQL, Auth email + password, Row Level Security,
  Storage bucket `inspeksi`). Aturan bisnis ditegakkan oleh trigger dan RLS;
  server adalah penentu akhir (nilai uang, status, hak akses).
- **Halaman publik:** `web-verify/index.html`, satu berkas statis untuk
  memeriksa QR reservasi tanpa login (tanpa nama/no HP pemesan).

Spesifikasi lengkap: [`docs/spesifikasi.md`](docs/spesifikasi.md).

---

## Daftar isi

1. [Struktur folder](#1-struktur-folder)
2. [Prasyarat](#2-prasyarat)
3. [Menyiapkan Supabase](#3-menyiapkan-supabase)
4. [Menjalankan aplikasi (pengembangan)](#4-menjalankan-aplikasi-pengembangan)
5. [Build APK release](#5-build-apk-release)
6. [Deploy halaman verifikasi QR (web-verify)](#6-deploy-halaman-verifikasi-qr-web-verify)
7. [Pengujian](#7-pengujian)
8. [Traceability UC → layar → WBS](#8-traceability-uc--layar--wbs)
9. [Aturan bisnis → penegakan → bukti](#9-aturan-bisnis--penegakan--bukti)
10. [Kriteria penerimaan](#10-kriteria-penerimaan)
11. [Keterbatasan & yang belum diverifikasi](#11-keterbatasan--yang-belum-diverifikasi)

---

## 1. Struktur folder

```
supabase/
  migrations/                 dijalankan BERURUTAN menurut nama berkas
    20261214000001_skema.sql            tabel, enum, indeks
    20261214000002_fungsi_trigger.sql   helper peran, trigger BR-01..BR-07, audit
    20261214000003_rls.sql              kebijakan RLS + bucket Storage "inspeksi"
    20261214000004_rpc.sql              verifikasi_qr, okupansi, dashboard_mov, admin_buat_pengguna
    20261215000001_foto_inspeksi_rls.sql  foto inspeksi hanya untuk homestay yang dikelola
  seed.sql                    data demo (akun, homestay, musim, reservasi)
  tests/uji_rls.sql           70 uji RLS & aturan bisnis (di-ROLLBACK, aman)
  tests/jalankan_lokal.sh     uji di PostgreSQL biasa tanpa Supabase
lib/
  core/       konfigurasi (env), tema, router + penjaga peran, registri fitur
  data/       Drift (db/), mesin sinkron (sync/), PenulisLokal, repositori (repo/)
  domain/     logika murni: tarif, kapasitas, status, QR, inspeksi, komisi,
              pembayaran, CSV, audit, dashboard
  features/   layar per fitur (setiap berkas diberi komentar "// UC-xx | WBS 3.3.x")
  widgets/    komponen bersama (indikator sinkron, tombol besar, dll.)
test/         68 tes Flutter (domain, repositori + sinkron, alur layar)
web-verify/   halaman verifikasi QR publik
docs/         spesifikasi
```

## 2. Prasyarat

| Kebutuhan | Versi yang dipakai saat pengembangan |
|---|---|
| Flutter SDK (Dart ≥ 3.12) | 3.44.1 stable |
| Android SDK + JDK 17 | target Android 8.0+ (`minSdk 26`) |
| Akun & proyek [Supabase](https://supabase.com) | paket gratis cukup |
| Opsional: Supabase CLI, `psql` | untuk migrasi lewat terminal dan uji SQL |

## 3. Menyiapkan Supabase

### 3.1 Buat proyek
1. Buat proyek baru di dashboard Supabase. Pilih region terdekat, misalnya
   *Southeast Asia (Singapore)*, dan simpan password database.
2. **Authentication → Sign In / Providers → Email:** biarkan aktif, dan
   biarkan **Allow new users to sign up** aktif untuk Portal Wisatawan
   (CR-01). Pendaftar mandiri **selalu** menjadi `wisatawan`; peran lain
   hanya bisa dibuat admin dari aplikasi (UC-15). Wisatawan tidak punya akses
   ke tabel operasional mana pun (dibuktikan uji K1–K2, N1–N5).
   - **Confirm email** boleh aktif (disarankan). Setelah mengklik tautan di
     email, wisatawan kembali ke portal dan otomatis masuk.
   - **Authentication → URL Configuration:** isi **Site URL** dengan alamat
     portal, misalnya `https://<akun>.github.io/desawisata_digital/wisatawan.html`,
     dan tambahkan alamat yang sama ke **Redirect URLs**.
3. **Project Settings → API:** catat **Project URL** dan **anon / publishable
   key**. Keduanya memang publik. Jangan pernah memasukkan `service_role`
   key ke aplikasi atau halaman web.

### 3.2 Jalankan migrasi
Pilih salah satu cara.

**Cara A: SQL Editor (tanpa instal apa pun).** Buka *SQL Editor*, lalu tempel
dan jalankan isi berkas `supabase/migrations/*.sql` **satu per satu sesuai
urutan nama berkas** (…0001 → …0004, 20261215000001, lalu 20261216000001
dan 20261216000002 untuk portal wisatawan). Setiap berkas harus selesai tanpa
error sebelum lanjut ke berkas berikutnya. Kedua berkas 20261216… **harus**
dijalankan terpisah, karena nilai enum `wisatawan` baru bisa dipakai setelah
berkas pertama selesai.

**Cara B: Supabase CLI.**
```bash
supabase login
supabase link --project-ref <ref-proyek>      # ref ada di URL dashboard
supabase db push                              # menjalankan supabase/migrations/ berurutan
```

Migrasi juga membuat bucket Storage privat `inspeksi` beserta kebijakannya.
Periksa di menu **Storage**; bucket ini tidak perlu dibuat manual.

### 3.3 Isi data demo (opsional, disarankan untuk presentasi)
Jalankan **`supabase/seed.sql`** **sekali** pada database yang baru dimigrasi,
lewat SQL Editor atau dengan:
```bash
psql "<connection string dari Project Settings → Database>" -v ON_ERROR_STOP=1 -f supabase/seed.sql
```
Seed membuat 9 akun lewat `admin_buat_pengguna`, 3 kecamatan dengan 6 homestay,
musim, pengaturan komisi, dan contoh reservasi berbagai status. Tanggal
reservasi dihitung relatif dari hari dijalankan. Seed tidak bisa dijalankan
dua kali karena email akun sudah terdaftar.

| Akun (password `Demo123!`) | Peran |
|---|---|
| admin@demo.id | Admin koperasi |
| keuangan@demo.id | Keuangan |
| mutu@demo.id | Petugas mutu |
| agen1@demo.id, agen2@demo.id | Agen wisata |
| pengelola1@demo.id (Ubud), pengelola2@demo.id (Pakem), pengelola3@demo.id (Sembalun) | Pengelola homestay |
| pendamping1@demo.id (mendampingi pengelola2 & pengelola3) | Pendamping |
| wisatawan1@demo.id (Maria Ulfa) | Wisatawan (portal web): reservasi Sembalun selesai dan belum diulas, siap untuk demo ulasan & kartu kenangan |
| wisatawan2..4@demo.id | Wisatawan dengan ulasan contoh |

QR `demo-qr-ubud-0000000000000000001` sengaja **belum** diklaim siapa pun,
untuk peragaan alur pindai QR → "Simpan ke akun saya".

> **Proyek yang sudah berisi seed lama:** jangan jalankan ulang `seed.sql`.
> Setelah migrasi 20261216…, jalankan **`supabase/seed_cr01.sql`**, yang hanya
> berisi data demo portal wisatawan dan aman dijalankan ulang.

> Untuk proyek sungguhan (bukan demo), **jangan** jalankan seed. Buat akun
> admin pertama lewat SQL Editor:
> `select public.admin_buat_pengguna('email@koperasi.id', 'PasswordKuat123', 'Nama Admin', 'admin');`
> Akun lainnya dibuat admin dari menu **Pengguna & Penugasan** di aplikasi.

### 3.4 Uji RLS & aturan bisnis di Supabase
```bash
psql "<connection string>" -v ON_ERROR_STOP=1 -f supabase/tests/uji_rls.sql
```
Semua uji berjalan dalam satu transaksi lalu di-`ROLLBACK`, jadi data tidak
berubah. Hasil akhir yang diharapkan: `lulus 106 | gagal 0 | total 106`.
Uji ini memakai UUID akun dan homestay dari seed, jadi jalankan setelah
langkah 3.3.

## 4. Menjalankan aplikasi (pengembangan)

```bash
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=https://<ref-proyek>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-atau-publishable-key> \
  --dart-define=VERIFY_URL=https://<alamat-web-verify>/     # opsional, lihat bagian 6
```

Supaya tidak mengetik ulang, simpan nilainya di `env.json` (sudah di-*ignore*
git):
```json
{
  "SUPABASE_URL": "https://<ref-proyek>.supabase.co",
  "SUPABASE_ANON_KEY": "<anon-atau-publishable-key>",
  "VERIFY_URL": "https://<alamat-web-verify>/"
}
```
lalu jalankan `flutter run --dart-define-from-file=env.json`.

Setelah mengubah tabel Drift (`lib/data/db/tables.dart`), jalankan
`dart run build_runner build`.

## 5. Build APK release

### 5.1 Kunci penandatangan (sekali saja)
```bash
keytool -genkey -v -keystore ~/desawisata-rilis.jks -keyalg RSA -keysize 2048 \
        -validity 10000 -alias desawisata
```
Buat `android/key.properties` (sudah di-*ignore* git; **jangan di-commit**
atau dibagikan):
```properties
storePassword=<password keystore>
keyPassword=<password kunci>
keyAlias=desawisata
storeFile=C:/Users/<anda>/desawisata-rilis.jks
```
Tanpa berkas ini, build release tetap jalan tetapi ditandatangani kunci
*debug*. Itu cukup untuk uji coba, tetapi tidak untuk distribusi, karena
pembaruan APK harus memakai kunci yang sama.

### 5.2 Build
```bash
flutter build apk --release --split-per-abi \
  --dart-define=SUPABASE_URL=https://<ref-proyek>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-atau-publishable-key> \
  --dart-define=VERIFY_URL=https://<alamat-web-verify>/
# atau: flutter build apk --release --split-per-abi --dart-define-from-file=env.json
```
Hasilnya ada di `build/app/outputs/flutter-apk/`:

| Berkas | Untuk |
|---|---|
| `app-arm64-v8a-release.apk` | hampir semua HP Android 64-bit (pilih ini lebih dulu) |
| `app-armeabi-v7a-release.apk` | HP lama 32-bit |
| `app-x86_64-release.apk` | emulator / Chromebook |

### 5.3 Pasang
- Lewat kabel: `adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- Atau salin APK ke HP, buka dari aplikasi File, dan izinkan
  "Instal aplikasi tidak dikenal" untuk aplikasi File tersebut.

Aplikasi butuh izin **Kamera** (pindai QR dan foto inspeksi) serta internet.
Aplikasi tetap bisa dipakai tanpa sinyal setelah login pertama berhasil.

## 6. Deploy halaman verifikasi QR (web-verify)

1. Buka `web-verify/index.html`, lalu isi blok `KONFIGURASI`:
   ```js
   const KONFIGURASI = {
     SUPABASE_URL: "https://<ref-proyek>.supabase.co",
     SUPABASE_ANON_KEY: "<anon-atau-publishable-key>",
   };
   ```
   Halaman hanya memanggil RPC `verifikasi_qr`. Anon key tidak bisa membaca
   tabel apa pun secara langsung (uji J1–J2).
2. Unggah berkas itu apa adanya:
   - **GitHub Pages:** taruh di repositori (misalnya folder `docs/` atau
     root), lalu **Settings → Pages → Deploy from a branch**.
   - **Netlify:** *Add new site → Deploy manually*, lalu seret folder `web-verify/`.
3. Catat alamatnya, misalnya `https://koperasi.github.io/desawisata/`, lalu
   build aplikasi dengan `--dart-define=VERIFY_URL=<alamat itu>`. QR reservasi
   akan berisi `<alamat>?t=<token>`, sehingga tamu atau siapa pun bisa
   memindainya dengan kamera biasa. Tanpa `VERIFY_URL`, QR hanya berisi token
   dan tetap bisa diperiksa petugas mutu lewat menu **Pindai QR**.
4. Coba dengan token dari seed:
   `select qr_token from public.reservasi limit 1;` → buka `<alamat>?t=<token>`.

Halaman memakai Content-Security-Policy yang hanya mengizinkan koneksi ke
`https://*.supabase.co`. Kalau memakai domain Supabase kustom, sesuaikan
`connect-src` di `<head>`.

### 6.1 Portal Wisatawan (CR-01)
`web-verify/wisatawan.html` ikut ter-deploy bersama `index.html` (satu folder).
Isi blok `KONFIGURASI` di file itu dengan nilai yang **sama** seperti
`index.html`. Portal berisi:
- **Daftar / Masuk** (Supabase Auth email + password, lewat REST tanpa library);
- **Reservasi Saya**: klaim reservasi dengan kode/tautan QR (UC-17), atau dari
  halaman verifikasi QR lewat tombol **Simpan ke akun saya**;
- **Ulasan terverifikasi** + jumlah rombongan (UC-19), maksimal 30 hari setelah
  check-out;
- **Kartu kenangan** yang bisa diunduh atau dibagikan (UC-20);
- **Jelajah Desa**: homestay per kecamatan dengan rating publik, plus
  **direktori agen** yang bisa dihubungi lewat WhatsApp (UC-18, wajib login).

Agen hanya tampil di direktori bila admin mengaktifkan **Tampil di direktori
wisatawan** di menu Pengguna, dengan persetujuan agen tersebut.

## 7. Pengujian

| Perintah | Isi | Hasil terakhir |
|---|---|---|
| `flutter analyze` | analisis statis | bersih |
| `flutter test` | 69 tes: domain, repositori + mesin sinkron terhadap server tiruan (`test/fake_postgrest.dart`), alur layar dari beranda | 69/69 lulus |
| `supabase/tests/uji_rls.sql` | 106 uji RLS, trigger, RPC, audit, rumus dashboard, portal wisatawan (bagian N) | 106/106 lulus (PostgreSQL 16 lokal) |

Menjalankan uji SQL **tanpa** Supabase (PostgreSQL 16 biasa, misalnya di WSL):
```bash
PGHOST=/tmp PGPORT=55432 PGUSER=postgres bash supabase/tests/jalankan_lokal.sh
```
Skrip ini membuat database baru, memuat stub skema `auth`/`storage`
(`tests/00_stub_supabase_lokal.sql`), menjalankan semua migrasi, seed, lalu
uji.

## 8. Traceability UC → layar → WBS

Sumber kebenaran menu dan hak akses ada di `lib/core/fitur.dart`
(`daftarFitur`, `menuPeran`). Rute dipasang di `lib/core/router.dart`, dan
penjaga rute menolak peran yang tidak berhak.

| UC | Nama | Peran | Rute | Layar (lib/features/…) | WBS | Bukti uji |
|---|---|---|---|---|---|---|
| UC-01 | Registrasi homestay | admin, pendamping (lihat: pengelola, petugas mutu) | `/homestay`, `/homestay/baru`, `/homestay/:id` | `homestay/homestay_list_screen.dart`, `homestay/homestay_form_screen.dart` | 3.3.1 | `repo_test` UC-01; SQL A1, C1, D3 |
| UC-15 | Kelola pengguna & penugasan pendamping | admin | `/pengguna`, `/pengguna/baru`, `/pengguna/:id` | `pengguna/pengguna_list_screen.dart`, `pengguna/pengguna_form_screen.dart` | 3.3.1 | `repo_test` UC-15; SQL I4, K1–K2 |
| UC-02 | Catat reservasi | pengelola, pendamping, agen, admin | `/reservasi/baru` | `reservasi/reservasi_form_screen.dart`, `reservasi/rincian_tarif_card.dart` | 3.3.2 | `alur_reservasi_test`; `repo_test` UC-02; SQL A5, B6, E6–E7, F1 |
| UC-13 | Input atas nama pengelola (pendamping) | pendamping | `/reservasi/baru` | `reservasi/reservasi_form_screen.dart` | 3.3.2 | `repo_test` UC-13; SQL C2–C3 |
| UC-03 | Check-in / check-out + tamu datang | pengelola, pendamping, agen, admin | `/reservasi`, `/reservasi/:id` | `reservasi/reservasi_list_screen.dart`, `reservasi/reservasi_detail_screen.dart` | 3.3.2 | `repo_test` UC-03; SQL E1–E5 |
| UC-04 | Sinkronisasi + indikator | semua | `/sinkron` (+ indikator di setiap AppBar) | `sync/sinkron_screen.dart`, `widgets/indikator_sinkron.dart`, `data/sync/` | 3.3.2 | `sync_engine_test`; SQL F2–F3 |
| UC-12 | QR reservasi, pemindai, halaman publik | QR: pemilik reservasi; pindai: petugas mutu, admin; web: publik | `/reservasi/:id`, `/pindai`, `/pindai/hasil` | `qr/qr_reservasi_card.dart`, `qr/pindai_screen.dart`, `qr/hasil_verifikasi_screen.dart`, `web-verify/index.html` | 3.3.3 | `qr_test`; SQL J1–J4 |
| UC-10 | Atur kapasitas | petugas mutu, admin | `/kapasitas` | `kapasitas/kapasitas_screen.dart` | 3.3.4 | `alur_mutu_test` UC-10; `inspeksi_test` UC-10; SQL D4 |
| UC-11 | Catat inspeksi + foto (< 200 KB) | petugas mutu, admin | `/inspeksi`, `/inspeksi/baru`, `/inspeksi/:id` | `inspeksi/inspeksi_list_screen.dart`, `inspeksi/inspeksi_form_screen.dart`, `inspeksi/inspeksi_detail_screen.dart`, `inspeksi/ambil_foto.dart` | 3.3.4 | `alur_mutu_test` UC-11; `inspeksi_test`; SQL L1–L4 |
| UC-05 | Kelola tarif, musim, komisi | admin | `/tarif/kelola` | `tarif/kelola_tarif_screen.dart` | 3.3.5 | `alur_tarif_test` UC-05; `tarif_test` |
| UC-06 | Rincian tarif | semua | `/tarif` | `tarif/rincian_tarif_screen.dart` | 3.3.5 | `alur_tarif_test` UC-06; `domain_test` tarif |
| UC-14 | Laporan komisi | agen (miliknya), admin (semua agen) | `/komisi` | `komisi/laporan_komisi_screen.dart` | 3.3.5 | `alur_tarif_test` UC-14; `tarif_test` ringkasKomisi; SQL B1–B2 |
| UC-07 | Ajukan pencairan | pengelola, pendamping, admin | `/pencairan` (+ kartu di `/reservasi/:id`) | `pembayaran/pencairan_screen.dart`, `pembayaran/komponen_bayar.dart` | 3.3.6 | `alur_bayar_test` UC-07; `pembayaran_test`; SQL G1–G2 |
| UC-08 | Approval keuangan | keuangan, admin | `/approval` | `pembayaran/approval_screen.dart` | 3.3.6 | `alur_bayar_test` UC-08; `pembayaran_test`; SQL G3–G6 |
| UC-09 | Pantau status bayar | pengelola, pendamping, keuangan, admin | `/status-bayar` | `pembayaran/status_bayar_screen.dart` | 3.3.6 | `alur_bayar_test` UC-09; SQL A3, D1, G7 |
| UC-16 | Dashboard per kecamatan & bulan | admin | `/dashboard` | `dashboard/dashboard_screen.dart` | 3.3.7 | `alur_laporan_test` UC-16; `laporan_test`; SQL I2–I3, J5, M1–M7 |
| NFR | Audit log, ekspor CSV per tabel | admin | `/audit` | `audit/audit_screen.dart`, `audit/hasil_ekspor.dart` | 3.3.8 | `alur_laporan_test` NFR; `laporan_test`; SQL B4, H1–H7 |
| NFR | Uji RLS | — | — | `supabase/tests/uji_rls.sql` | 3.3.8 | 106 uji SQL |
| UC-17 | Akun wisatawan & klaim reservasi lewat QR (CR-01) | wisatawan | web `wisatawan.html#masuk`, `#daftar`, `#saya`, `#klaim/<token>`; tombol di `index.html` | `web-verify/wisatawan.html`, `web-verify/index.html`; `auth/auth_service.dart` (akun wisatawan ditolak di aplikasi) | 3.3.9 | SQL K1–K2, N1–N10, N13, N25, N31, N36 |
| UC-18 | Direktori agen per kecamatan (CR-01) | wisatawan (lihat); admin (persetujuan agen) | web `#jelajah/<kecamatan>`; app `/pengguna/:id` | `web-verify/wisatawan.html`; `pengguna/pengguna_form_screen.dart` | 3.3.9 | `repo_test` CR-01; SQL N21–N24 |
| UC-19 | Ulasan terverifikasi + konfirmasi rombongan (CR-01) | wisatawan (tulis); publik (baca, nama disamarkan); pengelola, pendamping, petugas mutu, admin (baca + rombongan) | web `#ulas/<id>`, `#jelajah/<kecamatan>` | `web-verify/wisatawan.html` | 3.3.9 | SQL N11, N14–N17, N20, N26–N30, N33, N35 |
| UC-20 | Kartu kenangan (CR-01) | wisatawan | web `#kartu/<id>` | `web-verify/wisatawan.html` | 3.3.9 | SQL N12, N18–N19 |
| — | Login, beranda per peran | semua | `/login`, `/memuat`, `/` | `auth/login_screen.dart`, `auth/memuat_screen.dart`, `home/beranda_screen.dart` | 3.3.1 | semua tes alur dimulai dari beranda |

Menu beranda per peran (`menuPeran`), tugas inti di urutan pertama:

| Peran | Menu |
|---|---|
| pengelola | Catat Reservasi, Reservasi & Check-in, Ajukan Pencairan, Status Pembayaran, Homestay, Rincian Tarif |
| pendamping | Catat Reservasi, Reservasi & Check-in, Homestay, Ajukan Pencairan, Status Pembayaran, Rincian Tarif |
| agen | Catat Reservasi, Reservasi & Check-in, Laporan Komisi, Rincian Tarif |
| keuangan | Antrean Approval, Status Pembayaran, Rincian Tarif |
| petugas_mutu | Pindai QR, Catat Inspeksi, Atur Kapasitas, Homestay, Rincian Tarif |
| admin | Dashboard, Reservasi, Homestay, Pengguna, Kelola Tarif, Approval, Audit Log & Ekspor, Catat Reservasi, Inspeksi, Komisi |

## 9. Aturan bisnis → penegakan → bukti

| Aturan | Klien (offline, sebelum simpan) | Server (penentu) | Bukti uji |
|---|---|---|---|
| BR-01 kapasitas | `domain/kapasitas.dart` + RPC `okupansi` (reservasi orang lain tanpa data pribadi) menolak sebelum simpan | tidak menolak; bila tetap terlampaui (konflik offline) → BR-07 | `domain_test` kapasitas; `alur_reservasi_test`; SQL B7 |
| BR-02 tanggal | `reservasi_repo.dart` | trigger + constraint `reservasi_tanggal_valid` | `repo_test` UC-02; SQL E6–E7 |
| BR-03 tarif & komisi | `domain/tarif.dart` (tampilan) | trigger menghitung ulang nilai resmi | `domain_test` tarif; SQL B6, G2 |
| BR-04 status reservasi | `domain/status.dart` | trigger menolak transisi tak sah | `domain_test` status; SQL E1–E5, F4, I1 |
| BR-05 status pembayaran | `domain/pembayaran.dart` | trigger + RLS | `pembayaran_test`; SQL G1–G7 |
| BR-06 audit append-only | — | trigger `zz_audit`, RLS admin-only, tolak UPDATE/DELETE/TRUNCATE | SQL H1–H7; `alur_laporan_test` |
| BR-07 konflik → `perlu_tinjau` | — | trigger insert | `sync_engine_test` konflik; SQL F1 |
| BR-08 privasi | data lokal dihapus saat keluar | RLS per peran; `verifikasi_qr` tanpa nama/HP | SQL A1–A4, B1–B4, B7, C1, J3, L1–L4 |

## 10. Kriteria penerimaan

| Kriteria (spesifikasi) | Status | Bukti |
|---|---|---|
| Reservasi melebihi kapasitas ditolak di aplikasi; konflik dua perangkat offline menjadi `perlu_tinjau` setelah sinkron | terbukti | `alur_reservasi_test`, `domain_test`; `sync_engine_test` konflik; SQL F1 |
| Data dari mode pesawat terkirim 100% setelah online, tanpa duplikat | terbukti (server tiruan) | `sync_engine_test` mode pesawat & respons hilang; `pembayaran_test` urutan outbox; SQL F3 |
| pengelola1 tidak melihat data pengelola lain; agen1 tidak melihat reservasi agen2 | terbukti | SQL A1–A4, B1–B2 |
| Transisi status tidak sah ditolak server | terbukti | SQL E1–E5, G1, G4, G7 |
| Halaman QR publik tanpa nama/no HP pemesan | terbukti | SQL J3; halaman `web-verify` dicoba di Chrome pada Tahap 4 |
| Perubahan reservasi & pembayaran tercatat di audit_log dan tidak bisa diubah | terbukti | SQL H3–H7 |
| Membuat reservasi baru ≤ 3 layar dari beranda | terbukti | `alur_reservasi_test` |
| `flutter analyze` bersih | terbukti | — |
| APK release terpasang dan berjalan di Android 8+ | **sebagian**: APK release (split-per-abi) berhasil di-build, `minSdk 26` | **belum dipasang di HP/emulator** |

## 11. Keterbatasan & yang belum diverifikasi

- Aplikasi **belum pernah dijalankan di HP/emulator** dan **belum tersambung ke
  proyek Supabase sungguhan**. Uji Flutter memakai server tiruan, dan uji SQL
  memakai PostgreSQL 16 lokal dengan stub skema `auth`/`storage`.
- Belum diuji di perangkat: kamera dan pemindai QR, pengambilan dan kompresi
  foto di Android, unggahan ke Storage asli, serta lokasi berkas ekspor CSV
  (`Android/data/id.desawisata.desawisata_digital/files/ekspor`).
- Dashboard dan audit log hanya bisa dibuka saat online. Ekspor tabel memakai
  data di HP, termasuk data yang belum terkirim.
- Inspeksi belum bisa diubah atau dihapus dari aplikasi, supaya jejaknya utuh.
- Belum ada tombol "Bagikan" untuk berkas CSV. Penambahannya butuh paket `share_plus`.
- **Portal wisatawan (CR-01)** sudah dicoba di Chrome terhadap fungsi SQL asli
  di PostgreSQL lokal, lewat server uji yang **meniru** Supabase Auth. Belum
  dicoba: Supabase Auth sungguhan (termasuk email konfirmasi dan batas laju
  pendaftaran), serta berbagi kartu lewat Web Share API di HP.
- Ulasan dan selisih rombongan belum ditampilkan di aplikasi Android. Untuk saat
  ini petugas mutu dan admin hanya bisa melihatnya lewat SQL/Table Editor di
  Supabase (RLS sudah mengizinkan); tabel `ulasan` belum ikut sinkron ke HP.
