-- =====================================================================
-- DesaWisata Digital — SEED DATA DEMO
-- Dijalankan otomatis oleh `supabase db reset`, atau tempel di SQL Editor
-- setelah semua migrasi. Semua password: Demo123!
-- Tanggal reservasi relatif terhadap current_date agar demo selalu segar.
-- UUID tetap (…a0xx = akun, …b0xx = homestay) dipakai skrip uji RLS.
-- =====================================================================

-- ---------- Akun (UC-15) ----------
select public.admin_buat_pengguna('admin@demo.id',      'Demo123!', 'Admin Koperasi',      'admin',        '081100000001', null,       '00000000-0000-0000-0000-00000000a001');
select public.admin_buat_pengguna('keuangan@demo.id',   'Demo123!', 'Sari (Keuangan)',     'keuangan',     '081100000002', null,       '00000000-0000-0000-0000-00000000a002');
select public.admin_buat_pengguna('mutu@demo.id',       'Demo123!', 'Bayu (Petugas Mutu)', 'petugas_mutu', '081100000003', null,       '00000000-0000-0000-0000-00000000a003');
select public.admin_buat_pengguna('agen1@demo.id',      'Demo123!', 'Agen Nusantara Trip', 'agen',         '081100000004', null,       '00000000-0000-0000-0000-00000000a004');
select public.admin_buat_pengguna('agen2@demo.id',      'Demo123!', 'Agen Lombok Explore', 'agen',         '081100000005', null,       '00000000-0000-0000-0000-00000000a005');
select public.admin_buat_pengguna('pengelola1@demo.id', 'Demo123!', 'Made Wirawan',        'pengelola',    '081100000011', 'Ubud',     '00000000-0000-0000-0000-00000000a011');
select public.admin_buat_pengguna('pengelola2@demo.id', 'Demo123!', 'Sri Lestari',         'pengelola',    '081100000012', 'Pakem',    '00000000-0000-0000-0000-00000000a012');
select public.admin_buat_pengguna('pengelola3@demo.id', 'Demo123!', 'Lalu Ahmad',          'pengelola',    '081100000013', 'Sembalun', '00000000-0000-0000-0000-00000000a013');
select public.admin_buat_pengguna('pendamping1@demo.id','Demo123!', 'Rina (Pendamping)',   'pendamping',   '081100000021', 'Pakem',    '00000000-0000-0000-0000-00000000a021');

-- pendamping1 ditugaskan ke pengelola2 & pengelola3 (UC-13)
insert into public.pendamping_assignment (id, pendamping_id, pengelola_id) values
  ('00000000-0000-0000-0000-00000000c001', '00000000-0000-0000-0000-00000000a021', '00000000-0000-0000-0000-00000000a012'),
  ('00000000-0000-0000-0000-00000000c002', '00000000-0000-0000-0000-00000000a021', '00000000-0000-0000-0000-00000000a013');

-- ---------- Pengaturan & musim (UC-05) ----------
insert into public.pengaturan (id, persen_komisi_default, batas_hari_approval)
values ('00000000-0000-0000-0000-00000000d001', 10, 2);

insert into public.musim (id, nama, tanggal_mulai, tanggal_selesai, faktor) values
  ('00000000-0000-0000-0000-00000000e001', 'Libur akhir tahun', '2025-12-20', '2026-01-05', 1.3),
  ('00000000-0000-0000-0000-00000000e002', 'Libur sekolah',     '2026-06-14', '2026-07-16', 1.3),
  ('00000000-0000-0000-0000-00000000e003', 'Libur akhir tahun', '2026-12-20', '2027-01-05', 1.3),
  ('00000000-0000-0000-0000-00000000e004', 'Libur sekolah',     '2027-06-14', '2027-07-16', 1.3),
  ('00000000-0000-0000-0000-00000000e005', 'Libur akhir tahun', '2027-12-20', '2028-01-05', 1.3);

-- ---------- Homestay (UC-01) — 2 per kecamatan ----------
insert into public.homestays
  (id, kode, nama, pengelola_id, desa, kecamatan, provinsi, lat, lng, jumlah_kamar, kapasitas_maks, tarif_dasar)
