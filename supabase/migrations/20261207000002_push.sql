-- Avisos en el móvil. La base de datos decide a quién avisar; la función `notify` solo envía
-- un texto genérico. Nunca sale de aquí el contenido de un mensaje, una tarea o una foto.

create extension if not exists pg_net;

create table public.push_tokens (
  token text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  dynamic_id uuid not null references public.dynamics (id) on delete cascade,
  locale text not null default 'es',
  last_sent_at timestamptz,
  updated_at timestamptz not null default now()
);
create index push_tokens_user_idx on public.push_tokens (user_id, dynamic_id);
-- sin políticas: solo se toca con las funciones de abajo
alter table public.push_tokens enable row level security;

-- Contraseña compartida entre el disparador y la función de envío; la genera la propia base de datos.
create table public.push_config (
  id boolean primary key default true check (id),
  secret text not null default replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '')
);
alter table public.push_config enable row level security;
insert into public.push_config default values;

create or replace function public.register_push_token(p_token text, p_dynamic uuid, p_locale text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
begin
  if uid is null or not public.is_member(p_dynamic) then raise exception 'not allowed'; end if;
  if length(coalesce(p_token, '')) not between 20 and 4096 then raise exception 'bad token'; end if;
  -- el mismo móvil con otra cuenta pasa a ser de la cuenta actual
  insert into public.push_tokens (token, user_id, dynamic_id, locale)
  values (p_token, uid, p_dynamic, left(coalesce(p_locale, 'es'), 5))
  on conflict (token) do update
    set user_id = excluded.user_id, dynamic_id = excluded.dynamic_id, locale = excluded.locale, updated_at = now();
end;
$$;

create or replace function public.unregister_push_token(p_token text)
returns void language sql security definer set search_path = '' as $$
  delete from public.push_tokens where token = p_token and user_id = (select auth.uid());
$$;

-- Para la función de envío (rol de servicio).
create or replace function public.push_secret()
returns text language sql stable security definer set search_path = '' as $$
  select secret from public.push_config;
$$;

create or replace function public.drop_push_token(p_token text)
returns void language sql security definer set search_path = '' as $$
  delete from public.push_tokens where token = p_token;
$$;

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

create trigger records_notify_trg after insert on public.records
  for each row when (not new.deleted) execute function public.records_notify();

revoke all on function public.register_push_token(text, uuid, text) from public, anon;
revoke all on function public.unregister_push_token(text) from public, anon;
revoke all on function public.push_secret() from public, anon, authenticated;
revoke all on function public.drop_push_token(text) from public, anon, authenticated;
revoke all on function public.records_notify() from public, anon, authenticated;
grant execute on function public.register_push_token(text, uuid, text) to authenticated;
grant execute on function public.unregister_push_token(text) to authenticated;
grant execute on function public.push_secret() to service_role;
grant execute on function public.drop_push_token(text) to service_role;
