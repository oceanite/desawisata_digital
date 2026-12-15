-- =====================================================================
-- DesaWisata Digital — UJI RLS & ATURAN BISNIS SERVER (NFR WBS 3.3.8)
--
-- Prasyarat: semua migrasi + seed.sql sudah dijalankan.
-- Jalankan sebagai superuser/postgres:
--     psql "$DB_URL" -v ON_ERROR_STOP=1 -f supabase/tests/uji_rls.sql
-- Seluruh uji berjalan di dalam satu transaksi lalu di-ROLLBACK,
-- jadi database tidak berubah. Hasil: tabel "hasil_uji" + ringkasan.
--
-- Cara kerja: pg_temp.sebagai(uuid) meniru JWT Supabase (claim sub) dan
-- berpindah ke peran "authenticated" (atau "anon"), persis seperti
-- permintaan dari aplikasi lewat PostgREST.
-- =====================================================================
\set QUIET on
\pset tuples_only on
\pset format unaligned
begin;

create temp table hasil_uji (
  no serial primary key, uji text not null, lulus boolean not null, detail text
);
grant all on hasil_uji to public;
grant all on sequence hasil_uji_no_seq to public;

-- ganti identitas: NULL = anon
create function pg_temp.sebagai(p_user uuid) returns void
language plpgsql as $$
begin
  reset role;
  perform set_config('request.jwt.claim.sub', coalesce(p_user::text, ''), true);
  perform set_config('request.jwt.claims',
    case when p_user is null then '{"role":"anon"}'
         else json_build_object('sub', p_user, 'role', 'authenticated')::text end, true);
  if p_user is null then
    set local role anon;
  else
    set local role authenticated;
  end if;
end
$$;

create function pg_temp.cek(p_uji text, p_lulus boolean, p_detail text default null)
returns void language sql as $$
  insert into pg_temp.hasil_uji (uji, lulus, detail)
  values (p_uji, coalesce(p_lulus, false), p_detail)
$$;

-- lulus bila p_sql MENGHASILKAN ERROR (ditolak server)
create function pg_temp.harus_ditolak(p_uji text, p_sql text) returns void
language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    perform pg_temp.cek(p_uji, true, 'ditolak: ' || sqlerrm);
    return;
  end;
  perform pg_temp.cek(p_uji, false, 'TIDAK ditolak: ' || p_sql);
end
$$;

-- lulus bila p_sql (UPDATE/DELETE) tidak mengenai baris apa pun ATAU error
create function pg_temp.tak_berefek(p_uji text, p_sql text) returns void
language plpgsql as $$
declare n int;
begin
  begin
    execute p_sql;
    get diagnostics n = row_count;
  exception when others then
    perform pg_temp.cek(p_uji, true, 'ditolak: ' || sqlerrm);
    return;
  end;
  perform pg_temp.cek(p_uji, n = 0, n || ' baris terkena');
end
$$;

-- hitung baris hasil query (string) di bawah identitas saat ini
create function pg_temp.hitung(p_sql text) returns bigint
language plpgsql as $$
declare n bigint;
begin
  execute 'select count(*) from (' || p_sql || ') q' into n;
  return n;
end
$$;

grant execute on all functions in schema pg_temp to public;

-- =====================================================================
-- A. PENGELOLA1 tidak bisa melihat / mengubah data pengelola lain
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a011');   -- pengelola1 (Ubud)

select pg_temp.cek('A1 pengelola1 hanya melihat 2 homestay miliknya',
  pg_temp.hitung('select 1 from homestays') = 2
  and pg_temp.hitung('select 1 from homestays where pengelola_id <> ''00000000-0000-0000-0000-00000000a011''') = 0,
  pg_temp.hitung('select 1 from homestays')::text || ' homestay terlihat');

