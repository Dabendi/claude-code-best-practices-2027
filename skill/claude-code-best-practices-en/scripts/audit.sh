#!/usr/bin/env bash
# Read-only audit of a repository's Claude Code setup.
# Prints facts only; makes no changes and never reads secret file contents.
set -uo pipefail

root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$root" 2>/dev/null || exit 1

say() { printf '\n== %s ==\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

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
  \( -name 'CLAUDE.md' -o -name 'CLAUDE.local.md' \) -print 2>/dev/null |
while IFS= read -r f; do
  lines=$(wc -l < "$f" 2>/dev/null | tr -d ' ')
  printf '%6s lines  %s\n' "${lines:-?}" "$f"
done

say ".claude files"
find .claude -maxdepth 4 -type f 2>/dev/null | sort || true

say "settings keys and rules"
for f in .claude/settings.json .claude/settings.local.json; do
  [ -f "$f" ] || continue
  echo "--- $f"
  if have jq && jq -e . "$f" >/dev/null 2>&1; then
    printf 'keys: '
    jq -r 'keys | join(", ")' "$f"
    hooks=$(jq -r '(.hooks // {}) | keys | join(", ")' "$f")
    [ -n "$hooks" ] && printf 'hooks: %s\n' "$hooks"
    deny=$(jq -r '(.permissions.deny // []) | join("; ")' "$f")
    [ -n "$deny" ] && printf 'deny: %s\n' "$deny"
    allow=$(jq -r '(.permissions.allow // []) | join("; ")' "$f")
    [ -n "$allow" ] && printf 'allow: %s\n' "$allow"
  else
    echo "INVALID JSON or jq missing"
  fi
done

say "hook matchers"
for f in .claude/settings.json .claude/settings.local.json; do
  [ -f "$f" ] || continue
  have jq || break
  jq -r --arg f "$f" '
    (.hooks // {}) | to_entries[] |
    .key as $event |
    (.value // [])[] |
    "\($f)  \($event)  matcher=\(.matcher // "*")  handlers=\((.hooks // []) | length)"
  ' "$f" 2>/dev/null || true
done

say "rules and paths"
if [ -d .claude/rules ]; then
  for f in .claude/rules/*.md; do
    [ -f "$f" ] || continue
    printf '%s  ' "$f"
    paths=$(awk '
      /^---[[:space:]]*$/ { n++; next }
      n==1 && /^paths:/ { p=1; next }
      n==1 && p && /^[[:space:]]*-/ { sub(/^[[:space:]]*-[[:space:]]*/, ""); gsub(/["\047]/, ""); printf "%s ", $0; next }
      n>=2 { exit }
    ' "$f")
    if [ -n "$paths" ]; then printf 'paths: %s\n' "$paths"; else echo "paths: (none - always on)"; fi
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

say "sensitive paths (names only, contents not read)"
find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' \
     -o -name 'secrets' -o -name 'secrets.*' \) -print 2>/dev/null | head -30

say "generated / noisy dirs"
for d in dist build out target coverage .next .nuxt vendor src/gen gen; do
  [ -d "$d" ] && echo "$d"
done

say "recent commits"
git log --oneline -5 2>/dev/null || true
