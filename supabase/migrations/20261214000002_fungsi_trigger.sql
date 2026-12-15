-- =====================================================================
-- DesaWisata Digital — Migrasi 2: fungsi helper & trigger aturan bisnis
-- BR-02, BR-03, BR-04, BR-05, BR-06, BR-07 ditegakkan DI SERVER.
-- Konvensi pesan error: diawali kode aturan ("BR-04: ...") agar klien
-- dapat menampilkannya apa adanya saat sinkronisasi ditolak (UC-04).
--
-- "Konteks sistem" = auth.uid() IS NULL (SQL editor / service_role /
-- seed). Peran anon tidak punya hak tabel sama sekali, jadi konteks ini
-- hanya bisa dicapai pihak tepercaya.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Helper peran (dipakai RLS). SECURITY DEFINER agar tidak rekursif
-- terhadap RLS tabel profiles. Selalu panggil dengan prefiks skema:
-- public.current_role() — "current_role" tanpa prefiks adalah kata
-- kunci SQL bawaan.
-- ---------------------------------------------------------------------
create or replace function public.current_role()
returns public.peran_pengguna
language sql stable security definer
set search_path = public
as $$
  select p.peran from public.profiles p where p.id = auth.uid() and p.aktif
$$;

create or replace function public.is_admin()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select coalesce(public.current_role() = 'admin', false)
$$;

-- UC-13 | WBS 3.3.2 — apakah user saat ini pendamping aktif untuk pengelola tsb.
create or replace function public.is_pendamping_for(pengelola uuid)
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.pendamping_assignment a
    join public.profiles p on p.id = a.pendamping_id
    where a.pendamping_id = auth.uid()
      and a.pengelola_id = pengelola
      and p.aktif and p.peran = 'pendamping'
  )
$$;

-- Boleh "mengelola" (tulis reservasi/pembayaran) homestay ini?
-- pengelola pemilik, pendamping yang ditugaskan, atau admin.
create or replace function public.can_kelola_homestay(p_homestay uuid)
returns boolean
language sql stable security definer
set search_path = public
as $$
  select public.is_admin() or exists (
    select 1 from public.homestays h
    where h.id = p_homestay
      and (
        (h.pengelola_id = auth.uid() and public.current_role() = 'pengelola')
        or public.is_pendamping_for(h.pengelola_id)
      )
  )
$$;

-- ---------------------------------------------------------------------
-- updated_at (semua tabel): selalu jam server.
-- Nama trigger diawali "zz_" agar berjalan TERAKHIR di antara trigger
-- BEFORE (PostgreSQL menjalankannya berurutan alfabetis).
-- ---------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'INSERT' then
    new.created_at := coalesce(new.created_at, now());
  else
    new.created_at := old.created_at;
  end if;
  new.updated_at := now();
  return new;
end
$$;

do $$
declare t text;
begin
  foreach t in array array['profiles', 'pendamping_assignment', 'homestays',
                           'musim', 'pengaturan', 'reservasi', 'pembayaran',
                           'inspeksi']
  loop
    execute format(
      'create trigger zz_updated_at before insert or update on public.%I
         for each row execute function public.set_updated_at()', t);
  end loop;
end
$$;

-- ---------------------------------------------------------------------
-- UC-15 | WBS 3.3.1 — profil otomatis untuk setiap user auth baru.
-- Peran HANYA diambil dari raw_app_meta_data (tidak bisa diisi sendiri
-- oleh pengguna lewat signUp). Pendaftar mandiri → pengelola NONAKTIF
-- sampai diaktifkan admin.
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
    coalesce(nullif(new.raw_user_meta_data ->> 'nama', ''), split_part(new.email, '@', 1)),
    new.raw_user_meta_data ->> 'no_hp',
    coalesce((new.raw_app_meta_data ->> 'peran')::public.peran_pengguna, 'pengelola'),
    new.raw_app_meta_data ->> 'kecamatan',
    (new.raw_app_meta_data ? 'peran')
  )
  on conflict (id) do nothing;
  return new;
end
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Non-admin hanya boleh mengubah nama & no_hp miliknya sendiri.
create or replace function public.profiles_lindungi_kolom()
returns trigger
language plpgsql
as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    new.id        := old.id;
    new.peran     := old.peran;
    new.aktif     := old.aktif;
    new.kecamatan := old.kecamatan;
  end if;
  return new;
