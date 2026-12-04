-- YouAndMe: esquema inicial de sincronización.
-- Seguridad: RLS en todas las tablas; solo las personas de una dinámica ven sus datos.

create table public.dynamics (
  id uuid primary key default gen_random_uuid(),
  name text not null default '',
  created_by uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.memberships (
  dynamic_id uuid not null references public.dynamics (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  member_id text not null,                      -- id de la persona dentro de los datos de la app
  role text not null check (role in ('handler', 'pet', 'switcher', 'other')),
  joined_at timestamptz not null default now(),
  primary key (dynamic_id, user_id)
);
create index memberships_user_idx on public.memberships (user_id);

create table public.invites (
  code text primary key,
  dynamic_id uuid not null references public.dynamics (id) on delete cascade,
  role text not null check (role in ('handler', 'pet', 'switcher', 'other')),
  created_by uuid not null references auth.users (id) on delete cascade,
  expires_at timestamptz not null,
  used_by uuid references auth.users (id) on delete set null,
  used_at timestamptz
);

create table public.records (
  dynamic_id uuid not null references public.dynamics (id) on delete cascade,
  collection text not null,
  id text not null,
  data jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users (id) on delete set null,
  deleted boolean not null default false,
  primary key (dynamic_id, collection, id)
);
create index records_sync_idx on public.records (dynamic_id, updated_at);

-- ───────── funciones auxiliares (security definer, sin recursión de RLS) ─────────
create or replace function public.is_member(dyn uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.memberships m where m.dynamic_id = dyn and m.user_id = (select auth.uid()));
$$;

create or replace function public.my_member_id(dyn uuid)
returns text language sql stable security definer set search_path = '' as $$
  select m.member_id from public.memberships m where m.dynamic_id = dyn and m.user_id = (select auth.uid());
$$;

create or replace function public.is_handler(dyn uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.memberships m
    where m.dynamic_id = dyn and m.user_id = (select auth.uid()) and m.role in ('handler', 'switcher')
  );
$$;

-- ───────── RLS ─────────
alter table public.dynamics enable row level security;
alter table public.memberships enable row level security;
alter table public.invites enable row level security;
alter table public.records enable row level security;

create policy dynamics_select on public.dynamics for select to authenticated
  using (public.is_member(id));
create policy dynamics_update on public.dynamics for update to authenticated
  using (public.is_handler(id)) with check (public.is_handler(id));

create policy memberships_select on public.memberships for select to authenticated
  using (public.is_member(dynamic_id));

-- Las invitaciones solo se gestionan con las funciones de abajo.
create policy invites_select on public.invites for select to authenticated
  using (public.is_member(dynamic_id));

-- Lectura: miembros de la dinámica. Las notas privadas del diario solo las lee quien las escribió.
create policy records_select on public.records for select to authenticated
  using (
    public.is_member(dynamic_id)
    and (
      collection <> 'journal'
      or coalesce((data ->> 'shared')::boolean, false)
      or data ->> 'authorId' = public.my_member_id(dynamic_id)
    )
  );

-- Escritura: miembros. Los protocolos solo los escribe quien guía; el diario solo su autor.
create policy records_insert on public.records for insert to authenticated
  with check (
    public.is_member(dynamic_id)
    and (collection <> 'rules' or public.is_handler(dynamic_id))
    and (collection <> 'journal' or data ->> 'authorId' = public.my_member_id(dynamic_id))
  );
create policy records_update on public.records for update to authenticated
  using (
    public.is_member(dynamic_id)
    and (collection <> 'journal' or data ->> 'authorId' = public.my_member_id(dynamic_id))
  )
  with check (
    public.is_member(dynamic_id)
    and (collection <> 'rules' or public.is_handler(dynamic_id))
    and (collection <> 'journal' or data ->> 'authorId' = public.my_member_id(dynamic_id))
  );
-- No se borra nunca: se marca `deleted` para que el borrado llegue a los demás móviles.

-- La hora y el autor los pone el servidor.
create or replace function public.records_stamp()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  new.updated_by := (select auth.uid());
  return new;
end;
$$;
create trigger records_stamp_trg before insert or update on public.records
  for each row execute function public.records_stamp();

-- ───────── funciones de la app ─────────
create or replace function public.create_dynamic(p_name text, p_member_id text, p_role text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
  new_id uuid;
begin
  if uid is null then raise exception 'not authenticated'; end if;
  insert into public.dynamics (name, created_by) values (coalesce(p_name, ''), uid) returning id into new_id;
  insert into public.memberships (dynamic_id, user_id, member_id, role) values (new_id, uid, p_member_id, p_role);
  return new_id;
end;
$$;

create or replace function public.create_invite(p_dynamic uuid, p_role text)
returns text language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
  new_code text;
begin
  if uid is null or not public.is_member(p_dynamic) then raise exception 'not allowed'; end if;
  new_code := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
  insert into public.invites (code, dynamic_id, role, created_by, expires_at)
  values (new_code, p_dynamic, p_role, uid, now() + interval '48 hours');
  return new_code;
end;
$$;

create or replace function public.redeem_invite(p_code text, p_member_id text)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
  inv public.invites%rowtype;
begin
  if uid is null then raise exception 'not authenticated'; end if;
  select * into inv from public.invites where code = upper(trim(p_code)) for update;
  if not found or inv.used_at is not null or inv.expires_at < now() then
    raise exception 'invalid or expired invite';
  end if;
  insert into public.memberships (dynamic_id, user_id, member_id, role)
  values (inv.dynamic_id, uid, p_member_id, inv.role)
  on conflict do nothing;
  update public.invites set used_by = uid, used_at = now() where code = inv.code;
  return inv.dynamic_id;
end;
$$;

revoke all on function public.create_dynamic(text, text, text) from public, anon;
revoke all on function public.create_invite(uuid, text) from public, anon;
revoke all on function public.redeem_invite(text, text) from public, anon;
revoke all on function public.is_member(uuid) from public, anon;
revoke all on function public.my_member_id(uuid) from public, anon;
revoke all on function public.is_handler(uuid) from public, anon;
grant execute on function public.create_dynamic(text, text, text) to authenticated;
grant execute on function public.create_invite(uuid, text) to authenticated;
grant execute on function public.redeem_invite(text, text) to authenticated;
grant execute on function public.is_member(uuid) to authenticated;
grant execute on function public.my_member_id(uuid) to authenticated;
grant execute on function public.is_handler(uuid) to authenticated;

-- Cambios en vivo para las personas de la dinámica (Realtime respeta RLS).
alter publication supabase_realtime add table public.records;