select pg_temp.cek('A2 pengelola1 tidak melihat reservasi homestay lain',
  pg_temp.hitung('select 1 from reservasi where homestay_id not in
     (''00000000-0000-0000-0000-00000000b001'',''00000000-0000-0000-0000-00000000b002'')') = 0
  and pg_temp.hitung('select 1 from reservasi') > 0,
  pg_temp.hitung('select 1 from reservasi')::text || ' reservasi terlihat');

select pg_temp.cek('A3 pengelola1 tidak melihat pembayaran pengelola lain (Pakem/Sembalun)',
  pg_temp.hitung('select 1 from pembayaran where reservasi_id in
     (''00000000-0000-0000-0000-0000000f0005'',''00000000-0000-0000-0000-0000000f0007'')') = 0);

select pg_temp.cek('A4 pengelola1 tidak melihat profil pengguna lain',
  pg_temp.hitung('select 1 from profiles where id <> ''00000000-0000-0000-0000-00000000a011''') = 0);

select pg_temp.harus_ditolak('A5 pengelola1 INSERT reservasi di homestay pengelola2 ditolak',
  $q$insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout,
       jumlah_tamu_dipesan, nama_pemesan)
     values ('00000000-0000-0000-0000-0000000ff001', 'RSV-X-1',
       '00000000-0000-0000-0000-00000000b003', current_date + 30, current_date + 31, 1, 'Penyusup')$q$);

select pg_temp.tak_berefek('A6 pengelola1 UPDATE reservasi pengelola2 tidak berefek',
  $q$update reservasi set nama_pemesan = 'diubah' where id = '00000000-0000-0000-0000-0000000f0005'$q$);

select pg_temp.tak_berefek('A7 pengelola1 tidak bisa menghapus reservasinya sendiri',
  $q$delete from reservasi where id = '00000000-0000-0000-0000-0000000f0010'$q$);

-- pengelola1 mencoba eskalasi peran dirinya sendiri
update profiles set peran = 'admin', aktif = true where id = '00000000-0000-0000-0000-00000000a011';
reset role;
select pg_temp.cek('A8 pengelola1 tidak bisa mengubah perannya jadi admin',
  (select peran::text from profiles where id = '00000000-0000-0000-0000-00000000a011') = 'pengelola');

-- =====================================================================
-- B. AGEN1 tidak bisa melihat reservasi AGEN2
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a004');   -- agen1

select pg_temp.cek('B1 agen1 hanya melihat reservasi miliknya',
  pg_temp.hitung('select 1 from reservasi') > 0
  and pg_temp.hitung('select 1 from reservasi where agen_id is distinct from ''00000000-0000-0000-0000-00000000a004''') = 0,
  pg_temp.hitung('select 1 from reservasi')::text || ' reservasi terlihat');

select pg_temp.cek('B2 agen1 tidak melihat reservasi agen2 (RSV 0011 & 0005)',
  pg_temp.hitung('select 1 from reservasi where id in
     (''00000000-0000-0000-0000-0000000f0011'',''00000000-0000-0000-0000-0000000f0005'')') = 0);

select pg_temp.cek('B3 agen1 boleh melihat daftar semua homestay',
  pg_temp.hitung('select 1 from homestays') = 6);

select pg_temp.cek('B4 agen1 tidak melihat pembayaran, inspeksi, audit_log',
  pg_temp.hitung('select 1 from pembayaran') = 0
  and pg_temp.hitung('select 1 from inspeksi') = 0
  and pg_temp.hitung('select 1 from audit_log') = 0);

select pg_temp.tak_berefek('B5 agen1 tidak bisa UPDATE reservasinya (hanya INSERT/SELECT)',
  $q$update reservasi set jumlah_tamu_dipesan = 1 where id = '00000000-0000-0000-0000-0000000f0010'$q$);

-- agen1 mencoba memalsukan agen_id = agen2 → server memaksa agen_id = dirinya
insert into reservasi (id, kode, homestay_id, agen_id, tgl_checkin, tgl_checkout,
                       jumlah_tamu_dipesan, nama_pemesan, total)
values ('00000000-0000-0000-0000-0000000ff002', 'RSV-UJI-B6', '00000000-0000-0000-0000-00000000b006',
        '00000000-0000-0000-0000-00000000a005', current_date + 40, current_date + 42, 2, 'Tamu Agen', 1);
select pg_temp.cek('B6 agen_id dipaksa = agen yang login; total klien (1) diabaikan',
  (select agen_id = '00000000-0000-0000-0000-00000000a004' and total = 380000 * 2
     from reservasi where id = '00000000-0000-0000-0000-0000000ff002'),
  (select 'agen_id=' || agen_id || ' total=' || total from reservasi
     where id = '00000000-0000-0000-0000-0000000ff002'));

select pg_temp.cek('B7 RPC okupansi untuk agen tidak memuat nama/HP pemesan',
  (select count(*) from okupansi()) > 0
  and not exists (
     select 1 from information_schema.routines r
     join information_schema.parameters p on p.specific_name = r.specific_name
     where r.routine_name = 'okupansi' and p.parameter_mode = 'OUT'
       and p.parameter_name in ('nama_pemesan', 'hp_pemesan', 'agen_id')));

-- =====================================================================
-- C. PENDAMPING (UC-13)
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a021');   -- pendamping1

select pg_temp.cek('C1 pendamping1 melihat 4 homestay pengelola2 & 3, bukan milik pengelola1',
  pg_temp.hitung('select 1 from homestays') = 4
  and pg_temp.hitung('select 1 from homestays where pengelola_id = ''00000000-0000-0000-0000-00000000a011''') = 0);

insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan)
values ('00000000-0000-0000-0000-0000000ff003', 'RSV-UJI-C2', '00000000-0000-0000-0000-00000000b004',
        current_date + 20, current_date + 21, 2, 'Tamu via pendamping');
select pg_temp.cek('C2 input atas nama: dibuat_oleh = pendamping, atas_nama = pengelola2',
  (select dibuat_oleh = '00000000-0000-0000-0000-00000000a021'
      and atas_nama = '00000000-0000-0000-0000-00000000a012'
     from reservasi where id = '00000000-0000-0000-0000-0000000ff003'));

select pg_temp.harus_ditolak('C3 pendamping1 INSERT reservasi di homestay pengelola1 ditolak',
  $q$insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan)
     values ('00000000-0000-0000-0000-0000000ff004', 'RSV-X-2', '00000000-0000-0000-0000-00000000b001',
       current_date + 30, current_date + 31, 1, 'x')$q$);

-- =====================================================================
-- D. KEUANGAN & PETUGAS MUTU
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a002');   -- keuangan
select pg_temp.cek('D1 keuangan melihat semua reservasi & pembayaran',
  pg_temp.hitung('select 1 from reservasi') >= 14 and pg_temp.hitung('select 1 from pembayaran') = 7);
select pg_temp.tak_berefek('D2 keuangan tidak bisa mengubah reservasi',
  $q$update reservasi set nama_pemesan = 'x' where id = '00000000-0000-0000-0000-0000000f0010'$q$);
select pg_temp.harus_ditolak('D3 keuangan tidak bisa membuat homestay',
  $q$insert into homestays (kode, nama, pengelola_id, desa, kecamatan, provinsi, jumlah_kamar, kapasitas_maks, tarif_dasar)
     values ('HS-X', 'x', '00000000-0000-0000-0000-00000000a011', 'x', 'x', 'x', 1, 1, 1)$q$);

select pg_temp.sebagai('00000000-0000-0000-0000-00000000a003');   -- petugas_mutu
update homestays set kapasitas_maks = 7, tarif_dasar = 1, nama = 'Diubah Mutu'
where id = '00000000-0000-0000-0000-00000000b002';
select pg_temp.cek('D4 petugas_mutu ubah kapasitas berhasil; tarif & nama tidak berubah',
  (select kapasitas_maks = 7 and tarif_dasar = 600000 and nama = 'Rumah Teras Penestanan'
     from homestays where id = '00000000-0000-0000-0000-00000000b002'));
select pg_temp.tak_berefek('D5 petugas_mutu tidak bisa mengubah reservasi',
  $q$update reservasi set nama_pemesan = 'x' where id = '00000000-0000-0000-0000-0000000f0010'$q$);

-- =====================================================================
-- E. BR-04 transisi status reservasi (sebagai pengelola1)
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a011');
select pg_temp.harus_ditolak('E1 dipesan → check_out tanpa check_in ditolak',
  $q$update reservasi set status = 'check_out', jumlah_tamu_datang = 4
     where id = '00000000-0000-0000-0000-0000000f0010'$q$);
select pg_temp.harus_ditolak('E2 check_in tanpa jumlah tamu datang ditolak',
  $q$update reservasi set status = 'check_in' where id = '00000000-0000-0000-0000-0000000f0010'$q$);
select pg_temp.harus_ditolak('E3 check_out → dipesan ditolak',
  $q$update reservasi set status = 'dipesan' where id = '00000000-0000-0000-0000-0000000f0008'$q$);
update reservasi set status = 'check_in', jumlah_tamu_datang = 4 where id = '00000000-0000-0000-0000-0000000f0010';
update reservasi set status = 'check_out' where id = '00000000-0000-0000-0000-0000000f0010';
select pg_temp.cek('E4 alur sah dipesan → check_in → check_out berhasil',
  (select status = 'check_out' from reservasi where id = '00000000-0000-0000-0000-0000000f0010'));
select pg_temp.harus_ditolak('E5 dibatalkan dari check_out ditolak',
  $q$update reservasi set status = 'dibatalkan' where id = '00000000-0000-0000-0000-0000000f0010'$q$);
select pg_temp.harus_ditolak('E6 BR-02 pengelola membuat reservasi tanggal lampau ditolak',
  $q$insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan)
     values ('00000000-0000-0000-0000-0000000ff005', 'RSV-X-3', '00000000-0000-0000-0000-00000000b002',
       current_date - 10, current_date - 8, 1, 'x')$q$);
select pg_temp.harus_ditolak('E7 BR-02 checkout <= checkin ditolak',
  $q$insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan)
     values ('00000000-0000-0000-0000-0000000ff006', 'RSV-X-4', '00000000-0000-0000-0000-00000000b002',
       current_date + 5, current_date + 5, 1, 'x')$q$);

