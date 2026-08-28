# thumbscroll — Android

## What's implemented

- `gesture/CircularGestureDetector.kt` — the full gesture algorithm, pure
  Kotlin, unit-tested (`app/src/test/.../CircularGestureDetectorTest.kt`).
- `service/ThumbScrollAccessibilityService.kt` — turns a `ScrollTick` into
  a synthesized swipe via `AccessibilityService.dispatchGesture()`. This
  half is fully wired up.
- `ui/MainActivity.kt` — onboarding screen that deep-links to
  Settings → Accessibility, the "install like a keyboard" flow.

## What's a TODO

`ThumbScrollAccessibilityService.onSample()` is the entry point for feeding
live touch samples into the detector, but wiring it to an actual
system-wide touch source isn't done yet — see the class doc comment for
the options (touch-exploration motion events vs. a capture overlay).

## Build

Requires Android Studio / the Android SDK (not available in this
environment to actually build/test the APK). Standard Gradle project:

```
./gradlew test          # runs CircularGestureDetectorTest
./gradlew assembleDebug
```

## Enabling

Once built and installed: open the app → "Enable ThumbScroll" → toggle it
on in Settings → Accessibility → Installed apps.
