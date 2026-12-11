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

- APK: `flutter build apk --release`
- Google Play: `flutter build appbundle --release`
- Los APK y AAB se dejan en `dist/<versión>/` (fuera de git) con `SHA256SUMS.txt`.

## Versiones

- **1.0.0+1:** primera versión (solo español).
- **1.1.0+2:** icono propio, inglés por defecto y español según el idioma principal del teléfono (cualquier otro idioma → inglés), pantalla siempre encendida mientras la app está abierta.
- **1.2.0+3:** Ajustes (idioma: automático, English, Español; pantalla encendida, activada por defecto; acerca de y licencias), el botón «Aplicar» del tamaño del panel se actualiza al escribir. Licencia GPL-3.0.
