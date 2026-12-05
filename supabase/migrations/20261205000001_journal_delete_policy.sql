-- Borrar una nota del diario enviaba una tumba sin datos (`{}`) y la regla pedía
-- `authorId` en la fila nueva, así que el servidor la rechazaba y la nota reaparecía.
-- Las tumbas se aceptan siempre; seguir siendo el autor se exige sobre la fila ya
-- existente (cláusula USING de records_update), así que nadie borra notas ajenas.

drop policy records_insert on public.records;
create policy records_insert on public.records for insert to authenticated
  with check (
    is_member(dynamic_id)
    and (collection <> 'rules' or is_handler(dynamic_id))
    and (collection <> 'journal' or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
  );

drop policy records_update on public.records;
create policy records_update on public.records for update to authenticated
  using (
    is_member(dynamic_id)
    and (collection <> 'journal' or (data ->> 'authorId') = my_member_id(dynamic_id))
  )
  with check (
    is_member(dynamic_id)
    and (collection <> 'rules' or is_handler(dynamic_id))
    and (collection <> 'journal' or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
  );

-- El upsert de una tumba también pasa por la regla de lectura sobre la fila nueva
-- (PostgreSQL lo exige en ON CONFLICT DO UPDATE). Una tumba no lleva contenido, así
-- que dejarla ver no filtra nada.
drop policy records_select on public.records;
create policy records_select on public.records for select to authenticated
  using (
    is_member(dynamic_id)
    and (
      collection <> 'journal'
      or deleted
      or coalesce((data ->> 'shared')::boolean, false)
      or (data ->> 'authorId') = my_member_id(dynamic_id)
    )
  );
