# Spesifikasi DesaWisata Digital (prompt awal proyek)

Disalin apa adanya dari prompt awal pengguna. Jika ada konflik dengan
docs/rancangan-sistem.md, spesifikasi ini yang diikuti.

---

Kamu adalah engineer senior Flutter + Supabase. Bangun aplikasi Android
"DesaWisata Digital" sebagai prototipe untuk tugas Manajemen Proyek Perangkat
Lunak. Spesifikasi lengkap ada di docs/rancangan-sistem.md; ringkasan wajibnya ada
di bawah. Jika ada konflik, ikuti prompt ini.

== KONTEKS ==
Koperasi desa wisata mengoordinasikan pengelola homestay di Bali, Yogyakarta dan
Lombok. Masalah: selisih catatan 17%, pembayaran ke pengelola 14 hari, 20% homestay
melanggar kapasitas, tarif tidak transparan, sulit ditelusuri, 45% pengguna
berinternet tidak stabil, literasi digital beragam, agen takut kehilangan komisi,
pengelola takut data kunjungan dipakai menekan harga.
Prinsip: OFFLINE-FIRST, sederhana, data milik organisasi, setiap fitur punya
nomor use case (UC) dan node WBS.

== STACK ==
- Flutter 3 (Dart), Material 3, Riverpod, go_router.
- Lokal: Drift (SQLite). Paket: supabase_flutter, connectivity_plus, uuid,
  qr_flutter, mobile_scanner, image_picker, flutter_image_compress, intl.
- Backend: Supabase (PostgreSQL, Auth email+password, Row Level Security,
  Storage bucket "inspeksi").
- Halaman verifikasi QR publik: satu file statis web-verify/index.html (HTML+JS
  tanpa framework) yang memanggil RPC verifikasi_qr dengan anon key; bisa
  di-deploy ke GitHub Pages/Netlify.
- Konfigurasi lewat --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
- Warna: primary #1D546C, secondary #1A3D64, gelap #0C2B4E, latar #F4F4F4.
- Bahasa UI: Indonesia. Ikon besar, tombol besar, tugas inti maksimal 3 layar.
  Target Android 8+, RAM 2 GB.

== PERAN ==
pengelola, pendamping, agen, keuangan, petugas_mutu, admin.
Wisatawan TIDAK login; hanya membuka halaman verifikasi QR publik.

== MODEL DATA (PostgreSQL; struktur sama di Drift + tabel outbox lokal) ==
Semua tabel: id uuid PK (dibuat di klien), created_at, updated_at timestamptz
(updated_at di-set server via trigger now()).
- profiles(id = auth.users.id, nama, no_hp, peran, kecamatan, aktif bool)
- pendamping_assignment(id, pendamping_id, pengelola_id)
- homestays(id, kode unik mis. HS-BLI-0001, nama, pengelola_id, desa, kecamatan,
  provinsi, lat, lng, jumlah_kamar int, kapasitas_maks int, tarif_dasar numeric)
- musim(id, nama, tanggal_mulai, tanggal_selesai, faktor numeric)
- pengaturan(id, persen_komisi_default numeric default 10, batas_hari_approval int default 2)
- reservasi(id, kode unik mis. RSV-20270104-0001, homestay_id, agen_id null,
  tgl_checkin date, tgl_checkout date, jumlah_tamu_dipesan int,
  jumlah_tamu_datang int null, nama_pemesan, hp_pemesan, total numeric,
  komisi numeric, bagian_pengelola numeric,
  status enum('dipesan','check_in','check_out','dibatalkan','perlu_tinjau'),
  qr_token text unik acak, dibuat_oleh uuid, atas_nama uuid)
- pembayaran(id, reservasi_id unik, jumlah, status enum('diajukan','disetujui',
  'ditolak','dibayar'), diajukan_at, disetujui_at, dibayar_at, disetujui_oleh,
  alasan_tolak)
- inspeksi(id, homestay_id, petugas_id, tanggal, hasil enum('sesuai','tidak_sesuai'),
  jumlah_tamu_saat_inspeksi int, catatan, foto_path)
- audit_log(id bigserial, tabel, record_id, aksi, oleh, waktu, nilai_lama jsonb,
  nilai_baru jsonb) — append-only.
