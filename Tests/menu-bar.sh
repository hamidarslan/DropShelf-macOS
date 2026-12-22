#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "$ROOT/script/macos_toolchain.sh"
WORK="$(mktemp -d /tmp/dropshelf-menu-bar.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" -module-cache-path /tmp/dropshelf-swift-modules -o "$WORK/guard-policy" \
    "$ROOT/Sources/Models/MenuBarGuardPolicy.swift" \
    "$ROOT/Tests/MenuBarGuard/main.swift"
"$WORK/guard-policy"

xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" -module-cache-path /tmp/dropshelf-swift-modules -o "$WORK/regression" \
    "$ROOT/Sources/Models/MenuBarGuardPolicy.swift" \
    "$ROOT/Sources/Models/MenuBarOrganizerState.swift" \
    "$ROOT/Sources/Services/MenuBarOrganizerController.swift" \
    "$ROOT/Sources/Services/MenuBarControlMonitor.swift" \
    "$ROOT/Sources/Services/AppKitMenuBarOrganizerRuntime.swift" \
    "$ROOT/Tests/MenuBarOrganizer/main.swift" -framework Cocoa -framework Carbon
"$WORK/regression"

xcrun --sdk macosx swiftc -target arm64-apple-macosx13.0 -sdk "$SDK_PATH" -module-cache-path /tmp/dropshelf-swift-modules -o "$WORK/recorder" \
    "$ROOT/Sources/Models/MenuBarGuardPolicy.swift" \
    "$ROOT/Sources/Models/MenuBarOrganizerState.swift" \
    "$ROOT/Sources/Services/MenuBarOrganizerController.swift" \
    "$ROOT/Sources/Services/MenuBarControlMonitor.swift" \
    "$ROOT/Sources/Services/AppKitMenuBarOrganizerRuntime.swift" \
    "$ROOT/Sources/UI/MenuBarShortcutRecorder.swift" \
    "$ROOT/Tests/MenuBarRecorder/main.swift" -framework Cocoa -framework Carbon -framework SwiftUI
"$WORK/recorder"

bash "$ROOT/Tests/menu-bar-control.sh"
