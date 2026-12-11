-- AgroGranja Manager · base de datos en Supabase
-- Pega TODO este archivo en Supabase > SQL Editor > New query > Run

create table profiles (
  id uuid primary key references auth.users on delete cascade,
  usuario text unique not null, nombre text default '', telefono text default '',
  rol text not null default 'cliente' check (rol in ('admin','vendedor','almacen','cajero','cliente')),
  activo boolean not null default true, created_at timestamptz default now());

create table agm_state (id int primary key default 1, data jsonb not null, version int not null default 1, updated_at timestamptz default now());

create table catalogo (id text primary key, especie text, especie_nombre text, raza text, sexo text, edad text,
  peso_kg numeric, cant int, precio numeric, foto text, individual boolean);

create table interes (user_id uuid references auth.users on delete cascade, lote_id text,
  fav boolean default false, interesa boolean default false, est int default 0, ts timestamptz default now(),
  primary key (user_id, lote_id));

create table vistas (lote_id text primary key, n int not null default 0);

create function es_staff() returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from profiles where id=auth.uid() and activo and rol in ('admin','vendedor','almacen','cajero')) $$;
create function es_admin() returns boolean language sql stable security definer set search_path=public as
$$ select exists(select 1 from profiles where id=auth.uid() and activo and rol='admin') $$;

-- toda cuenta nueva nace como "cliente"; solo un admin cambia roles
create function nuevo_perfil() returns trigger language plpgsql security definer set search_path=public as
$$ begin insert into profiles(id,usuario,nombre,telefono) values (new.id, lower(new.raw_user_meta_data->>'usuario'),
  coalesce(new.raw_user_meta_data->>'nombre',''), coalesce(new.raw_user_meta_data->>'telefono','')); return new; end $$;
create trigger al_crear_usuario after insert on auth.users for each row execute function nuevo_perfil();

create function publicar_catalogo(items jsonb) returns void language plpgsql security definer set search_path=public as
$$ begin if not es_staff() then raise exception 'no autorizado'; end if;
  delete from catalogo where true;
  insert into catalogo select * from jsonb_populate_recordset(null::catalogo, items); end $$;

create function ver_animal(p_lote text) returns void language sql security definer set search_path=public as
$$ insert into vistas(lote_id,n) values (p_lote,1) on conflict (lote_id) do update set n=vistas.n+1 $$;

create view popularidad as
  select l.lote_id, coalesce(i.fav,0) fav, coalesce(i.interesa,0) interesa, coalesce(i.n_est,0) n_est, coalesce(i.sum_est,0) sum_est, coalesce(v.n,0) vis
  from (select lote_id from interes union select lote_id from vistas) l
  left join (select lote_id, count(*) filter (where fav) fav, count(*) filter (where interesa) interesa,
             count(*) filter (where est>0) n_est, coalesce(sum(est),0) sum_est from interes group by lote_id) i using (lote_id)
  left join vistas v using (lote_id);

alter table profiles enable row level security; alter table agm_state enable row level security;
alter table catalogo enable row level security; alter table interes enable row level security; alter table vistas enable row level security;

create policy p_ver on profiles for select using (id=auth.uid() or es_staff());
create policy p_admin on profiles for update using (es_admin()) with check (es_admin());
create policy s_all on agm_state for all using (es_staff()) with check (es_staff());
create policy c_ver on catalogo for select to authenticated using (true);
create policy i_ver on interes for select using (user_id=auth.uid() or es_staff());
create policy i_esc on interes for all using (user_id=auth.uid()) with check (user_id=auth.uid());
create policy v_ver on vistas for select using (es_staff());
grant select on popularidad to authenticated;
