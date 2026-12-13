-- RILSSHOT private photo library. Run this in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.photos (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null check (category in ('portraits','weddings','clients','modeling')),
  client_name text,
  storage_path text not null unique,
  is_public boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.photos enable row level security;

-- An authenticated user can see only their own admin membership record.
create policy "Admins can read own membership" on public.admin_users
for select to authenticated using (user_id = auth.uid());

-- Public visitors can read only photographs deliberately published to the portfolio.
create policy "Anyone can read published photos" on public.photos
for select to anon, authenticated using (is_public = true);

-- Only users explicitly added to admin_users can manage all photo records.
create policy "Admins can read all photos" on public.photos
for select to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins can insert photos" on public.photos
for insert to authenticated with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins can update photos" on public.photos
for update to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins can delete photos" on public.photos
for delete to authenticated using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('rilsshot-images','rilsshot-images',false,20971520,array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "Admins can upload RILSSHOT images" on storage.objects
for insert to authenticated with check (bucket_id = 'rilsshot-images' and exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins can manage RILSSHOT images" on storage.objects
for update to authenticated using (bucket_id = 'rilsshot-images' and exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
with check (bucket_id = 'rilsshot-images' and exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins can delete RILSSHOT images" on storage.objects
for delete to authenticated using (bucket_id = 'rilsshot-images' and exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins and published portfolio images can be viewed" on storage.objects
for select to anon, authenticated using (
  bucket_id = 'rilsshot-images' and (
    exists (select 1 from public.admin_users a where a.user_id = auth.uid()) or
    exists (select 1 from public.photos p where p.storage_path = name and p.is_public = true)
  )
);

-- After creating your Supabase Auth user, run this once with that user's UUID:
-- insert into public.admin_users (user_id) values ('YOUR-AUTH-USER-UUID');
