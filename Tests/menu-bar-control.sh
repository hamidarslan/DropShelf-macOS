#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-menu-bar-control.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" \
    -module-cache-path /tmp/dropshelf-swift-modules \
    "$ROOT/Sources/Services/MenuBarControlMonitor.swift" \
    "$ROOT/Tests/MenuBarControlMonitor/main.swift" \
    -framework Cocoa -framework ApplicationServices -o "$WORK/tests"
"$WORK/tests"
