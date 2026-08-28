using ThumbScroll.Core;
using Xunit;

namespace ThumbScroll.Core.Tests;

public class CircularGestureDetectorTests
{
    private static GestureConfig Config() => new()
    {
        MinRadiusPx = 5,
        TriggerAngleDeg = 270,
        IdleTimeoutMs = 250,
        WindowMs = 1_000,
    };

    private static List<ScrollTick> FeedCircle(
        CircularGestureDetector detector,
        int steps,
        bool clockwise,
        double radius = 50,
        double centerX = 100,
        double centerY = 100,
        double stepDegrees = 10,
        double startTime = 0)
    {
        var ticks = new List<ScrollTick>();
        double angleDeg = 0;
        double t = startTime;
        for (int i = 0; i < steps; i++)
        {
            double rad = angleDeg * Math.PI / 180;
            double x = centerX + radius * Math.Cos(rad);
            double y = centerY + radius * Math.Sin(rad);
            var tick = detector.OnSample(x, y, t);
            if (tick is { } value)
            {
                ticks.Add(value);
            }
            angleDeg += clockwise ? stepDegrees : -stepDegrees;
            t += 16;
        }
        return ticks;
    }

    [Fact]
    public void ClockwiseCircleFiresScrollUp()
    {
        var detector = new CircularGestureDetector(Config());
        var ticks = FeedCircle(detector, steps: 60, clockwise: true);
        Assert.NotEmpty(ticks);
        Assert.All(ticks, t => Assert.Equal(ScrollDirection.Up, t.Direction));
    }

    [Fact]
    public void CounterClockwiseCircleFiresScrollDown()
    {
        var detector = new CircularGestureDetector(Config());
        var ticks = FeedCircle(detector, steps: 60, clockwise: false);
        Assert.NotEmpty(ticks);
        Assert.All(ticks, t => Assert.Equal(ScrollDirection.Down, t.Direction));
    }

    [Fact]
    public void IdleGapResetsAccumulatedAngle()
    {
        var detector = new CircularGestureDetector(Config());
        var firstArc = FeedCircle(detector, steps: 20, clockwise: true, stepDegrees: 10);
        Assert.Empty(firstArc);

        var secondArc = FeedCircle(
            detector,
            steps: 20,
            clockwise: true,
            stepDegrees: 10,
            startTime: 20 * 16 + Config().IdleTimeoutMs + 1_000);
        Assert.Empty(secondArc);
    }
}