-- =====================================================================
-- F. BR-07 konflik dua perangkat offline → perlu_tinjau
--    Pondok Sawah Ubud kapasitas 6, kosong pada +60..+62.
-- =====================================================================
insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan)
values ('00000000-0000-0000-0000-0000000ff007', 'RSV-UJI-F1', '00000000-0000-0000-0000-00000000b001',
        current_date + 60, current_date + 62, 4, 'Perangkat A');
insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan)
values ('00000000-0000-0000-0000-0000000ff008', 'RSV-UJI-F1', '00000000-0000-0000-0000-00000000b001',
        current_date + 61, current_date + 63, 3, 'Perangkat B');
select pg_temp.cek('F1 reservasi pertama tetap dipesan, kedua (4+3 > 6) jadi perlu_tinjau',
  (select status = 'dipesan' from reservasi where id = '00000000-0000-0000-0000-0000000ff007')
  and (select status = 'perlu_tinjau' from reservasi where id = '00000000-0000-0000-0000-0000000ff008'));
select pg_temp.cek('F2 kode bentrok dari perangkat offline diberi sufiks, tidak gagal',
  (select kode <> 'RSV-UJI-F1' from reservasi where id = '00000000-0000-0000-0000-0000000ff008'));

-- idempoten: kirim ulang baris yang sama (upsert id) tidak menggandakan
insert into reservasi (id, kode, homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan)
values ('00000000-0000-0000-0000-0000000ff007', 'RSV-UJI-F1', '00000000-0000-0000-0000-00000000b001',
        current_date + 60, current_date + 62, 4, 'Perangkat A')
on conflict (id) do nothing;
select pg_temp.cek('F3 kirim ulang (upsert id) tidak menduplikasi data',
  pg_temp.hitung('select 1 from reservasi where nama_pemesan = ''Perangkat A''') = 1);

