-- Comprobación de las políticas de seguridad. Se ejecuta en el editor SQL de Supabase.
-- Crea usuarios de prueba y lo deshace todo al final: si sale "ALL POLICY CHECKS PASSED", todo bien;
-- cualquier mensaje "FAIL: ..." indica una política rota.
do $$
declare
  u_dom uuid := gen_random_uuid();
  u_pet uuid := gen_random_uuid();
  u_out uuid := gen_random_uuid();
  dyn uuid;
  code text;
  n int;
begin
  insert into auth.users (id, email, aud, role) values
    (u_dom, 'dom@test.invalid', 'authenticated', 'authenticated'),
    (u_pet, 'pet@test.invalid', 'authenticated', 'authenticated'),
    (u_out, 'out@test.invalid', 'authenticated', 'authenticated');

  perform set_config('request.jwt.claims', json_build_object('sub', u_dom, 'role', 'authenticated')::text, true);
  set local role authenticated;
  dyn := public.create_dynamic('Pack', 'mDom', 'handler');
  code := public.create_invite(dyn, 'pet');
  insert into public.records (dynamic_id, collection, id, data) values (dyn, 'tasks', 't1', '{"title":"x"}');
  insert into public.records (dynamic_id, collection, id, data) values (dyn, 'journal', 'jPriv', '{"authorId":"mDom","shared":false}');
  insert into public.records (dynamic_id, collection, id, data) values (dyn, 'journal', 'jShared', '{"authorId":"mDom","shared":true}');
  reset role;

  perform set_config('request.jwt.claims', json_build_object('sub', u_pet, 'role', 'authenticated')::text, true);
  set local role authenticated;
  perform public.redeem_invite(code, 'mPet');
  select count(*) into n from public.records where dynamic_id = dyn;
  if n <> 2 then raise exception 'FAIL: pet should see 2 records (task + shared note), saw %', n; end if;
  select count(*) into n from public.records where id = 'jPriv';
  if n <> 0 then raise exception 'FAIL: pet can read the private note'; end if;
  begin
    insert into public.records (dynamic_id, collection, id, data) values (dyn, 'rules', 'r1', '{"title":"x"}');
    raise exception 'FAIL: pet could write a rule';
  exception when insufficient_privilege then null; when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  insert into public.records (dynamic_id, collection, id, data) values (dyn, 'completions', 'c1', '{"day":"2026-12-04"}');
  begin
    insert into public.records (dynamic_id, collection, id, data) values (dyn, 'journal', 'jFake', '{"authorId":"mDom","shared":true}');
    raise exception 'FAIL: pet wrote a note as the Dom';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  -- Borrar la nota del Dom (tumba con data vacía) no está permitido a otra persona.
  begin
    insert into public.records (dynamic_id, collection, id, data, deleted) values (dyn, 'journal', 'jShared', '{}', true)
      on conflict (dynamic_id, collection, id) do update set data = excluded.data, deleted = excluded.deleted;
    raise exception 'FAIL: pet deleted a note of the Dom';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  -- Imágenes: un miembro sube a la carpeta de su dinámica y a ninguna otra.
  insert into storage.objects (bucket_id, name) values ('task-images', dyn::text || '/ok.jpg');
  begin
    insert into storage.objects (bucket_id, name) values ('task-images', gen_random_uuid()::text || '/ajena.jpg');
    raise exception 'FAIL: pet uploaded to another dynamic folder';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  -- Chat: un miembro escribe como sí mismo, no como otra persona, y no borra mensajes ajenos.
  insert into public.records (dynamic_id, collection, id, data) values (dyn, 'messages', 'mPet1', '{"authorId":"mPet","text":"hola"}');
  begin
    insert into public.records (dynamic_id, collection, id, data) values (dyn, 'messages', 'mFake', '{"authorId":"mDom","text":"suplantado"}');
    raise exception 'FAIL: pet wrote a chat message as the Dom';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  reset role;
  perform set_config('request.jwt.claims', json_build_object('sub', u_dom, 'role', 'authenticated')::text, true);
  set local role authenticated;
  select count(*) into n from public.records where id = 'mPet1';
  if n <> 1 then raise exception 'FAIL: dom cannot read the pet chat message'; end if;
  begin
    insert into public.records (dynamic_id, collection, id, data, deleted) values (dyn, 'messages', 'mPet1', '{}', true)
      on conflict (dynamic_id, collection, id) do update set data = excluded.data, deleted = excluded.deleted;
    raise exception 'FAIL: dom deleted a chat message of the pet';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  reset role;
  perform set_config('request.jwt.claims', json_build_object('sub', u_pet, 'role', 'authenticated')::text, true);
  set local role authenticated;
  reset role;

  -- Pruebas en foto: cada persona publica solo sus claves y envía solo sus pruebas.
  reset role;
  perform set_config('request.jwt.claims', json_build_object('sub', u_pet, 'role', 'authenticated')::text, true);
  set local role authenticated;
  insert into public.records (dynamic_id, collection, id, data) values (dyn, 'proofs', 'pf1', '{"authorId":"mPet"}');
  insert into storage.objects (bucket_id, name) values ('task-proofs', dyn::text || '/ok.bin');
  begin
    insert into public.records (dynamic_id, collection, id, data) values (dyn, 'deviceKeys', 'mDom:x', '{"authorId":"mDom"}');
    raise exception 'FAIL: pet published a key as the Dom';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  reset role;
  perform set_config('request.jwt.claims', json_build_object('sub', u_dom, 'role', 'authenticated')::text, true);
  set local role authenticated;
  begin
    insert into public.records (dynamic_id, collection, id, data, deleted) values (dyn, 'proofs', 'pf1', '{}', true)
      on conflict (dynamic_id, collection, id) do update set data = excluded.data, deleted = excluded.deleted;
    raise exception 'FAIL: dom deleted a proof of the pet';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  reset role;

  -- La autora sí puede borrar su nota (tumba con data vacía) y la otra persona recibe la tumba.
  perform set_config('request.jwt.claims', json_build_object('sub', u_dom, 'role', 'authenticated')::text, true);
  set local role authenticated;
  insert into public.records (dynamic_id, collection, id, data, deleted) values (dyn, 'journal', 'jPriv', '{}', true)
    on conflict (dynamic_id, collection, id) do update set data = excluded.data, deleted = excluded.deleted;
  insert into public.records (dynamic_id, collection, id, data, deleted) values (dyn, 'journal', 'jShared', '{}', true)
    on conflict (dynamic_id, collection, id) do update set data = excluded.data, deleted = excluded.deleted;
  reset role;
  perform set_config('request.jwt.claims', json_build_object('sub', u_pet, 'role', 'authenticated')::text, true);
  set local role authenticated;
  select count(*) into n from public.records where id = 'jShared' and deleted and data = '{}'::jsonb;
  if n <> 1 then raise exception 'FAIL: pet did not receive the deleted-note tombstone'; end if;
  select count(*) into n from public.records where id = 'jPriv';
  if n <> 1 then raise exception 'FAIL: pet should only see an empty tombstone of the deleted private note'; end if;
  select count(*) into n from public.records where id = 'jPriv' and data <> '{}'::jsonb;
  if n <> 0 then raise exception 'FAIL: pet can read the content of a private note'; end if;
  reset role;

  perform set_config('request.jwt.claims', json_build_object('sub', u_out, 'role', 'authenticated')::text, true);
  set local role authenticated;
  select count(*) into n from public.records;
  if n <> 0 then raise exception 'FAIL: outsider sees % records', n; end if;
  select count(*) into n from public.dynamics;
  if n <> 0 then raise exception 'FAIL: outsider sees dynamics'; end if;
  begin
    insert into storage.objects (bucket_id, name) values ('task-images', dyn::text || '/intruso.jpg');
    raise exception 'FAIL: outsider uploaded an image';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  select count(*) into n from storage.objects where bucket_id = 'task-proofs' and name like dyn::text || '/%';
  if n <> 0 then raise exception 'FAIL: outsider sees proof files'; end if;
  begin
    perform public.redeem_invite(code, 'mOut');
    raise exception 'FAIL: used invite worked twice';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  begin
    insert into public.records (dynamic_id, collection, id, data) values (dyn, 'tasks', 'evil', '{}');
    raise exception 'FAIL: outsider wrote records';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;
  reset role;

  raise exception 'ALL POLICY CHECKS PASSED (rolled back)';
end $$;
