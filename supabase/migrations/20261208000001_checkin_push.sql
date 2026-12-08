-- Avisar también a quien guía cuando hay un check-in nuevo. El aviso sigue siendo genérico.

create or replace function public.records_notify()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  targets jsonb;
  to_handlers boolean := false;
  to_member text;
begin
  if new.collection = 'messages' then
    null; -- a todas las demás personas
  elsif new.collection = 'tasks' then
    if coalesce((new.data ->> 'proposed')::boolean, false) then
      to_handlers := true;
    else
      to_member := coalesce(new.data ->> 'assigneeId', '');
    end if;
  elsif new.collection = 'completions' and new.data ->> 'status' = 'pending' then
    to_handlers := true;
  elsif new.collection = 'checkIns' then
    to_handlers := true;
  else
    return new;
  end if;

  -- como mucho un aviso cada 30 segundos por móvil
  with due as (
    update public.push_tokens t set last_sent_at = now()
      from public.memberships m
     where m.dynamic_id = new.dynamic_id and t.dynamic_id = m.dynamic_id and t.user_id = m.user_id
       and m.user_id is distinct from new.updated_by
       and (not to_handlers or m.role in ('handler', 'switcher'))
       and (to_member is null or m.member_id = to_member)
       and (t.last_sent_at is null or t.last_sent_at < now() - interval '30 seconds')
    returning t.token, t.locale
  )
  select jsonb_agg(jsonb_build_object('token', token, 'locale', locale)) into targets from due;

  if targets is not null then
    perform net.http_post(
      url := 'https://vfssjbucgkbctpehvatd.supabase.co/functions/v1/notify',
      headers := jsonb_build_object('Content-Type', 'application/json',
                                    'x-push-secret', (select secret from public.push_config)),
      body := jsonb_build_object('targets', targets));
  end if;
  return new;
exception when others then
  return new; -- un aviso que falla nunca impide guardar
end;
$$;
