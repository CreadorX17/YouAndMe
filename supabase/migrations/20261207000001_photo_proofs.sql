-- Pruebas en foto. El archivo se cifra en el móvil: aquí solo llegan datos que el servidor no puede abrir.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('task-proofs', 'task-proofs', false, 4194304, array['application/octet-stream'])
on conflict (id) do update
  set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

create policy task_proofs_select on storage.objects for select to authenticated
  using (bucket_id = 'task-proofs' and public.is_member(((storage.foldername(name))[1])::uuid));

create policy task_proofs_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'task-proofs' and public.is_member(((storage.foldername(name))[1])::uuid));

create policy task_proofs_delete on storage.objects for delete to authenticated
  using (bucket_id = 'task-proofs' and public.is_member(((storage.foldername(name))[1])::uuid));

-- Claves públicas de dispositivo y pruebas: como el chat, cada fila solo la escribe y la borra
-- quien figura como autor. Así nadie publica una clave "en nombre de" su pareja.
drop policy records_insert on public.records;
create policy records_insert on public.records for insert to authenticated
  with check (
    is_member(dynamic_id)
    and (collection <> 'rules' or is_handler(dynamic_id))
    and (collection not in ('journal', 'messages', 'deviceKeys', 'proofs')
         or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
  );

drop policy records_update on public.records;
create policy records_update on public.records for update to authenticated
  using (
    is_member(dynamic_id)
    and (collection not in ('journal', 'messages', 'deviceKeys', 'proofs')
         or (data ->> 'authorId') = my_member_id(dynamic_id))
  )
  with check (
    is_member(dynamic_id)
    and (collection <> 'rules' or is_handler(dynamic_id))
    and (collection not in ('journal', 'messages', 'deviceKeys', 'proofs')
         or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
  );

-- A las 24 horas el servidor borra las claves de cada foto: aunque quedara el archivo, ya no se puede abrir.
-- El archivo lo elimina la app la siguiente vez que se abre.
create extension if not exists pg_cron;

select cron.schedule(
  'expire-photo-proofs',
  '*/10 * * * *',
  $$update public.records set data = '{}'::jsonb, deleted = true
    where collection = 'proofs' and not deleted and updated_at < now() - interval '24 hours'$$
);