select pg_temp.harus_ditolak('F4 hanya admin yang boleh memutuskan perlu_tinjau → dipesan',
  $q$update reservasi set status = 'dipesan' where id = '00000000-0000-0000-0000-0000000ff008'$q$);

-- =====================================================================
-- G. BR-05 transisi pembayaran
-- =====================================================================
select pg_temp.harus_ditolak('G1 pengajuan pencairan sebelum check_out ditolak',
  $q$insert into pembayaran (id, reservasi_id) values
     ('00000000-0000-0000-0000-0000000ff101', '00000000-0000-0000-0000-0000000ff007')$q$);
insert into pembayaran (id, reservasi_id, jumlah)
values ('00000000-0000-0000-0000-0000000ff102', '00000000-0000-0000-0000-0000000f0008', 1);
select pg_temp.cek('G2 pengajuan setelah check_out sah; jumlah = bagian_pengelola (bukan nilai klien)',
  (select p.status = 'diajukan' and p.jumlah = r.bagian_pengelola and p.diajukan_at is not null
     from pembayaran p join reservasi r on r.id = p.reservasi_id
    where p.id = '00000000-0000-0000-0000-0000000ff102'));
select pg_temp.harus_ditolak('G3 pengelola menyetujui pembayarannya sendiri ditolak',
  $q$update pembayaran set status = 'disetujui' where id = '00000000-0000-0000-0000-0000000ff102'$q$);

select pg_temp.sebagai('00000000-0000-0000-0000-00000000a002');   -- keuangan
select pg_temp.harus_ditolak('G4 diajukan → dibayar (lompat approval) ditolak',
  $q$update pembayaran set status = 'dibayar' where id = '00000000-0000-0000-0000-0000000ff102'$q$);
select pg_temp.harus_ditolak('G5 tolak tanpa alasan ditolak',
  $q$update pembayaran set status = 'ditolak' where id = '00000000-0000-0000-0000-0000000ff102'$q$);
update pembayaran set status = 'disetujui' where id = '00000000-0000-0000-0000-0000000ff102';
update pembayaran set status = 'dibayar' where id = '00000000-0000-0000-0000-0000000ff102';
select pg_temp.cek('G6 alur sah diajukan → disetujui → dibayar; stempel & penyetuju diisi server',
  (select status = 'dibayar' and disetujui_oleh = '00000000-0000-0000-0000-00000000a002'
          and disetujui_at is not null and dibayar_at is not null
     from pembayaran where id = '00000000-0000-0000-0000-0000000ff102'));
select pg_temp.harus_ditolak('G7 dibayar → diajukan ditolak',
  $q$update pembayaran set status = 'diajukan' where id = '00000000-0000-0000-0000-0000000ff102'$q$);

-- =====================================================================
-- H. BR-06 audit log append-only
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a011');
select pg_temp.cek('H1 pengelola tidak bisa membaca audit_log',
  pg_temp.hitung('select 1 from audit_log') = 0);
select pg_temp.harus_ditolak('H2 pengguna tidak bisa menulis audit_log',
  $q$insert into audit_log (tabel, aksi) values ('palsu', 'INSERT')$q$);

select pg_temp.sebagai('00000000-0000-0000-0000-00000000a001');   -- admin
select pg_temp.cek('H3 perubahan reservasi & pembayaran tercatat di audit_log',
  pg_temp.hitung($q$select 1 from audit_log where tabel = 'reservasi'
                    and record_id = '00000000-0000-0000-0000-0000000f0010' and aksi = 'UPDATE'$q$) >= 2
  and pg_temp.hitung($q$select 1 from audit_log where tabel = 'pembayaran'
                    and record_id = '00000000-0000-0000-0000-0000000ff102'$q$) >= 3);
select pg_temp.harus_ditolak('H4 admin pun tidak bisa UPDATE audit_log',
  $q$update audit_log set aksi = 'X' where true$q$);
select pg_temp.harus_ditolak('H5 admin pun tidak bisa DELETE audit_log',
  $q$delete from audit_log where true$q$);
reset role;
select pg_temp.harus_ditolak('H6 superuser pun tidak bisa DELETE audit_log (trigger)',
  $q$delete from audit_log where true$q$);
select pg_temp.harus_ditolak('H7 superuser pun tidak bisa TRUNCATE audit_log (trigger)',
  $q$truncate audit_log$q$);

-- =====================================================================
-- I. Admin: perlu_tinjau, dashboard
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a001');
update reservasi set status = 'dibatalkan' where id = '00000000-0000-0000-0000-0000000ff008';
select pg_temp.cek('I1 admin memutuskan perlu_tinjau → dibatalkan',
  (select status = 'dibatalkan' from reservasi where id = '00000000-0000-0000-0000-0000000ff008'));
select pg_temp.cek('I2 admin dapat memanggil dashboard_mov',
  (select count(*) from dashboard_mov()) > 0);
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a002');
select pg_temp.harus_ditolak('I3 non-admin (keuangan) memanggil dashboard_mov ditolak',
  $q$select * from dashboard_mov()$q$);
select pg_temp.harus_ditolak('I4 non-admin memanggil admin_buat_pengguna ditolak',
  $q$select admin_buat_pengguna('x@x.id', 'Demo123!', 'x', 'admin')$q$);

-- =====================================================================
-- J. Anon / wisatawan (halaman QR publik) — BR-08
-- =====================================================================
select pg_temp.sebagai(null);
select pg_temp.harus_ditolak('J1 anon tidak bisa SELECT reservasi langsung',
  $q$select * from reservasi$q$);
