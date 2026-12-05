-- Comprobación de borrar la cuenta. Se ejecuta en el editor SQL de Supabase y lo deshace todo al final.
do $$
declare
  u_dom uuid := gen_random_uuid();
  u_pet uuid := gen_random_uuid();
  u_solo uuid := gen_random_uuid();
  dyn uuid;
  dyn_solo uuid;
  code text;
  n int;
begin
  insert into auth.users (id, email, aud, role) values
    (u_dom, 'dom@test.invalid', 'authenticated', 'authenticated'),
    (u_pet, 'pet@test.invalid', 'authenticated', 'authenticated'),
    (u_solo, 'solo@test.invalid', 'authenticated', 'authenticated');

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
  reset role;

  -- una persona sin cuenta no puede borrar nada
  perform set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
  begin
    perform public.delete_my_account();
    raise exception 'FAIL: anonymous could call delete_my_account';
  exception when others then
    if sqlerrm like 'FAIL%' then raise; end if;
  end;

  -- el Dom (creador) borra su cuenta: la dinámica sigue con la pareja
  perform set_config('request.jwt.claims', json_build_object('sub', u_dom, 'role', 'authenticated')::text, true);
  set local role authenticated;
  perform public.delete_my_account();
  reset role;

  select count(*) into n from auth.users where id = u_dom;
  if n <> 0 then raise exception 'FAIL: account was not deleted'; end if;
  select count(*) into n from public.dynamics where id = dyn;
  if n <> 1 then raise exception 'FAIL: the dynamic disappeared while a partner remains'; end if;
  select count(*) into n from public.dynamics where id = dyn and created_by = u_pet;
  if n <> 1 then raise exception 'FAIL: ownership did not pass to the partner'; end if;
  select count(*) into n from public.records where dynamic_id = dyn and id = 'jPriv' and deleted;
  if n <> 1 then raise exception 'FAIL: private note was not erased'; end if;
  select count(*) into n from public.records where dynamic_id = dyn and id in ('t1', 'jShared') and not deleted;
  if n <> 2 then raise exception 'FAIL: shared data was lost'; end if;

  -- quien estaba solo se lleva la dinámica entera
  perform set_config('request.jwt.claims', json_build_object('sub', u_solo, 'role', 'authenticated')::text, true);
  set local role authenticated;
  dyn_solo := public.create_dynamic('Solo', 'mSolo', 'handler');
  insert into public.records (dynamic_id, collection, id, data) values (dyn_solo, 'tasks', 't9', '{"title":"x"}');
  perform public.delete_my_account();
  reset role;
  select count(*) into n from public.dynamics where id = dyn_solo;
  if n <> 0 then raise exception 'FAIL: a dynamic with no members was left behind'; end if;
  select count(*) into n from public.records where dynamic_id = dyn_solo;
  if n <> 0 then raise exception 'FAIL: records of an empty dynamic were left behind'; end if;

  raise notice 'ALL DELETE-ACCOUNT CHECKS PASSED';
  raise exception 'rollback on purpose';
exception when others then
  if sqlerrm = 'rollback on purpose' then
    raise notice 'rolled back (ok)';
  else
    raise;
  end if;
end $$;
