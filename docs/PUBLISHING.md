# Publicar: Google Play y APK directo

Mismo patrón que Estiba (`fervalis/estiba` → `docs/ESPECIFICACION.md` §16). Claves y compilación en `docs/SIGNING.md`; web y política de privacidad en `docs/WEB.md`.

## Qué hay en `dist/<versión>/` (fuera de git)

| Archivo | Para qué | Firma |
|---|---|---|
| `circuit_colors-<v>.aab` | Google Play (arm, arm64, x86_64; Play entrega a cada teléfono lo suyo) | clave de subida |
| `circuit_colors-<v>.apk` | APK universal ARM para instalar a mano (GitHub Releases, tiendas alternativas) | clave de la app |
| `circuit_colors-<v>-arm64-v8a.apk`, `-armeabi-v7a.apk` | APK por procesador, más pequeños | clave de la app |
| `SHA256SUMS.txt` | sumas de comprobación | |
| `ficha/` | icono 512, gráfico de funciones 1024×500 y capturas 1080×2160 en `en` y `es` | |

Compilar (sube `version:` en `pubspec.yaml` antes):

```sh
flutter build appbundle --release
flutter build apk --release --target-platform android-arm,android-arm64
flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 -P force-version-code-ignoring-abi=true
```

`force-version-code-ignoring-abi` mantiene el mismo `versionCode` en todas las variantes (sin él Flutter suma 1000/2000 y no se podría pasar de un APK por procesador al universal). Gradle quita del APK las librerías nativas de las ABI no compiladas (`android/app/build.gradle.kts`).

Comprobar: `keytool -printcert -jarfile <aab>` → «CN=Circuit Colors Upload»; `apksigner verify --print-certs <apk>` → SHA-256 `1199f9a1…48b2`.

**Misma firma en todos los canales:** al activar Play App Signing, elegir «Proporcionar una copia de tu clave» y subir `circuit_colors-release.jks` con PEPK. Así el APK de GitHub y el de Play se actualizan entre sí sin desinstalar (desinstalar borra las etiquetas y esquemas).

## Antes de publicar (pendiente del usuario)

1. **Repositorio** `fervalis/circuit-colors`: créalo en GitHub **público** (la app es GPL-3.0 y enlaza al código y a los *issues*), vacío. Luego se añade el remoto y se hace push.
2. **Cloudflare** (necesita confirmación): proyecto Pages `circuit-colors-web`, dominio `circuit-colors.fervalis.com` y dirección `support@circuit-colors.fervalis.com` en Email Routing.
3. **GitHub Release** `v1.5.0` (o la versión que se publique): subir el APK universal, los dos por procesador y `SHA256SUMS.txt`. La web enlaza a `/releases`.
4. **Play Console:** crear la app con el `applicationId` `com.fervalis.circuit_colors` y registrar la huella SHA-256 de la clave de la app (verificación de desarrolladores de Android).

## Play Console: configuración

- **Nombre:** Circuit Colors · **Gratis** · **Categoría:** Herramientas (*Tools*) · **Etiquetas:** herramientas, productividad.
- **Contacto:** `support@circuit-colors.fervalis.com` · **Sitio web:** `https://circuit-colors.fervalis.com`.
- **Política de privacidad:** `https://circuit-colors.fervalis.com/privacy`.
- **Acceso a la app:** todas las funciones están disponibles sin restricciones (no hay cuenta).
- **Anuncios:** no contiene anuncios.
- **Clasificación de contenido:** categoría «Utilidad, productividad, comunicación u otra»; todas las respuestas «No» (sin violencia, sexo, lenguaje, drogas, apuestas, interacción entre usuarios, compras ni ubicación) → Para todos / PEGI 3.
- **Público objetivo:** 18 años o más (herramienta profesional para electricistas). No está dirigida a niños; no aparece en Familias.
- **Seguridad de los datos:** «¿Recoge o comparte la app alguno de los tipos de datos de usuario requeridos?» → **No**. La app no tiene permiso de internet; compartir pasa por el menú de Android a la app que elige el usuario, y las sugerencias se envían desde su propia app de correo (no las recoge la app). Cifrado en tránsito: no aplica. Solicitud de eliminación: no aplica (no hay datos ni cuentas).
- **App gubernamental / financiera / salud / noticias:** no.
- **Países:** todos los disponibles, **excepto** los sancionados por EE. UU. (pendiente de consulta legal; Play ya no ofrece Cuba, Irán, Corea del Norte, Siria ni Crimea, pero revisar la lista al publicar).
- **Prueba cerrada:** una cuenta de desarrollador **personal** creada después de noviembre de 2023 necesita 12 testers durante 14 días antes de producción. Con una cuenta de **organización** (Fervalis LLC, con D-U-N-S) no hace falta.
- **Idiomas de la ficha:** inglés (EE. UU.) por defecto y español (Latinoamérica, `es-419`); opcionalmente también `es-US` y `es-ES` con el mismo texto.

