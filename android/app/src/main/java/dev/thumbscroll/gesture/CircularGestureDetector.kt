package dev.thumbscroll.gesture

import kotlin.math.abs
import kotlin.math.atan2
import kotlin.math.hypot

enum class ScrollDirection { UP, DOWN }

data class ScrollTick(val direction: ScrollDirection)

data class GestureConfig(
    val minRadiusPx: Float = 8f,
    val triggerAngleDeg: Float = 270f,
    val idleTimeoutMs: Long = 250L,
    val windowMs: Long = 150L,
    val maxStepAngleDeg: Float = 90f,
)

/**
 * Detects a circular finger motion and emits [ScrollTick]s as the
 * accumulated rotation crosses [GestureConfig.triggerAngleDeg].
 * Clockwise accumulation (positive signed angle in screen coordinates,
 * y-down) fires UP; counter-clockwise fires DOWN.
 *
 * Pure logic, no Android dependencies — see docs/GESTURE_ALGORITHM.md.
 */
class CircularGestureDetector(private val config: GestureConfig = GestureConfig()) {

    private data class Sample(val x: Float, val y: Float, val t: Long)

    private val window = ArrayDeque<Sample>()
    private var cumulativeAngleRad = 0.0
    private var lastSampleTime: Long? = null

    private val triggerAngleRad = Math.toRadians(config.triggerAngleDeg.toDouble())
    private val maxStepAngleRad = Math.toRadians(config.maxStepAngleDeg.toDouble())

    fun reset() {
        window.clear()
        cumulativeAngleRad = 0.0
        lastSampleTime = null
    }

    fun onSample(x: Float, y: Float, t: Long): ScrollTick? {
        lastSampleTime?.let { last ->
            if (t - last > config.idleTimeoutMs) {
                cumulativeAngleRad = 0.0
                window.clear()
            }
        }
        lastSampleTime = t

        val previous = window.lastOrNull()
        window.addLast(Sample(x, y, t))
        while (window.isNotEmpty() && t - window.first().t > config.windowMs) {
            window.removeFirst()
        }

        if (previous == null || window.size < 2) return null

        val centroidX = window.sumOf { it.x.toDouble() } / window.size
        val centroidY = window.sumOf { it.y.toDouble() } / window.size

        val prevVecX = previous.x - centroidX
        val prevVecY = previous.y - centroidY
        val currVecX = x - centroidX
        val currVecY = y - centroidY

        val prevRadius = hypot(prevVecX, prevVecY)
        val currRadius = hypot(currVecX, currVecY)
        if (prevRadius < config.minRadiusPx || currRadius < config.minRadiusPx) {
            return null
        }

        val cross = prevVecX * currVecY - prevVecY * currVecX
        val dot = prevVecX * currVecX + prevVecY * currVecY
        var stepAngle = atan2(cross, dot)
        stepAngle = stepAngle.coerceIn(-maxStepAngleRad, maxStepAngleRad)

        cumulativeAngleRad += stepAngle

        // In screen coordinates (y-down), a visually clockwise sweep yields a
        // positive signed angle under atan2(cross, dot) — see docs/GESTURE_ALGORITHM.md.
        if (cumulativeAngleRad >= triggerAngleRad) {
            cumulativeAngleRad -= triggerAngleRad
            return ScrollTick(ScrollDirection.UP)
        }
        if (cumulativeAngleRad <= -triggerAngleRad) {
            cumulativeAngleRad += triggerAngleRad
            return ScrollTick(ScrollDirection.DOWN)
        }
        return null
    }
}