select pg_temp.harus_ditolak('J2 anon tidak bisa SELECT homestays langsung',
  $q$select * from homestays$q$);
select pg_temp.cek('J3 verifikasi_qr token valid → terverifikasi, tanpa nama/HP pemesan',
  (select terverifikasi and nama_homestay = 'Pondok Sawah Ubud'
     from verifikasi_qr('demo-qr-ubud-0000000000000000001'))
  and not exists (
     select 1 from information_schema.routines r
     join information_schema.parameters p on p.specific_name = r.specific_name
     where r.routine_name = 'verifikasi_qr' and p.parameter_mode = 'OUT'
       and p.parameter_name in ('nama_pemesan', 'hp_pemesan', 'agen_id', 'total')));
select pg_temp.cek('J4 verifikasi_qr token palsu → terverifikasi = false',
  (select not terverifikasi and nama_homestay is null from verifikasi_qr('token-palsu-12345678')));
select pg_temp.harus_ditolak('J5 anon tidak bisa memanggil dashboard_mov',
  $q$select * from dashboard_mov()$q$);

-- =====================================================================
-- K. Pendaftar mandiri = wisatawan (CR-01); tidak melihat data operasional
-- =====================================================================
reset role;
insert into auth.users (instance_id, id, aud, role, email, raw_app_meta_data, raw_user_meta_data)
values ('00000000-0000-0000-0000-000000000000', '00000000-0000-0000-0000-0000000ff999',
        'authenticated', 'authenticated', 'daftar.sendiri@x.id',
        '{"provider":"email"}', '{"nama":"Pendaftar","peran":"admin"}');
select pg_temp.cek('K1 pendaftar mandiri (meski meminta peran admin di metadata) → wisatawan, bukan admin',
  (select peran = 'wisatawan' from profiles where id = '00000000-0000-0000-0000-0000000ff999'));
select pg_temp.sebagai('00000000-0000-0000-0000-0000000ff999');
select pg_temp.cek('K2 wisatawan tidak melihat homestay/reservasi lewat tabel',
  pg_temp.hitung('select 1 from homestays') = 0 and pg_temp.hitung('select 1 from reservasi') = 0);

-- =====================================================================
-- L. BR-08 foto inspeksi (Storage): hanya homestay yang dikelola
-- =====================================================================
reset role;
insert into storage.objects (bucket_id, name) values
  ('inspeksi', '00000000-0000-0000-0000-00000000b001/f1.jpg'),   -- Ubud, pengelola1
  ('inspeksi', '00000000-0000-0000-0000-00000000b003/f2.jpg'),   -- Pakem, pengelola2
  ('inspeksi', 'bukan-uuid/f3.jpg');
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a011');   -- pengelola1
select pg_temp.cek('L1 pengelola1 hanya melihat foto inspeksi homestay miliknya',
  pg_temp.hitung($q$select 1 from storage.objects where bucket_id = 'inspeksi'$q$) = 1
  and pg_temp.hitung($q$select 1 from storage.objects
                        where name like '00000000-0000-0000-0000-00000000b001/%'$q$) = 1);
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a021');   -- pendamping1
select pg_temp.cek('L2 pendamping1 melihat foto homestay dampingan, bukan milik pengelola1',
  pg_temp.hitung($q$select 1 from storage.objects where bucket_id = 'inspeksi'$q$) = 1
  and pg_temp.hitung($q$select 1 from storage.objects
                        where name like '00000000-0000-0000-0000-00000000b003/%'$q$) = 1);
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a003');   -- petugas_mutu
select pg_temp.cek('L3 petugas_mutu melihat semua foto inspeksi',
  pg_temp.hitung($q$select 1 from storage.objects where bucket_id = 'inspeksi'$q$) = 3);
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a004');   -- agen1
select pg_temp.cek('L4 agen tidak melihat foto inspeksi',
  pg_temp.hitung($q$select 1 from storage.objects where bucket_id = 'inspeksi'$q$) = 0);

-- =====================================================================
-- M. UC-16 rumus dashboard_mov (WBS 3.3.7) — data terkendali di kecamatan
--    "Kec Uji" bulan Maret 2030 (trigger dimatikan sementara agar nilai
--    dibuat_oleh/atas_nama/status persis seperti yang diuji).
-- =====================================================================
reset role;
set local session_replication_role = replica;
insert into homestays (id, kode, nama, pengelola_id, desa, kecamatan, provinsi,
                       jumlah_kamar, kapasitas_maks, tarif_dasar)
values ('00000000-0000-0000-0000-0000000c0001', 'HS-UJI-0001', 'Homestay Uji',
        '00000000-0000-0000-0000-00000000a011', 'Desa Uji', 'Kec Uji', 'Bali', 2, 6, 100000);
