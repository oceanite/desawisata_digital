-- =====================================================================
-- DesaWisata Digital — Migrasi 3: Row Level Security & hak akses
-- BR-08 privasi | NFR uji RLS (WBS 3.3.8)
--
-- Ringkasan:
--   pengelola    : homestay/reservasi/pembayaran milik homestay-nya
--   pendamping   : sama, untuk pengelola yang ditugaskan (UC-13)
--   agen         : SELECT homestays; INSERT & SELECT reservasi miliknya
--   keuangan     : SELECT semua reservasi; SELECT/UPDATE pembayaran
--   petugas_mutu : SELECT homestays & reservasi; UPDATE kapasitas; CRUD inspeksi
--   admin        : semua
--   anon         : hanya RPC verifikasi_qr (migrasi 4)
-- Tidak ada kebijakan DELETE kecuali yang disebut eksplisit → hapus
-- data operasional ditolak (jejak audit tetap utuh).
-- =====================================================================

-- ---------- hak dasar (lapisan pertama; RLS lapisan kedua) ----------
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;

grant select, insert, update on
  public.profiles, public.pendamping_assignment, public.homestays,
  public.musim, public.pengaturan, public.reservasi, public.pembayaran,
  public.inspeksi
to authenticated;
grant delete on public.pendamping_assignment, public.inspeksi, public.musim to authenticated;
grant select on public.audit_log to authenticated;     -- RLS: hanya admin

alter default privileges in schema public revoke all on tables from anon;

-- ---------- aktifkan RLS ----------
alter table public.profiles              enable row level security;
alter table public.pendamping_assignment enable row level security;
alter table public.homestays             enable row level security;
alter table public.musim                 enable row level security;
alter table public.pengaturan            enable row level security;
alter table public.reservasi             enable row level security;
alter table public.pembayaran            enable row level security;
alter table public.inspeksi              enable row level security;
alter table public.audit_log             enable row level security;

-- ---------- profiles (UC-15) ----------
create policy profiles_select on public.profiles for select to authenticated
using (
  id = auth.uid()
  or public.current_role() in ('admin', 'keuangan', 'petugas_mutu')
  or public.is_pendamping_for(id)
  -- pengelola boleh melihat profil pendampingnya
  or exists (select 1 from public.pendamping_assignment a
             where a.pengelola_id = auth.uid() and a.pendamping_id = profiles.id)
);
create policy profiles_update_sendiri on public.profiles for update to authenticated
using (id = auth.uid()) with check (id = auth.uid());
create policy profiles_admin on public.profiles for all to authenticated
using (public.is_admin()) with check (public.is_admin());

-- ---------- pendamping_assignment (UC-15) ----------
create policy pa_select on public.pendamping_assignment for select to authenticated
using (pendamping_id = auth.uid() or pengelola_id = auth.uid() or public.is_admin());
create policy pa_admin on public.pendamping_assignment for all to authenticated
using (public.is_admin()) with check (public.is_admin());

-- ---------- homestays (UC-01, UC-10) ----------
create policy homestays_select on public.homestays for select to authenticated
using (
  public.current_role() in ('admin', 'agen', 'keuangan', 'petugas_mutu')
  or (pengelola_id = auth.uid() and public.current_role() = 'pengelola')
  or public.is_pendamping_for(pengelola_id)
);
create policy homestays_insert on public.homestays for insert to authenticated
with check (public.is_admin() or public.is_pendamping_for(pengelola_id));
create policy homestays_update on public.homestays for update to authenticated
using (
  public.current_role() in ('admin', 'petugas_mutu')
  or (pengelola_id = auth.uid() and public.current_role() = 'pengelola')
  or public.is_pendamping_for(pengelola_id)
)
with check (
  public.current_role() in ('admin', 'petugas_mutu')
  or (pengelola_id = auth.uid() and public.current_role() = 'pengelola')
  or public.is_pendamping_for(pengelola_id)
);
-- kolom yang boleh diubah per peran ditegakkan trigger homestays_sebelum_tulis

-- ---------- musim & pengaturan (UC-05): baca semua, tulis admin ----------
create policy musim_select on public.musim for select to authenticated
using (public.current_role() is not null);
create policy musim_admin on public.musim for all to authenticated
using (public.is_admin()) with check (public.is_admin());

create policy pengaturan_select on public.pengaturan for select to authenticated
using (public.current_role() is not null);
create policy pengaturan_admin on public.pengaturan for all to authenticated
using (public.is_admin()) with check (public.is_admin());

