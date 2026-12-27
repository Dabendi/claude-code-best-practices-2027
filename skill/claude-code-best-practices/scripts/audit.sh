#!/usr/bin/env bash
# Read-only audit of a repository's Claude Code setup.
# Prints facts only; makes no changes and never reads secret file contents.
set -uo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root" 2>/dev/null || exit 1

# Saved permission rules, npm scripts and CI files can hold real keys. This masks
# common formats. It can't know every one, so allow rules are also shortened below.
redact() {
  local word='([Kk][Ee][Yy]|[Tt][Oo][Kk][Ee][Nn]|[Ss][Ee][Cc][Rr][Ee][Tt]|[Pp][Aa][Ss][Ss]([Ww][Oo]?[Rr]?[Dd])?|[Cc][Rr][Ee][Dd][Ee][Nn][Tt][Ii][Aa][Ll][Ss]?)'
  local value="(\\\\?\"[^\"]*\"|'[^']*'|[^[:space:]\"']+)"
  sed -E \
    -e "s/([A-Za-z0-9_-]*$word[A-Za-z0-9_]*=)$value/\1***/g" \
    -e "s/(--[A-Za-z0-9-]*$word) +$value/\1 ***/g" \
    -e "s/(\"[A-Za-z0-9_-]*$word[A-Za-z0-9_]*\\\\?\" *: *)\\\\?\"[^\"]*\"/\1***/g" \
    -e "s/(([Aa]uthorization|[Cc]ookie|[A-Za-z]+-[A-Za-z-]*$word): *)[^\"']+/\1***/g" \
    -e "s/( -u| --user) +$value/\1 ***/g" \
    -e 's/([Bb]earer|[Bb]asic) +[^[:space:]"]+/\1 ***/g' \
    -e 's#://[^/@[:space:]]+@#://***@#g' \
    -e 's#hooks\.slack\.com/[^[:space:]"]+#hooks.slack.com/***#g' \
    -e 's/(sk-|sk_|pk_|rk_|gh[a-z]_|github_pat_|glpat-|xox[a-z]-|AKIA|AIza|eyJ)[A-Za-z0-9_.-]{6,}/***/g'
}

