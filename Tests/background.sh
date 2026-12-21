#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-background.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
xcrun --sdk macosx swiftc -O -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" \
  -module-cache-path /tmp/dropshelf-swift-modules -o "$WORK/regression" \
  "$ROOT"/Sources/Models/*.swift "$ROOT"/Sources/Services/*.swift \
  "$ROOT"/Sources/UI/*.swift "$ROOT"/Sources/AppDelegate.swift \
  "$ROOT"/Tests/Background/main.swift \
  -framework Cocoa -framework SwiftUI -framework Quartz -framework QuickLookThumbnailing \
  -framework UniformTypeIdentifiers -framework PDFKit -framework Vision -framework CoreML \
  -framework CoreImage -framework ImageIO -framework ServiceManagement
"$WORK/regression" "$@"
