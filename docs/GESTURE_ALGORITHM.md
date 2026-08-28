# Circular gesture detection

## Input

A stream of `(x, y, t)` samples for a single tracked finger (touchpad
index finger, or mobile thumb), arriving from whatever the platform's
raw pointer/touch API provides.

## Core idea

A circular motion is a sequence of small steps that keep turning the
same direction. We don't try to fit a circle — we just accumulate the
signed turning angle of the path and watch for it to add up to a full
revolution.

1. **Track a moving centroid.** Keep a short rolling window (e.g. the
   last ~150ms of samples) and use its average position as the gesture's
   current center. This lets the center drift naturally instead of
   assuming a fixed pivot point.
2. **Compute the signed angle step.** For each new sample, take the
   vector from the centroid to the new point, and the vector from the
   centroid to the previous point. The signed angle between them
   (`atan2` of the cross and dot product, `cross = prevX·currY − prevY·currX`)
   is the turning contribution of this step. In screen coordinates
   (y-down), this makes a visually clockwise sweep positive and a
   counter-clockwise sweep negative.
3. **Reject noise.** Discard steps where the point is too close to the
   centroid (radius below `minRadiusPx`) — angle is undefined/noisy at
   the center — and clamp implausibly large single-step angles (fast
   jumps, e.g. from a lifted-and-replaced finger) so they don't fire a
   spurious full turn.
4. **Accumulate.** Sum signed angle steps into `cumulativeAngle`.
5. **Fire on threshold.** When `abs(cumulativeAngle) >= triggerAngle`
   (default: a fraction of 360°, e.g. 270°, so the gesture feels
   responsive rather than requiring a full lap):
   - `cumulativeAngle > 0` (clockwise) → emit **scroll up**.
   - `cumulativeAngle < 0` (counter-clockwise) → emit **scroll down**.
   - Subtract the fired threshold from `cumulativeAngle` (don't reset to
     zero) so a continuing circular motion keeps firing smoothly instead
     of losing the remainder.
6. **Decay on direction reversal or pause.** If the sign of incoming
   steps flips consistently, or no new sample arrives within
   `idleTimeoutMs`, decay `cumulativeAngle` back toward zero rather than
   hard-resetting, so a brief wobble doesn't erase real progress but a
   genuine change of intent (stop circling, or reverse) doesn't leave
   stale state that causes a spurious fire.

## Emitted event

```
ScrollTick(direction: UP | DOWN, magnitude: 1)
```

`magnitude` is always 1 per threshold crossing; platforms translate that
into their native scroll unit (an `AccessibilityService` scroll action,
a synthesized wheel delta, etc.) and can scale it by gesture speed if
they choose — that's a platform-layer decision, not part of the core
detector.

## Pseudocode

```
class CircularGestureDetector(minRadiusPx, triggerAngleDeg, idleTimeoutMs):
    window = RollingWindow(150ms)
    cumulativeAngle = 0.0
    lastSampleTime = null

    function onSample(x, y, t):
        if lastSampleTime != null and t - lastSampleTime > idleTimeoutMs:
            cumulativeAngle = 0.0
        lastSampleTime = t

        window.push(x, y, t)
        centroid = window.average()

        prevVec = window.previous() - centroid
        currVec = (x, y) - centroid

        if |prevVec| < minRadiusPx or |currVec| < minRadiusPx:
            return null  # too close to center, skip this step

        stepAngle = signedAngleBetween(prevVec, currVec)
        stepAngle = clamp(stepAngle, -MAX_STEP_ANGLE, MAX_STEP_ANGLE)
        cumulativeAngle += stepAngle

        triggerRad = radians(triggerAngleDeg)
        if cumulativeAngle >= triggerRad:
            cumulativeAngle -= triggerRad
            return ScrollTick(UP)
        if cumulativeAngle <= -triggerRad:
            cumulativeAngle += triggerRad
            return ScrollTick(DOWN)
        return null
```

## Tuning knobs

| Parameter | Purpose | Starting default |
|---|---|---|
| `minRadiusPx` | ignore angle noise near the pivot | 8px (touchpad), 12px (touchscreen) |
| `triggerAngleDeg` | how much rotation fires one tick | 270° |
| `idleTimeoutMs` | gap that resets accumulated angle | 250ms |
| rolling window | centroid smoothing | 150ms |

These should be exposed as user-tunable sensitivity settings, since
touchpad size and thumb reach vary a lot across devices.

## Reference implementations

- Android (Kotlin): [`android/app/src/main/java/dev/thumbscroll/gesture/CircularGestureDetector.kt`](../android/app/src/main/java/dev/thumbscroll/gesture/CircularGestureDetector.kt),
  with unit tests at [`android/app/src/test/java/dev/thumbscroll/gesture/CircularGestureDetectorTest.kt`](../android/app/src/test/java/dev/thumbscroll/gesture/CircularGestureDetectorTest.kt).
- macOS (Swift): [`macos/Sources/ThumbScrollCore/CircularGestureDetector.swift`](../macos/Sources/ThumbScrollCore/CircularGestureDetector.swift),
  tests at [`macos/Tests/ThumbScrollCoreTests/CircularGestureDetectorTests.swift`](../macos/Tests/ThumbScrollCoreTests/CircularGestureDetectorTests.swift).
- Windows (C#): [`windows/ThumbScroll.Core/CircularGestureDetector.cs`](../windows/ThumbScroll.Core/CircularGestureDetector.cs),
  tests at [`windows/ThumbScroll.Core.Tests/CircularGestureDetectorTests.cs`](../windows/ThumbScroll.Core.Tests/CircularGestureDetectorTests.cs).
- Browser extension (JS, shared across Safari/Chromium/Firefox): [`extensions/shared/content.js`](../extensions/shared/content.js),
  tests at [`extensions/test/gestureDetector.test.js`](../extensions/test/gestureDetector.test.js).

All four follow the pseudocode above so behavior stays consistent across
platforms; only the input source and the scroll-dispatch side differ.
All four have been cross-checked against the same clockwise/
counter-clockwise/idle-reset scenarios and agree.
