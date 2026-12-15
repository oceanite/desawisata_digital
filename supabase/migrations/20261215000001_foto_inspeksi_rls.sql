-- =====================================================================
-- DesaWisata Digital — Migrasi 5: perbaikan privasi foto inspeksi
-- BR-08 | UC-11 | WBS 3.3.4
--
-- Sebelumnya kebijakan inspeksi_foto_baca hanya memeriksa PERAN, sehingga
-- pengelola/pendamping dapat membaca foto inspeksi SEMUA homestay.
-- Foto disimpan dengan nama "<homestay_id>/<inspeksi_id>.jpg"; folder
-- pertama dipakai untuk memeriksa hak atas homestay tersebut, sama
-- seperti RLS tabel inspeksi (inspeksi_select).
-- =====================================================================

create or replace function public.boleh_baca_foto_inspeksi(p_nama text)
returns boolean
language plpgsql stable security definer
set search_path = public
as $$
declare
  v_role public.peran_pengguna := public.current_role();
  v_hs   uuid;
begin
  if v_role in ('admin', 'petugas_mutu') then
    return true;
  end if;
  if v_role is null or v_role not in ('pengelola', 'pendamping') then
    return false;
  end if;
  begin
    v_hs := split_part(p_nama, '/', 1)::uuid;
  exception when invalid_text_representation then
    return false; -- nama di luar pola "<homestay_id>/..." tidak dibuka
  end;
  return public.can_kelola_homestay(v_hs);
end
$$;

revoke execute on function public.boleh_baca_foto_inspeksi(text) from public, anon;
grant execute on function public.boleh_baca_foto_inspeksi(text) to authenticated;

drop policy if exists inspeksi_foto_baca on storage.objects;
create policy inspeksi_foto_baca on storage.objects for select to authenticated
using (bucket_id = 'inspeksi' and public.boleh_baca_foto_inspeksi(name));
