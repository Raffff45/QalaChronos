-- Run in Supabase SQL Editor. Private avatar bucket, one file per account.
-- No user can read or overwrite another user's file.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('qalachronos-avatars', 'qalachronos-avatars', false, 5242880, array['image/png'])
on conflict (id) do update set public = false, file_size_limit = 5242880, allowed_mime_types = array['image/png'];

drop policy if exists "qala_avatar_select" on storage.objects;
create policy "qala_avatar_select" on storage.objects for select to authenticated
using (bucket_id = 'qalachronos-avatars' and name = ((select auth.uid())::text || '/avatar.png'));

drop policy if exists "qala_avatar_insert" on storage.objects;
create policy "qala_avatar_insert" on storage.objects for insert to authenticated
with check (bucket_id = 'qalachronos-avatars' and name = ((select auth.uid())::text || '/avatar.png'));

drop policy if exists "qala_avatar_update" on storage.objects;
create policy "qala_avatar_update" on storage.objects for update to authenticated
using (bucket_id = 'qalachronos-avatars' and name = ((select auth.uid())::text || '/avatar.png'))
with check (bucket_id = 'qalachronos-avatars' and name = ((select auth.uid())::text || '/avatar.png'));