end
$$;

create trigger a10_profiles_lindungi
  before update on public.profiles
  for each row execute function public.profiles_lindungi_kolom();

-- ---------------------------------------------------------------------
-- UC-01 / UC-10 / UC-05 — perlindungan kolom homestay.
--   kapasitas_maks & jumlah_kamar : petugas_mutu / admin (UC-10)
--   tarif_dasar                   : admin (UC-05)
--   pengelola_id, kode            : admin
-- Kolom yang tidak berhak diubah DIKEMBALIKAN ke nilai lama (bukan error)
-- agar sinkronisasi offline dengan data basi tidak macet (last-write-wins
-- hanya untuk kolom yang memang boleh diubah peran tersebut).
-- ---------------------------------------------------------------------
create or replace function public.homestays_sebelum_tulis()
returns trigger
language plpgsql
as $$
declare
  v_role public.peran_pengguna := public.current_role();
begin
  if tg_op = 'INSERT' then
    -- kode unik: bila dua perangkat offline kebetulan membuat kode sama
    if exists (select 1 from public.homestays where kode = new.kode and id <> new.id) then
      new.kode := new.kode || '-' || upper(left(replace(new.id::text, '-', ''), 4));
    end if;
    return new;
  end if;

  if auth.uid() is null or v_role = 'admin' then
    return new;
  end if;

  new.id := old.id;
  new.kode := old.kode;
  new.pengelola_id := old.pengelola_id;
  if v_role is distinct from 'admin' then
    new.tarif_dasar := old.tarif_dasar;
  end if;
  if v_role is distinct from 'petugas_mutu' then
    new.kapasitas_maks := old.kapasitas_maks;
    new.jumlah_kamar := old.jumlah_kamar;
  else
    -- petugas_mutu hanya boleh kapasitas & jumlah kamar
    new.nama := old.nama;
    new.desa := old.desa;
    new.kecamatan := old.kecamatan;
    new.provinsi := old.provinsi;
    new.lat := old.lat;
    new.lng := old.lng;
  end if;
  return new;
end
$$;

create trigger a10_homestays_sebelum_tulis
  before insert or update on public.homestays
  for each row execute function public.homestays_sebelum_tulis();

-- ---------------------------------------------------------------------
-- BR-03 | UC-06 | WBS 3.3.5 — perhitungan tarif resmi.
--   total  = tarif_dasar × jumlah_malam × faktor_musim
--            (faktor TERTINGGI dari musim yang beririsan dg malam inap,
--             default 1.0)
--   komisi = total × persen_komisi/100 bila ada agen, selain itu 0
--   bagian_pengelola = total − komisi
-- Klien menghitung rumus yang sama untuk tampilan offline.
-- ---------------------------------------------------------------------
create or replace function public.hitung_tarif(
  p_homestay uuid, p_checkin date, p_checkout date, p_ada_agen boolean,
  out total numeric, out komisi numeric, out bagian_pengelola numeric,
  out faktor numeric, out jumlah_malam int, out tarif_dasar numeric,
  out persen_komisi numeric)
language plpgsql stable security definer
set search_path = public
as $$
begin
  select h.tarif_dasar into tarif_dasar from public.homestays h where h.id = p_homestay;
  jumlah_malam := p_checkout - p_checkin;
  -- malam inap = tanggal p_checkin .. p_checkout-1
  select coalesce(max(m.faktor), 1.0) into faktor
  from public.musim m
  where m.tanggal_mulai <= p_checkout - 1
    and m.tanggal_selesai >= p_checkin;
  select coalesce((select s.persen_komisi_default from public.pengaturan s
                   order by s.created_at limit 1), 10)
    into persen_komisi;

  total := round(coalesce(tarif_dasar, 0) * jumlah_malam * faktor, 2);
  komisi := case when p_ada_agen then round(total * persen_komisi / 100, 2) else 0 end;
  bagian_pengelola := total - komisi;
end
$$;

-- ---------------------------------------------------------------------
-- RESERVASI — BEFORE INSERT
--   identitas pembuat (UC-13), BR-02 tanggal lampau, BR-03 tarif,
--   BR-07 konflik kapasitas → 'perlu_tinjau' (tidak ditolak/dihapus).
-- ---------------------------------------------------------------------
create or replace function public.reservasi_sebelum_insert()
returns trigger
language plpgsql security definer
set search_path = public
as $$
declare
  v_uid   uuid := auth.uid();
  v_role  public.peran_pengguna := public.current_role();
  v_hs    public.homestays%rowtype;
  v_tarif record;
  v_terisi int;
  v_hari_ini date;
