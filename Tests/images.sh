#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-images.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" \
  -module-cache-path /tmp/dropshelf-swift-modules \
  -o "$WORK/regression" \
  "$ROOT/Sources/Services/ImageProcessingService.swift" \
  "$ROOT/Tests/MediaImages/main.swift" \
  -framework Cocoa -framework UniformTypeIdentifiers -framework ImageIO
"$WORK/regression"
