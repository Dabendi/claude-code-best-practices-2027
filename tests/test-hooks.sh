#!/usr/bin/env bash
# Behavior tests for templates/dot-claude/hooks. Needs bash and jq.
set -u
cd "$(dirname "$0")/.."
hooks=templates/dot-claude/hooks
fail=0
check() { # name, expected, actual
  if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1: expected '$2', got '$3'"; fail=1; fi
}
protect() { printf '%s' "$1" | bash "$hooks/protect-paths.sh" migrations src/gen >/dev/null 2>&1; echo $?; }
edit() { jq -n --arg p "$1" '{tool_input:{file_path:$p}}'; }

check "blocks a protected file"        2 "$(protect "$(edit /repo/migrations/001.sql)")"
check "blocks a relative path"         2 "$(protect "$(edit migrations/001.sql)")"
check "blocks a two-level directory"   2 "$(protect "$(edit /repo/src/gen/client.ts)")"
check "blocks a different letter case" 2 "$(protect "$(edit /repo/Migrations/001.sql)")"
check "blocks a Windows path"          2 "$(protect "$(edit 'C:\repo\migrations\001.sql')")"
check "blocks a notebook"              2 "$(protect '{"tool_input":{"notebook_path":"/repo/src/gen/a.ipynb"}}')"
check "blocks ./ and // in a path"     2 "$(protect "$(edit /repo/src/.//gen/x.ts)")"
check "blocks .. in a path"            2 "$(protect "$(edit /repo/src/foo/../gen/x.ts)")"
check "blocks a path with spaces"      2 "$(protect "$(edit '/my repo/src/gen/a b.ts')")"
check "ignores parent folder names"    0 "$(CLAUDE_PROJECT_DIR=/work/migrations/app protect "$(edit /work/migrations/app/src/a.ts)")"
check "still blocks inside them"       2 "$(CLAUDE_PROJECT_DIR=/work/migrations/app protect "$(edit /work/migrations/app/migrations/a.sql)")"
check "allows another file"            0 "$(protect "$(edit /repo/src/app.ts)")"
check "allows a similar name"          0 "$(protect "$(edit /repo/migrations-guide/a.md)")"
check "blocks unreadable input"        2 "$(protect 'not json')"
check "blocks empty input"             2 "$(protect '')"

export TMPDIR=$(mktemp -d)
stop() { echo '{}' | bash "$hooks/stop-check.sh" "$@"; }
check "passing check stays silent"     "" "$(stop true)"
check "failing check blocks"           block "$(stop sh -c 'exit 3' | jq -r .decision)"
check "reason carries the exit code"   true "$(stop sh -c 'exit 3' | jq '.reason | contains("exit code 3")')"
check "ENOENT output still blocks"     block "$(stop sh -c 'echo "x: No such file or directory" >&2; exit 1' | jq -r .decision)"
check "quotes in output stay valid"    true "$(stop sh -c 'echo "a \"b\" \\ c"; exit 1' | jq '.reason | contains("a \"b\"")')"
check "missing command blocks"         block "$(stop no-such-command-xyz | jq -r .decision)"
check "one huge line still blocks"     block "$(stop sh -c 'head -c 1500000 /dev/zero | tr "\0" x; exit 1' | jq -r .decision)"
again() { echo '{"session_id":"s1","stop_hook_active":true}' | bash "$hooks/stop-check.sh" "$1"; }
echo '{"session_id":"s1","stop_hook_active":false}' | bash "$hooks/stop-check.sh" false >/dev/null
check "rounds two and three block"     "block block" "$(echo $(again false | jq -r .decision) $(again false | jq -r .decision))"
check "then it lets Claude stop"       true "$(again false | jq '(.decision | not) and (.systemMessage | length > 0)')"
check "and starts counting again"      block "$(again false | jq -r .decision)"
two() { echo "{\"session_id\":\"s2\",\"stop_hook_active\":$1}" | bash "$hooks/stop-check.sh" "$2" | jq -r '.decision // "stop"'; }
seen=$(for active in false true true true; do two $active true >/dev/null; two $active false; done)
check "two checks count separately"    "block block block stop" "$(echo $seen)"
check "blocks when it can't count"     block "$(echo '{}' | TMPDIR=/nonexistent bash "$hooks/stop-check.sh" false 2>&1 | jq -r .decision)"
nojq=$(mktemp -d); for c in bash cat sh sed head id grep rm cksum cut; do ln -s "$(command -v $c)" "$nojq/$c"; done
check "blocks without jq"              block "$(echo '{}' | PATH=$nojq bash "$hooks/stop-check.sh" sh -c 'exit 4' | jq -r .decision)"
rm -r "$nojq"

# batch.sh with a stand-in for the claude CLI: nothing is sent anywhere.
tmp=$(mktemp -d); trap 'rm -rf "$TMPDIR" "$tmp"' EXIT
cat >"$tmp/claude" <<'S'
#!/usr/bin/env bash
case "$*" in
  *"-p Migrate good.ts "*) echo '{"is_error":false,"structured_output":{"ok":true,"summary":"done"}}' ;;
  *apierr.ts*) echo '{"is_error":true,"subtype":"success"}' ;;
  *) echo '{"is_error":false,"structured_output":{"ok":false,"summary":"no"}}' ;;
esac
S
chmod +x "$tmp/claude"
printf 'good.ts\napierr.ts\nbad.ts' >"$tmp/files"
out=$(PATH="$tmp:$PATH" bash templates/scripts/batch.sh "$tmp/files" "Migrate {}" 2>/dev/null); code=$?
check "batch reports each file"        "OK good.ts FAIL apierr.ts FAIL bad.ts" "$(echo $out)"
check "batch exits 1 on any failure"   1 "$code"
printf 'good.ts\r\n' >"$tmp/crlf"
check "batch accepts Windows lines"    "OK good.ts" "$(echo $(PATH="$tmp:$PATH" bash templates/scripts/batch.sh "$tmp/crlf" "Migrate {}" 2>/dev/null))"
PATH="$tmp:$PATH" bash templates/scripts/batch.sh "$tmp/none" "Migrate {}" >/dev/null 2>&1
check "batch fails on a missing list"  1 "$?"
check "batch leaves no stray files"    "" "$(git status --porcelain -- '}')"

exit "$fail"
