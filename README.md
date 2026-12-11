# Circuit Colors

App Android (Flutter) que muestra el color del cable de cada circuito en un panel eléctrico estándar de EE. UU.: impares a la izquierda, pares a la derecha, y las fases A/B/C repitiéndose cada tres filas.

- Panel de 48 circuitos por defecto, ampliable a cualquier número par (hasta 998).
- Bajo voltaje (120/208 V: negro, rojo, azul) y alto voltaje (277/480 V: marrón, amarillo, púrpura), con esquemas de color personalizados de 2 o 3 fases.
- Buscador por número de circuito y detalle de breakers de 1, 2 y 3 polos, con etiquetas por circuito.
- Inglés y español: sigue el idioma principal del teléfono (inglés si no es español) o el elegido en Ajustes.
- Opción para mantener la pantalla encendida mientras la app está abierta.

Gratis y sin anuncios. Hecho por [Fervalis](https://fervalis.com).

## Desarrollo

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

- Textos: `lib/l10n/app_en.arb` (plantilla) y `app_es.arb`; `flutter gen-l10n` regenera `app_localizations*.dart`.
- Firma y compilación de producción: [`docs/SIGNING.md`](docs/SIGNING.md). Las claves y `android/key.properties` no están en el repositorio.

## Licencia

Software libre bajo la **GNU General Public License v3.0** ([`LICENSE`](LICENSE)).

Copyright © 2026 Fervalis.

La fuente Lato (`assets/fonts/`) se distribuye bajo la SIL Open Font License 1.1 ([`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)).