- Lokal saja: outbox(id, tabel, operasi, payload json, created_at,
  status 'menunggu'|'gagal', pesan_error), sync_state(tabel, last_synced_at).

== ATURAN BISNIS ==
BR-01 Kapasitas: tolak reservasi jika jumlah tamu semua reservasi aktif
  (dipesan/check_in/perlu_tinjau) yang tanggalnya beririsan + tamu baru >
  kapasitas_maks. Validasi di klien (data lokal) SEBELUM menyimpan.
BR-02 tgl_checkout > tgl_checkin; tanggal lampau hanya boleh oleh admin.
BR-03 total = tarif_dasar × jumlah_malam × faktor_musim (faktor tertinggi musim
  yang beririsan, default 1.0); komisi = total × persen_komisi jika ada agen,
  selain itu 0; bagian_pengelola = total − komisi. Dihitung di klien untuk
  tampilan offline DAN dihitung ulang server (trigger) sebagai nilai resmi.
BR-04 Status reservasi: dipesan→check_in→check_out; dipesan→dibatalkan;
  perlu_tinjau→dipesan|dibatalkan (admin). Transisi lain DITOLAK trigger server.
BR-05 Status pembayaran: diajukan→disetujui→dibayar; diajukan→ditolak;
  ditolak→diajukan. Pengajuan hanya jika reservasi check_out. Ditolak trigger
  server jika tidak sah.
BR-06 Trigger audit pada reservasi & pembayaran menulis audit_log. RLS
  audit_log: hanya admin boleh SELECT; tidak ada UPDATE/DELETE untuk siapa pun.
BR-07 Trigger server saat INSERT reservasi: jika kapasitas terlampaui (konflik dua
  perangkat offline), set status='perlu_tinjau' (JANGAN tolak/hapus).
BR-08 Privasi lewat RLS (lihat bawah). Halaman QR publik tidak menampilkan
  nama/no HP pemesan.

== HAK AKSES (RLS, ditegakkan di server) ==
Buat fungsi helper: current_role(), is_pendamping_for(pengelola uuid).
- pengelola: homestay & reservasi & pembayaran milik homestay-nya.
- pendamping: sama seperti pengelola untuk pengelola yang ditugaskan; dibuat_oleh
  = pendamping, atas_nama = pengelola.
- agen: SELECT homestays (daftar), INSERT reservasi dengan agen_id = dirinya,
  SELECT reservasi miliknya.
- keuangan: SELECT semua reservasi; SELECT/UPDATE pembayaran.
- petugas_mutu: SELECT homestays & reservasi; UPDATE kapasitas; CRUD inspeksi.
- admin: semua.
- anon: hanya EXECUTE RPC verifikasi_qr(token) (security definer) yang
  mengembalikan: nama homestay, desa, kecamatan, tgl_checkin, tgl_checkout,
  status, "terverifikasi" bool.

== SINKRONISASI (UC-04) ==
- Semua tulis → Drift dulu + baris outbox. UI membaca dari Drift.
- Saat koneksi tersedia (connectivity_plus) / tombol "Sinkronkan sekarang" /
  setelah login: PUSH outbox berurutan (upsert ke Supabase), lalu PULL per tabel
  baris dengan updated_at > last_synced_at (RLS otomatis membatasi data).
- Konflik: master data last-write-wins (updated_at server). Jika server menolak
  transisi status → tandai outbox 'gagal' dengan pesan, ambil ulang record dari
  server, tampilkan notifikasi.
- Idempoten: upsert berdasarkan id, jadi pengiriman ulang tidak menggandakan data.
- Indikator global di AppBar: hijau "Tersinkron", kuning "n data menunggu",
  merah "Gagal – coba lagi".
- Foto inspeksi dikompres <200 KB dan diunggah terpisah setelah data inspeksi.

== USE CASE & LAYAR ==
UC-01 Registrasi homestay (admin, pendamping)          — WBS 3.3.1
UC-15 Kelola pengguna & penugasan pendamping (admin)   — WBS 3.3.1
UC-02 Catat reservasi (pengelola, pendamping, agen)    — WBS 3.3.2
UC-03 Check-in/check-out + jumlah tamu datang          — WBS 3.3.2
UC-04 Sinkronisasi                                     — WBS 3.3.2
UC-13 Input atas nama pengelola (pendamping)           — WBS 3.3.2
UC-12 QR per reservasi, pemindai (petugas_mutu),
      halaman publik web-verify                        — WBS 3.3.3
