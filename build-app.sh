#!/bin/zsh
# Builds Recede.app (Apple silicon) into ./build.
#
# By default the app is ad-hoc signed, which is enough to run it on this Mac.
# For distribution, set:
#   SIGN_IDENTITY   a Developer ID Application identity (name or SHA-1), for
#                   example "Developer ID Application: bitmovin GmbH (7UXPEM3WRB)".
#                   Signs with the hardened runtime and a secure timestamp.
#   NOTARY_PROFILE  a notarytool keychain profile (xcrun notarytool store-credentials).
#                   Also notarizes the app and staples the ticket to it.
#   NOTARY_KEYCHAIN  optional keychain holding that profile (used in CI).
set -euo pipefail
cd "$(dirname "$0")"
swift build -c release --arch arm64
APP=build/Recede.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$(swift build -c release --arch arm64 --show-bin-path)/Recede" "$APP/Contents/MacOS/Recede"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

if [[ -z "${SIGN_IDENTITY:-}" ]]; then
  codesign --force --sign - "$APP"
  echo "Built $APP (ad-hoc signed)"
  exit 0
fi

codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP"
codesign --verify --strict --verbose=2 "$APP"

if [[ -n "${NOTARY_PROFILE:-}" ]]; then
  # notarytool takes a zip; the ticket is then stapled to the app itself,
  # so it also passes Gatekeeper offline.
  ZIP=$(mktemp -d)/Recede.zip
  ditto -c -k --keepParent "$APP" "$ZIP"
  KEYCHAIN_ARGS=()
  [[ -n "${NOTARY_KEYCHAIN:-}" ]] && KEYCHAIN_ARGS=(--keychain "$NOTARY_KEYCHAIN")
  xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY_PROFILE" "${KEYCHAIN_ARGS[@]}" --wait
  xcrun stapler staple "$APP"
  spctl --assess --type execute --verbose=2 "$APP"
  echo "Built $APP (Developer ID signed, notarized)"
else
  echo "Built $APP (Developer ID signed, not notarized)"
fi
