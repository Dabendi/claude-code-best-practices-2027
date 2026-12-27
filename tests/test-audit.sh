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
touch .env.example
mkdir -p "packages/my api/.claude" && echo '{"permissions":{"deny":["Read(pkg-rule)"]}}' >"packages/my api/.claude/settings.json"
echo '{"mcpServers":{"tracker":{"command":"x","env":{"API_TOKEN":"leak-mcp"}}}}' >.mcp.json
cat >.claude/settings.local.json <<'J'
{"permissions":{"allow":["Bash(STRIPE_KEY=leak-one curl x)","Bash(curl -H \"Authorization: Bearer leak-two\" x)","Bash(psql postgres://me:leak-three@db/x)","Bash(tool --api-key leak-four)","Bash(echo ghp_leakfive12345)","Bash(curl -d '{\"password\":\"leak-a\"}' x)","Bash(curl -H 'Authorization: token leak-b' x)","Bash(curl -u me:leak-c x)","Bash(DB_PASS=leak-d x)","Bash(API_KEY=\"leak e\" x)","Bash(mysql -pleak-f db)","Bash(redis-cli -a leak-g)","Bash(tool --auth leak-h)","Bash(pnpm vitest run *)","Bash(pnpm tsc --noEmit)","mcp__tracker__*"]}}
J
echo '{"scripts":{"deploy":"TOKEN=\"leak six\" ./deploy.sh","test":"vitest run","check:keys":"node keys.mjs","ask":"llm --max-tokens 500","hook":"curl https://hooks.slack.com/services/leak-i","call":"curl -H 'X-Api-Key: leak-j' -H 'Cookie: s=leak-k' -u me:leak-l x","jwt":"echo eyJleak-m.abc.def"}}' >package.json
echo 'ANTHROPIC_API_KEY=leak-seven claude -p "go"' >>ci/run.sh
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
hasnt "masks keys in rules and scripts" "leak"
has "keeps ordinary scripts"        "test: vitest run"
has "reads package settings"        "Read(pkg-rule)"
has "keeps setting names"           "keys: env, hooks, permissions"
has "keeps harmless allow rules"    "Bash(pnpm vitest run *); Bash(pnpm tsc --noEmit); mcp__tracker__*"
has "keeps scripts about keys"      "check:keys: node keys.mjs"
has "keeps --max-tokens"            "--max-tokens 500"
has "names MCP servers"             ".mcp.json: tracker"
if sed -n "/^== sensitive/,/^== generated/p" <<<"$out" | grep -q "env.example"; then echo "FAIL  lists .env.example as sensitive"; fail=1; else echo "ok    skips example env files"; fi
printf '@AGENTS.md\n' >CLAUDE.md
out=$(bash "$audit" 2>&1)
hasnt "import clears the warning"   "AGENTS.md is not imported"
if [ -z "$(git -C "$tmp" status --porcelain | grep -vE '\?\? "?(\.claude/|\.claudeignore|\.env|\.mcp\.json|AGENTS\.md|CLAUDE\.md|ci/|package)')" ]; then echo "ok    changes nothing"; else echo "FAIL  wrote files"; fail=1; fi
cmp -s "$audit" "$root/skill/claude-code-best-practices/scripts/audit.sh" && echo "ok    both skills ship the same script" || { echo "FAIL  audit.sh copies differ"; fail=1; }
for skill in claude-code-best-practices claude-code-best-practices-en; do
  if diff -rq -x .DS_Store "$root/templates" "$root/skill/$skill/assets" >/dev/null; then echo "ok    $skill ships the current templates"
  else echo "FAIL  $skill has old templates; run scripts/sync-skills.sh"; fail=1; fi
done
exit "$fail"
