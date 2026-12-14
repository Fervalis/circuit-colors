# Firma y compilación de producción

- **`applicationId`:** `com.fervalis.circuit_colors`. No se puede cambiar una vez publicada (un id nuevo es otra app, sin actualización ni datos).
- **Clave de firma de la app:** `~/.android-keys/circuit_colors/circuit_colors-release.jks` (PKCS12, RSA 4096, alias `circuit_colors`, «CN=Circuit Colors, O=Fervalis», válida 31 años). Firma los APK que se distribuyen fuera de Play; en Play App Signing se sube una copia con PEPK («Proporcionar una copia de tu clave»).
  - SHA-1 `99:8C:5C:ED:61:2B:8E:80:3B:0C:C9:BE:AF:06:26:94:F0:59:5B:38`
  - SHA-256 `11:99:F9:A1:83:D5:B8:2F:25:2E:5D:34:D2:51:0F:E6:DA:D3:07:6C:3B:D6:4D:70:12:4B:C9:E2:C8:8F:48:B2`
- **Clave de subida:** `~/.android-keys/circuit_colors/circuit_colors-upload.jks` (alias `upload`). Solo firma los `.aab` para Play Console; si se pierde o se filtra, Google permite cambiarla.
  - SHA-256 `B0:5A:C6:7D:91:7F:B6:C5:BF:D5:B6:20:4D:66:DE:DB:B5:C9:7B:57:34:E6:44:D9:69:33:5B:1B:41:F7:86:CD`
- **Contraseñas:** en `android/key.properties` (fuera de git, permisos 600). Gradle firma `bundleRelease` con la de subida y los APK con la de la app. Sin ese archivo la compilación de producción falla a propósito.
- **Perder la clave de la app = no poder actualizar nunca más** la app donde ya esté instalada. Guardar copia de los dos `.jks` y de `key.properties` fuera de este PC.
- **Verificación de desarrolladores de Android:** registrar en Play Console la huella SHA-256 de la clave de la app.

## Compilar una versión

Sube `version:` en `pubspec.yaml` antes.

- Google Play: `flutter build appbundle --release`
- APK universal ARM: `flutter build apk --release --target-platform android-arm,android-arm64`
- APK por procesador: `flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 -P force-version-code-ignoring-abi=true`
- Los APK y el AAB se dejan en `dist/<versión>+<build>/` (fuera de git) con `SHA256SUMS.txt` y la ficha de Play. Detalles y textos de la tienda en `docs/PUBLISHING.md`.

## Versiones

- **1.0.0+1:** primera versión (solo español).
- **1.1.0+2:** icono propio, inglés por defecto y español según el idioma principal del teléfono (cualquier otro idioma → inglés), pantalla siempre encendida mientras la app está abierta.
- **1.2.0+3:** Ajustes (idioma: automático, English, Español; pantalla encendida, activada por defecto; acerca de y licencias), el botón «Aplicar» del tamaño del panel se actualiza al escribir. Licencia GPL-3.0.
- **1.3.0+4:** etiquetas de breakers guardadas al escribir, con su número de polos (un breaker de 2 o 3 polos agrupa sus circuitos), visibles en el panel y en la búsqueda; las de 1.2.0 (por circuito) se convierten en breakers de 1 polo. Ajustes: compartir el directorio del panel, borrar todas las etiquetas, sugerencias por correo (`support@circuit-colors.fervalis.com`) o en GitHub, política de privacidad y código fuente. Un breaker nuevo se abre con 1 polo. Compilada en `dist/1.3.0+4/`, no publicada.
- **1.4.0+5:** varios paneles (cada uno con nombre, tamaño, voltaje y etiquetas; los esquemas de colores son comunes). Se cambia tocando el nombre del panel en la cabecera; crear, duplicar, cambiar nombre y borrar (nunca el último). Los datos de 1.3.0 pasan a «Panel principal» y se borran las claves sueltas (`count`, `voltage`, `breakers`, `labels`); ahora se guardan en `panels` y `currentPanel`. Los breakers de 2 y 3 polos se ven unidos en el panel (2P/3P y una barra entre polos); mantener pulsado un circuito abre su breaker.
- **1.5.0+6:** cable y torque por breaker (amperaje, calibre AWG/kcmil, Cu/Al, torque guardado en lb-in, fecha de apriete, aviso NEC 240.4(D) revisable); por panel, marca y torque por defecto por rango de calibre (claves `brand` y `torques` en `panels`); vista Cables y torque, directorio con lista de apriete y CSV; preferencias `torqueUnit`, `necCheck`, `wiresView` y `tutorialSeen` (tutorial de primer arranque, con fragmentos de capturas reales en `assets/tutorial/`, ver `tool/tutorial/README.md`). El aviso NEC cubre 14–10 AWG con 240.4(D) y calibres mayores con la tabla 310.16 a 75 °C y 240.4(B). Tarjeta unida para 2 y 3 polos sin etiqueta 2P/3P.