-- ---------- reservasi (UC-02, UC-03, UC-13, UC-14) ----------
create policy reservasi_select on public.reservasi for select to authenticated
using (
  public.current_role() in ('admin', 'keuangan', 'petugas_mutu')
  or (public.current_role() = 'agen' and agen_id = auth.uid())
  or (public.current_role() in ('pengelola', 'pendamping')
      and public.can_kelola_homestay(homestay_id))
);
create policy reservasi_insert on public.reservasi for insert to authenticated
with check (
  public.is_admin()
  or (public.current_role() = 'agen' and agen_id = auth.uid())
  or (public.current_role() in ('pengelola', 'pendamping')
      and public.can_kelola_homestay(homestay_id))
);
create policy reservasi_update on public.reservasi for update to authenticated
using (
  public.is_admin()
  or (public.current_role() in ('pengelola', 'pendamping')
      and public.can_kelola_homestay(homestay_id))
)
with check (
  public.is_admin()
  or (public.current_role() in ('pengelola', 'pendamping')
      and public.can_kelola_homestay(homestay_id))
);

-- ---------- pembayaran (UC-07, UC-08, UC-09) ----------
create policy pembayaran_select on public.pembayaran for select to authenticated
using (
  public.current_role() in ('admin', 'keuangan')
  or exists (select 1 from public.reservasi r
             where r.id = reservasi_id
               and public.current_role() in ('pengelola', 'pendamping')
               and public.can_kelola_homestay(r.homestay_id))
);
create policy pembayaran_insert on public.pembayaran for insert to authenticated
with check (
  public.is_admin()
  or exists (select 1 from public.reservasi r
             where r.id = reservasi_id
               and public.current_role() in ('pengelola', 'pendamping')
               and public.can_kelola_homestay(r.homestay_id))
);
create policy pembayaran_update on public.pembayaran for update to authenticated
using (
  public.current_role() in ('admin', 'keuangan')
  or exists (select 1 from public.reservasi r
             where r.id = reservasi_id
               and public.current_role() in ('pengelola', 'pendamping')
               and public.can_kelola_homestay(r.homestay_id))
)
with check (
  public.current_role() in ('admin', 'keuangan')
  or exists (select 1 from public.reservasi r
             where r.id = reservasi_id
               and public.current_role() in ('pengelola', 'pendamping')
               and public.can_kelola_homestay(r.homestay_id))
);
-- transisi yang sah per peran ditegakkan trigger pembayaran_sebelum_update

-- ---------- inspeksi (UC-11) ----------
create policy inspeksi_select on public.inspeksi for select to authenticated
using (
  public.current_role() in ('admin', 'petugas_mutu')
  or (public.current_role() in ('pengelola', 'pendamping')
      and public.can_kelola_homestay(homestay_id))
);
create policy inspeksi_tulis on public.inspeksi for all to authenticated
using (public.current_role() in ('admin', 'petugas_mutu'))
with check (public.current_role() in ('admin', 'petugas_mutu'));

-- ---------- audit_log (BR-06): SELECT admin saja; tanpa INSERT/UPDATE/DELETE ----------
create policy audit_log_select_admin on public.audit_log for select to authenticated
using (public.is_admin());

-- ---------- fungsi: tutup default EXECUTE untuk publik ----------
revoke execute on all functions in schema public from public, anon;
grant execute on function
  public.current_role(), public.is_admin(), public.is_pendamping_for(uuid),
  public.can_kelola_homestay(uuid),
  public.hitung_tarif(uuid, date, date, boolean)
to authenticated;

-- ---------- Storage bucket foto inspeksi (UC-11) ----------
insert into storage.buckets (id, name, public)
values ('inspeksi', 'inspeksi', false)
on conflict (id) do nothing;

create policy inspeksi_foto_tulis on storage.objects for insert to authenticated
with check (bucket_id = 'inspeksi'
            and public.current_role() in ('admin', 'petugas_mutu'));
create policy inspeksi_foto_update on storage.objects for update to authenticated
using (bucket_id = 'inspeksi' and public.current_role() in ('admin', 'petugas_mutu'));
create policy inspeksi_foto_baca on storage.objects for select to authenticated
using (bucket_id = 'inspeksi'
       and public.current_role() in ('admin', 'petugas_mutu', 'pengelola', 'pendamping'));
