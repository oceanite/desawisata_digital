-- =====================================================================
-- DesaWisata Digital — Migrasi CR-01 (1/2): peran "wisatawan"
-- UC-17 | WBS 3.3.9 — akun wisatawan di portal web.
-- Dipisah dari migrasi berikutnya: nilai enum baru tidak boleh dipakai
-- di transaksi yang sama dengan ALTER TYPE ... ADD VALUE.
-- =====================================================================
alter type public.peran_pengguna add value if not exists 'wisatawan';
