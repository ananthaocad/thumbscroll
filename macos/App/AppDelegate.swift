import AppKit
import ApplicationServices

/// Menu-bar app entry point — the macOS analogue of the Windows tray app
/// and Android's "flip one toggle" install flow: launch, grant permission
/// once, then it runs quietly in the menu bar.
///
/// TODO: `TrackpadListener` isn't wired to a real input source yet (needs
/// `MultitouchSupport.framework`, see that file's doc comment), so this
/// delegate only handles the permission-request flow and menu-bar shell.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let dispatcher = CGEventScrollDispatcher()
    private lazy var trackpadListener = TrackpadListener(dispatcher: dispatcher)

    func applicationDidFinishLaunching(_ notification: Notification) {
        requestAccessibilityPermissionIfNeeded()
        setUpStatusItem()
    }

    private func requestAccessibilityPermissionIfNeeded() {
        guard !hasAccessibilityPermission() else { return }
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private func setUpStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.title = "⟳"

        let menu = NSMenu()
        menu.addItem(withTitle: "ThumbScroll", action: nil, keyEquivalent: "").isEnabled = false
        menu.addItem(NSMenuItem.separator())
        menu.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu

        statusItem = item
    }
}
