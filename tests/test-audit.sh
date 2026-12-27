#!/usr/bin/env bash
# Runs the audit script on a throwaway repository and checks what it reports.
set -u
cd "$(dirname "$0")/.."
root=$PWD
audit="$root/skill/claude-code-best-practices-en/scripts/audit.sh"
fail=0
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp" && git init -q .
mkdir -p .claude/rules/team ci
echo 'Use pnpm.' >AGENTS.md
echo '# Commands' >CLAUDE.md
touch .claudeignore
printf 'TOKEN=do-not-print-me\n' >.env
printf -- '---\npaths: "src/api/**, src/web/**"\n---\n- a\n' >.claude/rules/inline.md
printf -- '---\npaths:\n  - "lib/**"\n---\n- b\n' >.claude/rules/team/nested.md
printf -- '- c\n' >.claude/rules/global.md
echo '{"permissions":{"ask":["Bash(git push *)"],"deny":["Read(.env)"]},"env":{"KEY":"do-not-print-me"},"hooks":{"PreToolUse":[{"matcher":"Bash","hooks":[{"type":"command","command":"x"}]}]}}' >.claude/settings.json
echo 'claude -p "fix it"' >ci/run.sh
out=$(bash "$audit" 2>&1)

has() { if grep -qF -- "$2" <<<"$out"; then echo "ok    $1"; else echo "FAIL  $1: missing '$2'"; fail=1; fi; }
hasnt() { if grep -qF -- "$2" <<<"$out"; then echo "FAIL  $1: found '$2'"; fail=1; else echo "ok    $1"; fi; }
has "lists AGENTS.md"               "./AGENTS.md"
has "warns about hidden AGENTS.md"  "AGENTS.md is not imported by CLAUDE.md"
has "warns about .claudeignore"     ".claudeignore has no effect"
has "reads comma-separated paths"   "inline.md  paths: src/api/**, src/web/**"
has "finds rules in subfolders"     "team/nested.md  paths: lib/**"
has "marks unscoped rules"          "global.md  paths: (none - always on)"
has "prints ask rules"              "ask: Bash(git push *)"
has "shows hooks that fail open"    "onFailure=unset"
has "finds headless calls"          "ci/run.sh:1:"
hasnt "never prints secret values"  "do-not-print-me"
printf '@AGENTS.md\n' >CLAUDE.md
out=$(bash "$audit" 2>&1)
hasnt "import clears the warning"   "AGENTS.md is not imported"
if [ -z "$(git -C "$tmp" status --porcelain | grep -vE '\?\? (\.claude/|\.claudeignore|\.env|AGENTS\.md|CLAUDE\.md|ci/)')" ]; then echo "ok    changes nothing"; else echo "FAIL  wrote files"; fail=1; fi
cmp -s "$audit" "$root/skill/claude-code-best-practices/scripts/audit.sh" && echo "ok    both skills ship the same script" || { echo "FAIL  audit.sh copies differ"; fail=1; }
for skill in claude-code-best-practices claude-code-best-practices-en; do
  if diff -rq -x .DS_Store "$root/templates" "$root/skill/$skill/assets" >/dev/null; then echo "ok    $skill ships the current templates"
  else echo "FAIL  $skill has old templates; run scripts/sync-skills.sh"; fail=1; fi
done
exit "$fail"
