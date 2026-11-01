# Checklist criteria

For each item: **pass criteria / how to verify / where to fix / severity**.
Report only problems you can prove. Do not list something because it “might” be an issue.

## 1. Verification command (P0)

**Pass:** at least one real, runnable pass/fail command checks the change, and a single test file can be run.

**Verify:**
- Find test / lint / typecheck / build commands in `package.json` scripts, `Makefile`, `pyproject.toml`, `go.mod`, `Cargo.toml`, or CI config.
- Run it once (or at least `--help` / a dry run) to confirm it exists.
- Check whether CLAUDE.md records it.

**Fix:** put the command under `# Commands` in CLAUDE.md. Add a Stop hook if it should be enforced. If there are no tests, choose build / typecheck / lint / a smoke script — **do not create a test suite**.

## 2. CLAUDE.md exists and is lean (P1)

**Pass:** a root CLAUDE.md exists and is ≤200 lines (target 50–80); it contains only facts Claude cannot read from the code; no architecture overview, file layout, or generic coding advice.

**Verify:**
- `wc -l` on each CLAUDE.md.
- For each section ask: could Claude discover this by reading the code? Would it actually look? If both yes, it is deletable.
- Look for “this project uses MVC”, “the directory structure is”, etc.
- Look for procedures longer than about 10 lines.

**Fix:** show the deletion list before editing; preserve the user's wording and team facts. Move personal preferences to `CLAUDE.local.md` and gitignore it.

## 3. Verification command is committed (P0)

**Pass:** the command from item 1 appears in CLAUDE.md in copy-pasteable form, including how to run a single test file.

**Fix:** add it under `# Commands`.

## 4. Completion is enforced (P1)

**Pass:** a Stop hook runs typecheck/lint/critical tests and exits 2 to block the end of the turn; or the user explicitly chose not to, with another enforced check (CI, pre-commit).

**Verify:**
- Read `hooks.Stop` in `.claude/settings.json` / `.claude/settings.local.json`.
- Confirm the command can actually fail (not always `exit 0`).
- Confirm compiler output is redirected to stderr; otherwise Claude cannot see the reason.

**Fix:** use the Stop hook template in `references/templates.md`; merge it into existing hooks. CI is a last line of defense, not a replacement for the in-session loop.

## 5. Secrets and generated files (P0)

**Pass:** `permissions.deny` covers `.env*`, `secrets/**`, key files, and generated directories (e.g. `src/gen/**`, `dist/**`).

**Verify:**
- `jq '.permissions.deny' .claude/settings.json`.
- Confirm those paths exist in the repo (`audit.sh` lists names only).
- Confirm the repo does not rely only on a CLAUDE.md line saying “do not read .env” — that is non-deterministic.

**Fix:** add deny rules; recommend `/sandbox` for security-sensitive projects. Remind the user that a Read rule does not stop a script that opens the file; the sandbox is the OS-level boundary.

## 6. “After every X, do Y” (P1)

**Pass:** formatting, linting, license headers, and similar “must happen after every edit” actions run from a PostToolUse hook, not from an imperative in CLAUDE.md.

**Verify:** search CLAUDE.md for always / every time / must; check whether hooks cover them.

**Fix:** add a `PostToolUse` command hook with matcher `Edit|Write`; delete the corresponding line from CLAUDE.md.

## 7. Local rules are scoped (P2)

**Pass:** rules that affect only some directories or file types live in `.claude/rules/*.md` with a `paths:` filter, not in the always-on CLAUDE.md.

**Verify:** read the rules frontmatter. A rule without `paths:` is equivalent to CLAUDE.md and should be global only if it truly applies everywhere.

**Fix:** add `paths:`. For cross-cutting constraints spanning several but not all directories, prefer a path-scoped rule over multiple subdirectory CLAUDE.md files.

## 8. Procedures are externalized (P2)

**Pass:** release, incident, review, and other flows longer than about 10 lines live in `.claude/skills/<name>/SKILL.md`; side-effect flows set `disable-model-invocation: true`.

**Verify:** look for numbered steps in CLAUDE.md; check `.claude/skills/`; inspect skill frontmatter.

**Fix:** move the flow into a skill and keep the trigger conditions in the description. Optionally leave a one-line pointer in CLAUDE.md.

## 9. Subagents are restricted (P2)

**Pass:** reviewer / explorer subagents get only the tools they need (usually `Read, Grep, Glob`); simple jobs set `model: haiku`; they return short summaries.

**Verify:** read `tools:` and `model:` in `.claude/agents/*.md` frontmatter.

**Fix:** restrict tools and model; turn “read-only” from a prompt request into a harness-enforced limit.

## 10. Unattended runs have caps (P1)

**Pass:** `claude -p` scripts use `--allowedTools`, `--permission-mode dontAsk`, and `--max-turns` or `--max-budget-usd`; there is a clear completion condition and a human approval point.

**Verify:** search the repo for `claude -p`, CI jobs, and `/schedule` configuration; look for bare runs.

**Fix:** add the flags; try three samples first; add human merge/approve for irreversible actions.

## Configuration hygiene

- **Merge hooks:** are existing event arrays being replaced wholesale? New hooks should append.
- **No personal config committed:** `.claude/settings.local.json` and `CLAUDE.local.md` should be in `.gitignore`.
- **No credentials:** tokens, API keys, or `.env` contents in committed config. If found, stop and tell the user; do not copy them.
- **Review cadence:** has the config gone 3–6 months without review? Does it still contain workarounds for older models (e.g. “every refactor must be split into single-file changes”)?
- **Size of the enforced set:** more than ~10 hooks + deny rules? Ask of each one: “does it have exceptions?” If yes, move it back to CLAUDE.md.

## Severity

- **P0:** without it, Claude can produce wrong results or cross a security boundary.
- **P1:** significantly increases rework, tokens, or manual intervention.
- **P2:** structurally suboptimal but currently usable.

Report at most 7 findings; all P0s must appear, and fill the rest by leverage.