begin
  -- Pengiriman ulang (upsert dengan id yang sudah ada): biarkan jalur
  -- UPDATE yang menangani; jangan hitung kapasitas dua kali.
  if exists (select 1 from public.reservasi where id = new.id) then
    return new;
  end if;

  -- kunci baris homestay → insert bersamaan untuk homestay yang sama
  -- diproses berurutan (BR-07 tetap konsisten).
  select * into v_hs from public.homestays where id = new.homestay_id for update;
  if not found then
    raise exception 'Homestay % tidak ditemukan', new.homestay_id;
  end if;

  if v_uid is not null then
    new.dibuat_oleh := v_uid;
    case v_role
      when 'agen' then
        new.agen_id := v_uid;
        new.atas_nama := v_uid;
      when 'pengelola' then
        new.atas_nama := v_uid;
      when 'pendamping' then
        new.atas_nama := v_hs.pengelola_id;          -- UC-13
      else
        new.atas_nama := coalesce(new.atas_nama, v_hs.pengelola_id);
    end case;

    if new.status is distinct from 'dipesan' then
      raise exception 'BR-04: reservasi baru harus berstatus dipesan (diterima: %)', new.status;
    end if;
    new.jumlah_tamu_datang := null;

    -- BR-02: tanggal lampau hanya admin. Acuan = tanggal reservasi dibuat
    -- di perangkat (offline), dibatasi tidak lebih maju dari jam server,
    -- toleransi 1 hari untuk beda zona waktu WIB/WITA.
    v_hari_ini := (least(coalesce(new.created_at, now()), now())
                   at time zone 'Asia/Makassar')::date;
    if v_role is distinct from 'admin' and new.tgl_checkin < v_hari_ini - 1 then
      raise exception 'BR-02: tanggal check-in % sudah lewat; hanya admin yang boleh', new.tgl_checkin;
    end if;
  end if;

  if new.agen_id is not null and not exists (
       select 1 from public.profiles where id = new.agen_id and peran = 'agen') then
    raise exception 'agen_id % bukan akun agen', new.agen_id;
  end if;

  -- kode unik (antisipasi tabrakan antar-perangkat offline)
  if exists (select 1 from public.reservasi where kode = new.kode) then
    new.kode := new.kode || '-' || upper(left(replace(new.id::text, '-', ''), 4));
  end if;
  if new.qr_token is null or length(new.qr_token) < 16 then
    new.qr_token := encode(extensions.gen_random_bytes(16), 'hex');
  end if;

  -- BR-03: nilai resmi dihitung ulang di server
  select * into v_tarif
  from public.hitung_tarif(new.homestay_id, new.tgl_checkin, new.tgl_checkout,
                           new.agen_id is not null);
  new.total := v_tarif.total;
  new.komisi := v_tarif.komisi;
  new.bagian_pengelola := v_tarif.bagian_pengelola;

  -- BR-07: konflik kapasitas (mis. dua perangkat offline) → perlu_tinjau
  if new.status in ('dipesan', 'check_in', 'perlu_tinjau') then
    select coalesce(sum(r.jumlah_tamu_dipesan), 0) into v_terisi
    from public.reservasi r
    where r.homestay_id = new.homestay_id
      and r.status in ('dipesan', 'check_in', 'perlu_tinjau')
      and r.tgl_checkin < new.tgl_checkout
      and r.tgl_checkout > new.tgl_checkin;
    if v_terisi + new.jumlah_tamu_dipesan > v_hs.kapasitas_maks then
      new.status := 'perlu_tinjau';
    end if;
  end if;

  return new;
end
$$;

create trigger a10_reservasi_sebelum_insert
  before insert on public.reservasi
  for each row execute function public.reservasi_sebelum_insert();

