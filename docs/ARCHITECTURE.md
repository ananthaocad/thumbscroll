# Architecture

## Goal

A single gesture — trace a small circle, clockwise to scroll up,
counter-clockwise to scroll down — available system-wide (or as close to
system-wide as each OS allows), installed the way a user installs a new
keyboard: an opt-in add-on that runs alongside the platform's existing
input methods, not a replacement for them.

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

### iOS

iOS is the hard case — see [`ios/README.md`](../ios/README.md) for the
full constraint writeup. Short version: a Custom Keyboard Extension
cannot see touches outside its own keyboard view, so it cannot be a
system-wide gesture layer the way Android's AccessibilityService or a
Windows tray app can. What's achievable within Apple's sandbox:
  - A **Custom Keyboard Extension** that offers circular-gesture
    scrolling for the text view it's attached to (e.g. scrolling long
    text fields, chat history above the keyboard in apps that support
    it) — genuinely "installed like a keyboard," but scoped to wherever
    a keyboard is active.
  - **AssistiveTouch** is a possible integration point (custom gestures
    trigger accessibility actions) but is a system feature we can only
    configure, not extend with our own detection logic.
  - A true system-wide equivalent to Android's approach isn't possible
    without a jailbreak, which is out of scope for a distributable app.

## Distribution

Not yet packaged. Target: Android via APK/Play Store listing, Windows
via a signed installer or winget, iOS via TestFlight/App Store scoped to
the keyboard-extension use case described above.
