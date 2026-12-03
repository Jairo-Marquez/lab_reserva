-- LabReserva: esquema inicial en Supabase (Postgres).
-- Ejecutar una vez en el SQL Editor del proyecto (o con `supabase db push`).
-- Tablas: perfiles (rol de cada usuario), equipos (catálogo) y prestamos
-- (base para el módulo de solicitudes). Todo protegido con Row Level Security.

create extension if not exists btree_gist with schema extensions;

-- ---------------------------------------------------------------------------
-- Perfiles: uno por usuario de Supabase Auth. Se crea solo al registrarse.
-- ---------------------------------------------------------------------------
create table public.perfiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nombre text not null,
  rol text not null default 'estudiante'
    check (rol in ('estudiante', 'encargado')),
  creado_en timestamptz not null default now()
);

alter table public.perfiles enable row level security;

-- security definer: consulta perfiles sin pasar por su propia RLS.
create or replace function public.es_encargado()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.perfiles
    where id = (select auth.uid()) and rol = 'encargado'
  );
$$;

revoke execute on function public.es_encargado() from public, anon;
grant execute on function public.es_encargado() to authenticated;

create policy "Cada usuario ve su perfil; el encargado ve todos"
  on public.perfiles for select to authenticated
  using (id = (select auth.uid()) or (select public.es_encargado()));

create or replace function public.crear_perfil()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.perfiles (id, nombre)
  values (
    new.id,
    coalesce(
      nullif(trim(new.raw_user_meta_data ->> 'nombre'), ''),
      split_part(new.email, '@', 1)
    )
  );
  return new;
end;
$$;

create trigger al_registrar_usuario
  after insert on auth.users
  for each row execute function public.crear_perfil();

-- ---------------------------------------------------------------------------
-- Equipos: catálogo del laboratorio. Lo leen todos; lo edita el encargado.
-- ---------------------------------------------------------------------------
create table public.equipos (
  id bigint generated always as identity primary key,
  codigo text not null unique check (length(trim(codigo)) > 0),
  nombre text not null check (length(trim(nombre)) > 0),
  categoria text not null check (length(trim(categoria)) > 0),
  laboratorio text not null check (length(trim(laboratorio)) > 0),
  descripcion text not null default '',
  estado text not null default 'disponible'
    check (estado in ('disponible', 'mantenimiento', 'baja')),
  creado_en timestamptz not null default now()
);

alter table public.equipos enable row level security;

create policy "Usuarios autenticados ven el catálogo"
  on public.equipos for select to authenticated
  using (true);

create policy "El encargado agrega equipos"
  on public.equipos for insert to authenticated
  with check ((select public.es_encargado()));

create policy "El encargado edita equipos"
  on public.equipos for update to authenticated
  using ((select public.es_encargado()))
  with check ((select public.es_encargado()));

create policy "El encargado elimina equipos"
  on public.equipos for delete to authenticated
  using ((select public.es_encargado()));

-- ---------------------------------------------------------------------------
-- Préstamos: base para el módulo de solicitudes (Santiago).
-- La restricción prestamos_sin_cruce impide dos préstamos aprobados o
-- entregados del mismo equipo en fechas que se crucen.
-- ---------------------------------------------------------------------------
create table public.prestamos (
  id bigint generated always as identity primary key,
  equipo_id bigint not null references public.equipos (id) on delete restrict,
  estudiante_id uuid not null default auth.uid()
    references public.perfiles (id) on delete cascade,
  fecha_inicio date not null,
  fecha_devolucion date not null,
  estado text not null default 'pendiente'
    check (estado in ('pendiente', 'aprobado', 'rechazado', 'entregado', 'devuelto')),
  creado_en timestamptz not null default now(),
  constraint prestamos_fechas_validas check (fecha_devolucion >= fecha_inicio),
  constraint prestamos_sin_cruce exclude using gist (
    equipo_id with =,
    daterange(fecha_inicio, fecha_devolucion, '[]') with &&
  ) where (estado in ('aprobado', 'entregado'))
);

create index prestamos_estudiante_idx on public.prestamos (estudiante_id);

alter table public.prestamos enable row level security;

create policy "El estudiante ve sus préstamos; el encargado ve todos"
  on public.prestamos for select to authenticated
  using (estudiante_id = (select auth.uid()) or (select public.es_encargado()));

create policy "El estudiante crea solicitudes pendientes propias"
  on public.prestamos for insert to authenticated
  with check (estudiante_id = (select auth.uid()) and estado = 'pendiente');

create policy "El encargado cambia el estado de los préstamos"
  on public.prestamos for update to authenticated
  using ((select public.es_encargado()))
  with check ((select public.es_encargado()));

-- Equipos ocupados (préstamo aprobado o entregado) entre dos fechas.
-- security definer: el estudiante no ve préstamos ajenos, pero sí necesita
-- saber qué equipos están ocupados para consultar la disponibilidad.
create or replace function public.equipos_ocupados(desde date, hasta date)
returns setof bigint
language sql
stable
security definer
set search_path = ''
as $$
  select distinct p.equipo_id
  from public.prestamos p
  where p.estado in ('aprobado', 'entregado')
    and daterange(p.fecha_inicio, p.fecha_devolucion, '[]')
        && daterange(desde, hasta, '[]');
$$;

revoke execute on function public.equipos_ocupados(date, date) from public, anon;
grant execute on function public.equipos_ocupados(date, date) to authenticated;

-- ---------------------------------------------------------------------------
-- Datos iniciales del catálogo.
-- ---------------------------------------------------------------------------
insert into public.equipos (codigo, nombre, categoria, laboratorio, descripcion) values
  ('ELE-001', 'Arduino Uno', 'Microcontroladores', 'Laboratorio de Electrónica', 'Placa Arduino Uno R3 con cable USB.'),
  ('ELE-002', 'Multímetro digital', 'Medición', 'Laboratorio de Electrónica', 'Multímetro con puntas de prueba, mide voltaje, corriente y resistencia.'),
  ('ELE-003', 'Osciloscopio digital', 'Medición', 'Laboratorio de Electrónica', 'Osciloscopio de 2 canales, 100 MHz.'),
  ('ELE-004', 'Fuente de alimentación', 'Energía', 'Laboratorio de Electrónica', 'Fuente regulable 0-30 V / 0-5 A.'),
  ('SIS-001', 'Raspberry Pi 4', 'Microcontroladores', 'Laboratorio de Sistemas', 'Raspberry Pi 4 de 4 GB con fuente y microSD.'),
  ('SIS-002', 'Kit de sensores IoT', 'Sensores', 'Laboratorio de Sistemas', 'Sensores de temperatura, humedad, distancia y movimiento.'),
  ('RED-001', 'Router Cisco', 'Redes', 'Laboratorio de Redes', 'Router Cisco ISR para prácticas de enrutamiento.');