insert into reservasi (id, kode, homestay_id, agen_id, tgl_checkin, tgl_checkout,
                       jumlah_tamu_dipesan, jumlah_tamu_datang, nama_pemesan, status,
                       qr_token, dibuat_oleh, atas_nama) values
  -- mandiri, selesai: dipesan 4 datang 3
  ('00000000-0000-0000-0000-0000000c0101', 'RSV-UJI-1', '00000000-0000-0000-0000-0000000c0001', null,
   '2030-03-03', '2030-03-05', 4, 3, 'A', 'check_out', 'uji-m1',
   '00000000-0000-0000-0000-00000000a011', '00000000-0000-0000-0000-00000000a011'),
  -- diwakilkan pendamping, lewat agen1, selesai: dipesan 2 datang 2
  ('00000000-0000-0000-0000-0000000c0102', 'RSV-UJI-2', '00000000-0000-0000-0000-0000000c0001',
   '00000000-0000-0000-0000-00000000a004',
   '2030-03-08', '2030-03-10', 2, 2, 'B', 'check_out', 'uji-m2',
   '00000000-0000-0000-0000-00000000a021', '00000000-0000-0000-0000-00000000a011'),
  -- dibatalkan (agen2): tidak dihitung
  ('00000000-0000-0000-0000-0000000c0103', 'RSV-UJI-3', '00000000-0000-0000-0000-0000000c0001',
   '00000000-0000-0000-0000-00000000a005',
   '2030-03-12', '2030-03-14', 3, null, 'C', 'dibatalkan', 'uji-m3',
   '00000000-0000-0000-0000-00000000a021', '00000000-0000-0000-0000-00000000a011'),
  -- masih dipesan, mandiri
  ('00000000-0000-0000-0000-0000000c0104', 'RSV-UJI-4', '00000000-0000-0000-0000-0000000c0001', null,
   '2030-03-18', '2030-03-20', 2, null, 'D', 'dipesan', 'uji-m4',
   '00000000-0000-0000-0000-00000000a011', '00000000-0000-0000-0000-00000000a011');
insert into pembayaran (reservasi_id, jumlah, status, diajukan_at, disetujui_at, dibayar_at) values
  ('00000000-0000-0000-0000-0000000c0101', 1, 'dibayar', now(), now(),
   timestamptz '2030-03-07 00:00 Asia/Makassar'),          -- 2 hari setelah check-out
  ('00000000-0000-0000-0000-0000000c0102', 1, 'dibayar', now(), now(),
   timestamptz '2030-03-15 00:00 Asia/Makassar');          -- 5 hari setelah check-out
insert into inspeksi (homestay_id, petugas_id, tanggal, hasil, catatan) values
  ('00000000-0000-0000-0000-0000000c0001', '00000000-0000-0000-0000-00000000a003', '2030-03-04', 'sesuai', null),
  ('00000000-0000-0000-0000-0000000c0001', '00000000-0000-0000-0000-00000000a003', '2030-03-09', 'tidak_sesuai', 'x'),
  ('00000000-0000-0000-0000-0000000c0001', '00000000-0000-0000-0000-00000000a003', '2030-03-19', 'sesuai', null);
set local session_replication_role = origin;

select pg_temp.sebagai('00000000-0000-0000-0000-00000000a001');   -- admin
create temp table m_uji as
  select * from dashboard_mov('2030-03-01', '2030-03-31') where kecamatan = 'Kec Uji';
select pg_temp.cek('M1 dashboard: satu baris Kec Uji Maret 2030, 3 reservasi (batal tidak dihitung)',
  (select count(*) = 1 and bool_and(bulan = '2030-03-01' and jumlah_reservasi = 3) from m_uji));
select pg_temp.cek('M2 selisih = Σ|dipesan−datang| / Σ dipesan = 1/6 = 16,7%',
  (select selisih_pct = 16.7 from m_uji));
select pg_temp.cek('M3 median hari bayar = median(2, 5) = 3,5',
  (select median_hari_bayar = 3.5 from m_uji));
select pg_temp.cek('M4 pelanggaran inspeksi = 1/3 = 33,3%',
  (select pct_pelanggaran = 33.3 from m_uji));
select pg_temp.cek('M5 reservasi mandiri = 2/3 = 66,7% (diwakilkan pendamping tidak mandiri)',
  (select pct_mandiri = 66.7 from m_uji));
select pg_temp.cek('M6 agen aktif = 1 agen / total agen aktif (agen reservasi batal tidak dihitung)',
  (select pct_agen_aktif = round(100.0 / (select count(*) from profiles where peran = 'agen' and aktif), 1)
   from m_uji));
select pg_temp.cek('M7 rentang tanggal: bulan di luar p_dari..p_sampai tidak ikut',
  not exists (select 1 from dashboard_mov('2030-04-01', '2030-04-30') where kecamatan = 'Kec Uji'));

-- =====================================================================
-- N. CR-01 Portal wisatawan (UC-17..UC-20 | WBS 3.3.9)
--    ff999 = pendaftar mandiri (wisatawan baru), a101..a104 = wisatawan seed
-- =====================================================================
select pg_temp.sebagai('00000000-0000-0000-0000-0000000ff999');
select pg_temp.cek('N1 wisatawan: 0 baris di semua tabel operasional, profil hanya miliknya',
  pg_temp.hitung('select 1 from musim') = 0 and pg_temp.hitung('select 1 from pengaturan') = 0
  and pg_temp.hitung('select 1 from pembayaran') = 0 and pg_temp.hitung('select 1 from inspeksi') = 0
  and pg_temp.hitung('select 1 from audit_log') = 0 and pg_temp.hitung('select 1 from ulasan') = 0
  and pg_temp.hitung('select 1 from klaim_reservasi') = 0 and pg_temp.hitung('select 1 from pendamping_assignment') = 0
  and pg_temp.hitung('select 1 from profiles') = 1);
