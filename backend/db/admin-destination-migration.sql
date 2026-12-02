-- Jalankan sekali di Supabase Dashboard > SQL Editor setelah deploy kode.
-- 1. Menambahkan role admin dan metadata durasi, peta, serta foto tambahan.
-- 2. Memastikan hanya admin yang dapat mengubah katalog destinasi/kategori.

alter table public.profiles
  add column if not exists role text not null default 'user';

do $$ begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'profiles_role_check'
      and conrelid = 'public.profiles'::regclass
  ) then
    alter table public.profiles add constraint profiles_role_check
      check (role in ('user', 'admin'));
  end if;
end $$;

-- Pengguna tidak dapat menaikkan role-nya sendiri melalui API/browser.
create or replace function public.prevent_profile_role_escalation()
returns trigger language plpgsql set search_path = '' as $$
begin
  if auth.uid() is not null and new.role is distinct from old.role then
    raise exception 'Role hanya dapat diubah oleh pengelola database.';
  end if;
  return new;
end;
$$;
drop trigger if exists protect_profile_role on public.profiles;
create trigger protect_profile_role before update on public.profiles
for each row execute function public.prevent_profile_role_escalation();

alter table public.destinations
  add column if not exists ideal_duration text,
  add column if not exists maps_url text not null default '',
  add column if not exists images text[] not null default '{}';

-- Pertahankan durasi bawaan pada katalog lama yang belum memiliki kolom ini.
update public.destinations
set ideal_duration = case name
  when 'Raja Ampat' then '4–5 hari'
  when 'Ubud' then '3–4 hari'
  when 'Labuan Bajo' then '3–4 hari'
  when 'Yogyakarta' then '3–4 hari'
  when 'Dataran Tinggi Dieng' then '2 hari'
  when 'Candi Borobudur' then '1–2 hari'
  when 'Taman Nasional Komodo' then '3–4 hari'
  when 'Danau Toba' then '3–4 hari'
  else '2–3 hari'
end
where ideal_duration is null;

alter table public.destinations
  alter column ideal_duration set default '2–3 hari',
  alter column ideal_duration set not null;

-- Fungsi SECURITY DEFINER mencegah policy katalog membaca profiles secara rekursif.
create or replace function public.is_travelbucket_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'admin'
  );
$$;
revoke all on function public.is_travelbucket_admin() from public;
grant execute on function public.is_travelbucket_admin() to authenticated;

alter table public.destinations enable row level security;
alter table public.categories enable row level security;

drop policy if exists "destinations insertable" on public.destinations;
drop policy if exists "admin manage destinations" on public.destinations;
create policy "admin manage destinations" on public.destinations
  for all to authenticated
  using (public.is_travelbucket_admin())
  with check (public.is_travelbucket_admin());

drop policy if exists "admin manage categories" on public.categories;
create policy "admin manage categories" on public.categories
  for all to authenticated
  using (public.is_travelbucket_admin())
  with check (public.is_travelbucket_admin());

notify pgrst, 'reload schema';

-- Naikkan hanya akun pengelola yang kamu pilih setelah akun itu dibuat.
-- Contoh: update public.profiles set role='admin' where email='email-kamu@example.com';