-- ---------------------------------------------------------------------
-- RESERVASI — BEFORE UPDATE
--   BR-04 mesin status:
--     dipesan → check_in → check_out
--     dipesan → dibatalkan
--     perlu_tinjau → dipesan | dibatalkan   (admin saja)
--   Transisi lain DITOLAK. Kolom identitas tidak dapat diubah.
-- ---------------------------------------------------------------------
create or replace function public.reservasi_sebelum_update()
returns trigger
language plpgsql security definer
set search_path = public
as $$
declare
  v_role  public.peran_pengguna := public.current_role();
  v_sistem boolean := auth.uid() is null;
  v_tarif record;
begin
  -- kolom identitas & keamanan tidak boleh berubah
  new.id          := old.id;
  new.kode        := old.kode;
  new.homestay_id := old.homestay_id;
  new.agen_id     := old.agen_id;
  new.dibuat_oleh := old.dibuat_oleh;
  new.atas_nama   := old.atas_nama;
  new.qr_token    := old.qr_token;

  if new.status is distinct from old.status then
    if not (
         (old.status = 'dipesan'      and new.status in ('check_in', 'dibatalkan'))
      or (old.status = 'check_in'     and new.status = 'check_out')
      or (old.status = 'perlu_tinjau' and new.status in ('dipesan', 'dibatalkan')
                                      and (v_sistem or v_role = 'admin'))
    ) then
      raise exception 'BR-04: transisi status % → % tidak sah', old.status, new.status
        using errcode = 'P0001';
    end if;
  end if;

  if new.status in ('check_in', 'check_out') and new.jumlah_tamu_datang is null then
    raise exception 'BR-04: jumlah tamu datang wajib diisi saat check-in';
  end if;

  -- Tanggal & jumlah tamu hanya bisa diubah selama belum check-in.
  if old.status not in ('dipesan', 'perlu_tinjau') then
    new.tgl_checkin := old.tgl_checkin;
    new.tgl_checkout := old.tgl_checkout;
    new.jumlah_tamu_dipesan := old.jumlah_tamu_dipesan;
  end if;

  -- BR-03: nilai uang tidak pernah diterima dari klien; hitung ulang
  -- hanya jika tanggal berubah, selain itu bekukan nilai lama.
  if new.tgl_checkin is distinct from old.tgl_checkin
     or new.tgl_checkout is distinct from old.tgl_checkout then
    select * into v_tarif
    from public.hitung_tarif(new.homestay_id, new.tgl_checkin, new.tgl_checkout,
                             new.agen_id is not null);
    new.total := v_tarif.total;
    new.komisi := v_tarif.komisi;
    new.bagian_pengelola := v_tarif.bagian_pengelola;
  else
    new.total := old.total;
    new.komisi := old.komisi;
    new.bagian_pengelola := old.bagian_pengelola;
  end if;

  return new;
end
$$;

create trigger a10_reservasi_sebelum_update
  before update on public.reservasi
  for each row execute function public.reservasi_sebelum_update();

-- ---------------------------------------------------------------------
-- PEMBAYARAN — BR-05
--   diajukan → disetujui → dibayar ; diajukan → ditolak ; ditolak → diajukan
--   Pengajuan hanya bila reservasi sudah check_out.
--   Stempel waktu & penyetuju diisi server.
-- ---------------------------------------------------------------------
create or replace function public.pembayaran_sebelum_insert()
returns trigger
language plpgsql security definer
set search_path = public
as $$
declare
  v_res public.reservasi%rowtype;
begin
  if exists (select 1 from public.pembayaran where id = new.id) then
    return new;     -- pengiriman ulang
  end if;

  select * into v_res from public.reservasi where id = new.reservasi_id;
  if not found then
    raise exception 'Reservasi % tidak ditemukan', new.reservasi_id;
  end if;
  if v_res.status <> 'check_out' then
    raise exception 'BR-05: pencairan hanya bisa diajukan setelah check-out (status reservasi: %)', v_res.status
      using errcode = 'P0001';
  end if;

  new.jumlah := v_res.bagian_pengelola;

  if auth.uid() is not null then
    if new.status is distinct from 'diajukan' then
      raise exception 'BR-05: pembayaran baru harus berstatus diajukan';
    end if;
    new.diajukan_at := now();
    new.disetujui_at := null;
    new.disetujui_oleh := null;
    new.dibayar_at := null;
    new.alasan_tolak := null;
  else
    new.diajukan_at := coalesce(new.diajukan_at, now());
  end if;
  return new;
end
$$;

create trigger a10_pembayaran_sebelum_insert
  before insert on public.pembayaran
  for each row execute function public.pembayaran_sebelum_insert();

