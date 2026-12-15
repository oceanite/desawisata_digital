#!/usr/bin/env bash
# Uji migrasi + seed + RLS di PostgreSQL lokal biasa (tanpa Supabase CLI).
# Pemakaian:  PGHOST=/tmp PGPORT=55432 PGUSER=postgres bash supabase/tests/jalankan_lokal.sh
set -euo pipefail
cd "$(dirname "$0")/.."
DB=${DB:-desawisata_uji}
psql -X -q -d postgres -c "drop database if exists $DB" -c "create database $DB"
P="psql -X -q -v ON_ERROR_STOP=1 -d $DB"
$P -f tests/00_stub_supabase_lokal.sql
for f in migrations/*.sql; do echo "== $f"; $P -f "$f"; done
echo "== seed.sql"; $P -f seed.sql
echo "== uji_rls.sql"; psql -X -v ON_ERROR_STOP=1 -d $DB -f tests/uji_rls.sql