select pg_temp.cek('N2 wisatawan: okupansi() kosong (data kapasitas hanya untuk staf)',
  pg_temp.hitung('select 1 from okupansi()') = 0);
select pg_temp.harus_ditolak('N3 wisatawan tidak bisa memanggil hitung_tarif (mengungkap % komisi)',
  $q$select * from hitung_tarif('00000000-0000-0000-0000-00000000b001', current_date + 1, current_date + 3, true)$q$);
select pg_temp.harus_ditolak('N4 wisatawan tidak bisa membuat reservasi langsung',
  $q$insert into reservasi (homestay_id, tgl_checkin, tgl_checkout, jumlah_tamu_dipesan, nama_pemesan, status)
     values ('00000000-0000-0000-0000-00000000b002', current_date + 30, current_date + 31, 1, 'x', 'dipesan')$q$);
update profiles set peran = 'admin', aktif = true where id = '00000000-0000-0000-0000-0000000ff999';
select pg_temp.cek('N5 wisatawan tidak bisa menaikkan perannya sendiri',
  (select peran = 'wisatawan' from profiles where id = '00000000-0000-0000-0000-0000000ff999'));

-- klaim & baca dipisah: fungsi STABLE memakai snapshot awal pernyataan
create temp table n6_klaim as select klaim_reservasi('seed-qr-00000000000000000000013') as id;
select pg_temp.cek('N6 klaim lewat QR berhasil → muncul di reservasi_saya',
  (select id = '00000000-0000-0000-0000-0000000f0013' from n6_klaim)
  and (select count(*) = 1 and bool_and(nama_homestay = 'Rinjani View Sembalun' and status = 'dipesan')
       from reservasi_saya()));
select pg_temp.cek('N7 klaim ulang oleh pemilik yang sama tidak error (idempoten)',
  klaim_reservasi('seed-qr-00000000000000000000013') = '00000000-0000-0000-0000-0000000f0013');
select pg_temp.cek('N8 reservasi_saya tidak punya kolom nama/HP pemesan, komisi, tamu datang',
  (select not (proargnames && array['nama_pemesan','hp_pemesan','komisi','jumlah_tamu_datang','bagian_pengelola','agen_id'])
   from pg_proc where proname = 'reservasi_saya'));
select pg_temp.harus_ditolak('N9 klaim token tidak dikenal ditolak',
  $q$select klaim_reservasi('token-palsu-0000000000000000000')$q$);
select pg_temp.harus_ditolak('N10 klaim reservasi yang dibatalkan ditolak',
  $q$select klaim_reservasi('seed-qr-00000000000000000000012')$q$);
select pg_temp.harus_ditolak('N11 ulasan sebelum check-out ditolak',
  $q$select kirim_ulasan('00000000-0000-0000-0000-0000000f0013', 5, 4)$q$);
select pg_temp.harus_ditolak('N12 kartu kenangan sebelum check-out ditolak',
  $q$select * from kartu_kenangan('00000000-0000-0000-0000-0000000f0013')$q$);

select pg_temp.sebagai('00000000-0000-0000-0000-00000000a101');   -- wisatawan1
select pg_temp.harus_ditolak('N13 QR yang sudah diklaim akun lain ditolak',
  $q$select klaim_reservasi('seed-qr-00000000000000000000013')$q$);
select pg_temp.harus_ditolak('N14 tidak bisa mengulas reservasi milik wisatawan lain',
  $q$select kirim_ulasan('00000000-0000-0000-0000-0000000f0003', 1, 1, 'jahil')$q$);
select pg_temp.harus_ditolak('N15 rating di luar 1..5 ditolak',
  $q$select kirim_ulasan('00000000-0000-0000-0000-0000000f0007', 6, 4)$q$);
select pg_temp.harus_ditolak('N16 jumlah rombongan 0 ditolak',
  $q$select kirim_ulasan('00000000-0000-0000-0000-0000000f0007', 5, 0)$q$);
select kirim_ulasan('00000000-0000-0000-0000-0000000f0007', 5, 4, 'Pemandangan Rinjani luar biasa');
select kirim_ulasan('00000000-0000-0000-0000-0000000f0007', 4, 4, '  Diubah  ');
select pg_temp.cek('N17 kirim ulasan lalu ubah → tetap 1 ulasan dengan nilai terbaru',
  (select count(*) = 1 and bool_and(rating = 4 and komentar = 'Diubah' and jumlah_rombongan = 4)
   from reservasi_saya() where reservasi_id = '00000000-0000-0000-0000-0000000f0007'));
select pg_temp.cek('N18 kartu kenangan: 3 malam, total resmi, urutan tamu desa valid',
  (select jumlah_malam = 3 and total > 0
          and tamu_ke between 1 and tamu_desa_tahun_ini and rating = 4 and nama_wisatawan = 'Maria Ulfa'
   from kartu_kenangan('00000000-0000-0000-0000-0000000f0007')));
select pg_temp.harus_ditolak('N19 kartu kenangan reservasi orang lain ditolak',
  $q$select * from kartu_kenangan('00000000-0000-0000-0000-0000000f0003')$q$);
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a103');   -- wisatawan3, check-out 72 hari lalu
select pg_temp.harus_ditolak('N20 ulasan lewat 30 hari setelah check-out ditolak',
  $q$select kirim_ulasan('00000000-0000-0000-0000-0000000f0001', 1, 4)$q$);