values
  ('00000000-0000-0000-0000-00000000b001', 'HS-BLI-0001', 'Pondok Sawah Ubud',     '00000000-0000-0000-0000-00000000a011', 'Kelusa',          'Ubud',     'Bali',                 -8.4600, 115.2400, 3,  6, 450000),
  ('00000000-0000-0000-0000-00000000b002', 'HS-BLI-0002', 'Rumah Teras Penestanan','00000000-0000-0000-0000-00000000a011', 'Sayan',           'Ubud',     'Bali',                 -8.5050, 115.2490, 5, 10, 600000),
  ('00000000-0000-0000-0000-00000000b003', 'HS-YOG-0001', 'Omah Merapi',           '00000000-0000-0000-0000-00000000a012', 'Hargobinangun',   'Pakem',    'DI Yogyakarta',        -7.6250, 110.4200, 4,  8, 350000),
  ('00000000-0000-0000-0000-00000000b004', 'HS-YOG-0002', 'Griya Kaliurang',       '00000000-0000-0000-0000-00000000a012', 'Purwobinangun',   'Pakem',    'DI Yogyakarta',        -7.6400, 110.4000, 4,  8, 300000),
  ('00000000-0000-0000-0000-00000000b005', 'HS-LTB-0001', 'Rinjani View Sembalun', '00000000-0000-0000-0000-00000000a013', 'Sembalun Lawang',  'Sembalun', 'Nusa Tenggara Barat',  -8.3500, 116.5300, 4,  8, 400000),
  ('00000000-0000-0000-0000-00000000b006', 'HS-LTB-0002', 'Bale Bukit Pergasingan','00000000-0000-0000-0000-00000000a013', 'Sembalun Bumbung', 'Sembalun', 'Nusa Tenggara Barat',  -8.3600, 116.5400, 6, 12, 380000);

-- ---------- Reservasi contoh (berbagai status) ----------
-- Nilai total/komisi/bagian_pengelola dihitung trigger (BR-03).
-- r(id, homestay, agen, dibuat_oleh, atas_nama, checkin, checkout, tamu, datang, status, qr)
insert into public.reservasi
  (id, kode, homestay_id, agen_id, dibuat_oleh, atas_nama, tgl_checkin, tgl_checkout,
   jumlah_tamu_dipesan, jumlah_tamu_datang, nama_pemesan, hp_pemesan, status, qr_token, created_at)
select v.id::uuid,
       'RSV-' || to_char(current_date + v.ci, 'YYYYMMDD') || '-' || v.no,
       v.hs::uuid, v.agen::uuid, v.oleh::uuid, v.atas::uuid,
       current_date + v.ci, current_date + v.co,
       v.tamu, v.datang, v.pemesan, v.hp, v.status::public.status_reservasi,
       v.qr, (current_date + v.ci - 7)::timestamptz
