#!/usr/bin/env bash
# Stop hook: run the command passed as arguments; if it fails, send Claude back
# to work with the last lines of its output.
#   stop-check.sh pnpm tsc --noEmit
# It answers with JSON instead of exit code 2. On Stop, exit 2 with empty stdout
# and "No such file" in stderr is read as a missing hook script, so a failing
# test that prints ENOENT would let Claude stop.
# Runs at the end of every turn, so give it a check that takes seconds.
set -u

[ "$#" -gt 0 ] || { echo "stop-check.sh: no command given" >&2; exit 1; }
input=$(cat)

# Give up after this many failed rounds in a row, so an impossible check can't
# loop. Claude Code has its own cap, but any tool call resets it.
max_rounds=3
session=$(printf '%s' "$input" | sed -nE 's/.*"session_id"[[:space:]]*:[[:space:]]*"([A-Za-z0-9_-]+)".*/\1/p' | head -n 1)
check=$(printf '%s' "$*" | cksum | cut -d' ' -f1) # two checks count separately
rounds_file="${TMPDIR:-/tmp}/claude-stop-check-$(id -u)-${session:-none}-$check"

if output=$("$@" 2>&1); then
  rm -f "$rounds_file"
  exit 0
else
  status=$?
fi

# "stop_hook_active" is true while Claude is working because of an earlier block.
rounds=0
if grep -qE '"stop_hook_active"[[:space:]]*:[[:space:]]*true' <<<"$input"; then
  rounds=$(cat "$rounds_file" 2>/dev/null) || rounds=0
  case "$rounds" in '' | *[!0-9]*) rounds=0 ;; esac
fi
if [ "$rounds" -ge "$max_rounds" ]; then
  rm -f "$rounds_file"
  printf '{"systemMessage":"The Stop check still fails after %s rounds, so Claude was allowed to stop. Please look at it yourself."}\n' "$max_rounds"
  exit 0
fi
[ -L "$rounds_file" ] && rm -f "$rounds_file" # never write through a planted link
# If this can't be written, only Claude Code's own cap applies.
{ echo $((rounds + 1)) >"$rounds_file"; } 2>/dev/null || true

# Without jq, still block, with a fixed message.
command -v jq >/dev/null 2>&1 || {
  printf '{"decision":"block","reason":"The Stop check failed with exit code %s. Run it yourself to see why. (Install jq to get its output here.)"}\n' "$status"
  exit 0
}
# Pipe the output instead of passing it as an argument: one huge line would
# exceed the system limit and the hook would fail without blocking.
printf '%s\n' "$output" | tail -n 60 | tail -c 8000 |
  jq -Rs --arg cmd "$*" --arg status "$status" \
    '{decision: "block", reason: "`\($cmd)` failed with exit code \($status). Fix it before you stop.\n\n\(.)"}'
