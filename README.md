# Native Mouse Mover

A native Apple Silicon macOS menu bar app that keeps the Mac active by moving the pointer only after the user has been idle for 60 seconds.

This project is a focused reimplementation of the core behavior of [automatic-mouse-mover](https://github.com/prashantgupta24/automatic-mouse-mover), written in Swift and AppKit without RobotGo, window-title inspection, global keyboard logging, network access, or telemetry.

## Behavior

- Runs from the macOS menu bar.
- Reads the elapsed time since the last keyboard, mouse, trackpad, or tablet input.
- Posts a one-pixel mouse-move event only after 60 seconds without input.
- Alternates the movement direction to keep the pointer near its original position.
- Pauses while the Mac or display is asleep.
- Provides Start, Stop, Accessibility Settings, About, and Quit controls.
- Writes a small operational log to `~/Library/Logs/NativeMouseMover/native-mouse-mover.log`; it does not record keystrokes, window titles, or screen contents.

## Requirements

- Apple Silicon Mac.
- macOS 13 or later.
- Accessibility permission for posting mouse events.

## Build and install

```sh
./scripts/build-app.sh
ditto "dist/Native Mouse Mover.app" "/Applications/Native Mouse Mover.app"
open "/Applications/Native Mouse Mover.app"
```

On first launch, allow **Native Mouse Mover** in **System Settings → Privacy & Security → Accessibility**. Keep the app at its stable `/Applications` path so macOS can retain that permission across launches.

The local build is ad-hoc signed. Public distribution outside this private repository would require a Developer ID signature and Apple notarization.

## Diagnostics

The app can report its architecture, current idle duration, and permission state without moving the pointer:

```sh
"/Applications/Native Mouse Mover.app/Contents/MacOS/NativeMouseMover" --diagnose
```

To verify pointer-event permission with one one-pixel move:

```sh
"/Applications/Native Mouse Mover.app/Contents/MacOS/NativeMouseMover" --move-once
```

## Development

```sh
swift run -c release CoreTests
swift build -c release
```

The executable uses Swift Package Manager. `scripts/build-app.sh` runs the tests, creates the `.app` bundle, generates its icon, and verifies the ad-hoc signature.

## License

MIT