from (values
  -- ===== bulan-bulan lalu (data dashboard UC-16) =====
  ('00000000-0000-0000-0000-0000000f0001', '0001', '00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004', -75, -72, 4, 4,    'Budi Santoso',   '0812000001', 'check_out', 'seed-qr-00000000000000000000001'),
  ('00000000-0000-0000-0000-0000000f0002', '0002', '00000000-0000-0000-0000-00000000b003', null,                                    '00000000-0000-0000-0000-00000000a021', '00000000-0000-0000-0000-00000000a012', -70, -68, 6, 5,    'Ani Wijaya',     '0812000002', 'check_out', 'seed-qr-00000000000000000000002'),
  ('00000000-0000-0000-0000-0000000f0003', '0003', '00000000-0000-0000-0000-00000000b005', '00000000-0000-0000-0000-00000000a005', '00000000-0000-0000-0000-00000000a005', '00000000-0000-0000-0000-00000000a005', -45, -42, 5, 3,    'John Miller',    '0812000003', 'check_out', 'seed-qr-00000000000000000000003'),
  ('00000000-0000-0000-0000-0000000f0004', '0004', '00000000-0000-0000-0000-00000000b002', null,                                    '00000000-0000-0000-0000-00000000a011', '00000000-0000-0000-0000-00000000a011', -40, -37, 3, 3,    'Dewi Kartika',   '0812000004', 'check_out', 'seed-qr-00000000000000000000004'),
  -- ===== minggu-minggu terakhir (antrean keuangan UC-08) =====
  ('00000000-0000-0000-0000-0000000f0005', '0005', '00000000-0000-0000-0000-00000000b003', '00000000-0000-0000-0000-00000000a005', '00000000-0000-0000-0000-00000000a005', '00000000-0000-0000-0000-00000000a005', -10, -8,  5, 5,    'Siti Rahma',     '0812000005', 'check_out', 'seed-qr-00000000000000000000005'),
  ('00000000-0000-0000-0000-0000000f0006', '0006', '00000000-0000-0000-0000-00000000b004', null,                                    '00000000-0000-0000-0000-00000000a021', '00000000-0000-0000-0000-00000000a012', -6,  -4,  2, 3,    'Hendra Gunawan', '0812000006', 'check_out', 'seed-qr-00000000000000000000006'),
  ('00000000-0000-0000-0000-0000000f0007', '0007', '00000000-0000-0000-0000-00000000b005', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004', -5,  -2,  4, 4,    'Maria Ulfa',     '0812000007', 'check_out', 'seed-qr-00000000000000000000007'),
  ('00000000-0000-0000-0000-0000000f0008', '0008', '00000000-0000-0000-0000-00000000b001', null,                                    '00000000-0000-0000-0000-00000000a011', '00000000-0000-0000-0000-00000000a011', -4,  -1,  2, 2,    'Ketut Arsana',   '0812000008', 'check_out', 'seed-qr-00000000000000000000008'),
  -- ===== sedang menginap =====
  ('00000000-0000-0000-0000-0000000f0009', '0009', '00000000-0000-0000-0000-00000000b006', null,                                    '00000000-0000-0000-0000-00000000a013', '00000000-0000-0000-0000-00000000a013', -1,   2,  3, 2,    'Rizky Pratama',  '0812000009', 'check_in',  'seed-qr-00000000000000000000009'),
  -- ===== akan datang =====
  ('00000000-0000-0000-0000-0000000f0010', '0010', '00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004',  7,  10, 4, null, 'Emma Schmidt',   '0812000010', 'dipesan',   'demo-qr-ubud-0000000000000000001'),
  ('00000000-0000-0000-0000-0000000f0011', '0011', '00000000-0000-0000-0000-00000000b002', '00000000-0000-0000-0000-00000000a005', '00000000-0000-0000-0000-00000000a005', '00000000-0000-0000-0000-00000000a005',  9,  12, 6, null, 'Kenji Tanaka',   '0812000011', 'dipesan',   'seed-qr-00000000000000000000011'),
  ('00000000-0000-0000-0000-0000000f0012', '0012', '00000000-0000-0000-0000-00000000b004', null,                                    '00000000-0000-0000-0000-00000000a021', '00000000-0000-0000-0000-00000000a012',  3,   5, 2, null, 'Yusuf Hakim',    '0812000012', 'dibatalkan','seed-qr-00000000000000000000012'),
  ('00000000-0000-0000-0000-0000000f0013', '0013', '00000000-0000-0000-0000-00000000b005', null,                                    '00000000-0000-0000-0000-00000000a013', '00000000-0000-0000-0000-00000000a013',  5,   7, 4, null, 'Fitri Handayani','0812000013', 'dipesan',   'seed-qr-00000000000000000000013'),
  -- konflik kapasitas (kap. 8, sudah ada 4 di tanggal sama) → trigger BR-07 menandai perlu_tinjau
  ('00000000-0000-0000-0000-0000000f0014', '0014', '00000000-0000-0000-0000-00000000b005', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004', '00000000-0000-0000-0000-00000000a004',  6,   8, 6, null, 'Group Surabaya', '0812000014', 'dipesan',   'seed-qr-00000000000000000000014')
) as v(id, no, hs, agen, oleh, atas, ci, co, tamu, datang, pemesan, hp, status, qr);

-- ---------- Pembayaran (UC-07/08/09) ----------
insert into public.pembayaran
  (id, reservasi_id, status, diajukan_at, disetujui_at, dibayar_at, disetujui_oleh, alasan_tolak)
values
  ('00000000-0000-0000-0000-0000000a0001', '00000000-0000-0000-0000-0000000f0001', 'dibayar',   now() - interval '71 days', now() - interval '69 days', now() - interval '66 days', '00000000-0000-0000-0000-00000000a002', null),
  ('00000000-0000-0000-0000-0000000a0002', '00000000-0000-0000-0000-0000000f0002', 'dibayar',   now() - interval '67 days', now() - interval '66 days', now() - interval '63 days', '00000000-0000-0000-0000-00000000a002', null),
  ('00000000-0000-0000-0000-0000000a0003', '00000000-0000-0000-0000-0000000f0003', 'dibayar',   now() - interval '41 days', now() - interval '40 days', now() - interval '38 days', '00000000-0000-0000-0000-00000000a002', null),
  ('00000000-0000-0000-0000-0000000a0004', '00000000-0000-0000-0000-0000000f0004', 'disetujui', now() - interval '36 days', now() - interval '35 days', null,                       '00000000-0000-0000-0000-00000000a002', null),
  ('00000000-0000-0000-0000-0000000a0005', '00000000-0000-0000-0000-0000000f0005', 'diajukan',  now() - interval '4 days',  null, null, null, null),   -- > 2 hari → merah
  ('00000000-0000-0000-0000-0000000a0006', '00000000-0000-0000-0000-0000000f0006', 'diajukan',  now() - interval '1 day',   null, null, null, null),
  ('00000000-0000-0000-0000-0000000a0007', '00000000-0000-0000-0000-0000000f0007', 'ditolak',   now() - interval '2 days',  null, null, '00000000-0000-0000-0000-00000000a002', 'Jumlah tamu datang belum dikonfirmasi pengelola');

-- ---------- Inspeksi (UC-11) ----------
insert into public.inspeksi (id, homestay_id, petugas_id, tanggal, hasil, jumlah_tamu_saat_inspeksi, catatan) values
  ('00000000-0000-0000-0000-0000000b0001', '00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000a003', current_date - 74, 'sesuai',       4, 'Kamar bersih, jumlah tamu sesuai'),
  ('00000000-0000-0000-0000-0000000b0002', '00000000-0000-0000-0000-00000000b003', '00000000-0000-0000-0000-00000000a003', current_date - 69, 'tidak_sesuai', 9, 'Tamu melebihi kapasitas 8'),
  ('00000000-0000-0000-0000-0000000b0003', '00000000-0000-0000-0000-00000000b005', '00000000-0000-0000-0000-00000000a003', current_date - 44, 'sesuai',       5, null),
  ('00000000-0000-0000-0000-0000000b0004', '00000000-0000-0000-0000-00000000b006', '00000000-0000-0000-0000-00000000a003', current_date - 20, 'tidak_sesuai', 14,'Kasur tambahan di ruang tamu'),
  ('00000000-0000-0000-0000-0000000b0005', '00000000-0000-0000-0000-00000000b002', '00000000-0000-0000-0000-00000000a003', current_date - 3,  'sesuai',       0, 'Tidak ada tamu saat inspeksi');

-- =====================================================================
-- CR-01 Portal wisatawan (UC-17..UC-20 | WBS 3.3.9)
-- =====================================================================
-- Agen yang setuju tampil di direktori wisatawan (UC-18)
update public.profiles set kecamatan = 'Ubud',     tampil_direktori = true
 where id = '00000000-0000-0000-0000-00000000a004';
update public.profiles set kecamatan = 'Sembalun', tampil_direktori = true
 where id = '00000000-0000-0000-0000-00000000a005';

-- Akun wisatawan demo (UC-17). wisatawan1 = akun untuk demo langsung:
-- reservasi Sembalun sudah selesai & belum diulas (bisa diulas + kartu
-- kenangan). QR demo 'demo-qr-ubud-…0001' sengaja belum diklaim siapa pun
-- agar alur klaim bisa diperagakan.
select public.admin_buat_pengguna('wisatawan1@demo.id', 'Demo123!', 'Maria Ulfa',   'wisatawan', '081200000101', null, '00000000-0000-0000-0000-00000000a101');
select public.admin_buat_pengguna('wisatawan2@demo.id', 'Demo123!', 'John Miller',  'wisatawan', null,           null, '00000000-0000-0000-0000-00000000a102');
select public.admin_buat_pengguna('wisatawan3@demo.id', 'Demo123!', 'Budi Santoso', 'wisatawan', null,           null, '00000000-0000-0000-0000-00000000a103');
select public.admin_buat_pengguna('wisatawan4@demo.id', 'Demo123!', 'Siti Rahma',   'wisatawan', null,           null, '00000000-0000-0000-0000-00000000a104');

insert into public.klaim_reservasi (reservasi_id, wisatawan_id) values
  ('00000000-0000-0000-0000-0000000f0007', '00000000-0000-0000-0000-00000000a101'),
  ('00000000-0000-0000-0000-0000000f0003', '00000000-0000-0000-0000-00000000a102'),
  ('00000000-0000-0000-0000-0000000f0001', '00000000-0000-0000-0000-00000000a103'),
  ('00000000-0000-0000-0000-0000000f0005', '00000000-0000-0000-0000-00000000a104');

-- Ulasan terverifikasi (UC-19). John Miller melaporkan rombongan 5 orang,
-- sedangkan pengelola mencatat 3 datang → selisih terlihat petugas mutu.
insert into public.ulasan (reservasi_id, homestay_id, wisatawan_id, rating, komentar, jumlah_rombongan) values
  ('00000000-0000-0000-0000-0000000f0003', '00000000-0000-0000-0000-00000000b005', '00000000-0000-0000-0000-00000000a102',
   4, 'Great view of Rinjani, warm family. Cold at night, bring a jacket!', 5),
  ('00000000-0000-0000-0000-0000000f0001', '00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000a103',
   5, 'Bangun pagi langsung lihat sawah. Sarapan buatan keluarga Pak Made juara.', 4),
  ('00000000-0000-0000-0000-0000000f0005', '00000000-0000-0000-0000-00000000b003', '00000000-0000-0000-0000-00000000a104',
   5, 'Dekat Kaliurang, tuan rumah ramah dan mengantar ke jip lava tour.', 5);
