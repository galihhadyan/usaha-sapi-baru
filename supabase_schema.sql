-- =============================================================================
-- Usaha Sapi Baru - Skema Multi-Akun & Row Level Security (RLS) Supabase
-- =============================================================================
-- Cara menjalankan:
-- 1. Buka Dashboard Supabase > SQL Editor > New query
-- 2. Tempel seluruh isi file ini, lalu klik Run
--
-- Catatan untuk database yang SUDAH punya data lama (tanpa user_id):
-- Jika script berhenti dengan pesan "masih memiliki baris dengan user_id NULL",
-- jalankan salah satu perintah di bawah terlebih dahulu:
--
--   -- Opsi A: Hapus data contoh lama
--   delete from public.cows where user_id is null;
--   delete from public.transactions where user_id is null;
--   delete from public.profile where user_id is null;
--
--   -- Opsi B: Pindahkan data lama ke akun tertentu (ganti UUID di bawah)
--   -- (lihat UUID di Dashboard Supabase > Authentication > Users)
--   update public.cows set user_id = 'UUID_USER_ANDA' where user_id is null;
--   update public.transactions set user_id = 'UUID_USER_ANDA' where user_id is null;
--   update public.profile set user_id = 'UUID_USER_ANDA' where user_id is null;
-- =============================================================================

-- 1. Tabel baru (jika belum ada)
create table if not exists public.cows (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  name text not null,
  breed text not null,
  gender text not null,
  age_months integer not null,
  weight_kg double precision not null,
  status text not null default 'Sehat',
  note text not null default '',
  primary key (user_id, id)
);

create table if not exists public.transactions (
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  title text not null,
  amount bigint not null,
  date timestamptz not null,
  type text not null check (type in ('income', 'expense')),
  category text not null default '',
  primary key (user_id, id)
);

create table if not exists public.profile (
  user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  farm_name text not null default 'Usaha Sapi Baru',
  owner_name text not null default 'Pak Peternak',
  location text not null default 'Desa Sukamaju'
);

-- 2. Pastikan kolom user_id ada (untuk migrasi dari skema lama)
alter table public.cows
  add column if not exists user_id uuid default auth.uid() references auth.users(id) on delete cascade;

alter table public.transactions
  add column if not exists user_id uuid default auth.uid() references auth.users(id) on delete cascade;

alter table public.profile
  add column if not exists user_id uuid default auth.uid() references auth.users(id) on delete cascade;

-- 3. Pastikan tipe nominal transaksi mendukung angka besar (Rupiah)
alter table public.transactions
  alter column amount type bigint;

-- 4. Cek data lama tanpa user_id sebelum menerapkan NOT NULL & Primary Key baru
do $$
declare
  null_cows bigint;
  null_txs bigint;
  null_profiles bigint;
begin
  select count(*) into null_cows from public.cows where user_id is null;
  select count(*) into null_txs from public.transactions where user_id is null;
  select count(*) into null_profiles from public.profile where user_id is null;

  if null_cows > 0 or null_txs > 0 or null_profiles > 0 then
    raise exception
      'Migrasi dihentikan: masih memiliki baris dengan user_id NULL (cows: %, transactions: %, profile: %). Hapus data contoh lama atau isi user_id terlebih dahulu sesuai komentar di bagian atas file.',
      null_cows, null_txs, null_profiles;
  end if;
end $$;

-- 5. Terapkan default, NOT NULL, dan Primary Key per akun (aman dijalankan ulang)
alter table public.cows
  alter column user_id set default auth.uid(),
  alter column user_id set not null;

alter table public.transactions
  alter column user_id set default auth.uid(),
  alter column user_id set not null;

alter table public.profile
  alter column user_id set default auth.uid(),
  alter column user_id set not null;

do $$
begin
  -- Composite PK (user_id, id) agar tiap akun bisa memakai kode seperti S001 / T1
  if not exists (
    select 1
    from pg_constraint c
    join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any(c.conkey)
    where c.conrelid = 'public.cows'::regclass
      and c.contype = 'p'
      and a.attname = 'user_id'
  ) then
    alter table public.cows drop constraint if exists cows_pkey;
    alter table public.cows add primary key (user_id, id);
  end if;

  if not exists (
    select 1
    from pg_constraint c
    join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any(c.conkey)
    where c.conrelid = 'public.transactions'::regclass
      and c.contype = 'p'
      and a.attname = 'user_id'
  ) then
    alter table public.transactions drop constraint if exists transactions_pkey;
    alter table public.transactions add primary key (user_id, id);
  end if;

  if not exists (
    select 1
    from pg_constraint c
    join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any(c.conkey)
    where c.conrelid = 'public.profile'::regclass
      and c.contype = 'p'
      and a.attname = 'user_id'
  ) then
    alter table public.profile drop constraint if exists profile_pkey;
    alter table public.profile add primary key (user_id);
  end if;

  -- Hapus kolom id lama pada profile jika masih ada (agar insert baru tanpa id tidak gagal NOT NULL)
  if exists (
    select 1
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'profile'
      and column_name = 'id'
  ) then
    alter table public.profile drop column id;
  end if;
end $$;

-- 6. Index untuk mempercepat query per pengguna
create index if not exists idx_cows_user_id on public.cows(user_id);
create index if not exists idx_transactions_user_date on public.transactions(user_id, date desc);

-- 7. Aktifkan Row Level Security (RLS)
alter table public.cows enable row level security;
alter table public.transactions enable row level security;
alter table public.profile enable row level security;

-- 8. Policy akses per pengguna (user hanya bisa melihat & mengubah datanya sendiri)
drop policy if exists "cows_select_own" on public.cows;
drop policy if exists "cows_insert_own" on public.cows;
drop policy if exists "cows_update_own" on public.cows;
drop policy if exists "cows_delete_own" on public.cows;

create policy "cows_select_own" on public.cows
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "cows_insert_own" on public.cows
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "cows_update_own" on public.cows
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "cows_delete_own" on public.cows
  for delete to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "transactions_select_own" on public.transactions;
drop policy if exists "transactions_insert_own" on public.transactions;
drop policy if exists "transactions_update_own" on public.transactions;
drop policy if exists "transactions_delete_own" on public.transactions;

create policy "transactions_select_own" on public.transactions
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "transactions_insert_own" on public.transactions
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "transactions_update_own" on public.transactions
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "transactions_delete_own" on public.transactions
  for delete to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "profile_select_own" on public.profile;
drop policy if exists "profile_insert_own" on public.profile;
drop policy if exists "profile_update_own" on public.profile;
drop policy if exists "profile_delete_own" on public.profile;

create policy "profile_select_own" on public.profile
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "profile_insert_own" on public.profile
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "profile_update_own" on public.profile
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "profile_delete_own" on public.profile
  for delete to authenticated using ((select auth.uid()) = user_id);