create or replace function public.pembayaran_sebelum_update()
returns trigger
language plpgsql security definer
set search_path = public
as $$
declare
  v_role   public.peran_pengguna := public.current_role();
  v_sistem boolean := auth.uid() is null;
  v_keu    boolean := v_sistem or v_role in ('keuangan', 'admin');
  v_pemilik boolean := v_sistem or v_role in ('pengelola', 'pendamping', 'admin');
begin
  new.id := old.id;
  new.reservasi_id := old.reservasi_id;
  new.jumlah := old.jumlah;
  -- stempel hanya diubah server sesuai transisi di bawah
  new.diajukan_at := old.diajukan_at;
  new.disetujui_at := old.disetujui_at;
  new.disetujui_oleh := old.disetujui_oleh;
  new.dibayar_at := old.dibayar_at;

  if new.status is not distinct from old.status then
    new.alasan_tolak := old.alasan_tolak;
    return new;
  end if;

  if old.status = 'diajukan' and new.status = 'disetujui' and v_keu then
    new.disetujui_at := now();
    new.disetujui_oleh := auth.uid();
    new.alasan_tolak := null;
  elsif old.status = 'disetujui' and new.status = 'dibayar' and v_keu then
    new.dibayar_at := now();
  elsif old.status = 'diajukan' and new.status = 'ditolak' and v_keu then
    if coalesce(btrim(new.alasan_tolak), '') = '' then
      raise exception 'BR-05: alasan penolakan wajib diisi' using errcode = 'P0001';
    end if;
    new.disetujui_oleh := auth.uid();
  elsif old.status = 'ditolak' and new.status = 'diajukan' and v_pemilik then
    new.diajukan_at := now();
    new.disetujui_at := null;
    new.disetujui_oleh := null;
    new.alasan_tolak := null;
    new.jumlah := (select bagian_pengelola from public.reservasi where id = old.reservasi_id);
  else
    raise exception 'BR-05: transisi pembayaran % → % tidak sah untuk peran %',
      old.status, new.status, coalesce(v_role::text, 'sistem')
      using errcode = 'P0001';
  end if;
  return new;
end
$$;

create trigger a10_pembayaran_sebelum_update
  before update on public.pembayaran
  for each row execute function public.pembayaran_sebelum_update();

-- ---------------------------------------------------------------------
-- UC-11 — petugas inspeksi = pengguna yang mencatat.
-- ---------------------------------------------------------------------
create or replace function public.inspeksi_sebelum_tulis()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'UPDATE' then
    new.id := old.id;
    new.petugas_id := old.petugas_id;
  elsif auth.uid() is not null and not public.is_admin() then
    new.petugas_id := auth.uid();
  end if;
  return new;
end
$$;

create trigger a10_inspeksi_sebelum_tulis
  before insert or update on public.inspeksi
  for each row execute function public.inspeksi_sebelum_tulis();

-- ---------------------------------------------------------------------
-- BR-06 | WBS 3.3.8 — audit log append-only.
-- ---------------------------------------------------------------------
create or replace function public.tulis_audit()
returns trigger
language plpgsql security definer
set search_path = public
as $$
begin
  insert into public.audit_log (tabel, record_id, aksi, oleh, nilai_lama, nilai_baru)
  values (
    tg_table_name,
    case when tg_op = 'DELETE' then old.id else new.id end,
    tg_op,
    auth.uid(),
    case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end,
    case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end
  );
  return null;
end
$$;

do $$
declare t text;
begin
  foreach t in array array['reservasi', 'pembayaran', 'homestays', 'musim', 'pengaturan']
  loop
    execute format(
      'create trigger zz_audit after insert or update or delete on public.%I
         for each row execute function public.tulis_audit()', t);
  end loop;
end
$$;

create or replace function public.audit_log_tolak_ubah()
returns trigger
language plpgsql
as $$
begin
  raise exception 'BR-06: audit_log bersifat append-only; % tidak diizinkan', tg_op
    using errcode = '42501';
end
$$;

create trigger audit_log_tanpa_update_delete
  before update or delete on public.audit_log
  for each row execute function public.audit_log_tolak_ubah();

create trigger audit_log_tanpa_truncate
  before truncate on public.audit_log
  for each statement execute function public.audit_log_tolak_ubah();
