# thumbscroll — iOS

## Why this platform is different

Android's AccessibilityService and a Windows tray app can both observe
input and inject scroll events **system-wide**. iOS does not offer an
equivalent extension point for a third-party app:

- A **Custom Keyboard Extension** only receives touches within its own
  keyboard view. It cannot see or act on gestures made anywhere else on
  screen, and it cannot dispatch synthetic scroll events into the host
  app — the only thing it can do to the host is edit text through
  `UITextDocumentProxy`.
- There's no public API for a non-keyboard, non-jailbroken app to inject
  scroll/gesture events into arbitrary other apps.
- **AssistiveTouch** lets a user map a custom gesture to certain system
  actions, but that's Apple's own gesture recognizer and action list —
  we can configure it, not extend it with our own circular-gesture
  detector.

So "install like a keyboard" is literal on iOS in a way it isn't on the
other platforms: ThumbScroll ships as an actual custom keyboard
(`KeyboardExtension/`), enabled the same way any third-party keyboard is
(Settings → General → Keyboard → Keyboards → Add New Keyboard). Within
that keyboard's own surface it runs the identical `CircularGestureDetector`
core (`Sources/ThumbScrollCore/`) as Android and Windows.

## What's implemented

- `Sources/ThumbScrollCore/CircularGestureDetector.swift` — the same
  algorithm as the Android/Windows versions, unit-tested in
  `Tests/ThumbScrollCoreTests/`.
- `KeyboardExtension/KeyboardViewController.swift` — a minimal keyboard
  extension that captures a pan gesture over a small surface and feeds it
  to the detector, currently mapped to `UITextDocumentProxy` cursor
  movement as a placeholder "scroll" effect within the active text field.

## What's a TODO / open question

Whether a host app can offer ThumbScroll a real scroll hook (e.g. an app
exposing a custom keyboard-input action, or a companion Shortcuts
action) is a per-app integration question, not something a keyboard
extension can do unilaterally. This needs product scoping before more
iOS work is worth doing beyond the core detector.

## Build

Requires Xcode (not available in this environment). `Package.swift`
builds and tests the core detector on any platform with Swift installed:

```
swift test
```

The `KeyboardExtension` target needs an Xcode project/workspace wrapping
it into an app + extension bundle — not yet set up.
