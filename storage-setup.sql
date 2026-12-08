-- KONO media storage setup (run once in Supabase SQL Editor).
-- Images are publicly readable for marketplace display. Only signed-in owners
-- can upload, replace, or delete files inside their own user-id folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('kono-media', 'kono-media', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "KONO media is publicly readable" on storage.objects;
create policy "KONO media is publicly readable"
on storage.objects for select
to public using (bucket_id = 'kono-media');

drop policy if exists "KONO users upload to own folder" on storage.objects;
create policy "KONO users upload to own folder"
on storage.objects for insert
to authenticated
with check (bucket_id = 'kono-media' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "KONO users update own media" on storage.objects;
create policy "KONO users update own media"
on storage.objects for update
to authenticated
using (bucket_id = 'kono-media' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'kono-media' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "KONO users delete own media" on storage.objects;
create policy "KONO users delete own media"
on storage.objects for delete
to authenticated
using (bucket_id = 'kono-media' and (storage.foldername(name))[1] = auth.uid()::text);
