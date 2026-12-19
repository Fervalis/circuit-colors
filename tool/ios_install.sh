#!/bin/zsh
# Compila Circuit Colors (release) y la instala en el iPhone conectado a esta Mac.
# Uso: tool/ios_install.sh  (opcional: BUILD_KEYCHAIN y BUILD_KEYCHAIN_PASS_FILE, ver abajo)
set -euo pipefail
export PATH="$HOME/development/flutter/bin:$PATH"
cd "$(dirname "$0")/.."

# Llavero de compilación opcional: si BUILD_KEYCHAIN (ruta del llavero) y
# BUILD_KEYCHAIN_PASS_FILE (archivo con su contraseña) están definidas, se
# desbloquea sin pedir nada y va primero en la lista mientras dura la
# compilación; al salir se restaura el orden. Si no, se usa el llavero por
# defecto (Xcode puede pedir la contraseña de la Mac).
if [ -n "${BUILD_KEYCHAIN:-}" ] && [ -n "${BUILD_KEYCHAIN_PASS_FILE:-}" ]; then
  security unlock-keychain -p "$(cat "$BUILD_KEYCHAIN_PASS_FILE")" "$BUILD_KEYCHAIN"
  ORIG=($(security list-keychains -d user | tr -d '"' | grep -vF "$(basename "$BUILD_KEYCHAIN")"))
  restore() { security list-keychains -d user -s "${ORIG[@]}" "$BUILD_KEYCHAIN"; }
  trap restore EXIT
  security list-keychains -d user -s "$BUILD_KEYCHAIN" "${ORIG[@]}"
fi

DEVICE=$(xcrun devicectl list devices 2>/dev/null | awk '/iPhone/ && /physical/ && /connected|available/ {for(i=1;i<=NF;i++) if($i ~ /^[0-9A-F]{8}-[0-9A-F]{16}$/) print $i; exit}')
[ -n "$DEVICE" ] || { echo "No hay ningún iPhone conectado y desbloqueado."; exit 1; }
echo "iPhone: $DEVICE"

flutter build ios --release

APP=build/ios/iphoneos/Runner.app
xcrun devicectl device install app --device "$DEVICE" "$APP"
xcrun devicectl device process launch --device "$DEVICE" com.fervalis.circuitColors || \
  echo "Instalada. Si no se abre, confía en el desarrollador: Ajustes → General → VPN y gestión de dispositivos."
