-- Supabase ya no da permisos automáticos sobre las tablas nuevas a los roles
-- de la API. Sin estos GRANT la app recibe "permission denied" (42501).
-- Solo el rol authenticated: un usuario sin sesión no lee nada.
-- Qué filas ve o cambia cada usuario lo sigue decidiendo RLS.

grant select on public.perfiles to authenticated;
grant select, insert, update, delete on public.equipos to authenticated;
grant select, insert, update on public.prestamos to authenticated;
