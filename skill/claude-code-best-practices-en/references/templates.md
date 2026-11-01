# Copyable templates

Merge every JSON snippet into the matching event array in the existing `.claude/settings.json`. Never replace the file. Validate with `jq . .claude/settings.json` after writing.

## CLAUDE.md skeleton

Keep it to 50–80 lines; only facts Claude cannot read from the code.

```markdown
# Commands
- Install: pnpm install
- Run one test file: pnpm vitest run path/to/file.test.ts
- Typecheck: pnpm tsc --noEmit
- Lint: pnpm eslint .
# If the repo has no tests, use a real build / lint / smoke command. Do not invent one.

# Conventions
- Use the error helpers in src/lib/errors.ts, never throw raw strings
- src/legacy/ is still live but don't copy its patterns into new code

# Gotchas
- Integration tests need DATABASE_URL set, see .env.example
- Deploys go through CI only; never publish from a laptop
```

Do not write: architecture overviews, file layout, generic coding advice, or procedures longer than about 10 lines.

## Stop hook: the check must pass before finishing

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "pnpm tsc --noEmit 1>&2 || exit 2" }
        ]
      }
    ]
  }
}
```

- `exit 2` blocks the stop; stderr is fed back to Claude.
- After eight consecutive blocks with no tool call in between, the harness overrides the hook; adjust with `CLAUDE_CODE_STOP_HOOK_BLOCK_CAP`.
- If the check is slow, run it only when relevant files changed (`git diff --name-only`) instead of on every turn.

## PostToolUse: format after every edit

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "npx prettier --write --ignore-unknown \"$(jq -r '.tool_input.file_path')\""
          }
        ]
      }
    ]
  }
}
```

## PreToolUse: protect a directory (zero exceptions)

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "path=$(jq -r '.tool_input.file_path // empty'); case \"$path\" in *migrations/*) echo 'migrations/ is protected; ask a human to change it' >&2; exit 2;; esac"
          }
        ]
      }
    ]
  }
}
```

## Permission rules: sensitive paths and common read-only commands

```json
{
  "permissions": {
    "allow": ["Bash(pnpm tsc --noEmit)", "Bash(pnpm vitest run *)"],
    "ask": ["Bash(git push *)"],
    "deny": ["Read(./.env)", "Read(./.env.*)", "Read(./secrets/**)", "Edit(./src/gen/**)"]
  }
}
```

- Deny rules hold in auto and `bypassPermissions`.
- A Read rule catches `cat .env` but not a script that opens the file; add `/sandbox` for security-sensitive projects.
- Prefer deny rules plus ignore files for generated directories.

## Path-scoped rule

`.claude/rules/api.md`:

```markdown
---
paths:
  - "src/api/**/*.ts"
  - "**/*.handler.ts"
---
- Validate request bodies with the zod schemas in src/api/schemas/, don't hand-roll checks
- Every new endpoint needs an entry in openapi.yaml; CI fails without it
```

A rule without `paths:` is equivalent to CLAUDE.md and should be global only if it truly applies everywhere.

## Skill skeleton

`.claude/skills/release/SKILL.md`:

```markdown
---
name: release
description: Cut a new release. Bumps the version, writes the changelog entry, tags it and pushes the tag so CI can publish.
disable-model-invocation: true
---
1. Make sure you're on main with a clean tree. If not, stop and ask.
2. Run `pnpm changeset version` and commit the result.
3. Summarize the PRs merged since the last tag into CHANGELOG.md, one line each, user-facing changes only.
4. Tag `v<new version>` and push the tag. CI publishes from there, never publish from your machine.
```

- `disable-model-invocation: true` prevents Claude from cutting a release on its own; only `/release` can start it.
- The description is the only part loaded in every session; make the trigger conditions explicit.

## Reviewer subagent

`.claude/agents/reviewer.md`:

```markdown
---
name: reviewer
description: Reviews changed files against the spec they were built from. Use after implementing a feature, before opening the PR.
tools: Read, Grep, Glob
model: sonnet
---
You're reviewing code you didn't write. Compare the changed files against the spec you're given,
check that every requirement is implemented and the listed edge cases have tests,
and report only the gaps that affect correctness. Skip style.
```

- `tools` is enforced by the harness, not requested in the prompt.
- Use `model: haiku` for simple collection jobs.
- Require a short summary; twenty results otherwise refill the main context.

## Headless batch script

```bash
for file in $(cat files.txt); do
  claude --bare -p "Migrate $file to the new logger API and commit. Reply OK or FAIL." \
    --allowedTools "Read,Edit,Bash(git add *),Bash(git commit *)" \
    --permission-mode dontAsk \
    --max-turns 20
done
```

- `--bare` skips hooks/skills/plugins/MCP/CLAUDE.md so the run behaves the same everywhere, and never touches your claude.ai login.
- Try three files first, fix the prompt, then run the rest.
- Add `--max-budget-usd` when you need a budget cap.

## Parallel worktrees

```bash
claude -w feature-auth
```

`.worktreeinclude` (same syntax as `.gitignore`; small files only):

```text
.env
.env.local
config/dev-credentials.json
```

Use `worktree.symlinkDirectories` for large directories, or record the install command in CLAUDE.md so Claude can bootstrap a new checkout.

## Review report template

```markdown
## Conclusion
<one sentence: is the setup good enough; what is the biggest risk>

| Severity | Finding | Evidence | Recommendation | Deterministic? |
|---|---|---|---|---|
| P0 | ... | file:line / command output | ... | hook/permission or prompt/skill |

## Do these three first
1. ...
2. ...
3. ...

## Changes (after applying)
- Modified: ...
- Added: ...
- Not changed: ...

## Verification
$ <command>
<key output>
```
