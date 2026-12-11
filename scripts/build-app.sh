#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST="$ROOT/dist"
APP="$DIST/Native Mouse Mover.app"
CONTENTS="$APP/Contents"

cd "$ROOT"
swift run -c release CoreTests
swift build -c release --product NativeMouseMover

BIN_DIR="$(swift build -c release --show-bin-path)"
rm -rf "$APP"
mkdir -p "$CONTENTS/MacOS" "$CONTENTS/Resources"
cp "$BIN_DIR/NativeMouseMover" "$CONTENTS/MacOS/NativeMouseMover"
cp "$ROOT/Resources/Info.plist" "$CONTENTS/Info.plist"

ICONSET="$DIST/AppIcon.iconset"
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
swift "$ROOT/scripts/generate-icon.swift" "$ICONSET"
iconutil -c icns "$ICONSET" -o "$CONTENTS/Resources/AppIcon.icns"

plutil -lint "$CONTENTS/Info.plist"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"

file "$CONTENTS/MacOS/NativeMouseMover"
codesign -dv --verbose=2 "$APP" 2>&1 | sed -n '1,12p'
printf 'Built %s\n' "$APP"
