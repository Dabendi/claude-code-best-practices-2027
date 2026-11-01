---
name: claude-code-best-practices-en
description: Audit and improve a repository's (or the user's global) Claude Code setup against Anthropic's 2026 best practices. Use when the user asks to configure Claude Code for a project, write or trim CLAUDE.md, add hooks/rules/skills/subagents/permissions, reduce token cost or permission prompts, configure unattended/headless runs, or mentions "Claude Code best practices", "harness review", or "config audit".
---

# Claude Code Harness Review

Goal: make a repository's configuration **just good enough** — Claude knows what it cannot discover, can verify its own work, and cannot cross hard boundaries. Do not configure the entire official guide.

## Hard constraints

- Read before writing. Show the files you will touch and the diff first; ask before modifying `~/.claude/`, managed settings, or anything outside the repository.
- Never read, print, copy, or commit credentials. Leave existing tokens in settings untouched.
- Do not initialize git in `$HOME` or a parent of the repository.
- Keep the enforced set small: roughly 10 rules at most. Prefer editing existing files over creating new ones.
- If the repository has no tests, propose the smallest real check (build / typecheck / lint / smoke); do not invent a test suite.
- Do not add IMPORTANT / ALL CAPS, architecture descriptions, or long procedures to CLAUDE.md.
- If the audit finds everything is already in order, say so and stop. Do not manufacture changes.

## Step 0: Scope and mode

- Default: only the current git repository. Inspect `~/.claude/` only when the user asks.
- Record `git status --short` to distinguish the user's pre-existing changes from yours.
- Modes:
  - Default: audit → report → confirm each item → apply.
  - `quick` / “just check”: stop after the Step 3 report; change nothing.
  - `apply` / “go ahead”: after the plan is shown, apply continuously if the user has pre-authorized it; still show a diff per file.
  - `global`: review only `~/.claude/CLAUDE.md`, personal skills, and the **keys** in settings; do not read env values and do not modify `~/.claude/settings.json` automatically.
- State the scope in one sentence, then start collecting facts.

## Step 1: Collect facts (do not guess)

Run the bundled read-only script:

```bash
bash "$HOME/.claude/skills/claude-code-best-practices-en/scripts/audit.sh"
```

If that path does not exist, follow `references/audit-commands.md` manually. Also read (read-only):

- Root `CLAUDE.md`, `.claude/settings.json`, `.claude/settings.local.json`
- `.claude/rules/`, `.claude/skills/`, `.claude/agents/`
- `package.json` scripts / `Makefile` / `pyproject.toml` / `go.mod` / `Cargo.toml`
- `.github/workflows/` or other CI configuration

**Do not read the contents of `.env`, key files, or credential files**; record only their paths. Do not run any write operation the script does not perform.

## Step 2: Score by leverage

Full criteria are in `references/checklist.md`. Check at least these 10 items:

| # | Check | Pass criteria | Severity if missing |
|---|---|---|---|
| 1 | Verification command | A real pass/fail command exists and can run a single test | P0 |
| 2 | CLAUDE.md exists and is lean | Exists, ≤200 lines (target 50–80), facts only | P1 |
| 3 | Command is committed | The command from item 1 is in CLAUDE.md | P0 |
| 4 | Completion is enforced | A Stop hook runs typecheck/lint/tests, or there is a clear reason not to | P1 |
| 5 | Secrets and generated files | Deny rules cover `.env*`, `secrets/**`, generated directories | P0 |
| 6 | “After every X, do Y” | Implemented as a hook, not as an imperative in CLAUDE.md | P1 |
| 7 | Local rules are scoped | Rules for some files use `.claude/rules/` + `paths:` | P2 |
| 8 | Procedures are externalized | Flows over ~10 lines live in a skill, not CLAUDE.md | P2 |
| 9 | Subagents are restricted | Reviewer/explorer subagents limit `tools:`; simple jobs use haiku | P2 |
| 10 | Unattended runs have caps | Headless runs use `--allowedTools`, `dontAsk`, `--max-turns`, or a budget | P1 |

Configuration hygiene (mention it in the conclusion, not in the seven findings): hooks are merged rather than replaced, personal paths are not committed, and the config has been reviewed in the last 3–6 months.

## Step 3: Report

Use the user's language. Lead with the conclusion. Table columns:

`Severity | Finding | Evidence (file:line or command output) | Recommended change | Deterministic?`

Rules:

