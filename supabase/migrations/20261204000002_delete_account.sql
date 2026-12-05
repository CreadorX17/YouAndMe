-- Borrar la propia cuenta sin llevarse por delante la dinámica de la pareja.
--  · Si quedan otras personas en la dinámica, la propiedad pasa a otra de ellas y la dinámica sigue.
--  · Si era la única persona, la dinámica y todos sus datos se borran.
--  · Las notas privadas del diario de quien se va se borran siempre; las compartidas se quedan en la dinámica.
create or replace function public.delete_my_account()
returns void language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := (select auth.uid());
  d record;
  heir uuid;
begin
  if uid is null then raise exception 'not authenticated'; end if;

  for d in select m.dynamic_id, m.member_id from public.memberships m where m.user_id = uid loop
    -- notas privadas de esta persona: se marcan como borradas para que desaparezcan de todos los móviles
    update public.records
       set data = '{}'::jsonb, deleted = true
     where dynamic_id = d.dynamic_id
       and collection = 'journal'
       and data ->> 'authorId' = d.member_id
       and not coalesce((data ->> 'shared')::boolean, false);

    select m2.user_id into heir
      from public.memberships m2
     where m2.dynamic_id = d.dynamic_id and m2.user_id <> uid
     order by m2.joined_at limit 1;

    if heir is not null then
      update public.dynamics set created_by = heir where id = d.dynamic_id and created_by = uid;
    end if;
  end loop;

  -- Sin heredero, la dinámica cae junto con la cuenta (on delete cascade).
  delete from auth.users where id = uid;
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- Al borrar una cuenta la base de datos quita el autor de sus registros (on delete set null) y el sello
-- automático lo volvía a poner, lo que rompía el borrado. Ese caso concreto se deja tal cual.
create or replace function public.records_stamp()
returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and new.updated_by is null and old.updated_by is not null
     and new.data = old.data and new.deleted = old.deleted then
    new.updated_at := old.updated_at;
    return new;
  end if;
  new.updated_at := now();
  new.updated_by := (select auth.uid());
  return new;
end;
$$;
