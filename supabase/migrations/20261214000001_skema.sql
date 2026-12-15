-- =====================================================================
-- DesaWisata Digital — Migrasi 1: skema, enum, tabel
-- WBS 3.3.1–3.3.8 (fondasi data semua UC)
-- Semua id uuid dibuat di KLIEN (offline-first); server hanya default
-- cadangan. updated_at selalu di-set server (lihat migrasi 2).
-- =====================================================================

create extension if not exists pgcrypto with schema extensions;

-- ---------- ENUM ----------
create type public.peran_pengguna as enum
  ('pengelola', 'pendamping', 'agen', 'keuangan', 'petugas_mutu', 'admin');

create type public.status_reservasi as enum
  ('dipesan', 'check_in', 'check_out', 'dibatalkan', 'perlu_tinjau');

create type public.status_pembayaran as enum
  ('diajukan', 'disetujui', 'ditolak', 'dibayar');

create type public.hasil_inspeksi as enum ('sesuai', 'tidak_sesuai');

-- ---------- PROFIL & PENUGASAN (UC-15) ----------
create table public.profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  nama        text not null,
  no_hp       text,
  peran       public.peran_pengguna not null default 'pengelola',
  kecamatan   text,
  aktif       boolean not null default false,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

create table public.pendamping_assignment (
  id             uuid primary key default gen_random_uuid(),
  pendamping_id  uuid not null references public.profiles (id) on delete cascade,
  pengelola_id   uuid not null references public.profiles (id) on delete cascade,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (pendamping_id, pengelola_id)
);

-- ---------- HOMESTAY (UC-01, UC-10) ----------
create table public.homestays (
  id              uuid primary key default gen_random_uuid(),
  kode            text not null unique,              -- mis. HS-BLI-0001
  nama            text not null,
  pengelola_id    uuid not null references public.profiles (id),
  desa            text not null,
  kecamatan       text not null,
  provinsi        text not null,
  lat             double precision,
  lng             double precision,
  jumlah_kamar    int not null check (jumlah_kamar > 0),
  kapasitas_maks  int not null check (kapasitas_maks > 0),
  tarif_dasar     numeric(14, 2) not null check (tarif_dasar >= 0),
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);
create index homestays_pengelola_idx on public.homestays (pengelola_id);
create index homestays_kecamatan_idx on public.homestays (kecamatan);

-- ---------- TARIF: MUSIM & PENGATURAN (UC-05) ----------
create table public.musim (
  id               uuid primary key default gen_random_uuid(),
  nama             text not null,
  tanggal_mulai    date not null,
  tanggal_selesai  date not null,
  faktor           numeric(6, 3) not null default 1.0 check (faktor > 0),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  check (tanggal_selesai >= tanggal_mulai)
);

create table public.pengaturan (
  id                       uuid primary key default gen_random_uuid(),
  persen_komisi_default    numeric(5, 2) not null default 10
                           check (persen_komisi_default between 0 and 100),
  batas_hari_approval      int not null default 2 check (batas_hari_approval > 0),
  created_at               timestamptz not null default now(),
  updated_at               timestamptz not null default now()
);

-- ---------- RESERVASI (UC-02, UC-03, UC-12, UC-13) ----------
create table public.reservasi (
  id                   uuid primary key default gen_random_uuid(),
  kode                 text not null unique,         -- mis. RSV-20270104-0001
  homestay_id          uuid not null references public.homestays (id),
  agen_id              uuid references public.profiles (id),
  tgl_checkin          date not null,
  tgl_checkout         date not null,
  jumlah_tamu_dipesan  int not null check (jumlah_tamu_dipesan > 0),
  jumlah_tamu_datang   int check (jumlah_tamu_datang >= 0),
  nama_pemesan         text not null,
  hp_pemesan           text,
  total                numeric(14, 2) not null default 0,
  komisi               numeric(14, 2) not null default 0,
  bagian_pengelola     numeric(14, 2) not null default 0,
  status               public.status_reservasi not null default 'dipesan',
  qr_token             text not null unique
                       default encode(extensions.gen_random_bytes(16), 'hex'),
  dibuat_oleh          uuid references public.profiles (id),
  atas_nama            uuid references public.profiles (id),
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now(),
  -- BR-02: tanggal check-out harus setelah check-in
  constraint reservasi_tanggal_valid check (tgl_checkout > tgl_checkin)
);
create index reservasi_homestay_tgl_idx
  on public.reservasi (homestay_id, tgl_checkin, tgl_checkout);
create index reservasi_agen_idx on public.reservasi (agen_id);
create index reservasi_updated_idx on public.reservasi (updated_at);

-- ---------- PEMBAYARAN (UC-07, UC-08, UC-09) ----------
create table public.pembayaran (
  id              uuid primary key default gen_random_uuid(),
  reservasi_id    uuid not null unique references public.reservasi (id),
  jumlah          numeric(14, 2) not null default 0,
  status          public.status_pembayaran not null default 'diajukan',
  diajukan_at     timestamptz,
  disetujui_at    timestamptz,
  dibayar_at      timestamptz,
  disetujui_oleh  uuid references public.profiles (id),
  alasan_tolak    text,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);
create index pembayaran_status_idx on public.pembayaran (status, diajukan_at);

-- ---------- INSPEKSI (UC-11) ----------
create table public.inspeksi (
  id                        uuid primary key default gen_random_uuid(),
  homestay_id               uuid not null references public.homestays (id),
  petugas_id                uuid not null references public.profiles (id),
  tanggal                   date not null default current_date,
  hasil                     public.hasil_inspeksi not null,
  jumlah_tamu_saat_inspeksi int check (jumlah_tamu_saat_inspeksi >= 0),
  catatan                   text,
  foto_path                 text,                     -- path di bucket "inspeksi"
  created_at                timestamptz not null default now(),
  updated_at                timestamptz not null default now()
);
create index inspeksi_homestay_idx on public.inspeksi (homestay_id, tanggal);

-- ---------- AUDIT LOG (BR-06, NFR WBS 3.3.8) — append-only ----------
create table public.audit_log (
  id          bigserial primary key,
  tabel       text not null,
  record_id   uuid,
  aksi        text not null,                          -- INSERT / UPDATE / DELETE
  oleh        uuid,                                   -- auth.uid() saat kejadian
  waktu       timestamptz not null default now(),
  nilai_lama  jsonb,
  nilai_baru  jsonb
);
create index audit_log_record_idx on public.audit_log (tabel, record_id);
create index audit_log_waktu_idx on public.audit_log (waktu);
