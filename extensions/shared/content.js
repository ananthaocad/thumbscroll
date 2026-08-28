// ThumbScroll content script.
//
// Ports the same circular-gesture algorithm as the Android/Windows/macOS
// native implementations (see docs/GESTURE_ALGORITHM.md) to plain JS,
// driven by real touch events. This is the one platform where the gesture
// is observed through standard web APIs rather than a native input
// source — see README.md in this directory for why that both makes this
// the easiest platform to ship and the narrowest in reach (mobile Safari
// web pages only, not native apps).

(function () {
  "use strict";

  const CONFIG = {
    minRadiusPx: 12,
    triggerAngleRad: (270 * Math.PI) / 180,
    idleTimeoutMs: 250,
    windowMs: 150,
    maxStepAngleRad: (90 * Math.PI) / 180,
    scrollPxPerTick: 120,
  };

  class CircularGestureDetector {
    constructor(config) {
      this.config = config;
      this.window = [];
      this.cumulativeAngle = 0;
      this.lastSampleTime = null;
    }

    reset() {
      this.window = [];
      this.cumulativeAngle = 0;
      this.lastSampleTime = null;
    }

    // Returns "up", "down", or null.
    onSample(x, y, t) {
      const { config } = this;

      if (this.lastSampleTime !== null && t - this.lastSampleTime > config.idleTimeoutMs) {
        this.cumulativeAngle = 0;
        this.window = [];
      }
      this.lastSampleTime = t;

      const previous = this.window.length ? this.window[this.window.length - 1] : null;
      this.window.push({ x, y, t });
      this.window = this.window.filter((s) => t - s.t <= config.windowMs);

      if (!previous || this.window.length < 2) return null;

      const centroidX = this.window.reduce((sum, s) => sum + s.x, 0) / this.window.length;
      const centroidY = this.window.reduce((sum, s) => sum + s.y, 0) / this.window.length;

      const prevVecX = previous.x - centroidX;
      const prevVecY = previous.y - centroidY;
      const currVecX = x - centroidX;
      const currVecY = y - centroidY;

      const prevRadius = Math.hypot(prevVecX, prevVecY);
      const currRadius = Math.hypot(currVecX, currVecY);
      if (prevRadius < config.minRadiusPx || currRadius < config.minRadiusPx) {
        return null;
      }

      const cross = prevVecX * currVecY - prevVecY * currVecX;
      const dot = prevVecX * currVecX + prevVecY * currVecY;
      let stepAngle = Math.atan2(cross, dot);
      stepAngle = Math.max(-config.maxStepAngleRad, Math.min(config.maxStepAngleRad, stepAngle));

      this.cumulativeAngle += stepAngle;

      if (this.cumulativeAngle >= config.triggerAngleRad) {
        this.cumulativeAngle -= config.triggerAngleRad;
        return "up";
      }
      if (this.cumulativeAngle <= -config.triggerAngleRad) {
        this.cumulativeAngle += config.triggerAngleRad;
        return "down";
      }
      return null;
    }
  }

  function findScrollableAncestor(el) {
    let node = el;
    while (node && node !== document.body) {
      const style = getComputedStyle(node);
      const overflowY = style.overflowY;
      if ((overflowY === "auto" || overflowY === "scroll") && node.scrollHeight > node.clientHeight) {
        return node;
      }
      node = node.parentElement;
    }
    return document.scrollingElement || document.documentElement;
  }

  // Exposed for unit testing (see test/gestureDetector.test.js); a no-op
  // in the browser, where `module` doesn't exist.
  if (typeof module !== "undefined") {
    module.exports = { CircularGestureDetector, CONFIG };
  }
  if (typeof document === "undefined") return;

  const detector = new CircularGestureDetector(CONFIG);
  let scrollTarget = null;

  document.addEventListener(
    "touchstart",
    (event) => {
      if (event.touches.length !== 1) return;
      detector.reset();
      scrollTarget = findScrollableAncestor(event.target);
    },
    { passive: true }
  );

  document.addEventListener(
    "touchmove",
    (event) => {
      if (event.touches.length !== 1 || !scrollTarget) return;
      const touch = event.touches[0];
      const direction = detector.onSample(touch.clientX, touch.clientY, event.timeStamp);
      if (direction === "up") {
        scrollTarget.scrollBy({ top: -CONFIG.scrollPxPerTick, behavior: "auto" });
      } else if (direction === "down") {
        scrollTarget.scrollBy({ top: CONFIG.scrollPxPerTick, behavior: "auto" });
      }
    },
    { passive: true }
  );

  document.addEventListener(
    "touchend",
    () => {
      detector.reset();
      scrollTarget = null;
    },
    { passive: true }
  );
})();
