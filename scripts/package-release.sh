#!/usr/bin/env bash
set -euo pipefail
TASK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TASK_APP="$TASK_ROOT/dist/Native Mouse Mover.app"
TASK_BINARY="$TASK_APP/Contents/MacOS/NativeMouseMover"
if [[ "$(lipo -archs "$TASK_BINARY")" != arm64 ]]; then
  echo 'Release must be an arm64 build.' >&2
  exit 1
fi
codesign --verify --deep --strict "$TASK_APP"
cd "$TASK_ROOT/dist"
# ditto preserves the .app root and executable permissions in the ZIP.
ditto -c -k --sequesterRsrc --keepParent 'Native Mouse Mover.app' NativeMouseMover-arm64.zip
shasum -a 256 NativeMouseMover-arm64.zip > SHA256SUMS.txt
unzip -tq NativeMouseMover-arm64.zip
cat SHA256SUMS.txt
