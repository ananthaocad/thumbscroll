# thumbscroll

A gesture-assist layer for scrolling. Instead of repeatedly swiping a
finger up or down, you trace small circles: **clockwise scrolls up**,
**counter-clockwise scrolls down**. One continuous, natural motion
replaces the flick-and-reset cycle of normal scrolling.

- **Mobile**: tracks your thumb on the touchscreen.
- **PC**: tracks your index finger on the touchpad.

The goal is to install it the way you'd install a new keyboard — a
lightweight input add-on that sits alongside the system's normal input
methods, not a replacement for them.

## How the gesture works

The detector accumulates the signed angle swept by the finger around its
own path centroid. Once the cumulative angle crosses a threshold (a
configurable fraction of a full revolution), it fires a scroll event in
the corresponding direction and resets, so a continued circular motion
produces continuous scrolling. See [`docs/GESTURE_ALGORITHM.md`](docs/GESTURE_ALGORITHM.md)
for the full writeup and pseudocode.

## Repo layout

| Path | What it is |
|---|---|
| [`docs/`](docs) | Architecture, gesture algorithm, and per-platform install model |
| [`android/`](android) | Android AccessibilityService implementation |
| [`ios/`](ios) | iOS implementation + the sandbox constraints that shape it |
| [`windows/`](windows) | Windows precision-touchpad tray app |

Each platform implements the same core detector (`CircularGestureDetector`)
in its native language, so the gesture behaves identically everywhere.

## Status

Early scaffold. The gesture-detection core is implemented and unit-tested
on Android; iOS and Windows have the same algorithm ported plus the
platform wiring stubbed out (see each folder's README for what's real vs.
TODO). Not yet packaged for distribution.

## Install model

- **Android**: enable ThumbScroll as an Accessibility Service, the same
  flow as enabling a third-party keyboard.
- **Windows**: runs as a tray app that starts at login, listening to
  precision-touchpad input alongside your normal touchpad driver.
- **iOS**: constrained by the OS sandbox — see
  [`ios/README.md`](ios/README.md) for what's actually achievable versus
  a system-wide gesture layer.

## License

MIT — see [`LICENSE`](LICENSE).
