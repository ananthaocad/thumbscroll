package dev.thumbscroll.service

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Path
import android.util.Log
import android.view.MotionEvent
import android.view.accessibility.AccessibilityEvent
import dev.thumbscroll.gesture.CircularGestureDetector
import dev.thumbscroll.gesture.GestureConfig
import dev.thumbscroll.gesture.ScrollDirection

/**
 * Accessibility service that watches the tracked finger's motion path and
 * translates circular gestures into scroll actions on whatever is focused.
 *
 * NOTE: AccessibilityService does not receive raw MotionEvents system-wide
 * by default. This class is structured so [onSample] is the entry point for
 * driving the detector — wiring [onSample] to a live system-wide touch
 * source (e.g. via `onMotionEvent` for services declared with
 * `flagRequestTouchExplorationMode` + `MotionEventSources.TOUCHSCREEN`, or a
 * fallback capture surface) is tracked as a TODO; this file focuses on the
 * gesture-to-scroll dispatch side, which is fully implemented.
 */
class ThumbScrollAccessibilityService : AccessibilityService() {

    private val detector = CircularGestureDetector(GestureConfig())

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.i(TAG, "ThumbScroll accessibility service connected")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        // Scroll dispatch doesn't depend on accessibility tree events; this
        // callback is required by the base class but intentionally unused.
    }

    override fun onInterrupt() {
        detector.reset()
    }

    /** Feed a raw pointer sample (from the platform's touch input source). */
    fun onSample(event: MotionEvent) {
        val tick = detector.onSample(event.x, event.y, event.eventTime) ?: return
        dispatchScroll(tick.direction)
    }

    private fun dispatchScroll(direction: ScrollDirection) {
        val displayMetrics = resources.displayMetrics
        val centerX = displayMetrics.widthPixels / 2f
        val centerY = displayMetrics.heightPixels / 2f
        val offset = displayMetrics.heightPixels / 6f

        // A swipe in the opposite direction of the intended scroll: swiping the
        // content up moves it up, which is a "scroll down" from the reader's
        // point of view, so ScrollDirection.UP swipes downward on screen.
        val path = Path().apply {
            when (direction) {
                ScrollDirection.UP -> {
                    moveTo(centerX, centerY - offset)
                    lineTo(centerX, centerY + offset)
                }
                ScrollDirection.DOWN -> {
                    moveTo(centerX, centerY + offset)
                    lineTo(centerX, centerY - offset)
                }
            }
        }

        val stroke = GestureDescription.StrokeDescription(path, 0L, SWIPE_DURATION_MS)
        val gesture = GestureDescription.Builder().addStroke(stroke).build()
        dispatchGesture(gesture, null, null)
    }

    companion object {
        private const val TAG = "ThumbScrollService"
        private const val SWIPE_DURATION_MS = 120L
    }
}
