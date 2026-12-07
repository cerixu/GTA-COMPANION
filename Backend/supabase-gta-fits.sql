-- GTA Fits community schema for Supabase (Postgres)
-- Run in Supabase SQL Editor after creating a project.
create table if not exists public.fit_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  character text not null check (character in ('Jason','Lucia')),
  title text not null check (char_length(title) between 1 and 70),
  style text not null,
  outfit jsonb not null default '{}'::jsonb,
  image_path text,
  caption text not null default '',
  created_at timestamptz not null default now()
);
create table if not exists public.fit_likes (
  post_id uuid not null references public.fit_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);
create table if not exists public.fit_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.fit_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);
create table if not exists public.fit_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null check (char_length(username) between 3 and 24),
  display_name text not null default '',
  avatar_path text,
  bio text not null default '',
  created_at timestamptz not null default now()
);
alter table public.fit_posts enable row level security;
alter table public.fit_likes enable row level security;
alter table public.fit_comments enable row level security;
alter table public.fit_profiles enable row level security;
create policy "Public can read posts" on public.fit_posts for select using (true);
create policy "Users create own posts" on public.fit_posts for insert to authenticated with check (auth.uid() = user_id);
create policy "Users update own posts" on public.fit_posts for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users delete own posts" on public.fit_posts for delete to authenticated using (auth.uid() = user_id);
create policy "Public can read likes" on public.fit_likes for select using (true);
create policy "Users manage own likes" on public.fit_likes for all to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Public can read comments" on public.fit_comments for select using (true);
create policy "Authenticated users comment as themselves" on public.fit_comments for insert to authenticated with check (auth.uid() = user_id);
create policy "Users delete own comments" on public.fit_comments for delete to authenticated using (auth.uid() = user_id);
create policy "Public can read profiles" on public.fit_profiles for select using (true);
create policy "Users manage own profile" on public.fit_profiles for all to authenticated using (auth.uid() = id) with check (auth.uid() = id);
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fit-images', 'fit-images', true, 8388608, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;
create policy "Public reads fit images" on storage.objects for select using (bucket_id = 'fit-images');
create policy "Users upload own fit images" on storage.objects for insert to authenticated with check (bucket_id = 'fit-images' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users update own fit images" on storage.objects for update to authenticated using (bucket_id = 'fit-images' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users delete own fit images" on storage.objects for delete to authenticated using (bucket_id = 'fit-images' and (storage.foldername(name))[1] = auth.uid()::text);
