#!/usr/bin/env bash
# Render both language editions from their HTML sources.
# Requires Chrome, Chromium, or Edge. Override with CHROME=/path/to/browser.
set -euo pipefail

cd "$(dirname "$0")/.."

CHROME="${CHROME:-}"
if [ -z "$CHROME" ]; then
  for candidate in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "$(command -v google-chrome || true)" \
    "$(command -v chromium || true)"; do
    if [ -n "$candidate" ] && [ -x "$candidate" ]; then
      CHROME="$candidate"
      break
    fi
  done
fi

if [ -z "$CHROME" ]; then
  echo "Chrome/Chromium/Edge not found. Set CHROME=/path/to/browser." >&2
  exit 1
fi

render() {
  local html="$1"
  local pdf="$2"
  echo "Rendering $html -> $pdf"
  "$CHROME" --headless=new --disable-gpu --no-first-run --no-default-browser-check \
    --user-data-dir="/tmp/ccbp-pdf-profile" --no-pdf-header-footer \
    --virtual-time-budget=5000 --print-to-pdf="$pdf" "file://$PWD/$html"
}

render best-practices-zh.html Claude-Code-Best-Practices-2026-zh.pdf
render best-practices-en.html Claude-Code-Best-Practices-2026-en.pdf

echo "Done."
