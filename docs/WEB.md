# circuit-colors.fervalis.com

Sitio estático de la app (Cloudflare Pages, proyecto `circuit-colors-web`): portada y política de privacidad en inglés (`/`, `/privacy` → `web/privacy.html`) y español (`/es/`, `/es/privacy` → `web/es/privacy.html`). Los `.html` se sirven sin extensión y sin barra final (así `/privacy` responde 200, sin redirección). Mismo patrón que `estiba.fervalis.com` (`fervalis/estiba` → `docs/WEB.md`).

La app enlaza a `/privacy` y `/es/privacy` (Ajustes → Acerca de), y Play Console pide la misma URL. **No cambiar esas rutas.**

## Publicar

Desde la raíz del repo (el token está en `~/.config/fervalis-cf-token`; el id de cuenta, en `fervalis/infra`):

```sh
CLOUDFLARE_API_TOKEN=$(cat ~/.config/fervalis-cf-token) CLOUDFLARE_ACCOUNT_ID=… \
  npx wrangler@4 pages deploy web --project-name circuit-colors-web --branch main
```

El id de cuenta está en `fervalis/infra` → `cloudflare/README.md`. El proyecto `circuit-colors-web` y el dominio `circuit-colors.fervalis.com` (CNAME con proxy) existen desde el 14-12-2026. Cualquier otro cambio en Cloudflare (proyecto, DNS, correo) necesita la confirmación del usuario.

## Correo

- `privacy@fervalis.com`: ya existe (Email Routing de `fervalis.com`).
- `support@circuit-colors.fervalis.com`: la app y la web lo usan para sugerencias y soporte. Creado el 14-12-2026 en Email Routing (MX y SPF del subdominio `circuit-colors`, igual que `support@estiba.fervalis.com`); reenvía al correo del desarrollador.

## Detalles

- **Contenido:** la política debe coincidir con lo que hace la app: ningún permiso en Android (ni internet ni cámara: las fotos llegan por la app de cámara y el selector del sistema), sin datos recogidos, paneles, breakers, notas y fotos guardados en el teléfono (con la copia de seguridad de Android o iCloud), compartir y CSV solo con la app que elige el usuario (sin fotos), sugerencias por correo. Si algo de eso cambia, actualizar las dos versiones y la fecha. Comprobar los permisos del APK con `aapt2 dump permissions`.
- **Capturas:** `web/assets/screens/<idioma>/N-nombre-v3.webp` (540×1080). Se generan sin emulador con la app real y los paneles de ejemplo de `tool/sample_data.dart`: `flutter test tool/web/shots_test.dart` (PNG de 1080×2160 en `build/web_shots/`, también válidos para Google Play) y `python3 tool/web/encode.py`. Si cambian, sube `VERSION` en `encode.py` y los nombres en las páginas. `og-<idioma>.png` (1200×630) sale del gráfico de funciones.
- **Caché:** `/assets/*` se sirve con caché de un año (`_headers`). `site.css` se enlaza con `?v=<hash>` (los 8 primeros caracteres de su SHA-256): al cambiarlo, actualiza el hash en todas las páginas. Si cambias una imagen, cámbiale el nombre.
- **CSP:** `style-src 'self'` bloquea los atributos `style=""`: los estilos van en `site.css` (por ejemplo, las clases `.w-<color>` de las píldoras de cables).
- **Idioma:** la portada en inglés redirige a `/es/` la primera visita de un navegador en español (no si se llega desde el propio sitio).