-- UC-18 direktori agen
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a101');
select pg_temp.cek('N21 direktori Sembalun: agen2 (profil) + agen1 (pernah pesan di Sembalun), dengan no HP',
  (select array_agg(nama order by nama) = array['Agen Lombok Explore', 'Agen Nusantara Trip']
          and bool_and(no_hp is not null) from direktori_agen('Sembalun')));
select pg_temp.cek('N22 direktori Pakem: hanya agen yang melayani Pakem (agen2)',
  (select array_agg(nama) = array['Agen Lombok Explore'] from direktori_agen('Pakem')));
reset role;
update profiles set tampil_direktori = false where id = '00000000-0000-0000-0000-00000000a004';
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a101');
select pg_temp.cek('N23 agen yang tidak setuju (tampil_direktori=false) tidak tampil',
  not exists (select 1 from direktori_agen('Sembalun') where nama = 'Agen Nusantara Trip'));
select pg_temp.sebagai(null);
select pg_temp.harus_ditolak('N24 anon tidak bisa melihat direktori agen (no HP)',
  $q$select * from direktori_agen('Ubud')$q$);
select pg_temp.harus_ditolak('N25 anon tidak bisa klaim reservasi',
  $q$select klaim_reservasi('seed-qr-00000000000000000000013')$q$);

-- publik (anon): kecamatan, rating homestay, ulasan tersamar
select pg_temp.cek('N26 anon: daftar kecamatan memuat Ubud, Pakem, Sembalun (2 homestay masing-masing)',
  (select count(*) = 3 and bool_and(jumlah_homestay = 2) from daftar_kecamatan()
   where kecamatan in ('Ubud', 'Pakem', 'Sembalun')));
select pg_temp.cek('N27 anon: rating Rinjani View = rata-rata ulasan (4 dan 4) = 4.0',
  (select rata_rating = 4.0 and jumlah_ulasan = 2 from homestay_publik('Sembalun')
   where homestay_id = '00000000-0000-0000-0000-00000000b005'));
select pg_temp.cek('N28 anon: nama pengulas disamarkan ("John M."), tanpa nama/HP pemesan',
  exists (select 1 from ulasan_publik('00000000-0000-0000-0000-00000000b005') where nama_samaran = 'John M.')
  and not exists (select 1 from ulasan_publik('00000000-0000-0000-0000-00000000b005') u
                  where u::text ilike '%0812%' or u::text ilike '%Maria Ulfa%'));

-- staf: ulasan per homestay sesuai RLS, data rombongan untuk petugas mutu
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a013');   -- pengelola3 (Sembalun)
select pg_temp.cek('N29 pengelola3 melihat 2 ulasan homestay-nya saja',
  pg_temp.hitung('select 1 from ulasan') = 2
  and pg_temp.hitung($q$select 1 from ulasan where homestay_id <> '00000000-0000-0000-0000-00000000b005'$q$) = 0);
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a004');   -- agen1
select pg_temp.cek('N30 agen tidak melihat tabel ulasan', pg_temp.hitung('select 1 from ulasan') = 0);
select pg_temp.harus_ditolak('N31 staf (agen) tidak bisa klaim reservasi wisatawan',
  $q$select klaim_reservasi('seed-qr-00000000000000000000011')$q$);
select pg_temp.cek('N32 agen tetap mendapat okupansi (regresi BR-01)',
  pg_temp.hitung('select 1 from okupansi()') > 0);
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a003');   -- petugas mutu
select pg_temp.cek('N33 petugas mutu melihat selisih rombongan vs tamu datang (John Miller: 5 vs 3)',
  exists (select 1 from ulasan u join reservasi r on r.id = u.reservasi_id
          where u.jumlah_rombongan <> r.jumlah_tamu_datang and r.id = '00000000-0000-0000-0000-0000000f0003'));
select pg_temp.sebagai('00000000-0000-0000-0000-00000000a002');   -- keuangan
select pg_temp.cek('N34 keuangan tidak melihat profil wisatawan',
  pg_temp.hitung($q$select 1 from profiles where peran = 'wisatawan'$q$) = 0);
select pg_temp.harus_ditolak('N35 ulasan tidak bisa ditulis langsung ke tabel (hanya lewat RPC)',
  $q$insert into ulasan (reservasi_id, homestay_id, wisatawan_id, rating, jumlah_rombongan)
     values ('00000000-0000-0000-0000-0000000f0004', '00000000-0000-0000-0000-00000000b002',
             '00000000-0000-0000-0000-00000000a002', 1, 1)$q$);
reset role;
select pg_temp.cek('N36 klaim & ulasan tercatat di audit_log',
  exists (select 1 from audit_log where tabel = 'klaim_reservasi' and record_id is not null
          and oleh = '00000000-0000-0000-0000-0000000ff999')
  and exists (select 1 from audit_log where tabel = 'ulasan' and aksi = 'UPDATE'
              and oleh = '00000000-0000-0000-0000-00000000a101'));

-- =====================================================================
-- RINGKASAN
-- =====================================================================
reset role;
\pset tuples_only off
\pset format aligned
\set QUIET off
select no, case when lulus then 'LULUS' else '** GAGAL **' end as hasil, uji, detail
from hasil_uji order by no;
select count(*) filter (where lulus) as lulus,
       count(*) filter (where not lulus) as gagal,
       count(*) as total
from hasil_uji;
rollback;
