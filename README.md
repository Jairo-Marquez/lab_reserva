# LabReserva

Aplicación móvil en Flutter para que los estudiantes soliciten préstamos de
equipos de laboratorio y el encargado gestione las solicitudes y devoluciones.

Proyecto de Programación Móvil II, Univalle.

| Integrante | Rol |
| --- | --- |
| Jairo Marquez | Git Master, autenticación y catálogo de equipos |
| Santiago Soria | Préstamos, solicitudes, aprobación e historial |

## Tecnologías

- Flutter (Dart), con `material_ui`.
- [Supabase](https://supabase.com): autenticación con correo y contraseña y
  base de datos Postgres en la nube, protegida con Row Level Security.

## Cómo ejecutarla

1. Pide al Git Master el archivo `config/supabase.json` (no se sube al
   repositorio) o cópialo desde `config/supabase.example.json` con los datos
   del proyecto de Supabase (*Project Settings → API Keys*).
2. Instala las dependencias y corre la app:

   ```powershell
   flutter pub get
   flutter run --dart-define-from-file=config/supabase.json
   ```

   En Windows, compilar plugins requiere tener activado el Modo de
   desarrollador.

## Base de datos

El esquema está en `supabase/migrations/`. Para un proyecto nuevo de
Supabase se pega cada archivo en el *SQL Editor*, en orden de fecha, y se
ejecuta una vez. `20261203_permisos_api.sql` da a los usuarios con sesión
permiso sobre las tablas; sin él la app muestra «No tienes permiso».

| Tabla | Contenido | Quién escribe |
| --- | --- | --- |
| `perfiles` | Nombre y rol (`estudiante` o `encargado`) de cada usuario. Se crea sola al registrarse. | Trigger al registrarse |
| `equipos` | Catálogo de equipos del laboratorio. | Encargado |
| `prestamos` | Solicitudes de préstamo con fechas y estado. | Estudiante (crea pendientes), encargado (cambia estado) |

- La restricción `prestamos_sin_cruce` impide dos préstamos aprobados o
  entregados del mismo equipo en fechas que se crucen.
- La función `equipos_ocupados(desde, hasta)` devuelve los equipos ocupados en
  un rango de fechas; la usa el catálogo para mostrar la disponibilidad.

Para convertir una cuenta en encargado (desde el *SQL Editor*):

```sql
update public.perfiles set rol = 'encargado'
where id = (select id from auth.users where email = 'correo@ejemplo.com');
```

## Flujo de trabajo en Git

- `main` solo recibe cambios por pull request.
- Cada integrante trabaja en su rama (`feature/...`) y abre un PR hacia `main`.
