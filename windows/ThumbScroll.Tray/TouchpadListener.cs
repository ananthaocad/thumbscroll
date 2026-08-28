using ThumbScroll.Core;

namespace ThumbScroll.Tray;

/// <summary>
/// Bridges raw Precision Touchpad (PTP) contact data into the shared
/// <see cref="CircularGestureDetector"/>.
///
/// TODO: this is not wired to real hardware input yet. The intended
/// source is the WinRT <c>Windows.Devices.Input.PointerDevice</c> /
/// <c>PointerPoint</c> APIs, which expose raw PTP contact position
/// (as opposed to the OS's already-interpreted two-finger scroll
/// gesture) — see docs/ARCHITECTURE.md for why PTP specifically is
/// required. <see cref="OnSample"/> is the entry point once that
/// wiring exists; it's exposed directly so it can be unit-tested by
/// feeding synthetic samples without touching real input.
/// </summary>
public sealed class TouchpadListener
{
    private readonly CircularGestureDetector _detector;
    private readonly IScrollDispatcher _dispatcher;

    public TouchpadListener(IScrollDispatcher dispatcher, GestureConfig? config = null)
    {
        _dispatcher = dispatcher;
        _detector = new CircularGestureDetector(config);
    }

    public void OnSample(double x, double y, double timestampMs)
    {
        var tick = _detector.OnSample(x, y, timestampMs);
        if (tick is { } value)
        {
            _dispatcher.Dispatch(value.Direction);
        }
    }

    public void Reset() => _detector.Reset();
}
