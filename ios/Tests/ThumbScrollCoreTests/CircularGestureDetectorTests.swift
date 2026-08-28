import XCTest
@testable import ThumbScrollCore

final class CircularGestureDetectorTests: XCTestCase {

    private func config() -> GestureConfig {
        GestureConfig(minRadiusPx: 5, triggerAngleDeg: 270, idleTimeoutMs: 250, windowMs: 1_000)
    }

    @discardableResult
    private func feedCircle(
        _ detector: CircularGestureDetector,
        steps: Int,
        clockwise: Bool,
        radius: Double = 50,
        centerX: Double = 100,
        centerY: Double = 100,
        stepDegrees: Double = 10,
        startTime: Double = 0
    ) -> [ScrollTick] {
        var ticks: [ScrollTick] = []
        var angleDeg = 0.0
        var t = startTime
        for _ in 0..<steps {
            let rad = angleDeg * .pi / 180
            let x = centerX + radius * cos(rad)
            let y = centerY + radius * sin(rad)
            if let tick = detector.onSample(x: x, y: y, t: t) {
                ticks.append(tick)
            }
            angleDeg += clockwise ? stepDegrees : -stepDegrees
            t += 16
        }
        return ticks
    }

    func testClockwiseCircleFiresScrollUp() {
        let detector = CircularGestureDetector(config: config())
        let ticks = feedCircle(detector, steps: 60, clockwise: true)
        XCTAssertFalse(ticks.isEmpty)
        XCTAssertTrue(ticks.allSatisfy { $0.direction == .up })
    }

    func testCounterClockwiseCircleFiresScrollDown() {
        let detector = CircularGestureDetector(config: config())
        let ticks = feedCircle(detector, steps: 60, clockwise: false)
        XCTAssertFalse(ticks.isEmpty)
        XCTAssertTrue(ticks.allSatisfy { $0.direction == .down })
    }

    func testIdleGapResetsAccumulatedAngle() {
        let detector = CircularGestureDetector(config: config())
        let firstArc = feedCircle(detector, steps: 20, clockwise: true, stepDegrees: 10)
        XCTAssertTrue(firstArc.isEmpty)

        let secondArc = feedCircle(
            detector,
            steps: 20,
            clockwise: true,
            stepDegrees: 10,
            startTime: 20 * 16 + config().idleTimeoutMs + 1_000
        )
        XCTAssertTrue(secondArc.isEmpty)
    }
}
