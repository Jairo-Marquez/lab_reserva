-- Proyecto final: foto (Cloudinary) y ubicación (mapa OSM) de cada equipo.
-- Ejecutar una vez en el SQL Editor del proyecto de Supabase.

alter table public.equipos
  add column foto_url text
    check (foto_url is null or foto_url like 'https://res.cloudinary.com/%'),
  add column latitud double precision
    check (latitud is null or latitud between -90 and 90),
  add column longitud double precision
    check (longitud is null or longitud between -180 and 180),
  add constraint equipos_ubicacion_completa
    check ((latitud is null) = (longitud is null));

-- Ubicación inicial: alrededor del campus Tiquipaya de Univalle
-- (-17.3314, -66.2257 según OpenStreetMap). Son puntos aproximados:
-- el encargado puede mover cada equipo desde la app tocando el mapa.
update public.equipos set latitud = -17.33125, longitud = -66.22595
  where laboratorio = 'Laboratorio de Electrónica';
update public.equipos set latitud = -17.33160, longitud = -66.22550
  where laboratorio = 'Laboratorio de Sistemas';
update public.equipos set latitud = -17.33110, longitud = -66.22530
  where laboratorio = 'Laboratorio de Redes';
