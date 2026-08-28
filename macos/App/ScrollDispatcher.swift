import CoreGraphics
import ThumbScrollCore

protocol ScrollDispatching {
    func dispatch(_ direction: ScrollDirection)
}

/// Injects a synthetic scroll-wheel event system-wide using the public
/// `CGEvent` API, so the scroll lands in whatever app/window currently has
/// focus — the same effect as the user turning a physical scroll wheel.
/// Requires Accessibility permission (System Settings > Privacy &
/// Security > Accessibility) to post events into other applications.
final class CGEventScrollDispatcher: ScrollDispatching {
    /// Scroll units per tick; tuned to feel comparable to one native
    /// trackpad "line" of scroll. Exposed for future sensitivity settings.
    var unitsPerTick: Int32 = 3

    func dispatch(_ direction: ScrollDirection) {
        let delta: Int32 = direction == .up ? unitsPerTick : -unitsPerTick
        guard let event = CGEvent(
            scrollWheelEvent2Source: nil,
            units: .line,
            wheelCount: 1,
            wheel1: delta,
            wheel2: 0,
            wheel3: 0
        ) else {
            return
        }
        event.post(tap: .cghidEventTap)
    }
}

/// Returns whether this process currently holds Accessibility permission.
/// Call before relying on `CGEventScrollDispatcher`; if `false`, prompt the
/// user via `AXIsProcessTrustedWithOptions` with `kAXTrustedCheckOptionPrompt`.
func hasAccessibilityPermission() -> Bool {
    AXIsProcessTrusted()
}
