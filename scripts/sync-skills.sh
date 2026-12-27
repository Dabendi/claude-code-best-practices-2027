#!/usr/bin/env bash
# Each skill must work on its own once installed, so both carry a copy of
# templates/ and audit.sh. Edit the originals, then run this.
set -euo pipefail
cd "$(dirname "$0")/.."
en=skill/claude-code-best-practices-en
zh=skill/claude-code-best-practices
cp "$en/scripts/audit.sh" "$zh/scripts/audit.sh"
for skill in "$en" "$zh"; do
  mkdir -p "$skill/assets"
  rsync -a --delete --exclude .DS_Store templates/ "$skill/assets/"
done
