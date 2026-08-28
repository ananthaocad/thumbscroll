# Architecture

## Goal

A single gesture — trace a small circle, clockwise to scroll up,
counter-clockwise to scroll down — available system-wide (or as close to
system-wide as each OS allows), installed with the same low friction as
enabling a new keyboard: a one-time opt-in through the OS's own settings,
running alongside existing input methods rather than replacing them.

That "like a keyboard" framing is about install *friction*, not the
literal mechanism — a real keyboard extension only sees touches on its
own keyboard view, which turns out to be unusable for scrolling a feed
(see the iOS section below for where that assumption broke). Each
platform below uses whatever its OS actually offers for system-wide (or
as close to it as possible) input capture and scroll dispatch.

## Shared core, platform-specific shell

Every platform implements the same `CircularGestureDetector` (see
[`GESTURE_ALGORITHM.md`](GESTURE_ALGORITHM.md)) — pure logic, no OS
dependencies, so it's unit-testable in isolation and behaves identically
everywhere. What differs per platform is:

1. **Input source** — how raw finger/pointer position is obtained.
2. **Dispatch** — how a `ScrollTick` becomes an actual scroll of
   whatever UI is focused.
3. **Install/enable flow** — how the user turns this on.

```
 raw pointer samples          ScrollTick(UP | DOWN)         actual scroll
        │                              │                          │
        ▼                              ▼                          ▼
┌───────────────┐   ┌──────────────────────────────┐   ┌────────────────────┐
│ platform input │──▶│   CircularGestureDetector    │──▶│ platform dispatch  │
│    source      │   │  (shared algorithm, per-lang)│   │ (scroll injection) │
└───────────────┘   └──────────────────────────────┘   └────────────────────┘
```

## Per-platform notes

### Android

- **Input source**: `AccessibilityService` can observe touch events
  system-wide when configured with `canRequestFilterKeyEvents` /
  `flagRequestTouchExplorationMode`-style gesture capture, or more
  reliably a dedicated touch overlay `View` for in-app capture. The
  cleanest system-wide approach is an `AccessibilityService` with
  `GESTURE_DETECTION` capabilities, mirroring how TalkBack captures
  touch gestures today.
- **Dispatch**: `AccessibilityService.dispatchGesture()` to synthesize a
  swipe, or `performGlobalAction` / `ACTION_SCROLL_FORWARD` /
  `ACTION_SCROLL_BACKWARD` on the focused scrollable node.
- **Install flow**: Settings → Accessibility → enable ThumbScroll. This
  is the closest Android analogue to "install like a keyboard" (which on
  Android is Settings → System → Languages & input → enable keyboard).

### Windows

- **Input source**: Precision Touchpad (PTP) devices report raw contact
  data via `Windows.Devices.Input.PointerDevice` / the WinRT
  `PointerPoint` APIs (`ContactRect`, `Position`) rather than
  pre-interpreted gestures, which is what lets us intercept the raw
  index-finger path instead of the OS's already-interpreted two-finger
  scroll. Requires a PTP-certified touchpad; older non-PTP touchpads
  only expose vendor driver gestures, which we can't hook into.
- **Dispatch**: synthesize `WM_MOUSEWHEEL` / `SendInput` wheel events,
  or call `UI Automation`'s scroll pattern on the element under the
  cursor for apps that support it.
- **Install flow**: a tray app set to start at login (`HKCU\...\Run` or
  a scheduled task), enabled/disabled from the tray icon — the desktop
  analogue of enabling a keyboard layout.

### macOS

- **Input source**: there is no public API for raw multitouch trackpad
  contact data delivered system-wide (independent of which app is
  frontmost) — `NSEvent`'s touch APIs only fire for your own app's
  focused window. Getting raw per-finger position system-wide requires
  Apple's private, undocumented `MultitouchSupport.framework`, the same
  one BetterTouchTool/Karabiner-Elements rely on. This is a real cost:
  not Mac App Store distributable, needs a second "Input Monitoring"
  permission prompt, and can break across macOS versions since the
  framework is unsupported.
- **Dispatch**: `CGEvent`'s public, documented scroll-wheel-event API
  (`CGEvent(scrollWheelEvent2Source:...)` + `.post(tap: .cghidEventTap)`)
  — this half is fully implemented, unlike the input side.
- **Install flow**: a menu-bar-only app (`LSUIElement`), direct download
  since it can't ship on the App Store; grant Accessibility (for
  dispatch) and Input Monitoring (for input) once on first launch.

### iOS

iOS is the hard case — see [`extensions/README.md`](../extensions/README.md)
for the full constraint writeup, including a verified compatibility
matrix across browsers. Short version: nothing short of a jailbreak
gives a distributable app touch visibility outside its own view, so
there's no way to build a system-wide gesture layer here the way
Android's AccessibilityService or the macOS/Windows apps do. This holds
even accounting for Apple's 2026 accessibility API additions (an
Assistive Access API, approved-partner Vision Pro camera access) — those
are narrow, Apple-vetted programs, not a general touch-capture API any
app can use. What's achievable within Apple's sandbox:
  - A **Safari Web Extension** (`extensions/safari/`) whose content
    script sees real `touchmove` events on web pages open in Safari —
    genuinely working, but only for Safari web content. It does **not**
    reach the native Facebook app, or any other native app. Safari is
    also the *only* browser this can install into on iOS: Firefox for
    iOS and Brave for iOS currently ship zero third-party extension
    support (verified, not just undocumented) — see
    `extensions/README.md` for the full per-browser matrix, which also
    covers the desktop Chromium/Firefox builds of the same extension.
  - A Custom Keyboard Extension was considered and dropped: it only
    receives touches inside its own keyboard view, so it can't see a
    scroll gesture happening anywhere else on screen — it was never
    actually capable of the "scroll whatever I'm looking at" goal.
  - **AssistiveTouch** is a possible integration point (custom gestures
    trigger accessibility actions) but is a system feature we can only
    configure, not extend with our own detection logic.

## Distribution

Not yet packaged. Target: Android via APK/Play Store listing, Windows
via a signed installer or winget, macOS via a signed/notarized direct
download or Homebrew cask (not the App Store — see the macOS section
above), Safari/Chromium/Firefox extensions via their respective stores
(scoped to touchscreen devices and, on iOS, Safari only — see
`extensions/README.md`).
