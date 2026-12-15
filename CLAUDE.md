# DesaWisata Digital — catatan untuk Claude

Prototipe Android offline-first (Flutter + Supabase) untuk tugas MPPL.
**Spesifikasi lengkap: `docs/spesifikasi.md`** (prompt awal; menang jika ada
konflik). `docs/rancangan-sistem.md` tidak ada.

## Cara kerja dengan pengguna
- Bahasa komunikasi & UI: Indonesia.
- Kerjakan per tahap, lalu **berhenti dan laporkan**; lanjut hanya setelah
  pengguna bilang "lanjut tahap N".
- Laporan tahap: apa yang dibangun, apa yang terbukti oleh tes, apa yang
  BELUM diverifikasi, keputusan desain/catatan.
- Jangan commit kecuali diminta; tanpa baris Co-Authored-By / "Generated with
  Claude Code". Repo git sendiri di folder ini (branch `main`), remote `origin` =
  github.com/oceanite/desawisata_digital (publik). web-verify di-deploy ke
  https://oceanite.github.io/desawisata_digital/ oleh `.github/workflows/pages.yml`.

## Progres (per 15 Des 2026)
| Tahap | Isi | Status |
|---|---|---|
| 1 | migrasi, trigger BR-01..07, RLS, RPC, seed, uji RLS | selesai (70/70 uji SQL, termasuk perbaikan foto & rumus dashboard 15 Des) |
| 2 | kerangka: auth, router per peran, Drift, sync engine + indikator | selesai |
| 3 | UC-01, 15, 02, 03, 13 offline | selesai |
| 4 | UC-12 QR, pemindai, web-verify/index.html | selesai (diuji di Chrome vs RPC asli) |
| 5 | UC-10 atur kapasitas, UC-11 inspeksi + foto (<200 KB, bucket `inspeksi`) | selesai (40 tes Flutter) |
| 6 | UC-05 tarif/musim/komisi, UC-06 rincian tarif, UC-14 laporan komisi | selesai (49 tes Flutter) |
| 7 | UC-07 ajukan pencairan, UC-08 approval, UC-09 status bayar | selesai (58 tes Flutter) |
| 8 | UC-16 dashboard (RPC dashboard_mov), ekspor CSV, layar audit log | selesai (68 tes Flutter) |
| 9 | README (setup Supabase, migrasi, APK release, web-verify) + traceability UC → layar → WBS | selesai |
| CR-01 | Portal wisatawan (UC-17 klaim QR, UC-18 direktori agen, UC-19 ulasan + rombongan, UC-20 kartu kenangan), WBS 3.3.9 — `docs/change-request-01.md` | selesai 16 Des (106/106 SQL, 69 tes Flutter, portal dicoba di Chrome via gateway lokal); **belum di-commit/push** |

Dashboard & audit log dibaca langsung dari server (butuh koneksi); ekspor
CSV tabel operasional dari Drift lokal (bisa offline) ke folder `ekspor`
(`direktoriEksporProvider`). Semua menu sudah punya layar.

Belum pernah: dijalankan di HP/emulator, tersambung ke Supabase asli. APK debug
& release (split-per-abi) di-build dengan URL contoh. Kunci rilis dibaca dari
`android/key.properties` (di-ignore); tanpa itu release memakai kunci debug.

## Struktur
- `supabase/migrations/2026121400000{1..4}_*.sql` — skema, fungsi+trigger, RLS, RPC;
  `20261215000001_foto_inspeksi_rls.sql` — foto inspeksi hanya homestay yang dikelola.
  `20261216000001_peran_wisatawan.sql` (enum, file terpisah) +
  `20261216000002_portal_wisatawan.sql` (CR-01: `is_staf()`, tabel `klaim_reservasi`,
  `ulasan`, kolom `profiles.tampil_direktori`, RPC portal). Pendaftar mandiri =
  wisatawan AKTIF tanpa akses tabel; kebijakan "pengguna aktif" memakai `is_staf()`.
  Seed: wisatawan1..4 (…a101–a104); QR demo `demo-qr-ubud-…0001` sengaja belum diklaim.
  `supabase/seed.sql` (UUID tetap: admin …a001, keuangan a002, mutu a003,
  agen1 a004, agen2 a005, pengelola1-3 a011-a013, pendamping1 a021;
  homestay b001..b006). `supabase/tests/uji_rls.sql` (+ stub lokal).
