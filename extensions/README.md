# thumbscroll — browser extensions

A content script (`shared/content.js`) that ports the same
[`CircularGestureDetector`](../docs/GESTURE_ALGORITHM.md) algorithm used
by Android/Windows/macOS to plain JS, driven by real `touchmove` events.
One shared, tested source file; a thin `manifest.json` per browser in
`safari/`, `chromium/`, and `firefox/`. Run `./build.sh` to assemble
installable `dist/<browser>/` folders.

This replaces the earlier iOS Custom Keyboard Extension plan — a keyboard
extension only sees touches inside its own keyboard view, so it could
never actually observe a scroll gesture happening elsewhere on screen.

## Read this before installing anywhere

There are two independent limits here, and mixing them up leads to
wrong expectations:

**1. Touch events only exist on touchscreens.** This extension listens
for `touchstart`/`touchmove`/`touchend` — the standard way a browser
reports finger contact on a touchscreen. A laptop trackpad is not a
touchscreen; no browser (Safari, Chrome, Brave, Firefox — any of them,
on any OS) delivers raw finger-position touch events for a trackpad
drag, only already-interpreted wheel/scroll deltas. So **installing
this extension on your MacBook's Safari/Chrome/Brave/Firefox will not
give you index-finger trackpad scrolling** — that use case is covered
by the native app in [`../macos/`](../macos), not by any extension, in
any browser. This extension only does something on an actual
touchscreen device (a phone, tablet, or touchscreen laptop).

**2. Not every browser allows extensions on every OS.** Verified current
status:

| Browser | Desktop (Win/macOS/Linux) | iOS |
|---|---|---|
| Safari | n/a (no touch events — see above) | ✅ Installable, works on touchscreens |
| Chrome / Brave (Chromium) | ✅ Installable, works on touchscreens | ❌ No extension support at all |
| Firefox | ✅ Installable, works on touchscreens | ❌ No extension support at all |

Firefox for iOS and Brave for iOS both ship zero third-party
extension/content-script support — this isn't partial or in-progress,
there's currently no mechanism to install anything like this in either.
Apple requires all iOS browsers to render with WebKit, and Safari is the
only one Apple lets ship an installable extension system on; Mozilla and
Brave haven't built their own on top of that (one niche browser, Kagi's
Orion, has — worth knowing it's technically possible, just not something
Firefox/Brave currently offer). So on an iPhone, Safari is the only
browser this can install into.

**Net effect for the two use cases discussed:**
- iPhone, scrolling `facebook.com` in a browser → **Safari only**, works.
- MacBook, index-finger trackpad scrolling any web page → **no browser
  extension can do this, in any browser** — that's the native macOS app.

## What's implemented

`shared/content.js` — full, tested algorithm, identical behavior to the
Android/Windows/macOS ports (all four have been run through the same
clockwise/counter-clockwise/idle-reset scenarios and agree). It finds
the nearest scrollable ancestor under the touch (falling back to the
page itself) and calls `scrollBy()` on it.

```
node --test                 # runs test/gestureDetector.test.js
./build.sh                  # assembles dist/{safari,chromium,firefox}/
```

## What's a TODO

- **Packaging**: `dist/<browser>/` is an unpacked extension folder,
  loadable via each browser's "load unpacked extension" developer mode.
  Store submission needs: a real icon asset (none included yet), a
  signed/notarized Safari extension wrapped via Xcode's
  `xcrun safari-web-extension-converter`, and each store's review
  process (Chrome Web Store, Firefox Add-ons, Apple's App Store review
  for the Safari extension's wrapping app).
- **Sensitivity tuning UI**: `CONFIG` in `shared/content.js` is currently
  fixed; no options page to adjust trigger angle / scroll speed per user.
