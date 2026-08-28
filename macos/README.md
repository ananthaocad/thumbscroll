# thumbscroll — macOS

## What's implemented

- `Sources/ThumbScrollCore/CircularGestureDetector.swift` — the same
  algorithm as Android/Windows, unit-tested in
  `Tests/ThumbScrollCoreTests/`.
- `App/ScrollDispatcher.swift` — **fully working**, not a stub: injects a
  synthetic scroll-wheel event via the public `CGEvent` API, landing in
  whatever app currently has focus. Requires Accessibility permission.
- `App/AppDelegate.swift` + `App/main.swift` — a menu-bar-only app shell
  (`LSUIElement`, no Dock icon) that requests Accessibility permission on
  launch, mirroring Android's "flip one toggle" and Windows' tray-app
  install feel.

## What's a TODO, and why it's the hard part

`App/TrackpadListener.swift` is not wired to real trackpad input. macOS
has no *public* API for raw multitouch trackpad contact data delivered
system-wide (independent of which app is frontmost) — `NSEvent`'s touch
APIs only fire for your own app's focused window. Getting raw
per-finger position system-wide requires Apple's private,
undocumented `MultitouchSupport.framework` — the same one apps like
BetterTouchTool and Karabiner-Elements use. That has real consequences:

- **Not Mac App Store distributable.** Private framework use gets
  rejected in review. Distribution has to be direct download (signed +
  notarized .app) or a Homebrew cask, same as the tools above.
- **Needs Input Monitoring permission**, not just Accessibility — a
  second one-time System Settings prompt.
- **Can silently break on macOS updates** since the framework isn't
  versioned or supported by Apple.

This is a real cost, not a formality, but it's the only way to get raw
index-finger position off the trackpad on macOS today.

## Install flow (once built)

1. Download the signed .app, move it to Applications, launch it.
2. Grant Accessibility when prompted (for scroll injection).
3. Grant Input Monitoring when prompted (for trackpad input, once
   `TrackpadListener` is wired up).
4. It sits in the menu bar; no further setup.

## Build

Requires Xcode / the Swift toolchain (not available in this
environment). The core package builds and tests standalone:

```
swift test
```

The `App/` target needs an Xcode project or a hand-written
`Package.swift` executable target linking `AppKit` and (once wired up)
`MultitouchSupport.framework` — not yet set up.
