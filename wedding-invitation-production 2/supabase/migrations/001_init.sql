create extension if not exists pgcrypto;

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.rsvps (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 80),
  people integer not null check (people between 1 and 20),
  phone text not null check (char_length(phone) between 6 and 30),
  message text not null default '' check (char_length(message) <= 1000),
  created_at timestamptz not null default now()
);

create table if not exists public.blessings (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 80),
  message text not null check (char_length(message) between 1 and 500),
  approved boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.admins enable row level security;
alter table public.rsvps enable row level security;
alter table public.blessings enable row level security;

create or replace function public.is_wedding_admin()
returns boolean language sql stable security definer
set search_path = '' as $$
  select exists (select 1 from public.admins a where a.user_id = (select auth.uid()));
$$;

revoke all on function public.is_wedding_admin() from public;
grant execute on function public.is_wedding_admin() to authenticated;

grant insert on public.rsvps to anon, authenticated;
grant select, update, delete on public.rsvps to authenticated;
grant insert on public.blessings to anon, authenticated;
grant select on public.blessings to anon, authenticated;
grant update, delete on public.blessings to authenticated;

create policy "admins can read own admin row" on public.admins
for select to authenticated using (user_id = (select auth.uid()));

create policy "visitors submit RSVP" on public.rsvps
for insert to anon, authenticated with check (
  char_length(name) between 1 and 80 and people between 1 and 20
  and char_length(phone) between 6 and 30 and char_length(message) <= 1000
);
create policy "admins read RSVPs" on public.rsvps
for select to authenticated using (public.is_wedding_admin());
create policy "admins update RSVPs" on public.rsvps
for update to authenticated using (public.is_wedding_admin()) with check (public.is_wedding_admin());
create policy "admins delete RSVPs" on public.rsvps
for delete to authenticated using (public.is_wedding_admin());

create policy "public read approved blessings" on public.blessings
for select to anon, authenticated using (approved = true);
create policy "admins read all blessings" on public.blessings
for select to authenticated using (public.is_wedding_admin());
create policy "visitors submit blessings for review" on public.blessings
for insert to anon, authenticated with check (approved = false);
create policy "admins moderate blessings" on public.blessings
for update to authenticated using (public.is_wedding_admin()) with check (public.is_wedding_admin());
create policy "admins delete blessings" on public.blessings
for delete to authenticated using (public.is_wedding_admin());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('wedding-photos', 'wedding-photos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "public can view wedding photos" on storage.objects
for select to anon, authenticated using (bucket_id = 'wedding-photos');
create policy "admins upload wedding photos" on storage.objects
for insert to authenticated with check (bucket_id = 'wedding-photos' and public.is_wedding_admin());
create policy "admins update wedding photos" on storage.objects
for update to authenticated using (bucket_id = 'wedding-photos' and public.is_wedding_admin())
with check (bucket_id = 'wedding-photos' and public.is_wedding_admin());
create policy "admins delete wedding photos" on storage.objects
for delete to authenticated using (bucket_id = 'wedding-photos' and public.is_wedding_admin());
