#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-icons.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
APP_BUNDLE="${1:-$ROOT/DropShelf.app}"
xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" -module-cache-path /tmp/dropshelf-swift-modules \
  "$ROOT"/Sources/Models/*.swift "$ROOT"/Sources/Services/*.swift \
  "$ROOT"/Sources/UI/*.swift "$ROOT"/Sources/AppDelegate.swift "$ROOT/Tests/IconAssets/main.swift" \
  -framework Cocoa -framework SwiftUI -framework Quartz -framework QuickLookThumbnailing \
  -framework UniformTypeIdentifiers -framework PDFKit -framework Vision -framework CoreML -framework CoreImage -framework ImageIO -framework ServiceManagement -o "$WORK/check-icons"
"$WORK/check-icons" "$APP_BUNDLE"
