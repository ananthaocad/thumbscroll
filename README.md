# thumbscroll

A gesture-assist layer for scrolling. Instead of repeatedly swiping a
finger up or down, you trace small circles: **clockwise scrolls up**,
**counter-clockwise scrolls down**. One continuous, natural motion
replaces the flick-and-reset cycle of normal scrolling.

- **Mobile**: tracks your thumb on the touchscreen.
- **PC**: tracks your index finger on the touchpad.

Each platform is installed with the same low friction as enabling a new
keyboard — a one-time toggle or permission grant in the OS's own
settings — but the underlying mechanism differs per OS, because a
literal keyboard extension turns out to be unusable for scrolling a feed
(it can't see touches outside its own keyboard view). See
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for what each platform
actually uses.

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
| [`android/`](android) | Android AccessibilityService implementation — genuinely system-wide, including inside other apps |
| [`macos/`](macos) | macOS menu-bar app: index-finger trackpad tracking + scroll injection |
| [`windows/`](windows) | Windows precision-touchpad tray app |
| [`safari-extension/`](safari-extension) | Safari Web Extension — thumb gesture on web pages in Safari only |

Each platform implements the same core detector (`CircularGestureDetector`)
in its native language, so the gesture behaves identically everywhere —
verified by running the same clockwise / counter-clockwise / idle-reset
test scenarios against all four ports.

## Status

Early scaffold. The gesture-detection core is implemented and tested
(and cross-checked for agreement) across all four platforms. Platform
wiring varies by how much each OS actually allows — see each folder's
README for what's real vs. TODO. Not yet packaged for distribution.

## Install model — and what each platform can actually reach

| Platform | Reaches | Doesn't reach |
|---|---|---|
| Android | Any app, including e.g. the Facebook app, via an enabled Accessibility Service | — |
| macOS | Any app, via a menu-bar app with Accessibility + Input Monitoring permission | Mac App Store distribution (needs a private framework for trackpad input) |
| Windows | Any app, via a tray app reading Precision Touchpad input | Non-PTP touchpads |
| iOS | Web pages open in Safari, via a Safari Web Extension | Native apps (e.g. the Facebook app) — not possible without a jailbreak |

The iOS gap is a real, hard OS limitation, not a TODO: nothing short of
a jailbreak lets an App Store–distributable app see or inject gestures
inside another app's native UI on iOS.

## License

MIT — see [`LICENSE`](LICENSE).
