# AgroGranja Manager para Render

Estructura (no cambies los nombres):
- `public/index.html`  → la página (es lo único que se publica)
- `render.yaml`        → configuración para Render
- `supabase.sql`       → la base de datos (se pega en Supabase, no se publica)

## 1. Supabase (base de datos gratis)
1. Crea un proyecto en https://supabase.com
2. Authentication → Sign In / Providers → Email: desactiva **Confirm email**.
3. SQL Editor → New query: pega todo `supabase.sql` y pulsa **Run**.
4. Project Settings → API: copia **Project URL** y la clave **anon public**.
5. Abre `public/index.html` con el Bloc de notas, busca `PEGA_AQUI` y reemplaza las dos frases por tu URL y tu clave (dentro de las comillas). Guarda.

## 2. GitHub
1. En https://github.com crea un repositorio **Private** (ej. `agrogranja`).
2. Pulsa **uploading an existing file** y arrastra el CONTENIDO de esta carpeta (`public`, `render.yaml`, `supabase.sql`, `LEEME.md`). Pulsa **Commit changes**.

## 3. Render
1. En https://render.com entra con tu cuenta de GitHub.
2. **New → Blueprint**, elige tu repositorio y pulsa **Apply**.
   (Alternativa manual: New → Static Site, Build Command vacío, **Publish Directory = public**.)
3. En unos minutos tendrás tu enlace `https://agrogranja.onrender.com`.

## 4. Administrador
1. Abre tu enlace → **Crear cuenta nueva** → usuario `admin`.
2. En Supabase (SQL Editor) ejecuta:
   `update profiles set rol = 'admin' where usuario = 'admin';`
3. Cierra sesión y entra de nuevo.
4. Los trabajadores se registran igual y tú les das el rol en Configuración → Usuarios → Editar.

## Para actualizar la página
Cambia `public/index.html` en GitHub (Add file → Upload files) y Render se actualiza solo.
Nunca pegues la clave `service_role` de Supabase en ningún archivo; solo la `anon public`.
