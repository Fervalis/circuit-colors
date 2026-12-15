# Circuit Colors

App Android (Flutter) que muestra el color del cable de cada circuito en un panel eléctrico estándar de EE. UU.: impares a la izquierda, pares a la derecha, y las fases A/B/C repitiéndose cada tres filas.

- Varios paneles guardados, cada uno con su nombre, tamaño (48 circuitos por defecto, ampliable a cualquier número par hasta 998), voltaje y etiquetas.
- Bajo voltaje (120/208 V: negro, rojo, azul) y alto voltaje (277/480 V: marrón, amarillo, púrpura), con esquemas de color personalizados de 2 o 3 fases.
- Buscador por número de circuito y breakers de 1, 2 y 3 polos, que se ven unidos en el panel.
- Etiquetas de breakers guardadas al escribir y visibles en el panel; se puede compartir el directorio del panel (texto o CSV).
- Notas y hasta 6 fotos por breaker (cámara o galería del sistema, sin permisos), calibre de cable y torque.
- Modo claro, oscuro o automático según el teléfono, y varios estilos de panel.
- Inglés y español: sigue el idioma principal del teléfono (inglés si no es español) o el elegido en Ajustes.
- Opción para mantener la pantalla encendida mientras la app está abierta.
- Sugerencias desde Ajustes (correo o GitHub). Sin permiso de internet ni recogida de datos.

Gratis y sin anuncios. Hecho por [Fervalis](https://fervalis.com). Web: <https://circuit-colors.fervalis.com>.

## Capturas

| Panel | Breaker | Notas | Cable |
|:-:|:-:|:-:|:-:|
| <img src="docs/screenshots/01-panel.png" width="200" alt="Panel"> | <img src="docs/screenshots/02-breaker.png" width="200" alt="Breaker"> | <img src="docs/screenshots/03-notes.png" width="200" alt="Notas"> | <img src="docs/screenshots/04-wire.png" width="200" alt="Cable"> |
| **Colores** | **Directorio** | **Buscar** | **Modo oscuro** |
| <img src="docs/screenshots/05-wires.png" width="200" alt="Colores"> | <img src="docs/screenshots/06-directory.png" width="200" alt="Directorio"> | <img src="docs/screenshots/07-search.png" width="200" alt="Buscar"> | <img src="docs/screenshots/08-dark.png" width="200" alt="Modo oscuro"> |

## Desarrollo

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

- Textos: `lib/l10n/app_en.arb` (plantilla) y `app_es.arb`; `flutter gen-l10n` regenera `app_localizations*.dart`.
- Código: ancho de línea 120 (`analysis_options.yaml`); `dart format lib/src lib/main.dart test` (no formatear `lib/l10n`).
- Firma y compilación de producción: [`docs/SIGNING.md`](docs/SIGNING.md). Las claves y `android/key.properties` no están en el repositorio.
- Publicar en Google Play y como APK: [`docs/PUBLISHING.md`](docs/PUBLISHING.md). Web y política de privacidad: [`docs/WEB.md`](docs/WEB.md) (`web/`).

## Licencia

Software libre bajo la **GNU General Public License v3.0** ([`LICENSE`](LICENSE)).

Copyright © 2026 Fervalis.

La fuente Lato (`assets/fonts/`) se distribuye bajo la SIL Open Font License 1.1 ([`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)).
