-- =====================================================================
-- DesaWisata Digital — Migrasi 4: RPC
--   verifikasi_qr        UC-12 | WBS 3.3.3  (anon, halaman publik)
--   okupansi             UC-02 | WBS 3.3.2  (BR-01 validasi offline di klien)
--   dashboard_mov        UC-16 | WBS 3.3.7  (admin)
--   admin_buat_pengguna  UC-15 | WBS 3.3.1  (admin)
--   admin_set_password   UC-15 | WBS 3.3.1  (admin)
-- =====================================================================

-- ---------------------------------------------------------------------
-- UC-12 | WBS 3.3.3 — verifikasi QR publik. BR-08: TIDAK mengembalikan
-- nama / no HP pemesan, agen, atau nilai uang. Token 128-bit acak →
-- tidak praktis ditebak. Token tak dikenal → satu baris terverifikasi=false.
-- ---------------------------------------------------------------------
create or replace function public.verifikasi_qr(token text)
returns table (
  nama_homestay  text,
  desa           text,
  kecamatan      text,
  tgl_checkin    date,
  tgl_checkout   date,
  status         public.status_reservasi,
  terverifikasi  boolean
)
language plpgsql stable security definer
set search_path = public
as $$
#variable_conflict use_column
begin
  return query
  select h.nama, h.desa, h.kecamatan, r.tgl_checkin, r.tgl_checkout, r.status,
         r.status in ('dipesan', 'check_in', 'check_out')
  from public.reservasi r
  join public.homestays h on h.id = r.homestay_id
  where r.qr_token = verifikasi_qr.token
    and length(coalesce(verifikasi_qr.token, '')) >= 16;

  if not found then
    return query select null::text, null::text, null::text, null::date, null::date,
                        null::public.status_reservasi, false;
  end if;
end
$$;

-- ---------------------------------------------------------------------
-- UC-02 | WBS 3.3.2 — okupansi anonim untuk validasi kapasitas BR-01
-- di klien saat offline. Agen tidak boleh melihat reservasi pihak lain
-- (privasi), jadi yang dikirim hanya id, homestay, tanggal, jumlah tamu.
-- ---------------------------------------------------------------------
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
  where public.current_role() is not null
    and r.status in ('dipesan', 'check_in', 'perlu_tinjau')
    and r.tgl_checkout >= p_dari
$$;

-- ---------------------------------------------------------------------
-- UC-16 | WBS 3.3.7 — Dashboard Measure of Value per kecamatan & bulan.
--   selisih_pct       = Σ|dipesan−datang| / Σ dipesan × 100
--                       (reservasi check_out, bulan = bulan tgl_checkout)
--   median_hari_bayar = median(dibayar_at − tgl_checkout) dalam hari
--                       (pembayaran dibayar, bulan = bulan tgl_checkout)
--   pct_pelanggaran   = inspeksi tidak_sesuai / total inspeksi × 100
--                       (bulan = bulan tanggal inspeksi)
--   pct_mandiri       = reservasi dibuat_oleh = atas_nama / total × 100
--                       (bulan = bulan tgl_checkin, kecuali dibatalkan)
--   pct_agen_aktif    = agen dg ≥1 reservasi di kecamatan itu bulan itu
--                       / total agen aktif × 100
-- ---------------------------------------------------------------------
create or replace function public.dashboard_mov(
  p_dari date default null,
  p_sampai date default null
)
returns table (
  kecamatan          text,
  bulan              date,
  jumlah_reservasi   bigint,
  selisih_pct        numeric,
  median_hari_bayar  numeric,
  pct_pelanggaran    numeric,
  pct_mandiri        numeric,
  pct_agen_aktif     numeric
)
language plpgsql stable security definer
set search_path = public
as $$
#variable_conflict use_column
declare
  v_total_agen int;
