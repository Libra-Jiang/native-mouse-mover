# Native Mouse Mover

[Website](https://libra-jiang.github.io/native-mouse-mover/) · [Download](https://github.com/Libra-Jiang/native-mouse-mover/releases/latest) · [Release notes](RELEASE_NOTES.md)

A native Apple Silicon macOS menu bar app that keeps the Mac active by moving the pointer only after the user has been idle for 60 seconds.

This project is a focused reimplementation of the core behavior of [automatic-mouse-mover](https://github.com/prashantgupta24/automatic-mouse-mover), written in Swift and AppKit without RobotGo, window-title inspection, global keyboard logging, network access, or telemetry.

## Behavior

- Runs from the macOS menu bar.
- Reads the elapsed time since the last keyboard, mouse, trackpad, or tablet input.
- Posts a one-pixel mouse-move event only after 60 seconds without input.
- Alternates the movement direction to keep the pointer near its original position.
- Pauses while the Mac or display is asleep.
- Provides Start, Stop, Accessibility Settings, About, and Quit controls.
- Updates the menu only when it opens or monitoring state changes, keeping mouse tracking responsive.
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

Release builds are ad-hoc signed and are not Apple-notarized. macOS may show a security prompt on first launch. Check the source and release SHA-256 checksum, or build locally. A Developer ID signature and notarization are needed for a smoother public installation experience.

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

## Website and releases

The static website lives in `docs/`. GitHub Pages is deployed with `.github/workflows/pages.yml` whenever website files change on `master`.

To publish an app release, run the **Release app** workflow with the tag matching `Resources/Info.plist`. It tests, builds on an ARM64 macOS runner, packages the `.app` using `ditto` to preserve executable permissions, and publishes the ZIP plus SHA-256 checksum to GitHub Releases. Existing releases are not overwritten.

## License

MIT
