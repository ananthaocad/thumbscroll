using System;
using System.Collections.Generic;
using System.Linq;

namespace ThumbScroll.Core;

public enum ScrollDirection
{
    Up,
    Down,
}

public readonly record struct ScrollTick(ScrollDirection Direction);

public sealed class GestureConfig
{
    public double MinRadiusPx { get; init; } = 8;
    public double TriggerAngleDeg { get; init; } = 270;
    public double IdleTimeoutMs { get; init; } = 250;
    public double WindowMs { get; init; } = 150;
    public double MaxStepAngleDeg { get; init; } = 90;
}

/// <summary>
/// Detects a circular finger motion and emits <see cref="ScrollTick"/>s as
/// the accumulated rotation crosses <see cref="GestureConfig.TriggerAngleDeg"/>.
/// Clockwise accumulation (positive signed angle in screen coordinates,
/// y-down) fires Up; counter-clockwise fires Down.
///
/// Pure logic, no Windows dependency — ports the same algorithm as the
/// Android and iOS implementations. See docs/GESTURE_ALGORITHM.md.
/// </summary>
public sealed class CircularGestureDetector
{
    private readonly record struct Sample(double X, double Y, double T);

    private readonly GestureConfig _config;
    private readonly LinkedList<Sample> _window = new();
    private double _cumulativeAngleRad;
    private double? _lastSampleTime;

    private readonly double _triggerAngleRad;
    private readonly double _maxStepAngleRad;

    public CircularGestureDetector(GestureConfig? config = null)
    {
        _config = config ?? new GestureConfig();
        _triggerAngleRad = _config.TriggerAngleDeg * Math.PI / 180;
        _maxStepAngleRad = _config.MaxStepAngleDeg * Math.PI / 180;
    }

    public void Reset()
    {
        _window.Clear();
        _cumulativeAngleRad = 0;
        _lastSampleTime = null;
    }

    /// <param name="t">Timestamp in milliseconds.</param>
    public ScrollTick? OnSample(double x, double y, double t)
    {
        if (_lastSampleTime is { } last && t - last > _config.IdleTimeoutMs)
        {
            _cumulativeAngleRad = 0;
            _window.Clear();
        }
        _lastSampleTime = t;

        Sample? previous = _window.Last?.Value;
        _window.AddLast(new Sample(x, y, t));
        while (_window.First is { } first && t - first.Value.T > _config.WindowMs)
        {
            _window.RemoveFirst();
        }

        if (previous is not { } prev || _window.Count < 2)
        {
            return null;
        }

        double centroidX = _window.Average(s => s.X);
        double centroidY = _window.Average(s => s.Y);

        double prevVecX = prev.X - centroidX;
        double prevVecY = prev.Y - centroidY;
        double currVecX = x - centroidX;
        double currVecY = y - centroidY;

        double prevRadius = Math.Sqrt(prevVecX * prevVecX + prevVecY * prevVecY);
        double currRadius = Math.Sqrt(currVecX * currVecX + currVecY * currVecY);
        if (prevRadius < _config.MinRadiusPx || currRadius < _config.MinRadiusPx)
        {
            return null;
        }

        double cross = prevVecX * currVecY - prevVecY * currVecX;
        double dot = prevVecX * currVecX + prevVecY * currVecY;
        double stepAngle = Math.Atan2(cross, dot);
        stepAngle = Math.Clamp(stepAngle, -_maxStepAngleRad, _maxStepAngleRad);

        _cumulativeAngleRad += stepAngle;

        if (_cumulativeAngleRad >= _triggerAngleRad)
        {
            _cumulativeAngleRad -= _triggerAngleRad;
            return new ScrollTick(ScrollDirection.Up);
        }
        if (_cumulativeAngleRad <= -_triggerAngleRad)
        {
            _cumulativeAngleRad += _triggerAngleRad;
            return new ScrollTick(ScrollDirection.Down);
        }
        return null;
    }
}