begin
  if not public.is_admin() then
    raise exception 'UC-16: dashboard hanya untuk admin' using errcode = '42501';
  end if;

  select count(*) into v_total_agen
  from public.profiles where peran = 'agen' and aktif;

  return query
  with rv as (
    select h.kecamatan as kec, r.*
    from public.reservasi r
    join public.homestays h on h.id = r.homestay_id
  ),
  ins as (
    select h.kecamatan as kec, i.*
    from public.inspeksi i
    join public.homestays h on h.id = i.homestay_id
  ),
  grid as (
    select distinct kec, date_trunc('month', tgl_checkin)::date as bln from rv
    union
    select kec, date_trunc('month', tgl_checkout)::date from rv where status = 'check_out'
    union
    select kec, date_trunc('month', tanggal)::date from ins
  ),
  m_res as (
    select kec, date_trunc('month', tgl_checkin)::date as bln,
           count(*) as n,
           count(*) filter (where dibuat_oleh = atas_nama) as n_mandiri,
           count(distinct agen_id) as n_agen
    from rv where status <> 'dibatalkan'
    group by 1, 2
  ),
  m_selisih as (
    select kec, date_trunc('month', tgl_checkout)::date as bln,
           sum(abs(jumlah_tamu_dipesan - coalesce(jumlah_tamu_datang, 0)))::numeric
             / nullif(sum(jumlah_tamu_dipesan), 0) * 100 as selisih
    from rv where status = 'check_out'
    group by 1, 2
  ),
  m_bayar as (
    select rv.kec, date_trunc('month', rv.tgl_checkout)::date as bln,
           percentile_cont(0.5) within group (
             order by extract(epoch from (p.dibayar_at
               - (rv.tgl_checkout::timestamp at time zone 'Asia/Makassar'))) / 86400.0
           ) as median_hari
    from rv join public.pembayaran p on p.reservasi_id = rv.id
    where p.status = 'dibayar' and p.dibayar_at is not null
    group by 1, 2
  ),
  m_ins as (
    select kec, date_trunc('month', tanggal)::date as bln,
           count(*) filter (where hasil = 'tidak_sesuai')::numeric
             / nullif(count(*), 0) * 100 as pelanggaran
    from ins group by 1, 2
  )
  select g.kec,
         g.bln,
         coalesce(mr.n, 0),
         round(ms.selisih, 1),
         round(mb.median_hari::numeric, 1),
         round(mi.pelanggaran, 1),
         round(mr.n_mandiri::numeric / nullif(mr.n, 0) * 100, 1),
         round(coalesce(mr.n_agen, 0)::numeric / nullif(v_total_agen, 0) * 100, 1)
  from grid g
  left join m_res mr     on mr.kec = g.kec and mr.bln = g.bln
  left join m_selisih ms on ms.kec = g.kec and ms.bln = g.bln
  left join m_bayar mb   on mb.kec = g.kec and mb.bln = g.bln
  left join m_ins mi     on mi.kec = g.kec and mi.bln = g.bln
  where (p_dari is null or g.bln >= date_trunc('month', p_dari)::date)
    and (p_sampai is null or g.bln <= p_sampai)
  order by g.bln desc, g.kec;
end
$$;

-- ---------------------------------------------------------------------
-- UC-15 | WBS 3.3.1 — admin membuat akun (email+password) beserta peran.
-- Peran ditulis ke raw_app_meta_data → trigger handle_new_user membuat
-- profil AKTIF. Butuh koneksi (pembuatan akun tidak bisa offline).
-- ---------------------------------------------------------------------
create or replace function public.admin_buat_pengguna(
  p_email     text,
  p_password  text,
  p_nama      text,
  p_peran     public.peran_pengguna,
  p_no_hp     text default null,
  p_kecamatan text default null,
  p_id        uuid default null
)
returns uuid
language plpgsql security definer
set search_path = public, extensions
as $$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
  v_email text := lower(btrim(p_email));
begin
  if auth.uid() is not null and not public.is_admin() then
    raise exception 'UC-15: hanya admin yang boleh membuat pengguna' using errcode = '42501';
  end if;
  if length(coalesce(p_password, '')) < 8 then
    raise exception 'Password minimal 8 karakter';
  end if;
  if exists (select 1 from auth.users where email = v_email) then
    raise exception 'Email % sudah terdaftar', v_email;
  end if;

  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change
  ) values (
    '00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated',
    v_email, extensions.crypt(p_password, extensions.gen_salt('bf')), now(),
    jsonb_build_object('provider', 'email', 'providers', jsonb_build_array('email'),
                       'peran', p_peran, 'kecamatan', p_kecamatan),
    jsonb_build_object('nama', p_nama, 'no_hp', p_no_hp),
    now(), now(), '', '', '', ''
  );

  insert into auth.identities (
    id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
  ) values (
    gen_random_uuid(), v_id, v_id::text,
    jsonb_build_object('sub', v_id::text, 'email', v_email, 'email_verified', true),
    'email', now(), now(), now()
  );

  return v_id;
end
$$;

create or replace function public.admin_set_password(p_user uuid, p_password text)
returns void
language plpgsql security definer
set search_path = public, extensions
as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    raise exception 'UC-15: hanya admin' using errcode = '42501';
  end if;
  if length(coalesce(p_password, '')) < 8 then
    raise exception 'Password minimal 8 karakter';
  end if;
  update auth.users
     set encrypted_password = extensions.crypt(p_password, extensions.gen_salt('bf')),
         updated_at = now()
   where id = p_user;
end
$$;

-- ---------- hak EXECUTE ----------
revoke execute on function
  public.verifikasi_qr(text), public.okupansi(date), public.dashboard_mov(date, date),
  public.admin_buat_pengguna(text, text, text, public.peran_pengguna, text, text, uuid),
  public.admin_set_password(uuid, text)
from public;

grant execute on function public.verifikasi_qr(text) to anon, authenticated;
grant execute on function public.okupansi(date) to authenticated;
grant execute on function public.dashboard_mov(date, date) to authenticated;
grant execute on function
  public.admin_buat_pengguna(text, text, text, public.peran_pengguna, text, text, uuid),
  public.admin_set_password(uuid, text)
to authenticated;