## Ficha: inglés (en-US)

**Nombre (≤30):** Circuit Colors

**Descripción breve (≤80):** Wire color and phase of every circuit in a US electrical panel.

**Descripción completa:**

```
Circuit Colors shows the wire color and phase of every circuit in a standard US electrical panel, at a glance.

Odd circuits on the left, even on the right, and phases A, B and C repeating every row, just like the panel in front of you. Tap a circuit to see its color, its phase, its side and row, and the breaker it belongs to.

LOW AND HIGH VOLTAGE
• Black, red and blue for 120/208 V.
• Brown, yellow and purple for 277/480 V.
• Switch between them with one tap.

SEVERAL PANELS
• Save every panel of the job: each keeps its name, size, voltage and breaker labels.
• Duplicate a panel to start the next one, rename or delete it.
• 48 circuits by default, extendable to any even number.
• Three-phase and split-phase (two-phase) panels.

YOUR OWN COLORS
• Create color schemes with your area's or your company's code.
• Choose which scheme the Low and High buttons use.
• White, gray and green stay reserved for neutral and ground.

BREAKER LABELS
• Write what each breaker feeds: "RTU-2 roof", "Lobby lights"…
• Mark 2 and 3-pole breakers: their circuits are joined on the panel, so you see which phases they take.
• Long-press a circuit to open its breaker.
• Labels are saved automatically and show on the panel.
• Share the whole panel directory, or clear all labels when you start a new job.

ON THE JOB
• Find a circuit with a big keypad.
• The screen stays on while the app is open (you can turn it off).
• Works fully offline.

PRIVATE, FREE AND OPEN SOURCE
• No account, no ads, no tracking.
• No internet permission: the app can't send your data anywhere.
• Free software under the GNU GPL v3. Source code: github.com/fervalis/circuit-colors
• English and Spanish.

Color codes vary by place, building and contractor. Always follow the identification posted at the panel and your local code, and verify with a tester before working.

Ideas or a color code we should add? Settings → Suggestions, or support@circuit-colors.fervalis.com.
```

**Notas de la versión 1.5.0:**

```
• Wire and torque per breaker: amperage, wire size, copper or aluminum, torque (lb-in or N·m) and the date it was tightened.
• New Wires & torque view on the panel, and a panel directory that works as a tightening checklist, with filters, share and CSV export.
• Panel values: breaker brand and default torque by wire size.
• Optional NEC notice when a breaker is too large for its wire (240.4(D) and Table 310.16).
• A tutorial with screenshots on first launch, also in Settings.
• 2 and 3-pole breakers now show as one joined card.
```

**Notas de la versión 1.4.0:**

```
• Several panels: each keeps its name, size, voltage and breaker labels. Tap the panel name to switch, create, duplicate, rename or delete.
• 2 and 3-pole breakers are joined on the panel and marked 2P / 3P.
• Long-press a circuit to open its breaker.
```

Si 1.4.0 es la primera versión en Play, usar en su lugar «First release.» + la descripción breve. Notas de 1.3.0 (por si se publica antes):

```
• Breaker labels are saved automatically, with their number of poles, and show on the panel.
• Share the panel directory or clear all labels from Settings.
• Send suggestions from Settings.
• Privacy policy and source code links.
```

## Ficha: español (es-419)

**Nombre (≤30):** Circuit Colors

**Descripción breve (≤80):** Color de cable y fase de cada circuito de un panel eléctrico de EE. UU.

**Descripción completa:**

