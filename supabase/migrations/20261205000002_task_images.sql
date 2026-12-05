-- Imágenes de las tareas: un bucket privado; cada archivo vive en `<dynamic_id>/<nombre>`.
-- Solo las personas de esa dinámica pueden verlas, subirlas o borrarlas.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('task-images', 'task-images', false, 3145728, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

create policy task_images_select on storage.objects for select to authenticated
  using (bucket_id = 'task-images' and public.is_member(((storage.foldername(name))[1])::uuid));

create policy task_images_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'task-images' and public.is_member(((storage.foldername(name))[1])::uuid));

create policy task_images_update on storage.objects for update to authenticated
  using (bucket_id = 'task-images' and public.is_member(((storage.foldername(name))[1])::uuid))
  with check (bucket_id = 'task-images' and public.is_member(((storage.foldername(name))[1])::uuid));

create policy task_images_delete on storage.objects for delete to authenticated
  using (bucket_id = 'task-images' and public.is_member(((storage.foldername(name))[1])::uuid));
