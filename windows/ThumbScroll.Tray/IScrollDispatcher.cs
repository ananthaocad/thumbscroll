using ThumbScroll.Core;

namespace ThumbScroll.Tray;

public interface IScrollDispatcher
{
    void Dispatch(ScrollDirection direction);
}

/// <summary>
/// TODO: not implemented. Intended to synthesize a mouse-wheel event via
/// <c>SendInput</c> (P/Invoke into user32.dll) so the scroll lands wherever
/// the OS would normally deliver a wheel event — i.e. whatever has focus
/// under the cursor, same as a physical scroll wheel.
/// </summary>
public sealed class SendInputScrollDispatcher : IScrollDispatcher
{
    public void Dispatch(ScrollDirection direction)
    {
        throw new NotImplementedException(
            "SendInput wheel-event injection is not wired up yet; see docs/ARCHITECTURE.md.");
    }
}
