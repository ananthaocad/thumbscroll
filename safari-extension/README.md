# thumbscroll — Safari Web Extension

This replaces the earlier plan of shipping ThumbScroll as an iOS Custom
Keyboard Extension. A keyboard extension only receives touches inside its
own keyboard view — it can't see a gesture made anywhere else on screen —
so it was never actually capable of scrolling a feed. A Safari Web
Extension can, within its real limits: it runs a content script
(`content.js`) inside the web page, which does get real `touchmove`
events for touches on the page itself.

## What this actually covers — read before relying on it

- **Works**: any web page open in Safari on iOS/iPadOS — including
  `facebook.com` in mobile Safari.
- **Does not work**: the native Facebook app, or any other native app.
  A Safari extension's content script only runs inside Safari's own web
  content; it has no reach into other apps. There is no supported way to
  get that reach on iOS without a jailbreak.
- **Does not work on macOS trackpads**: this extension only fires on
  `touchstart`/`touchmove`/`touchend`, which browsers only generate for
  actual touchscreens. A Mac trackpad is not a touchscreen — the browser
  never gives web content raw finger-position events for it, only
  already-interpreted wheel/scroll deltas. The macOS index-finger use
  case is handled by the separate native app in `../macos/`, not this
  extension.

So: if your primary goal is circular-gesture scrolling inside the native
Facebook app on iPhone, this doesn't get you there — nothing short of a
jailbreak does. If you're fine using facebook.com in Safari instead of
the app, this covers it.

## What's implemented

`content.js` is a full, tested port of the same
[`CircularGestureDetector`](../docs/GESTURE_ALGORITHM.md) algorithm used
by Android/Windows/macOS, driven by real `touchmove` coordinates. It
finds the nearest scrollable ancestor under the touch (falling back to
the page itself) and calls `scrollBy()` on it, so it works both for
page-level scrolling and for scrollable panels within a page.

Run the tests:

```
node --test
```

## What's a TODO

Packaging this `manifest.json` + `content.js` pair into an installable
Safari extension needs Xcode's Safari Web Extension Converter
(`xcrun safari-web-extension-converter`) to generate the wrapping iOS/macOS
app + extension target — not set up here, and not possible without Xcode.

## Install flow (once packaged)

Settings → Safari → Extensions → enable ThumbScroll, then grant it
per-site or "Allow on All Websites" permission — the standard Safari
extension install flow, comparable in friction to enabling a keyboard.
