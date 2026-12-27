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
cat >/dev/null # the hook input isn't needed

if output=$("$@" 2>&1); then
  exit 0
else
  status=$?
fi

tail=$(printf '%s\n' "$output" | tail -n 60)
jq -n --arg cmd "$*" --arg status "$status" --arg out "$tail" \
  '{decision: "block", reason: "`\($cmd)` failed with exit code \($status). Fix it before you stop.\n\n\($out)"}'
