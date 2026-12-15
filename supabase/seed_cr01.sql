-- =====================================================================
-- DesaWisata Digital — SEED TAMBAHAN CR-01 (Portal Wisatawan)
-- Untuk proyek Supabase yang SUDAH berisi seed.sql lama. Jalankan SETELAH
-- migrasi 20261216000001 dan 20261216000002. Aman dijalankan ulang:
-- akun yang sudah ada dilewati, klaim/ulasan ganda diabaikan.
-- (Isi sama dengan bagian akhir seed.sql.)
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
select public.admin_buat_pengguna('wisatawan1@demo.id', 'Demo123!', 'Maria Ulfa',   'wisatawan', '081200000101', null, '00000000-0000-0000-0000-00000000a101')
 where not exists (select 1 from auth.users where email = 'wisatawan1@demo.id');
select public.admin_buat_pengguna('wisatawan2@demo.id', 'Demo123!', 'John Miller',  'wisatawan', null,           null, '00000000-0000-0000-0000-00000000a102')
 where not exists (select 1 from auth.users where email = 'wisatawan2@demo.id');
select public.admin_buat_pengguna('wisatawan3@demo.id', 'Demo123!', 'Budi Santoso', 'wisatawan', null,           null, '00000000-0000-0000-0000-00000000a103')
 where not exists (select 1 from auth.users where email = 'wisatawan3@demo.id');
select public.admin_buat_pengguna('wisatawan4@demo.id', 'Demo123!', 'Siti Rahma',   'wisatawan', null,           null, '00000000-0000-0000-0000-00000000a104')
 where not exists (select 1 from auth.users where email = 'wisatawan4@demo.id');

insert into public.klaim_reservasi (reservasi_id, wisatawan_id) values
  ('00000000-0000-0000-0000-0000000f0007', '00000000-0000-0000-0000-00000000a101'),
  ('00000000-0000-0000-0000-0000000f0003', '00000000-0000-0000-0000-00000000a102'),
  ('00000000-0000-0000-0000-0000000f0001', '00000000-0000-0000-0000-00000000a103'),
  ('00000000-0000-0000-0000-0000000f0005', '00000000-0000-0000-0000-00000000a104')
on conflict (reservasi_id) do nothing;

-- Ulasan terverifikasi (UC-19). John Miller melaporkan rombongan 5 orang,
-- sedangkan pengelola mencatat 3 datang → selisih terlihat petugas mutu.
insert into public.ulasan (reservasi_id, homestay_id, wisatawan_id, rating, komentar, jumlah_rombongan) values
  ('00000000-0000-0000-0000-0000000f0003', '00000000-0000-0000-0000-00000000b005', '00000000-0000-0000-0000-00000000a102',
   4, 'Great view of Rinjani, warm family. Cold at night, bring a jacket!', 5),
  ('00000000-0000-0000-0000-0000000f0001', '00000000-0000-0000-0000-00000000b001', '00000000-0000-0000-0000-00000000a103',
   5, 'Bangun pagi langsung lihat sawah. Sarapan buatan keluarga Pak Made juara.', 4),
  ('00000000-0000-0000-0000-0000000f0005', '00000000-0000-0000-0000-00000000b003', '00000000-0000-0000-0000-00000000a104',
   5, 'Dekat Kaliurang, tuan rumah ramah dan mengantar ke jip lava tour.', 5)
on conflict (reservasi_id) do nothing;
