#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-auto-quit-tests.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" \
    -module-cache-path /tmp/dropshelf-swift-modules \
    "$ROOT/Sources/Models/AutoQuitState.swift" \
    "$ROOT/Sources/Services/AutoQuitController.swift" \
    "$ROOT/Sources/Services/AutoQuitObserverRuntime.swift" \
    "$ROOT/Tests/AutoQuit/main.swift" \
    -framework Cocoa -o "$WORK/auto-quit"
"$WORK/auto-quit"
