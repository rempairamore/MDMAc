#!/bin/bash
# Builds build/MDMAc.app (Universal: Apple Silicon + Intel) and build/MDMAc-<version>.dmg
# Usage: scripts/build.sh            (ad-hoc signature)
#        SIGN_ID="Developer ID Application: Nome (TEAMID)" scripts/build.sh
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-1.0.0}"
BUILD="${BUILD:-1}"
APP="build/MDMAc.app"
DMG="build/MDMAc-$VERSION.dmg"

swift build -c release --arch arm64 --arch x86_64
BIN_DIR="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"

rm -rf build && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/MDMAc" "$APP/Contents/MacOS/MDMAc"
cp -R Resources/web Resources/AppIcon.icns "$APP/Contents/Resources/"
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" Resources/Info.plist > "$APP/Contents/Info.plist"

# Quick Look extension (space bar preview in Finder)
APPEX="$APP/Contents/PlugIns/MDMAcQuickLook.appex"
mkdir -p "$APPEX/Contents/MacOS" "$APPEX/Contents/Resources"
cp "$BIN_DIR/MDMAcQuickLook" "$APPEX/Contents/MacOS/"
cp Resources/web/marked.js Resources/web/style.css "$APPEX/Contents/Resources/"
sed -e "s/__VERSION__/$VERSION/" -e "s/__BUILD__/$BUILD/" Resources/QuickLook/Info.plist > "$APPEX/Contents/Info.plist"

# Sign inside-out: the extension (sandboxed) first, then the app.
codesign --force --options runtime --timestamp=none --sign "${SIGN_ID:--}" \
  --entitlements Resources/QuickLook/QuickLook.entitlements "$APPEX"
codesign --force --options runtime --timestamp=none --sign "${SIGN_ID:--}" "$APP"
lipo -info "$APP/Contents/MacOS/MDMAc" "$APPEX/Contents/MacOS/MDMAcQuickLook"

STAGE="$(mktemp -d)"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
hdiutil create -volname "MDMAc" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
rm -rf "$STAGE"
echo "OK: $APP"
echo "OK: $DMG"
