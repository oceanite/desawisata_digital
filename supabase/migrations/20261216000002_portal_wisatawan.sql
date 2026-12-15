-- =====================================================================
-- DesaWisata Digital — Migrasi CR-01 (2/2): portal wisatawan
--   UC-17 Akun wisatawan & klaim reservasi lewat QR   | WBS 3.3.9
--   UC-18 Direktori agen per kecamatan                | WBS 3.3.9
--   UC-19 Ulasan terverifikasi + konfirmasi rombongan | WBS 3.3.9
--   UC-20 Kartu kenangan                              | WBS 3.3.9
--
-- Prinsip keamanan:
--   * Pendaftar mandiri = wisatawan AKTIF. Wisatawan TIDAK mendapat akses
--     tabel operasional apa pun; semua lewat RPC SECURITY DEFINER yang
--     hanya mengembalikan kolom yang aman.
--   * Kebijakan lama yang hanya memeriksa "pengguna aktif"
--     (current_role() is not null) diganti is_staf() agar tidak ikut
--     terbuka untuk wisatawan.
--   * Wisatawan tidak pernah melihat jumlah_tamu_datang, komisi, nama /
--     no HP pemesan, atau data reservasi yang tidak ia klaim.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Helper: staf koperasi = pengguna aktif selain wisatawan.
-- ---------------------------------------------------------------------
create or replace function public.is_staf()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select coalesce(public.current_role() <> 'wisatawan', false)
$$;

-- ---------------------------------------------------------------------
-- UC-17 — profil otomatis. Peran tetap HANYA dari raw_app_meta_data
-- (diisi admin_buat_pengguna); pendaftar mandiri → wisatawan aktif.
-- Metadata pengguna hanya dipakai untuk nama & no HP.
-- ---------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, nama, no_hp, peran, kecamatan, aktif)
  values (
    new.id,
    left(coalesce(nullif(trim(new.raw_user_meta_data ->> 'nama'), ''),
                  split_part(new.email, '@', 1)), 80),
    left(nullif(trim(new.raw_user_meta_data ->> 'no_hp'), ''), 20),
    coalesce((new.raw_app_meta_data ->> 'peran')::public.peran_pengguna, 'wisatawan'),
    new.raw_app_meta_data ->> 'kecamatan',
    true
  )
  on conflict (id) do nothing;
  return new;
end
$$;

-- ---------------------------------------------------------------------
-- UC-18 — persetujuan agen tampil di direktori wisatawan (opt-in).
-- Boleh diubah agen sendiri atau admin (trigger perlindungan profil
-- hanya mengunci id/peran/aktif/kecamatan).
-- ---------------------------------------------------------------------
alter table public.profiles
  add column if not exists tampil_direktori boolean not null default false;

-- ---------------------------------------------------------------------
-- Tutup akses yang sebelumnya terbuka untuk "semua pengguna aktif".
-- ---------------------------------------------------------------------
drop policy if exists musim_select on public.musim;
create policy musim_select on public.musim for select to authenticated
using (public.is_staf());

drop policy if exists pengaturan_select on public.pengaturan;
create policy pengaturan_select on public.pengaturan for select to authenticated
using (public.is_staf());

-- keuangan & petugas mutu tidak perlu melihat profil wisatawan
drop policy if exists profiles_select on public.profiles;
create policy profiles_select on public.profiles for select to authenticated
using (
  id = auth.uid()
  or public.is_admin()
  or (public.current_role() in ('keuangan', 'petugas_mutu') and peran <> 'wisatawan')
  or public.is_pendamping_for(id)
  or exists (select 1 from public.pendamping_assignment a
             where a.pengelola_id = auth.uid() and a.pendamping_id = profiles.id)
);

create or replace function public.okupansi(p_dari date default current_date - 1)
returns table (
  id                   uuid,
  homestay_id          uuid,
  tgl_checkin          date,
  tgl_checkout         date,
  jumlah_tamu_dipesan  int,
  status               public.status_reservasi
)
language sql stable security definer
set search_path = public
as $$
  select r.id, r.homestay_id, r.tgl_checkin, r.tgl_checkout,
         r.jumlah_tamu_dipesan, r.status
  from public.reservasi r
  where public.is_staf()
    and r.status in ('dipesan', 'check_in', 'perlu_tinjau')
    and r.tgl_checkout >= p_dari
$$;

-- hitung_tarif hanya dipakai trigger (SECURITY DEFINER); tidak perlu
-- dipanggil langsung oleh klien mana pun (mengungkap persen komisi).
revoke execute on function public.hitung_tarif(uuid, date, date, boolean) from authenticated;

