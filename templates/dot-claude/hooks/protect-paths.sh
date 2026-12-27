#!/usr/bin/env bash
# PreToolUse hook: block edits under the directories passed as arguments.
#   protect-paths.sh migrations src/gen
# Fails closed: unreadable input exits 2. Pair it with "onFailure": "block" so
# a missing script or a timeout blocks too, and with Edit(...) deny rules,
# because this hook never sees files changed by a shell command.
set -u

input=$(cat)
path=$(jq -er '.tool_input.file_path // .tool_input.notebook_path // ""' <<<"$input" 2>/dev/null) || {
  echo "Blocked: can't read hook input (is jq installed?)" >&2
  exit 2
}
[ -n "$path" ] || exit 0

# macOS and Windows file systems usually ignore case, so compare in lower case.
normalize() { printf '%s' "$1" | tr '[:upper:]\\' '[:lower:]/' | sed -E 's#/(\./)+#/#g; s#//+#/#g; s#^\./##'; }
haystack=$(normalize "$path")
# Look only inside the project, so a parent folder named "migrations" is fine.
root=$(normalize "${CLAUDE_PROJECT_DIR:-}")
[ -n "$root" ] && haystack=${haystack#"${root%/}/"}
haystack="/$haystack"
case "$haystack" in
  */../*) echo "Blocked: use a path without '..'" >&2; exit 2 ;;
esac
for dir in "$@"; do
  needle=$(normalize "${dir%/}")
  case "$haystack" in
    */"$needle"/*)
      echo "Blocked: $dir/ is protected. Ask a person to make this change." >&2
      exit 2
      ;;
  esac
done
exit 0
