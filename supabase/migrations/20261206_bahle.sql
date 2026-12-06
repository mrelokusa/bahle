-- Her space to write. Run once in the Supabase SQL editor for project afcretnuqilwhzxijssx
-- (the same project hey-uviwe uses; every table for this site is prefixed bahle_).
-- Every statement is safe to run again.

-- kind: 'note' (anything she wants to say), 'plan' (something we should still do).
create table if not exists public.bahle_notes (
  id         uuid primary key default gen_random_uuid(),
  kind       text not null default 'note' check (kind in ('note', 'plan')),
  body       text not null check (char_length(body) between 1 and 5000),
  created_at timestamptz not null default now()
);
alter table public.bahle_notes enable row level security;

-- Write-only from the site: anyone can add a note, nobody can read them back through the public key.
-- Read them in the Supabase dashboard (Table editor > bahle_notes).
drop policy if exists "anon add bahle notes" on public.bahle_notes;
create policy "anon add bahle notes" on public.bahle_notes for insert to anon, authenticated with check (true);

-- The shared album. Its own bucket, NOT the hey-uviwe "memories" bucket (that one is emptied by wipe_archive).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('bahle-photos', 'bahle-photos', true, 8388608, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;
drop policy if exists "anon upload bahle photos" on storage.objects;
create policy "anon upload bahle photos" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'bahle-photos');

-- One row per picture. Both of us can add and see them; a picture must be a file in our bucket.
create table if not exists public.bahle_photos (
  id         uuid primary key default gen_random_uuid(),
  media_url  text not null check (media_url like 'https://afcretnuqilwhzxijssx.supabase.co/storage/v1/object/public/bahle-photos/%'),
  caption    text check (caption is null or char_length(caption) <= 140),
  created_at timestamptz not null default now()
);
alter table public.bahle_photos enable row level security;
drop policy if exists "anon read bahle photos" on public.bahle_photos;
drop policy if exists "anon add bahle photos"  on public.bahle_photos;
create policy "anon read bahle photos" on public.bahle_photos for select to anon, authenticated using (true);
create policy "anon add bahle photos"  on public.bahle_photos for insert to anon, authenticated with check (true);