UC-10 Atur kapasitas; UC-11 Catat inspeksi (+foto)     — WBS 3.3.4
UC-05 Kelola tarif & musim & komisi (admin);
UC-06 Rincian tarif; UC-14 Laporan komisi (agen)       — WBS 3.3.5
UC-07 Ajukan pencairan; UC-08 Approval keuangan
      (antrean diurutkan umur, merah jika > 2 hari,
      tolak wajib alasan, tandai dibayar);
UC-09 Pantau status bayar                              — WBS 3.3.6
UC-16 Dashboard admin per kecamatan & bulan (RPC
      dashboard_mov, hanya admin):                      — WBS 3.3.7
   selisih = Σ|dipesan−datang| / Σ dipesan (reservasi check_out)
   median_hari_bayar = median(dibayar_at − tgl_checkout)
   pct_pelanggaran = inspeksi tidak_sesuai / total inspeksi
   pct_mandiri = reservasi dengan dibuat_oleh = atas_nama / total
   pct_agen_aktif = agen dengan ≥1 reservasi bulan itu / total agen
NFR (audit log, ekspor CSV per tabel oleh admin, uji RLS)— WBS 3.3.8
Beranda berbeda per peran. Setiap file/kelas fitur diberi komentar
"// UC-xx | WBS 3.3.x".

== SEED DATA DEMO ==
3 kecamatan: Ubud (Bali), Pakem (Yogyakarta), Sembalun (Lombok); 6 homestay
(2 per kecamatan, salah satunya kapasitas_maks 6). Musim "Libur akhir tahun"
20 Des–5 Jan faktor 1.3 dan "Libur sekolah" 14 Jun–16 Jul faktor 1.3.
Akun (password Demo123!): admin@demo.id, keuangan@demo.id, mutu@demo.id,
agen1@demo.id, agen2@demo.id, pengelola1..3@demo.id, pendamping1@demo.id
(ditugaskan ke pengelola2 & pengelola3). Beberapa reservasi contoh berbagai status.

== TAHAPAN KERJA (kerjakan berurutan, berhenti & laporkan setelah tiap tahap) ==
1. supabase/migrations: skema, enum, trigger (updated_at, BR-03, BR-04, BR-05,
   BR-06, BR-07), RLS, RPC verifikasi_qr & dashboard_mov, seed. Sertakan
   skrip uji RLS (SQL) yang membuktikan akses silang ditolak.
2. Kerangka Flutter: auth, routing per peran, Drift, sync engine + indikator.
   (WBS 3.3.1–3.3.2)
3. UC-01, UC-15, UC-02, UC-03, UC-13 bekerja offline penuh. (WBS 3.3.1–3.3.2)
4. UC-12 QR + web-verify/index.html. (WBS 3.3.3)
5. UC-10, UC-11. (WBS 3.3.4)
6. UC-05, UC-06, UC-14. (WBS 3.3.5)
7. UC-07, UC-08, UC-09. (WBS 3.3.6)
8. UC-16 dashboard, ekspor CSV, audit log. (WBS 3.3.7–3.3.8)
9. README: cara setup Supabase, menjalankan migrasi, build APK
   (flutter build apk --release --split-per-abi dengan --dart-define),
   deploy web-verify, dan tabel traceability UC → layar → WBS.

== KRITERIA PENERIMAAN (uji sebelum menyatakan selesai) ==
- Reservasi melebihi kapasitas ditolak di aplikasi; konflik dua perangkat offline
  menjadi 'perlu_tinjau' setelah sinkron.
- Data dibuat dalam mode pesawat terkirim 100% setelah online, tanpa duplikat.
- pengelola1 tidak bisa melihat data pengelola lain; agen1 tidak bisa melihat
  reservasi agen2 — dibuktikan oleh skrip uji RLS.
- Transisi status tidak sah (mis. dipesan→check_out tanpa check_in, diajukan
  sebelum check_out) ditolak server.
- Halaman QR publik tanpa nama/no HP pemesan.
- Perubahan reservasi & pembayaran tercatat di audit_log dan tidak bisa diubah.
- Membuat reservasi baru ≤ 3 layar dari beranda.
- flutter analyze bersih; APK release terpasang dan berjalan di Android 8+.