```
Circuit Colors muestra de un vistazo el color de cable y la fase de cada circuito de un panel eléctrico estándar de EE. UU.

Circuitos impares a la izquierda, pares a la derecha, y las fases A, B y C repitiéndose en cada fila, igual que el panel que tienes delante. Toca un circuito para ver su color, su fase, su lado y fila, y el breaker al que pertenece.

BAJO Y ALTO VOLTAJE
• Negro, rojo y azul para 120/208 V.
• Marrón, amarillo y púrpura para 277/480 V.
• Cambia entre ellos con un toque.

VARIOS PANELES
• Guarda todos los paneles de la obra: cada uno con su nombre, tamaño, voltaje y etiquetas.
• Duplica un panel para empezar el siguiente, cámbiale el nombre o bórralo.
• 48 circuitos por defecto, ampliable a cualquier número par.
• Paneles trifásicos y bifásicos.

TUS PROPIOS COLORES
• Crea esquemas de colores con el código de tu zona o de tu empresa.
• Elige qué esquema usan los botones Bajo y Alto.
• Blanco, gris y verde quedan reservados para neutro y tierra.

ETIQUETAS DE BREAKERS
• Escribe qué alimenta cada breaker: «RTU-2 azotea», «Luces lobby»…
• Marca breakers de 2 y 3 polos: sus circuitos quedan unidos en el panel para ver qué fases toman.
• Mantén pulsado un circuito para abrir su breaker.
• Las etiquetas se guardan solas y se ven en el panel.
• Comparte el directorio completo del panel o borra todas las etiquetas al empezar otra obra.

EN LA OBRA
• Busca un circuito con un teclado grande.
• La pantalla se mantiene encendida mientras la app está abierta (puedes desactivarlo).
• Funciona sin conexión.

PRIVADA, GRATUITA Y DE CÓDIGO ABIERTO
• Sin cuenta, sin anuncios, sin rastreo.
• Sin permiso de internet: la app no puede enviar tus datos a ningún sitio.
• Software libre bajo la GNU GPL v3. Código fuente: github.com/fervalis/circuit-colors
• En inglés y español.

Los códigos de colores cambian según el lugar, el edificio y el contratista. Sigue siempre la identificación indicada en el panel y el código local, y comprueba con un probador antes de trabajar.

¿Ideas o un código de colores que debamos añadir? Ajustes → Sugerencias, o support@circuit-colors.fervalis.com.
```

**Notas de la versión 1.5.0:**

```
• Cable y torque por breaker: amperaje, calibre, cobre o aluminio, torque (lb-in o N·m) y fecha de apriete.
• Nueva vista Cables y torque en el panel, y un directorio del panel que sirve como lista de apriete, con filtros, compartir y exportar a CSV.
• Valores del panel: marca de los breakers y torque por defecto según el calibre.
• Aviso opcional del NEC cuando un breaker es demasiado grande para su cable (240.4(D) y tabla 310.16).
• Un tutorial con capturas al abrir la app por primera vez, también en Ajustes.
• Los breakers de 2 y 3 polos se ven como una sola tarjeta unida.
```

**Notas de la versión 1.4.0:**

```
• Varios paneles: cada uno guarda su nombre, tamaño, voltaje y etiquetas. Toca el nombre del panel para cambiar, crear, duplicar, renombrar o borrar.
• Los breakers de 2 y 3 polos quedan unidos en el panel y marcados con 2P / 3P.
• Mantén pulsado un circuito para abrir su breaker.
```

Notas de 1.3.0 (por si se publica antes):

```
• Las etiquetas de los breakers se guardan solas, con su número de polos, y se ven en el panel.
• Comparte el directorio del panel o borra todas las etiquetas desde Ajustes.
• Envía sugerencias desde Ajustes.
• Enlaces a la política de privacidad y al código fuente.
```

## Recursos gráficos (`dist/<versión>/ficha/`)

- `icono-512.png`: icono de la app, 512×512.
- `grafico-funciones-en.png` / `-es.png`: gráfico de funciones, 1024×500.
- `capturas-en/`, `capturas-es/`: 7 capturas de teléfono, 1080×2160 (Play exige que el lado largo no pase del doble del corto: 1080×2400 no vale). Hechas en el emulador con el modo demo (09:41, batería llena) y etiquetas de ejemplo.
