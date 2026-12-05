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
