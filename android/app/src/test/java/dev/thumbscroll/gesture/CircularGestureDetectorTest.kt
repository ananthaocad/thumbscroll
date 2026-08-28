package dev.thumbscroll.gesture

import kotlin.math.cos
import kotlin.math.sin
import kotlin.test.Test
import kotlin.test.assertNull
import kotlin.test.assertTrue

class CircularGestureDetectorTest {

    private val config = GestureConfig(
        minRadiusPx = 5f,
        triggerAngleDeg = 270f,
        idleTimeoutMs = 250L,
        windowMs = 1_000L, // wide window so a small fixed-center circle stays one centroid in tests
    )

    /** Feeds points around a fixed-center circle, [clockwise] as seen on screen (y-down). */
    private fun feedCircle(
        detector: CircularGestureDetector,
        steps: Int,
        clockwise: Boolean,
        radius: Float = 50f,
        centerX: Float = 100f,
        centerY: Float = 100f,
        stepDegrees: Double = 10.0,
        startTime: Long = 0L,
    ): List<ScrollTick> {
        val ticks = mutableListOf<ScrollTick>()
        var angleDeg = 0.0
        var t = startTime
        repeat(steps) {
            val rad = Math.toRadians(angleDeg)
            val x = centerX + radius * cos(rad).toFloat()
            val y = centerY + radius * sin(rad).toFloat()
            detector.onSample(x, y, t)?.let { ticks.add(it) }
            angleDeg += if (clockwise) stepDegrees else -stepDegrees
            t += 16L
        }
        return ticks
    }

    @Test
    fun `clockwise circle fires scroll up`() {
        val detector = CircularGestureDetector(config)
        val ticks = feedCircle(detector, steps = 60, clockwise = true)
        assertTrue(ticks.isNotEmpty(), "expected at least one tick")
        assertTrue(ticks.all { it.direction == ScrollDirection.UP })
    }

    @Test
    fun `counter-clockwise circle fires scroll down`() {
        val detector = CircularGestureDetector(config)
        val ticks = feedCircle(detector, steps = 60, clockwise = false)
        assertTrue(ticks.isNotEmpty(), "expected at least one tick")
        assertTrue(ticks.all { it.direction == ScrollDirection.DOWN })
    }

    @Test
    fun `continuing rotation fires multiple ticks`() {
        val detector = CircularGestureDetector(config)
        val ticks = feedCircle(detector, steps = 150, clockwise = true)
        assertTrue(ticks.size >= 3, "expected multiple ticks for ~4 full revolutions, got ${ticks.size}")
    }

    @Test
    fun `small jitter near center does not fire`() {
        val detector = CircularGestureDetector(config)
        var lastTick: ScrollTick? = null
        var t = 0L
        repeat(20) { i ->
            val x = 100f + (if (i % 2 == 0) 1f else -1f)
            val y = 100f
            detector.onSample(x, y, t)?.let { lastTick = it }
            t += 16L
        }
        assertNull(lastTick, "jitter within minRadiusPx should not trigger a scroll")
    }

    @Test
    fun `idle gap resets accumulated angle`() {
        val detector = CircularGestureDetector(config)
        // First arc: 20 steps * 10deg = 200deg, below the 270deg trigger, so no tick yet.
        val firstArc = feedCircle(detector, steps = 20, clockwise = true, stepDegrees = 10.0)
        assertTrue(firstArc.isEmpty(), "200deg sweep should not reach the 270deg trigger")

        // Idle gap well past idleTimeoutMs, then another 200deg arc. If the gap correctly
        // reset the accumulator, this second arc alone (200deg) still shouldn't fire either.
        // If the gap were ignored, 200+200=400deg would have fired partway through.
        val secondArc = feedCircle(
            detector,
            steps = 20,
            clockwise = true,
            stepDegrees = 10.0,
            startTime = 20 * 16L + config.idleTimeoutMs + 1_000L,
        )
        assertTrue(secondArc.isEmpty(), "idle gap should reset accumulated angle, not carry it over")
    }
}
