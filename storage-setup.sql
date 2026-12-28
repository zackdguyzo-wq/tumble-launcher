-- TUMBLE LAUNCHER v9: spazio online per i giochi HTML
-- Esegui questo script una sola volta nel SQL Editor del progetto Supabase.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'tumble-games',
  'tumble-games',
  true,
  52428800,
  array['text/html', 'application/xhtml+xml']
)
on conflict (id) do update
set public = true,
    file_size_limit = 52428800,
    allowed_mime_types = array['text/html', 'application/xhtml+xml'];

drop policy if exists "Tumble games public read" on storage.objects;
create policy "Tumble games public read"
on storage.objects for select
using (bucket_id = 'tumble-games');

drop policy if exists "Tumble publishers upload" on storage.objects;
create policy "Tumble publishers upload"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'tumble-games'
  and (storage.foldername(name))[1] = auth.uid()::text
  and exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('publisher', 'admin')
  )
);

drop policy if exists "Tumble publishers update own files" on storage.objects;
create policy "Tumble publishers update own files"
on storage.objects for update
to authenticated
using (
  bucket_id = 'tumble-games'
  and (storage.foldername(name))[1] = auth.uid()::text
  and exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('publisher', 'admin')
  )
)
with check (
  bucket_id = 'tumble-games'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Tumble publishers delete own files" on storage.objects;
create policy "Tumble publishers delete own files"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'tumble-games'
  and (storage.foldername(name))[1] = auth.uid()::text
  and exists (
    select 1 from public.profiles
    where id = auth.uid() and role in ('publisher', 'admin')
  )
);
