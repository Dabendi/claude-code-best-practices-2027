# Manual audit commands

Use these read-only commands if `scripts/audit.sh` cannot run. Never read the contents of `.env`, key files, or credential files.

## Repository and state

```bash
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root"
git rev-parse --abbrev-ref HEAD
git status --short
git log --oneline -5
```

## Claude configuration

```bash
find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name 'CLAUDE.md' -o -name 'CLAUDE.local.md' \) -print

for f in $(find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name 'CLAUDE.md' -o -name 'CLAUDE.local.md' \) -print); do
  echo "$(wc -l < "$f") lines  $f"
done

find .claude -maxdepth 4 -type f 2>/dev/null | sort
```

## Settings and hooks (keys and rules only, no env values)

```bash
for f in .claude/settings.json .claude/settings.local.json; do
  [ -f "$f" ] || continue
  echo "--- $f"
  jq -r 'keys | join(", ")' "$f" 2>/dev/null || echo "INVALID JSON"
  jq -r '(.hooks // {}) | keys | join(", ")' "$f" 2>/dev/null
  jq -r '(.permissions.deny // [])[]' "$f" 2>/dev/null
  jq -r '(.permissions.allow // [])[]' "$f" 2>/dev/null
done
```

## Project commands

```bash
jq -r '.scripts // {} | to_entries[] | "\(.key): \(.value)"' package.json 2>/dev/null
rg -n 'pytest|vitest|jest|go test|cargo test|tsc|eslint|ruff|black' \
  package.json pyproject.toml Makefile 2>/dev/null | head -30
ls Makefile pyproject.toml go.mod Cargo.toml pnpm-workspace.yaml turbo.json nx.json 2>/dev/null
find .github/workflows -maxdepth 1 -type f 2>/dev/null
```

## Paths and sensitive files (names only)

```bash
find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' \
     -o -name 'secrets' -o -name 'secrets.*' \) -print

for d in dist build out target coverage .next vendor src/gen gen; do
  [ -d "$d" ] && echo "generated: $d"
done
```

## Rule paths

```bash
for f in .claude/rules/*.md; do
  [ -f "$f" ] || continue
  echo "--- $f"
  sed -n '1,12p' "$f"
done
```

## User-level settings (keys only, to avoid leaking tokens)

```bash
jq -r 'keys | join(", ")' "$HOME/.claude/settings.json" 2>/dev/null
jq -r '(.hooks // {}) | keys | join(", ")' "$HOME/.claude/settings.json" 2>/dev/null
```

## Additional checks

- Does CLAUDE.md contain “directory structure / architecture / stack overview”? → deletable.
- Does CLAUDE.md contain a numbered flow longer than 10 lines? → move it to a skill.
- Are there “always / every time / must” sentences with no matching hook? → decide whether they have exceptions.
- Does `.claude/settings.json` commit personal absolute paths or tokens? → stop and tell the user.
- Can the hook command actually fail (not always `exit 0`)?
- Does the Stop hook redirect output to stderr?
