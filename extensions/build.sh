#!/usr/bin/env bash
# Assembles an installable folder per browser by combining the shared,
# tested content.js with each browser's manifest.json. Keeps content.js
# as a single source of truth instead of copy-pasted per browser.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$DIR/dist"

for browser in safari chromium firefox; do
  target="$OUT/$browser"
  rm -rf "$target"
  mkdir -p "$target"
  cp "$DIR/shared/content.js" "$target/content.js"
  cp "$DIR/$browser/manifest.json" "$target/manifest.json"
  echo "Built $target"
done
