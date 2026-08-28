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
| [`extensions/`](extensions) | Browser extension (shared JS core) for Safari, Chrome/Brave, and Firefox |

Each platform implements the same core detector (`CircularGestureDetector`)
in its native language, so the gesture behaves identically everywhere —
verified by running the same clockwise / counter-clockwise / idle-reset
test scenarios against all five ports (Kotlin, Swift, C#, and JS, the
last shared across all three browser extensions).

## Status

Early scaffold. The gesture-detection core is implemented and tested
(and cross-checked for agreement) across all platforms. Platform wiring
varies by how much each OS/browser actually allows — see each folder's
README for what's real vs. TODO. Not yet packaged for distribution.

## Install model — and what each platform can actually reach

| Platform | Reaches | Doesn't reach |
|---|---|---|
| Android | Any app, including e.g. the Facebook app, via an enabled Accessibility Service | — |
| macOS (native app) | Any app, via a menu-bar app with Accessibility + Input Monitoring permission | Mac App Store distribution (needs a private framework for trackpad input) |
| Windows | Any app, via a tray app reading Precision Touchpad input | Non-PTP touchpads |
| Safari extension | Web pages, on iOS/iPadOS and macOS Safari | Native apps; on macOS, doesn't fire at all — trackpads don't emit touch events to any browser |
| Chrome/Brave, Firefox extension | Web pages, on any touchscreen desktop/tablet | iOS — neither browser supports extensions there at all; native apps |

Two things are hard OS/browser limits, not TODOs: nothing short of a
jailbreak lets an app see or inject gestures inside another app's native
UI on iOS, and no browser on any OS exposes raw trackpad finger position
to a content script — that's why the MacBook trackpad case is a native
app (`macos/`), not an extension. See [`extensions/README.md`](extensions/README.md)
for the full verified per-browser matrix.

## License

MIT — see [`LICENSE`](LICENSE).
