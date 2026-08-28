import Foundation

public enum ScrollDirection: Equatable {
    case up
    case down
}

public struct ScrollTick {
    public let direction: ScrollDirection
}

public struct GestureConfig {
    public var minRadiusPx: Double
    public var triggerAngleDeg: Double
    public var idleTimeoutMs: Double
    public var windowMs: Double
    public var maxStepAngleDeg: Double

    public init(
        minRadiusPx: Double = 12,
        triggerAngleDeg: Double = 270,
        idleTimeoutMs: Double = 250,
        windowMs: Double = 150,
        maxStepAngleDeg: Double = 90
    ) {
        self.minRadiusPx = minRadiusPx
        self.triggerAngleDeg = triggerAngleDeg
        self.idleTimeoutMs = idleTimeoutMs
        self.windowMs = windowMs
        self.maxStepAngleDeg = maxStepAngleDeg
    }
}

/// Detects a circular finger motion and emits `ScrollTick`s as the
/// accumulated rotation crosses `GestureConfig.triggerAngleDeg`.
/// Clockwise accumulation (positive signed angle in screen coordinates,
/// y-down) fires `.up`; counter-clockwise fires `.down`.
///
/// Pure logic, no UIKit dependency — ports the same algorithm as the
/// Android (`CircularGestureDetector.kt`) and Windows implementations.
/// See docs/GESTURE_ALGORITHM.md.
public final class CircularGestureDetector {
    private struct Sample {
        let x: Double
        let y: Double
        let t: Double
    }

    private let config: GestureConfig
    private var window: [Sample] = []
    private var cumulativeAngleRad: Double = 0
    private var lastSampleTime: Double?

    private let triggerAngleRad: Double
    private let maxStepAngleRad: Double

    public init(config: GestureConfig = GestureConfig()) {
        self.config = config
        self.triggerAngleRad = config.triggerAngleDeg * .pi / 180
        self.maxStepAngleRad = config.maxStepAngleDeg * .pi / 180
    }

    public func reset() {
        window.removeAll()
        cumulativeAngleRad = 0
        lastSampleTime = nil
    }

    /// - Parameter t: timestamp in milliseconds.
    @discardableResult
    public func onSample(x: Double, y: Double, t: Double) -> ScrollTick? {
        if let last = lastSampleTime, t - last > config.idleTimeoutMs {
            cumulativeAngleRad = 0
            window.removeAll()
        }
        lastSampleTime = t

        let previous = window.last
        window.append(Sample(x: x, y: y, t: t))
        window.removeAll { t - $0.t > config.windowMs }

        guard let previous, window.count >= 2 else { return nil }

        let centroidX = window.reduce(0) { $0 + $1.x } / Double(window.count)
        let centroidY = window.reduce(0) { $0 + $1.y } / Double(window.count)

        let prevVecX = previous.x - centroidX
        let prevVecY = previous.y - centroidY
        let currVecX = x - centroidX
        let currVecY = y - centroidY

        let prevRadius = (prevVecX * prevVecX + prevVecY * prevVecY).squareRoot()
        let currRadius = (currVecX * currVecX + currVecY * currVecY).squareRoot()
        guard prevRadius >= config.minRadiusPx, currRadius >= config.minRadiusPx else {
            return nil
        }

        let cross = prevVecX * currVecY - prevVecY * currVecX
        let dot = prevVecX * currVecX + prevVecY * currVecY
        var stepAngle = atan2(cross, dot)
        stepAngle = max(-maxStepAngleRad, min(maxStepAngleRad, stepAngle))

        cumulativeAngleRad += stepAngle

        if cumulativeAngleRad >= triggerAngleRad {
            cumulativeAngleRad -= triggerAngleRad
            return ScrollTick(direction: .up)
        }
        if cumulativeAngleRad <= -triggerAngleRad {
            cumulativeAngleRad += triggerAngleRad
            return ScrollTick(direction: .down)
        }
        return nil
    }
}
