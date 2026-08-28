import Foundation
import ThumbScrollCore

/// Bridges raw trackpad finger-position samples into the shared
/// `CircularGestureDetector`.
///
/// TODO: not wired to real hardware input yet. macOS does not expose raw
/// multitouch trackpad contact data (position per finger) through any
/// public API — `NSEvent`'s touch APIs only fire for the app's own
/// focused window, which is no good for a system-wide gesture layer.
/// Getting raw contacts system-wide (independent of which app is
/// frontmost) requires Apple's private `MultitouchSupport.framework`,
/// the same undocumented framework tools like BetterTouchTool and
/// Karabiner-Elements rely on. That means:
///   - This app cannot be distributed through the Mac App Store.
///   - It needs "Input Monitoring" permission (System Settings > Privacy
///     & Security > Input Monitoring), granted once, similar in spirit
///     to the Accessibility permission `ScrollDispatcher` needs.
///   - It can break across macOS versions since the framework is
///     unversioned and unsupported.
/// See docs/ARCHITECTURE.md for the full tradeoff writeup.
final class TrackpadListener {
    private let detector: CircularGestureDetector
    private let dispatcher: ScrollDispatching

    init(dispatcher: ScrollDispatching, config: GestureConfig = GestureConfig()) {
        self.dispatcher = dispatcher
        self.detector = CircularGestureDetector(config: config)
    }

    /// - Parameter t: timestamp in milliseconds.
    func onSample(x: Double, y: Double, t: Double) {
        if let tick = detector.onSample(x: x, y: y, t: t) {
            dispatcher.dispatch(tick.direction)
        }
    }

    func reset() {
        detector.reset()
    }
}
