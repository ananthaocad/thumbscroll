const assert = require("node:assert");
const test = require("node:test");
const { CircularGestureDetector, CONFIG } = require("../shared/content.js");

function feedCircle(detector, steps, clockwise, opts = {}) {
  const { radius = 50, cx = 100, cy = 100, stepDeg = 10, startT = 0 } = opts;
  const ticks = [];
  let angle = 0;
  let t = startT;
  for (let i = 0; i < steps; i++) {
    const rad = (angle * Math.PI) / 180;
    const x = cx + radius * Math.cos(rad);
    const y = cy + radius * Math.sin(rad);
    const tick = detector.onSample(x, y, t);
    if (tick) ticks.push(tick);
    angle += clockwise ? stepDeg : -stepDeg;
    t += 16;
  }
  return ticks;
}

test("clockwise circle fires scroll up", () => {
  const detector = new CircularGestureDetector(CONFIG);
  const ticks = feedCircle(detector, 60, true);
  assert.ok(ticks.length > 0);
  assert.ok(ticks.every((d) => d === "up"));
});

test("counter-clockwise circle fires scroll down", () => {
  const detector = new CircularGestureDetector(CONFIG);
  const ticks = feedCircle(detector, 60, false);
  assert.ok(ticks.length > 0);
  assert.ok(ticks.every((d) => d === "down"));
});

test("idle gap resets accumulated angle", () => {
  const detector = new CircularGestureDetector(CONFIG);
  const firstArc = feedCircle(detector, 20, true, { stepDeg: 10 });
  assert.strictEqual(firstArc.length, 0);

  const secondArc = feedCircle(detector, 20, true, {
    stepDeg: 10,
    startT: 20 * 16 + CONFIG.idleTimeoutMs + 1000,
  });
  assert.strictEqual(secondArc.length, 0);
});
