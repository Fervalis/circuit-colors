#!/bin/zsh
# Compila Circuit Colors para la App Store y la sube a App Store Connect
# (queda en TestFlight; el envío a revisión se hace en la web).
# Usa una clave de API de App Store Connect guardada en
# ~/.appstoreconnect/private_keys/AuthKey_<KEY_ID>.p8 (fuera del repo).
# Uso: ASC_KEY_ID=XXXXXXXXXX ASC_ISSUER_ID=xxxxxxxx-... tool/ios_release.sh
set -euo pipefail
export PATH="$HOME/development/flutter/bin:$PATH"
cd "$(dirname "$0")/.."
: "${ASC_KEY_ID:?Falta ASC_KEY_ID}" "${ASC_ISSUER_ID:?Falta ASC_ISSUER_ID}"
KEY="$HOME/.appstoreconnect/private_keys/AuthKey_$ASC_KEY_ID.p8"
[ -f "$KEY" ] || { echo "No está $KEY"; exit 1; }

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

# 1. Archivo (firma de desarrollo; la de distribución se aplica al exportar).
flutter build ipa --release --no-codesign
ARCHIVE=build/ios/archive/Runner.xcarchive
rm -rf "$ARCHIVE"
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$ARCHIVE" archive \
  -allowProvisioningUpdates -authenticationKeyPath "$KEY" \
  -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID" -quiet

# 2. Exportar con firma de distribución gestionada por Apple y subir.
OPTS=$(mktemp -t export).plist
cat > "$OPTS" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>upload</string>
  <key>teamID</key><string>XBCM877CYD</string>
  <key>signingStyle</key><string>automatic</string>
  <key>manageAppVersionAndBuildNumber</key><false/>
  <key>uploadSymbols</key><true/>
</dict></plist>
PLIST
xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$OPTS" \
  -exportPath build/ios/export -allowProvisioningUpdates -authenticationKeyPath "$KEY" \
  -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID"
echo "Subida. En unos minutos aparece en App Store Connect → TestFlight."
