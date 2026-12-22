#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-pdf.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" -module-cache-path /tmp/dropshelf-swift-modules \
  -o "$WORK/pdf-tests" \
  "$ROOT/Sources/Services/PDFProcessingService.swift" \
  "$ROOT/Tests/MediaPDF/main.swift" \
  -framework Foundation -framework AppKit -framework PDFKit -framework Quartz -framework ImageIO
"$WORK/pdf-tests"
