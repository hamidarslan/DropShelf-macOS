#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-visual.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/DropShelfVisual.app"
mkdir -p "$APP/Contents/MacOS"
cp -R "$ROOT/Resources" "$APP/Contents/Resources"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>com.dropshelf.visual-tests</string><key>CFBundleExecutable</key><string>Visual</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>
PLIST
xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" -module-cache-path /tmp/dropshelf-swift-modules -o "$APP/Contents/MacOS/Visual" \
  "$ROOT"/Sources/Models/*.swift "$ROOT"/Sources/Services/*.swift \
  "$ROOT"/Sources/UI/*.swift "$ROOT"/Sources/AppDelegate.swift \
  "$ROOT"/Tests/Visual/main.swift \
  -framework Cocoa -framework SwiftUI -framework Quartz -framework QuickLookThumbnailing \
  -framework UniformTypeIdentifiers -framework PDFKit -framework Vision -framework CoreML -framework CoreImage -framework ImageIO -framework ServiceManagement
"$APP/Contents/MacOS/Visual" "$ROOT" "${1:-/tmp/dropshelf-visual-renders}"
