#!/bin/bash
# Builds build/MDMAc.app (Universal: Apple Silicon + Intel) and build/MDMAc_v<version>.dmg
# The version comes from the VERSION file.
# Usage: scripts/build.sh            (ad-hoc signature)
#        SIGN_ID="Developer ID Application: Nome (TEAMID)" scripts/build.sh
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-$(tr -d '[:space:]' < VERSION)}"
BUILD="${BUILD:-$VERSION}"
APP="build/MDMAc.app"
DMG="build/MDMAc_v$VERSION.dmg"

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
cp Resources/web/marked.js Resources/web/code.js Resources/web/style.css "$APPEX/Contents/Resources/"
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
SHA256=$(shasum -a 256 "$DMG" | awk '{print $1}')
echo "OK: $APP"
echo "OK: $DMG"
echo "Homebrew cask values (homebrew-tap/Casks/mdmac.rb):"
echo "  version \"$VERSION\""
echo "  sha256 \"$SHA256\""

# Hand the results to the next GitHub Actions steps
if [ -n "${GITHUB_OUTPUT:-}" ]; then
  {
    echo "version=$VERSION"
    echo "app=$APP"
    echo "dmg=$DMG"
    echo "sha256=$SHA256"
  } >> "$GITHUB_OUTPUT"
fi
