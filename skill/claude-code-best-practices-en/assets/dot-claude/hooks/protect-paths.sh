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
haystack="/$(printf '%s' "$path" | tr '[:upper:]\\' '[:lower:]/')"
for dir in "$@"; do
  needle=$(printf '%s' "${dir%/}" | tr '[:upper:]' '[:lower:]')
  case "$haystack" in
    */"$needle"/*)
      echo "Blocked: $dir/ is protected. Ask a person to make this change." >&2
      exit 2
      ;;
  esac
done
exit 0
