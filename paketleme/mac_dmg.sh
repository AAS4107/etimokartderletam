#!/bin/bash
# macOS: .app'i imzalar ve .dmg uretir.
# Apple Developer ID secret'lari varsa: gercek imza + noter onayi (notarization).
# Yoksa: ad-hoc imza (Apple Silicon'da calismasi icin yeterli; Gatekeeper uyarisi kalir).
# Kullanim: bash paketleme/mac_dmg.sh dist/Etimokart.app cikti/Etimokart-1.0-macOS.dmg
set -euo pipefail
APP="$1"; OUT="$2"
GERCEK=0
if [ -n "${MACOS_CERT_P12_B64:-}" ] && [ -n "${MACOS_IDENTITY:-}" ]; then
  KC="$RUNNER_TEMP/imza.keychain-db"; KCP="$(uuidgen)"
  security create-keychain -p "$KCP" "$KC"
  security set-keychain-settings -lut 21600 "$KC"
  security unlock-keychain -p "$KCP" "$KC"
  echo "$MACOS_CERT_P12_B64" | base64 --decode > "$RUNNER_TEMP/cert.p12"
  security import "$RUNNER_TEMP/cert.p12" -P "${MACOS_CERT_PASS:-}" -A -t cert -f pkcs12 -k "$KC"
  security set-key-partition-list -S apple-tool:,apple: -k "$KCP" "$KC" >/dev/null
  security list-keychains -d user -s "$KC" $(security list-keychains -d user | tr -d '"')
  codesign --force --deep --options runtime --timestamp \
    --entitlements paketleme/entitlements.plist --sign "$MACOS_IDENTITY" "$APP"
  codesign --verify --deep --strict --verbose=2 "$APP"
  GERCEK=1
else
  echo "::warning::Apple Developer ID secret'lari yok: uygulama ad-hoc imzalaniyor (Gatekeeper uyarisi kalir)."
  codesign --force --deep --sign - "$APP"
fi

STAGE="$(mktemp -d)"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
mkdir -p "$(dirname "$OUT")"
hdiutil create -volname "Etimokart" -srcfolder "$STAGE" -ov -format UDZO "$OUT"

if [ "$GERCEK" = "1" ]; then
  codesign --force --timestamp --sign "$MACOS_IDENTITY" "$OUT"
  if [ -n "${APPLE_ID:-}" ] && [ -n "${APPLE_TEAM_ID:-}" ] && [ -n "${APPLE_APP_PASSWORD:-}" ]; then
    xcrun notarytool submit "$OUT" --apple-id "$APPLE_ID" --team-id "$APPLE_TEAM_ID" \
      --password "$APPLE_APP_PASSWORD" --wait && xcrun stapler staple "$OUT" \
      || echo "::warning::Noter onayi (notarization) basarisiz; dmg imzali ama onaysiz."
  else
    echo "::warning::APPLE_ID / APPLE_TEAM_ID / APPLE_APP_PASSWORD yok: noter onayi atlandi."
  fi
fi
