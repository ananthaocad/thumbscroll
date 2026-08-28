import UIKit
import ThumbScrollCore

/// A Custom Keyboard Extension that offers circular-gesture scrolling
/// scoped to the text view it's attached to — the "keyboard-shaped" slice
/// of ThumbScroll that iOS actually allows. See ../README.md for why this
/// can't be a system-wide gesture layer like the Android/Windows versions.
final class KeyboardViewController: UIInputViewController {

    private let detector = CircularGestureDetector()
    private var gestureSurface: UIView!

    override func viewDidLoad() {
        super.viewDidLoad()

        let surface = UIView()
        surface.backgroundColor = .secondarySystemBackground
        surface.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(surface)
        NSLayoutConstraint.activate([
            surface.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            surface.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            surface.topAnchor.constraint(equalTo: view.topAnchor),
            surface.heightAnchor.constraint(equalToConstant: 44),
        ])

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        surface.addGestureRecognizer(pan)
        gestureSurface = surface
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        detector.reset()
    }

    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        switch recognizer.state {
        case .began:
            detector.reset()
        case .changed:
            let point = recognizer.location(in: gestureSurface)
            let t = Date().timeIntervalSince1970 * 1000
            if let tick = detector.onSample(x: point.x, y: point.y, t: t) {
                dispatchScroll(tick.direction)
            }
        default:
            break
        }
    }

    private func dispatchScroll(_ direction: ScrollDirection) {
        // The keyboard extension can only affect the text document proxy —
        // there is no general "scroll the host app" API available to a
        // Custom Keyboard. For a text view, moving the insertion point
        // toward the start/end approximates a scroll-like effect; a host
        // app that wants real scroll support would need its own
        // integration point (see ../README.md).
        switch direction {
        case .up:
            textDocumentProxy.adjustTextPosition(byCharacterOffset: -1)
        case .down:
            textDocumentProxy.adjustTextPosition(byCharacterOffset: 1)
        }
    }
}
