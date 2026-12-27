#!/usr/bin/env bash
# Run one headless Claude job per line of a file list, and record each result.
#   ./batch.sh files.txt "Migrate {} to the new logger API and commit."
# Try three files first (head -3 files.txt), fix the prompt, then run the rest.
# --bare needs ANTHROPIC_API_KEY or cloud credentials, and no hooks run under it.
set -euo pipefail

list=${1:?usage: batch.sh FILE_LIST PROMPT}
prompt=${2:?usage: batch.sh FILE_LIST PROMPT}
[ -r "$list" ] || { echo "can't read $list" >&2; exit 1; }
# Newer bash treats & in a replacement as "the matched text".
shopt -u patsub_replacement 2>/dev/null || true
schema='{"type":"object","properties":{"ok":{"type":"boolean"},"summary":{"type":"string"}},"required":["ok","summary"]}'
failed=0

while IFS= read -r file || [ -n "$file" ]; do
  file=${file%$'\r'}
  [ -n "$file" ] || continue
  if result=$(claude --bare -p "${prompt//\{\}/$file}" \
      --allowedTools "Read,Edit,Bash(git add *),Bash(git commit *)" \
      --permission-mode dontAsk \
      --max-turns 20 --max-budget-usd 1 \
      --output-format json --json-schema "$schema" </dev/null) &&
    jq -e '(.is_error | not) and .structured_output.ok' <<<"$result" >/dev/null 2>&1; then
    echo "OK    $file"
  else
    echo "FAIL  $file"
    failed=$((failed + 1))
  fi
done <"$list"

[ "$failed" -eq 0 ] || { echo "$failed failed" >&2; exit 1; }
