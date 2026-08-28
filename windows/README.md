# thumbscroll — Windows

## What's implemented

- `ThumbScroll.Core/CircularGestureDetector.cs` — the full gesture
  algorithm, unit-tested in `ThumbScroll.Core.Tests/`.
- `ThumbScroll.Tray/TouchpadListener.cs` — bridges raw samples into the
  detector and forwards ticks to an `IScrollDispatcher`.
- `ThumbScroll.Tray/Program.cs` — a tray-icon shell (enable/disable
  toggle, exit).

## What's a TODO

- **Input**: reading raw Precision Touchpad contact data via
  `Windows.Devices.Input.PointerDevice`/`PointerPoint` and feeding it to
  `TouchpadListener.OnSample`. Requires a PTP-certified touchpad — see
  docs/ARCHITECTURE.md.
- **Dispatch**: `SendInputScrollDispatcher` throws `NotImplementedException`
  — needs a `SendInput` P/Invoke wheel-event injection.
- **Startup at login**: not yet registered (intended: a `HKCU\...\Run`
  entry or scheduled task set up by the installer).

## Build

Requires the .NET 8 SDK and, for the tray app, Windows (WinForms) — not
available in this environment to actually build/run.

```
dotnet test ThumbScroll.Core.Tests   # runs CircularGestureDetectorTests
dotnet build ThumbScroll.Tray        # Windows only
```
