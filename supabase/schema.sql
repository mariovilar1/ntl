-- National Tossit League: tablas y funciones en Supabase.
-- La contraseña NO se guarda aquí: se crea aparte con
--   insert into ntl_auth (username, pw_hash) values ('NTL', crypt('CONTRASEÑA', gen_salt('bf')));

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.ntl_state (
  id int primary key default 1 check (id = 1),
  data jsonb not null,
  version int not null default 1,
  updated_at timestamptz not null default now()
);

create table if not exists public.ntl_auth (
  username text primary key,
  pw_hash text not null
);

-- Sin políticas: nadie puede leer ni escribir las tablas directamente.
alter table public.ntl_state enable row level security;
alter table public.ntl_auth enable row level security;

insert into public.ntl_state (id, data)
values (1, '{"target":13,"players":["Víctor","Samuel","Mario","Xosé","Carlos","Chema"],"dates":["2026-12-09","","","",""],"results":{}}')
on conflict (id) do nothing;

create or replace function public.ntl_check(u text, p text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if not exists (select 1 from ntl_auth where lower(username) = lower(u) and pw_hash = crypt(p, pw_hash)) then
    raise exception 'Usuario o contraseña incorrectos' using errcode = '28P01';
  end if;
end $$;

create or replace function public.ntl_load(u text, p text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform ntl_check(u, p);
  return (select jsonb_build_object('data', data, 'version', version) from ntl_state where id = 1);
end $$;

create or replace function public.ntl_save(u text, p text, d jsonb, v int) returns int
language plpgsql security definer set search_path = public, extensions as $$
declare nv int;
begin
  perform ntl_check(u, p);
  update ntl_state set data = d, version = version + 1, updated_at = now()
   where id = 1 and version = v returning version into nv;
  if nv is null then
    raise exception 'Otra persona guardó a la vez' using errcode = '40001';
  end if;
  return nv;
end $$;

revoke all on function public.ntl_check(text, text) from public, anon, authenticated;
revoke all on function public.ntl_load(text, text) from public;
revoke all on function public.ntl_save(text, text, jsonb, int) from public;
grant execute on function public.ntl_load(text, text) to anon;
grant execute on function public.ntl_save(text, text, jsonb, int) to anon;
