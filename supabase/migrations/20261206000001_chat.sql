-- Chat de la dinámica: todas las personas del grupo leen los mensajes, pero cada mensaje
-- solo lo escribe y lo borra quien figura como autor (no se puede escribir "como" otra persona).
-- Las tumbas (borrados) se aceptan siempre; seguir siendo la autora se exige sobre la fila
-- ya existente (cláusula USING de records_update), igual que en el diario.

drop policy records_insert on public.records;
create policy records_insert on public.records for insert to authenticated
  with check (
    is_member(dynamic_id)
    and (collection <> 'rules' or is_handler(dynamic_id))
    and (collection <> 'journal' or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
    and (collection <> 'messages' or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
  );

drop policy records_update on public.records;
create policy records_update on public.records for update to authenticated
  using (
    is_member(dynamic_id)
    and (collection <> 'journal' or (data ->> 'authorId') = my_member_id(dynamic_id))
    and (collection <> 'messages' or (data ->> 'authorId') = my_member_id(dynamic_id))
  )
  with check (
    is_member(dynamic_id)
    and (collection <> 'rules' or is_handler(dynamic_id))
    and (collection <> 'journal' or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
    and (collection <> 'messages' or deleted or (data ->> 'authorId') = my_member_id(dynamic_id))
  );
