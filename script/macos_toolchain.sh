#!/usr/bin/env bash
# Resolve the compiler and SDK from a single full Xcode installation.
# Sourced by the app build and Swift regression scripts.
if [[ -z "${DEVELOPER_DIR:-}" ]]; then
    DEVELOPER_DIR="$(xcode-select -p 2>/dev/null || true)"
    if [[ ! -x "$DEVELOPER_DIR/usr/bin/xcodebuild" &&
          -x /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild ]]; then
        DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
    fi
elif [[ "$DEVELOPER_DIR" == *.app ]]; then
    DEVELOPER_DIR="$DEVELOPER_DIR/Contents/Developer"
fi
if [[ ! -x "$DEVELOPER_DIR/usr/bin/xcodebuild" ]]; then
    echo "DropShelf requires full Xcode. Set DEVELOPER_DIR to its Contents/Developer directory." >&2
    return 1
fi
export DEVELOPER_DIR
if [[ -n "${DROPSHELF_SDK:-}" ]]; then
    SDK_PATH="$DROPSHELF_SDK"
else
    SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)" || return 1
fi
if [[ ! -d "$SDK_PATH" || ! -f "$SDK_PATH/SDKSettings.json" ]]; then
    echo "DropShelf cannot use the macOS SDK at: $SDK_PATH" >&2
    return 1
fi