-- ---------------------------------------------------------------------
-- UC-17 — klaim reservasi oleh wisatawan (pemegang QR).
-- Tabel terpisah: tabel reservasi & sinkronisasi aplikasi tidak berubah.
-- ---------------------------------------------------------------------
create table public.klaim_reservasi (
  id            uuid primary key default gen_random_uuid(),
  reservasi_id  uuid not null unique references public.reservasi (id),
  wisatawan_id  uuid not null references public.profiles (id),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index on public.klaim_reservasi (wisatawan_id);

-- ---------------------------------------------------------------------
-- UC-19 — ulasan terverifikasi. Hanya lewat RPC kirim_ulasan.
-- jumlah_rombongan = konfirmasi independen dari tamu, pembanding
-- jumlah_tamu_datang yang dicatat pengelola (masalah selisih 17%).
-- ---------------------------------------------------------------------
create table public.ulasan (
  id                uuid primary key default gen_random_uuid(),
  reservasi_id      uuid not null unique references public.reservasi (id),
  homestay_id       uuid not null references public.homestays (id),
  wisatawan_id      uuid not null references public.profiles (id),
  rating            smallint not null check (rating between 1 and 5),
  komentar          text check (char_length(komentar) <= 500),
  jumlah_rombongan  int not null check (jumlah_rombongan between 1 and 50),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
create index on public.ulasan (homestay_id);

create trigger zz_updated_at before insert or update on public.klaim_reservasi
  for each row execute function public.set_updated_at();
create trigger zz_updated_at before insert or update on public.ulasan
  for each row execute function public.set_updated_at();
create trigger zz_audit after insert or update or delete on public.klaim_reservasi
  for each row execute function public.tulis_audit();
create trigger zz_audit after insert or update or delete on public.ulasan
  for each row execute function public.tulis_audit();

alter table public.klaim_reservasi enable row level security;
alter table public.ulasan enable row level security;
grant select on public.klaim_reservasi, public.ulasan to authenticated;

create policy klaim_select_admin on public.klaim_reservasi for select to authenticated
using (public.is_admin());

-- staf melihat ulasan homestay yang boleh ia lihat (termasuk rombongan
-- vs tamu datang untuk petugas mutu); wisatawan lewat RPC saja
create policy ulasan_select on public.ulasan for select to authenticated
using (
  public.current_role() in ('admin', 'petugas_mutu')
  or (public.current_role() in ('pengelola', 'pendamping')
      and public.can_kelola_homestay(homestay_id))
);

-- ---------------------------------------------------------------------
-- Helper: id wisatawan saat ini (error bila bukan wisatawan aktif).
-- ---------------------------------------------------------------------
create or replace function public.wajib_wisatawan()
returns uuid
language plpgsql stable security definer
set search_path = public
as $$
begin
  if public.current_role() is distinct from 'wisatawan' then
    raise exception 'Fitur ini khusus akun wisatawan' using errcode = '42501';
  end if;
  return auth.uid();
end
$$;

-- ---------------------------------------------------------------------
-- UC-17 — daftar reservasi milik wisatawan. Tanpa nama/no HP pemesan,
-- tanpa komisi, tanpa jumlah tamu datang.
-- ---------------------------------------------------------------------
create or replace function public.reservasi_saya()
returns table (
  reservasi_id         uuid,
  kode                 text,
  homestay_id          uuid,
  nama_homestay        text,
  desa                 text,
  kecamatan            text,
  provinsi             text,
  tgl_checkin          date,
  tgl_checkout         date,
  jumlah_malam         int,
  jumlah_tamu_dipesan  int,
  status               public.status_reservasi,
  total                numeric,
  rating               smallint,
  komentar             text,
  jumlah_rombongan     int,
  bisa_diulas          boolean
)
language plpgsql stable security definer
set search_path = public
as $$
declare
  v_saya uuid := public.wajib_wisatawan();
begin
  return query
  select r.id, r.kode, h.id, h.nama, h.desa, h.kecamatan, h.provinsi,
         r.tgl_checkin, r.tgl_checkout, (r.tgl_checkout - r.tgl_checkin)::int,
         r.jumlah_tamu_dipesan, r.status, r.total,
         u.rating, u.komentar, u.jumlah_rombongan,
         r.status = 'check_out' and current_date <= r.tgl_checkout + 30
  from public.klaim_reservasi k
  join public.reservasi r on r.id = k.reservasi_id
  join public.homestays h on h.id = r.homestay_id
  left join public.ulasan u on u.reservasi_id = r.id
  where k.wisatawan_id = v_saya
  order by r.tgl_checkin desc;
end
$$;

-- ---------------------------------------------------------------------
-- UC-17 — klaim lewat token QR. Hanya pemegang QR yang tahu tokennya
-- (128-bit acak). Satu reservasi hanya untuk satu akun.
-- ---------------------------------------------------------------------
create or replace function public.klaim_reservasi(p_token text)
returns uuid
language plpgsql security definer
set search_path = public
as $$
declare
  v_saya  uuid := public.wajib_wisatawan();
  v_res   public.reservasi%rowtype;
  v_milik uuid;
begin
  select * into v_res from public.reservasi where qr_token = p_token;
  if not found then
    raise exception 'Kode QR tidak dikenal' using errcode = 'P0001';
  end if;
  if v_res.status = 'dibatalkan' then
    raise exception 'Reservasi ini sudah dibatalkan' using errcode = 'P0001';
  end if;

  select wisatawan_id into v_milik from public.klaim_reservasi where reservasi_id = v_res.id;
  if v_milik is not null and v_milik <> v_saya then
    raise exception 'Reservasi ini sudah tersimpan di akun wisatawan lain' using errcode = 'P0001';
  end if;
  if v_milik is null then
    insert into public.klaim_reservasi (reservasi_id, wisatawan_id) values (v_res.id, v_saya);
  end if;
  return v_res.id;
end
$$;

-- ---------------------------------------------------------------------
-- UC-19 — kirim / ubah ulasan. Syarat: reservasi diklaim olehnya,
-- status check_out, paling lambat 30 hari setelah check-out.
-- ---------------------------------------------------------------------
create or replace function public.kirim_ulasan(
  p_reservasi uuid, p_rating int, p_jumlah_rombongan int, p_komentar text default null)
returns uuid
language plpgsql security definer
set search_path = public
as $$
declare
  v_saya uuid := public.wajib_wisatawan();
  v_res  public.reservasi%rowtype;
  v_id   uuid;
begin
  select r.* into v_res
  from public.reservasi r
  join public.klaim_reservasi k on k.reservasi_id = r.id and k.wisatawan_id = v_saya
  where r.id = p_reservasi;
  if not found then
    raise exception 'Reservasi tidak ada di akun Anda' using errcode = 'P0001';
  end if;
  if v_res.status <> 'check_out' then
    raise exception 'Ulasan bisa dikirim setelah check-out' using errcode = 'P0001';
  end if;
  if current_date > v_res.tgl_checkout + 30 then
    raise exception 'Batas waktu ulasan (30 hari setelah check-out) sudah lewat' using errcode = 'P0001';
  end if;

  insert into public.ulasan (reservasi_id, homestay_id, wisatawan_id, rating, komentar, jumlah_rombongan)
  values (v_res.id, v_res.homestay_id, v_saya, p_rating,
          nullif(trim(p_komentar), ''), p_jumlah_rombongan)
  on conflict (reservasi_id) do update
    set rating = excluded.rating,
        komentar = excluded.komentar,
        jumlah_rombongan = excluded.jumlah_rombongan
  returning id into v_id;
  return v_id;
end
$$;

-- ---------------------------------------------------------------------
-- Publik (anon) — daftar kecamatan, ringkasan rating homestay, ulasan.
-- Nama pengulas disamarkan (nama depan + inisial), tanpa tanggal persis.
-- ---------------------------------------------------------------------
create or replace function public.daftar_kecamatan()
returns table (kecamatan text, provinsi text, jumlah_homestay int)
language sql stable security definer
set search_path = public
as $$
  select h.kecamatan, min(h.provinsi), count(*)::int
  from public.homestays h
  group by h.kecamatan
  order by min(h.provinsi), h.kecamatan
$$;

create or replace function public.homestay_publik(p_kecamatan text)
returns table (
  homestay_id uuid, nama text, desa text, kecamatan text, provinsi text,
  kapasitas_maks int, rata_rating numeric, jumlah_ulasan int
)
language sql stable security definer
set search_path = public
as $$
  select h.id, h.nama, h.desa, h.kecamatan, h.provinsi, h.kapasitas_maks,
         round(avg(u.rating), 1), count(u.id)::int
  from public.homestays h
  left join public.ulasan u on u.homestay_id = h.id
  where h.kecamatan = p_kecamatan
  group by h.id
  order by avg(u.rating) desc nulls last, h.nama
$$;

create or replace function public.ulasan_publik(p_homestay uuid, p_batas int default 5)
returns table (nama_samaran text, rating smallint, komentar text, bulan_menginap date)
language sql stable security definer
set search_path = public
as $$
  select split_part(trim(p.nama), ' ', 1)
           || coalesce(' ' || nullif(left(split_part(trim(p.nama), ' ', 2), 1), '') || '.', ''),
         u.rating, u.komentar, date_trunc('month', r.tgl_checkin)::date
  from public.ulasan u
  join public.reservasi r on r.id = u.reservasi_id
  join public.profiles p on p.id = u.wisatawan_id
  where u.homestay_id = p_homestay
  order by u.created_at desc
  limit least(greatest(p_batas, 1), 20)
$$;

-- ---------------------------------------------------------------------
-- UC-18 — direktori agen per kecamatan (wajib login: melindungi no HP
-- agen dari pengambilan massal). Kecamatan layanan = kecamatan profil
-- ∪ kecamatan homestay yang pernah ia pesan 12 bulan terakhir.
-- Hanya agen aktif yang menyetujui tampil (tampil_direktori).
-- ---------------------------------------------------------------------
create or replace function public.direktori_agen(p_kecamatan text)
returns table (agen_id uuid, nama text, no_hp text, tamu_dilayani int, rata_rating numeric)
language plpgsql stable security definer
set search_path = public
as $$
begin
  if public.current_role() is null then
    raise exception 'Masuk dulu untuk melihat kontak agen' using errcode = '42501';
  end if;
  return query
  select p.id, p.nama, p.no_hp,
         (select count(*)::int from public.reservasi r
           where r.agen_id = p.id and r.status = 'check_out'),
         (select round(avg(u.rating), 1) from public.ulasan u
            join public.reservasi r on r.id = u.reservasi_id
           where r.agen_id = p.id)
  from public.profiles p
  where p.peran = 'agen' and p.aktif and p.tampil_direktori
    and p.no_hp is not null
    and (p.kecamatan = p_kecamatan
         or exists (select 1 from public.reservasi r
                      join public.homestays h on h.id = r.homestay_id
                     where r.agen_id = p.id and h.kecamatan = p_kecamatan
                       and r.status <> 'dibatalkan'
                       and r.tgl_checkin >= current_date - 365))
  order by 4 desc, p.nama;
end
$$;

-- ---------------------------------------------------------------------
-- UC-20 — kartu kenangan: data untuk kartu yang dibagikan wisatawan.
-- "tamu ke-N" = urutan reservasi selesai di desa itu pada tahun yang sama.
-- ---------------------------------------------------------------------
create or replace function public.kartu_kenangan(p_reservasi uuid)
returns table (
  nama_wisatawan text, nama_homestay text, desa text, kecamatan text, provinsi text,
  tgl_checkin date, tgl_checkout date, jumlah_malam int, total numeric,
  tamu_ke int, tamu_desa_tahun_ini int, rating smallint
)
language plpgsql stable security definer
set search_path = public
as $$
declare
  v_saya uuid := public.wajib_wisatawan();
  v_res  public.reservasi%rowtype;
  v_hs   public.homestays%rowtype;
begin
  select r.* into v_res
  from public.reservasi r
  join public.klaim_reservasi k on k.reservasi_id = r.id and k.wisatawan_id = v_saya
  where r.id = p_reservasi;
  if not found then
    raise exception 'Reservasi tidak ada di akun Anda' using errcode = 'P0001';
  end if;
  if v_res.status <> 'check_out' then
    raise exception 'Kartu kenangan tersedia setelah check-out' using errcode = 'P0001';
  end if;
  select * into v_hs from public.homestays where id = v_res.homestay_id;

  return query
  with selesai as (
    select r.id, r.tgl_checkout, r.created_at
    from public.reservasi r
    join public.homestays h on h.id = r.homestay_id
    where h.desa = v_hs.desa and h.kecamatan = v_hs.kecamatan
      and r.status = 'check_out'
      and extract(year from r.tgl_checkout) = extract(year from v_res.tgl_checkout)
  )
  select (select p.nama from public.profiles p where p.id = v_saya),
         v_hs.nama, v_hs.desa, v_hs.kecamatan, v_hs.provinsi,
         v_res.tgl_checkin, v_res.tgl_checkout,
         (v_res.tgl_checkout - v_res.tgl_checkin)::int, v_res.total,
         (select count(*)::int from selesai s
           where (s.tgl_checkout, s.created_at, s.id)
                 <= (v_res.tgl_checkout, v_res.created_at, v_res.id)),
         (select count(*)::int from selesai),
         (select u.rating from public.ulasan u where u.reservasi_id = v_res.id);
end
$$;

-- ---------------------------------------------------------------------
-- Hak EXECUTE (fungsi baru defaultnya terbuka untuk PUBLIC → tutup dulu)
-- ---------------------------------------------------------------------
revoke execute on function
  public.is_staf(), public.wajib_wisatawan(), public.reservasi_saya(),
  public.klaim_reservasi(text), public.kirim_ulasan(uuid, int, int, text),
  public.daftar_kecamatan(), public.homestay_publik(text),
  public.ulasan_publik(uuid, int), public.direktori_agen(text),
  public.kartu_kenangan(uuid)
from public, anon;

grant execute on function
  public.is_staf(), public.reservasi_saya(), public.klaim_reservasi(text),
  public.kirim_ulasan(uuid, int, int, text), public.direktori_agen(text),
  public.kartu_kenangan(uuid)
to authenticated;

grant execute on function
  public.daftar_kecamatan(), public.homestay_publik(text), public.ulasan_publik(uuid, int)
to anon, authenticated;
