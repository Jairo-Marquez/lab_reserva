# LabReserva

Aplicación móvil en Flutter para que los estudiantes soliciten préstamos de
equipos de laboratorio y el encargado gestione las solicitudes, entregas y
devoluciones.

Proyecto final de Programación Móvil II, Univalle.

- **Tablero Trello:** <https://trello.com/b/keC2YbLY/labreserva>
- **Repositorio:** <https://github.com/Jairo-Marquez/lab_reserva>

## Integrantes

| Integrante | Responsabilidad |
| --- | --- |
| Jairo Marquez | Git Master; autenticación, catálogo, MVVM y rutas, préstamos, favoritos locales, mapa y fotos |
| Santiago Soria | Pantalla de solicitud de préstamo (primera entrega, rama `solicitud-prestamo`) |

## Funcionalidades

- **Inicio de sesión y registro** con Supabase Auth. Cada usuario tiene un rol
  (`estudiante` o `encargado`); las rutas de alta y edición de equipos solo
  abren para el encargado.
- **Catálogo** de equipos en la nube con búsqueda, filtro por estado y
  disponibilidad en un rango de fechas.
- **Alta y edición de equipos** (encargado) con validaciones del código de
  inventario, foto subida a **Cloudinary** y ubicación marcada en el mapa.
- **Préstamos:** el estudiante solicita un equipo entre dos fechas; el
  encargado aprueba, rechaza, entrega y registra la devolución. La base de
  datos impide dos préstamos activos del mismo equipo en fechas cruzadas.
- **Favoritos** guardados en una base local **SQLite** (`sqflite`), también sin
  conexión.
- **Mapa OpenStreetMap** (`flutter_map`) con un marcador por laboratorio y la
  atribución © OpenStreetMap visible.
- Estados de carga, mensajes de error en español y botón de reintento en cada
  pantalla que consulta la nube.

## Tecnologías

- Flutter 3.50 y Dart 3.14, con `material_ui`.
- Arquitectura **MVVM**: repositorios (`lib/data`) → ViewModels con
  `ChangeNotifier` → vistas (`lib/ui`), unidos con `provider`.
- Navegación con **go_router**: pestañas Catálogo, Mapa, Préstamos y Favoritos
  (`StatefulShellRoute`) y redirecciones según la sesión y el rol.
- **Supabase**: Auth y Postgres con Row Level Security.
- **sqflite** para la base local.
- **flutter_map** + `latlong2` para el mapa OSM.
- **Cloudinary** (subida sin firma con `http` e `image_picker`).

## Cómo ejecutarla

1. Copia `config/supabase.example.json` a `config/supabase.json` y llena:

   | Variable | Dónde se obtiene |
   | --- | --- |
   | `SUPABASE_URL` | Supabase → *Project Settings → API* |
   | `SUPABASE_PUBLISHABLE_KEY` | Supabase → *Project Settings → API Keys* (clave pública) |
   | `CLOUDINARY_CLOUD_NAME` | Cloudinary → *Dashboard* |
   | `CLOUDINARY_UPLOAD_PRESET` | Cloudinary → *Settings → Upload → Upload presets* (modo **Unsigned**) |

   `config/supabase.json` está en `.gitignore`: el repositorio no guarda
   contraseñas, tokens ni el API secret de Cloudinary.
2. Instala las dependencias y corre la app:

   ```powershell
   flutter pub get
   flutter run --dart-define-from-file=config/supabase.json
   ```

   En Windows, compilar plugins requiere tener activado el Modo de
   desarrollador.
3. Pruebas automáticas:

   ```powershell
   flutter test
   ```

## Base de datos

### Nube (Supabase)

El esquema está en `supabase/migrations/`. Para un proyecto nuevo se pega cada
archivo en el *SQL Editor*, en orden de fecha, y se ejecuta una vez.

| Tabla | Contenido | Quién escribe |
| --- | --- | --- |
| `perfiles` | Nombre y rol de cada usuario. Se crea sola al registrarse. | Trigger al registrarse |
| `equipos` | Catálogo: código, nombre, categoría, laboratorio, estado, `foto_url`, `latitud`, `longitud`. | Encargado |
| `prestamos` | Solicitudes con equipo, estudiante, fechas y estado. | Estudiante (crea pendientes), encargado (cambia estado) |

- `prestamos_sin_cruce` impide dos préstamos aprobados o entregados del mismo
  equipo en fechas que se crucen.
- `equipos_ocupados(desde, hasta)` devuelve los equipos ocupados en un rango.

Para convertir una cuenta en encargado:

```sql
update public.perfiles set rol = 'encargado'
where id = (select id from auth.users where email = 'correo@ejemplo.com');
```

### Local (SQLite)

| Tabla | Contenido |
| --- | --- |
| `favoritos` | `usuario_id`, `equipo_id`, nombre, código y laboratorio del equipo, fecha. Clave primaria (`usuario_id`, `equipo_id`). |

## Flujo de trabajo en Git

- `main` solo recibe cambios por pull request.
- Cada funcionalidad se trabaja en una rama `feature/...` y se integra con un
  PR; cada tarjeta de Trello enlaza su PR.