- `lib/core/` env, tema (`Warna`), router (`halamanFitur` map + rute ekstra,
  penjaga peran via `fiturPemilik`), `fitur.dart` (`daftarFitur`, `menuPeran`),
  format, notifikasi.
- `lib/data/db/` Drift (`tables.dart`, `database.dart`, `.g.dart` hasil generate).
- `lib/data/sync/` `sync_engine.dart` (push outbox → pull keyset
  `updated_at|id`; tabel yang barisnya bisa dihapus — `tabelRekonsiliasi`:
  penugasan, musim — dicocokkan penuh per id), `sync_controller.dart`
  (`syncProvider`), `serial.dart`.
- `lib/data/local_writer.dart` (`PenulisLokal`: sisipkan(+`unggah:` dalam satu
  transaksi)/ubah/hapus/antreUnggah → Drift + outbox). `lib/data/foto_lokal.dart`
  foto inspeksi di direktori app (`direktoriFotoProvider`, dihapus saat keluar).
  `lib/data/repo/` repositori per fitur + `data_providers.dart`.
- `lib/domain/` logika murni: tarif (BR-03), kapasitas (BR-01), status (BR-04),
  kode, qr, inspeksi (puncakTerisi, terdaftarPada, kompresBertahap), komisi,
  pembayaran (BR-05 `transisiBayarSah`, umur antrean, `hariSampaiDibayar`),
  csv (RFC 4180 + BOM + penjaga rumus), audit (`perubahanAudit`), dashboard.
- `test/fake_postgrest.dart` meniru PostgREST + Storage + trigger BR-04/05/07,
  RPC tambahan (`server.rpc[...]`), filter `eq`/`order`/`range` generik.
- `lib/features/<fitur>/` layar; `lib/widgets/` komponen bersama.
- `web-verify/wisatawan.html` portal wisatawan (CR-01; HTML+JS, GoTrue REST,
  hanya RPC; data pengguna selalu lewat textContent). KONFIGURASI = sama dengan index.html.
- `web-verify/index.html` halaman publik; KONFIGURASI sudah berisi URL + publishable
  key proyek Supabase (memang publik).

## Konvensi
- Setiap file fitur diberi komentar `// UC-xx | WBS 3.3.x`.
- Semua tulis lewat `PenulisLokal` (Drift dulu + outbox); UI membaca Drift.
- Validasi klien meniru trigger server; server tetap penentu (nilai uang,
  `dibuat_oleh`, `atas_nama`, `agen_id` ditetapkan server).
- Di SQL selalu tulis `public.current_role()` (tanpa skema = kata kunci SQL).
- Kolom yang tak boleh diubah suatu peran dikembalikan diam-diam oleh trigger
  (agar sinkron data basi tidak macet); transisi status tidak sah → error.
- Tanggal di Drift disimpan teks `YYYY-MM-DD`.
- Dart-define: `SUPABASE_URL`, `SUPABASE_ANON_KEY` (diteruskan ke
  `publishableKey`), `VERIFY_URL` (opsional, untuk isi QR).

## Perintah
- `flutter analyze` (harus bersih) · `flutter test` (69 tes) ·
  `dart run build_runner build` setelah mengubah tabel Drift.
- Build debug: `flutter build apk --debug --dart-define=SUPABASE_URL=https://contoh.supabase.co --dart-define=SUPABASE_ANON_KEY=dummy`
- Uji SQL lokal (PostgreSQL 16 di WSL Ubuntu, port 55432, socket /tmp):
  `PGHOST=/tmp PGPORT=55432 PGUSER=postgres bash supabase/tests/jalankan_lokal.sh`
  (jalankan dari WSL; hasil akhir harus `106 | 0 | 106`). Fungsi STABLE di uji
  SQL memakai snapshot awal pernyataan: pisahkan pemanggilan yang menulis
  (mis. klaim) dan yang membaca ke pernyataan berbeda. Cluster dibuat sementara di
  `/tmp/pg_uji_desawisata` (`initdb -U postgres -A trust`, lalu `pg_ctl -o "-p 55432 -k /tmp"`);
  hilang saat WSL restart — buat ulang bila perlu, hentikan setelah selesai.
- Tes widget yang macet meninggalkan proses `flutter_tester`/`dart` yang
  mengunci `build/native_assets/windows/sqlite3.dll`; hentikan hanya proses
  yang Anda mulai sendiri.
- Tes widget memakai helper `_tunggu` (pump sampai future Drift selesai);
  jangan pakai `runAsync` untuk baca Drift.