main() {
say() { printf '\n== %s ==\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

# Packages in a monorepo can have their own settings; root settings don't reach them.
settings_files() {
  find . -maxdepth 5 \( -name .git -o -name node_modules \) -prune -o \
    -path '*/.claude/settings*.json' -type f -print 2>/dev/null | sed 's#^\./##' | sort
}

say "repo"
printf 'root: %s\n' "$root"
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf 'branch: %s\n' "$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"
  echo "status (first 20):"
  git status --short 2>/dev/null | head -20
else
  echo "not a git repo"
fi

say "instruction files"
find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name 'CLAUDE.md' -o -name 'CLAUDE.local.md' -o -name 'AGENTS.md' -o -name 'REVIEW.md' \) -print 2>/dev/null |
while IFS= read -r f; do
  lines=$(wc -l < "$f" 2>/dev/null | tr -d ' ')
  printf '%6s lines  %s\n' "${lines:-?}" "$f"
done
# Claude reads AGENTS.md on its own only while no CLAUDE.md or CLAUDE.local.md exists.
if [ -f AGENTS.md ]; then
  shadow=""; imported=""
  for f in CLAUDE.md .claude/CLAUDE.md CLAUDE.local.md; do
    [ -f "$f" ] || continue
    shadow="$shadow $f"
    { [ -L "$f" ] || grep -qE '@[^[:space:]]*AGENTS\.md' "$f"; } && imported=yes
  done
  if [ -n "$shadow" ] && [ -z "$imported" ]; then
    echo "WARNING: AGENTS.md is not imported by$shadow, so Claude may not read it"
  fi
fi
[ -f .claudeignore ] && echo "WARNING: .claudeignore has no effect; use Read deny rules"

say ".claude files"
find .claude -maxdepth 4 -type f 2>/dev/null | sort || true

say "settings keys and rules"
settings_files | while IFS= read -r f; do
  [ -f "$f" ] || continue
  echo "--- $f"
  if have jq && jq -e . "$f" >/dev/null 2>&1; then
    printf 'keys: '
    jq -r 'keys | join(", ")' "$f"
    hooks=$(jq -r '(.hooks // {}) | keys | join(", ")' "$f")
    [ -n "$hooks" ] && printf 'hooks: %s\n' "$hooks"
    deny=$(jq -r '(.permissions.deny // []) | join("; ")' "$f")
    [ -n "$deny" ] && printf 'deny: %s\n' "$deny"
    ask=$(jq -r '(.permissions.ask // []) | join("; ")' "$f")
    [ -n "$ask" ] && printf 'ask: %s\n' "$ask"
    # Show a rule in full only if it is plain words and bare flags.
    allow=$(jq -r '(.permissions.allow // []) | map(
      if test("^[A-Za-z0-9_*]+(\\([A-Za-z0-9_./:*]{1,40}( [A-Za-z0-9_./:*]{1,40})*( --[A-Za-z-]+)*\\))?$") then .
      else (capture("^(?<tool>[^(]*)\\(?(?<word>[A-Za-z0-9_./-]{0,30})") | "\(.tool)(\(.word) ...)") end) | join("; ")' "$f")
    [ -n "$allow" ] && printf 'allow: %s\n' "$allow"
    jq -r '(.permissions.defaultMode // empty) | "defaultMode: \(.)"' "$f"
    jq -r '(.sandbox // empty) | "sandbox: enabled=\(.enabled) keys=\(keys | join(","))"' "$f"
  else
    echo "INVALID JSON or jq missing"
  fi
done

say "hook matchers"
settings_files | while IFS= read -r f; do
  [ -f "$f" ] || continue
  have jq || break
  jq -r --arg f "$f" '
    (.hooks // {}) | to_entries[] |
    .key as $event |
    (.value // [])[] |
    (.matcher // "*") as $matcher |
    (.hooks // [])[] |
    "\($f)  \($event)  matcher=\($matcher)  type=\(.type // "?")  onFailure=\(.onFailure // "unset")"
  ' "$f" 2>/dev/null || true
done

say "project MCP servers (names only)"
find . -maxdepth 5 \( -name .git -o -name node_modules \) -prune -o -name .mcp.json -type f -print 2>/dev/null |
while IFS= read -r f; do
  printf '%s: ' "$f"
  jq -r '(.mcpServers // {}) | keys | join(", ")' "$f" 2>/dev/null || echo "INVALID JSON or jq missing"
done

say "rules and paths"
# paths: may be a YAML list or one comma-separated string; rules load from subfolders too.
if [ -d .claude/rules ]; then
  find -L .claude/rules -name '*.md' -type f 2>/dev/null | sort |
  while IFS= read -r f; do
    paths=$(awk '
      /^---[[:space:]]*$/ { n++; if (n == 2) exit; next }
      n != 1 { exit }
      /^paths:/ { p = 1; sub(/^paths:[[:space:]]*/, ""); gsub(/["\047\[\]]/, ""); if ($0 != "") printf "%s ", $0; next }
      p && /^[[:space:]]*-/ { sub(/^[[:space:]]*-[[:space:]]*/, ""); gsub(/["\047]/, ""); printf "%s ", $0; next }
      /^[^[:space:]]/ { p = 0 }
    ' "$f")
    printf '%s  paths: %s\n' "$f" "${paths:-(none - always on)}"
  done
fi

say "skills"
find .claude/skills -maxdepth 3 -name SKILL.md -print 2>/dev/null | sort || true
if [ -d "$HOME/.claude/skills" ]; then
  personal=$(find "$HOME/.claude/skills" -maxdepth 2 -name SKILL.md 2>/dev/null | wc -l | tr -d ' ')
  printf 'personal skills: %s\n' "$personal"
fi

say "subagents"
find .claude/agents -maxdepth 2 -name '*.md' -print 2>/dev/null | sort || true

say "project commands"
if [ -f package.json ] && have jq; then
  jq -r '.scripts // {} | to_entries[] | "npm script  \(.key): \(.value)"' package.json 2>/dev/null || true
fi
for f in Makefile pyproject.toml go.mod Cargo.toml pnpm-workspace.yaml turbo.json nx.json lerna.json; do
  [ -f "$f" ] && echo "found: $f"
done
if have rg; then
  rg -n --no-heading -m 20 \
    'pytest|vitest|jest|go test|cargo test|mix test|rspec|tsc|eslint|ruff|black' \
    package.json pyproject.toml Makefile 2>/dev/null | head -20 || true
fi

say "ci"
find .github/workflows -maxdepth 1 -type f 2>/dev/null | sort || true

say "headless claude calls"
grep -rnoE --include='*.sh' --include='*.yml' --include='*.yaml' --include='Makefile' --include='package.json' \
  --exclude-dir=node_modules --exclude-dir=.git 'claude( [^|;&]*)? (-p|--print)( .*|$)' . 2>/dev/null |
  cut -c1-200 | head -20 || true

say "sensitive paths (names only, contents not read)"
find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' \
     -o -name 'secrets' -o -name 'secrets.*' \) ! -name '*.example' ! -name '*.sample' ! -name '*.template' -print 2>/dev/null | head -30

say "generated / noisy dirs"
for d in dist build out target coverage .next .nuxt vendor src/gen gen; do
  [ -d "$d" ] && echo "$d"
done

say "recent commits"
git log --oneline -5 2>/dev/null || true
}

main | redact
