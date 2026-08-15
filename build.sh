#!/bin/bash
# Builds DeepSeekStats.app (host app + WidgetKit extension) without Xcode.
set -euo pipefail
cd "$(dirname "$0")"

SDK=$(xcrun --show-sdk-path)
TARGET=arm64-apple-macosx15.0
APP=build/DeepSeekStats.app
APPEX="$APP/Contents/PlugIns/WidgetExtension.appex"
RES="$APP/Contents/Resources"

rm -rf build
mkdir -p "$APP/Contents/MacOS" "$RES" "$APPEX/Contents/MacOS"

echo "== Compiling host app =="
swiftc -parse-as-library -swift-version 5 \
  -sdk "$SDK" -target "$TARGET" -O \
  -framework SwiftUI -framework AppKit -framework WidgetKit \
  Shared/*.swift WidgetExtension/WidgetComponents.swift WidgetExtension/WidgetViews.swift \
  DeepSeekStats/*.swift \
  -o "$APP/Contents/MacOS/DeepSeekStats"

echo "== Compiling widget extension =="
swiftc -parse-as-library -swift-version 5 \
  -sdk "$SDK" -target "$TARGET" -O \
  -framework SwiftUI -framework AppKit -framework WidgetKit \
  Shared/*.swift WidgetExtension/WidgetComponents.swift WidgetExtension/WidgetViews.swift \
  WidgetExtension/Provider.swift WidgetExtension/Widgets.swift \
  -o "$APPEX/Contents/MacOS/WidgetExtension"

cp Support/App-Info.plist "$APP/Contents/Info.plist"
cp Support/Appex-Info.plist "$APPEX/Contents/Info.plist"

echo "== Generating icon =="
ICONSET=build/AppIcon.iconset
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
if [ -f icon.jpg ] || [ -f icon.png ]; then
  # User-provided icon: mask it into a macOS-style rounded square.
  ICON_SRC=icon.jpg
  [ -f icon.png ] && ICON_SRC=icon.png
  swiftc -sdk "$SDK" -target "$TARGET" tools/mask_icon.swift -o build/mask_icon -framework AppKit
  build/mask_icon "$ICON_SRC" "$ICONSET"
else
  swiftc -sdk "$SDK" -target "$TARGET" tools/make_icon.swift -o build/make_icon -framework AppKit
  build/make_icon "$ICONSET"
fi
sips -z 16 16   "$ICONSET/icon_1024.png" --out "$ICONSET/icon_16x16.png"      >/dev/null
sips -z 32 32   "$ICONSET/icon_1024.png" --out "$ICONSET/icon_16x16@2x.png"   >/dev/null
sips -z 32 32   "$ICONSET/icon_1024.png" --out "$ICONSET/icon_32x32.png"      >/dev/null
sips -z 64 64   "$ICONSET/icon_1024.png" --out "$ICONSET/icon_32x32@2x.png"   >/dev/null
sips -z 128 128 "$ICONSET/icon_1024.png" --out "$ICONSET/icon_128x128.png"    >/dev/null
sips -z 256 256 "$ICONSET/icon_1024.png" --out "$ICONSET/icon_128x128@2x.png" >/dev/null
sips -z 256 256 "$ICONSET/icon_1024.png" --out "$ICONSET/icon_256x256.png"    >/dev/null
sips -z 512 512 "$ICONSET/icon_1024.png" --out "$ICONSET/icon_256x256@2x.png" >/dev/null
sips -z 512 512 "$ICONSET/icon_1024.png" --out "$ICONSET/icon_512x512.png"    >/dev/null
cp "$ICONSET/icon_1024.png" "$ICONSET/icon_512x512@2x.png"
iconutil -c icns "$ICONSET" -o build/AppIcon.icns
cp build/AppIcon.icns "$RES/AppIcon.icns"

echo "== Signing =="
codesign --force --sign - --entitlements Support/Entitlements-Appex.plist "$APPEX"
codesign --force --sign - --entitlements Support/Entitlements-App.plist "$APP"

echo "== Done: $APP =="