- **At most 7 findings**, ordered by leverage. Do not dump every small issue.
- Evidence must be something you actually read, never “might be”.
- Fill “Deterministic?” with `hook/permission` or `prompt/skill` so the user knows whether it can be enforced.
- After the table, give **“Do these three first”**, one line each, with the expected benefit.
- If item 1 (verification command) is missing, it is always the first finding.

## Step 4: Apply in order

Do one step at a time and show the diff first. Write directly only when the user has pre-authorized it.

1. **Verification loop**: put the real runnable command into CLAUDE.md; add a Stop hook if the user agrees. Never invent a command; run it first to confirm it exists.
2. **Sensitive boundaries**: add `.env*`, `secrets/**`, and generated directories to `permissions.deny` in `.claude/settings.json`; recommend `/sandbox` for security-sensitive projects.
3. **Trim CLAUDE.md**: preserve the user's wording; delete only what Claude can infer from the code. Target 50–80 lines, hard limit 200. Show the deletion list first.
4. **Deterministic guardrails**: turn “format after every edit”, “never edit migrations”, and similar zero-exception rules into PostToolUse / PreToolUse hooks, and delete the corresponding sentences from CLAUDE.md.
5. **Scoping**: move rules that affect only part of the tree into `.claude/rules/` with `paths:`.
6. **Procedures and side tasks**: put long flows into `.claude/skills/<name>/SKILL.md`; create a reviewer in `.claude/agents/reviewer.md` with `tools: Read, Grep, Glob`.
7. **Cost and automation**: change the model/effort only when it is actually wasteful; add `--allowedTools`, `--permission-mode dontAsk`, and `--max-turns` to headless scripts.

Implementation rules:

- **Merge JSON, never replace it.** Read the existing `.claude/settings.json` (including hooks injected by tools such as Otty) first, then append to the right event array. Validate with `jq .` after writing.
- Do not overwrite an existing `CLAUDE.md`; edit it and preserve the user's team facts.
- Do not automatically write `~/.claude/settings.json` or managed settings.
- When creating a skill, use the skeleton in `references/templates.md`; add `disable-model-invocation: true` if the flow has side effects.
- Do not use `bypassPermissions` as a way to reduce prompts; prefer allow lists or auto mode.

## Step 5: Verify and report

Run each of these and include the command and key output in the final reply:

```bash
jq . .claude/settings.json
```

- Run the check recorded in CLAUDE.md to confirm it exists and works.
- Verify the Stop hook by introducing a type error or failing test; confirm the turn is blocked (do not commit the temporary change).
- Verify the deny rule: confirm the `.env` path matches. Remind the user that a Read rule cannot stop a script that opens the file; use the sandbox for security boundaries.
- Show `git diff` and confirm you did not touch the user's pre-existing changes.
- Report: files changed, verification results, **what you deliberately did not change**, and up to three next steps.

## Decision table

| The user wants | Put it in |
|---|---|
| Facts: commands, gotchas, team decisions | Root `CLAUDE.md` (≤200 lines) |
| Conventions for one directory | `.claude/rules/*.md` + `paths:` |
| A reusable procedure | `.claude/skills/<name>/SKILL.md` |
| An isolated search/review/side task | `.claude/agents/<name>.md`, with restricted tools/model |
| A zero-exception guardrail | hook / `permissions.deny` / managed settings |
| An organization-wide security policy | managed settings (not project files) |

## Anti-patterns

- Describing architecture, file layout, or test-framework usage in CLAUDE.md — Claude reads the code itself.
- Using IMPORTANT, ALL CAPS, or “think harder” to fix compliance — make a zero-exception rule a hook; otherwise let the model judge.
- Writing a hook for a preference, or hard-coding “almost always” rules. The test is **whether the rule has exceptions**.
- Adding a dozen deny rules or hooks at once; each will misfire occasionally and needs maintenance.
- Using `bypassPermissions` in a shared repository.
- Building MCP or plugins before CLAUDE.md and a verification command exist.
- Committing personal paths, tokens, or `.env` contents.

## Reference files

- `references/checklist.md` — pass criteria, verification method, and fix channel for each check
- `references/templates.md` — copyable CLAUDE.md, hooks, deny rules, rules, skill, subagent, and headless templates
- `references/cheatsheet.md` — condensed official guidance, including the seven channels and obsolete advice
- `references/audit-commands.md` — manual commands when the script cannot run
- `scripts/audit.sh` — read-only fact collection

Read `references/cheatsheet.md` only when the user asks “why” or needs official detail; do not load the whole reference at the start.

## Output style

Concise; conclusion first; tables where useful; do not restate the entire best-practices document. The final reply must include: **files changed, verification commands and results, and what was not changed**.
