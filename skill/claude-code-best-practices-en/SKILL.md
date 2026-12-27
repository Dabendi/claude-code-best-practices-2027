---
name: claude-code-best-practices-en
description: Audit and improve a repository's (or the user's global) Claude Code setup against the 2027 best practices. Use when the user asks to configure Claude Code for a project, write or trim CLAUDE.md or AGENTS.md, add hooks, rules, skills, subagents or permissions, reduce cost or permission prompts, set up unattended or CI runs, or mentions "Claude Code best practices", "harness review" or "config audit".
---

# Claude Code setup review

Goal: a setup that is just good enough. Claude knows what it can't see, can check its own work, and can't cross the few hard lines. Most repositories need three changes, not thirty.

## Rules

- Read before you write. Show the files and the diff, and wait for a yes. `apply` counts as a yes for project files only.
- Ask separately before you change anything outside the repository, including `~/.claude/`.
- The script masks keys it recognizes. If you still see a secret, don't repeat it; tell the user where it is.
- Never read or print the contents of `.env`, key or credential files, or the `env` values in settings. Names are enough.
- Merge into existing settings. Never replace the file or its hook arrays.
- Never invent a command. Run it first.
- If the setup is already fine, say so and stop.

## Modes

- Default: audit, report, then fix what the user approves.
- `quick`: report only.
- `apply`: report, then fix project files without asking about each one.
- `global`: review `~/.claude/` only. The script covers one repository, so read `CLAUDE.md`, `rules/`, `skills/`, `agents/` and the setting names there by hand.

## 1. Collect facts

Run the read-only script from inside the repository:

```bash
bash "${CLAUDE_SKILL_DIR}/scripts/audit.sh"
```

Then read the instruction files, `.claude/`, `.mcp.json`, the project's scripts and the CI workflows it lists. If the script can't run, collect the same facts by hand.

## 2. Judge

Use `references/checklist.md`. It has twelve checks with pass conditions, and the details that are easy to get wrong. Skip checks that don't apply, such as CI for a repository without CI.

## 3. Report

Use the user's language. Lead with one sentence: is the setup good enough, and what is the biggest risk?

| Severity | Finding | Evidence | Fix | Advice or enforced? |
|---|---|---|---|---|

- At most seven findings, most important first. All P0 findings must appear.
- Evidence is a file and line, or command output. Never "might be".
- End with the first three things to do, one line each.

## 4. Fix, in this order

1. **Check:** put the real command in the instruction file. Offer a `Stop` hook if Claude often finishes too early and the check takes seconds.
2. **Hard lines:** `ask` for pushes, `deny` for secrets and protected folders, fail-closed hooks.
3. **Instructions:** remove what Claude can read from the code. Show the list of deletions first, and keep the user's wording and facts.
4. **Placement:** move file-specific rules to `.claude/rules/`, and procedures to skills.
5. **Unattended runs:** tool list, turn and budget limits, credentials, human approval.

Start from the tested files in `assets/` and change the commands to the project's own. `assets/dot-claude/` maps to `.claude/`, and `.example` is dropped from file names. Install only what a finding needs.

If the repository has an `AGENTS.md` and no `CLAUDE.md`, edit `AGENTS.md`. Creating a `CLAUDE.md` or `CLAUDE.local.md` stops Claude from reading it, unless the new file imports it with `@AGENTS.md`.

## 5. Verify

- `jq empty` on every settings file you changed.
- Run the check you recorded.
- Test each hook by piping sample input to its script: one case it must block, one it must allow, and one it can't read.
- Break the check on purpose, confirm the `Stop` hook reports it, and undo the break.
- Show `git diff`, and confirm the user's earlier changes are untouched.

Report what you changed, the commands you ran with their results, and what you left alone on purpose. Tell the user to restart Claude Code if instruction files changed.

## Don't

- Call the sandbox, a hook or a worktree a security boundary. For untrusted code, recommend a container or VM.
- Recommend `bypassPermissions` to reduce prompts. Use auto mode or a narrow `allow` list.
- Write a hook for a preference.
- Promise that a shorter `CLAUDE.md` improves results. It lowers cost and is easier to maintain.

When behavior is in doubt, read the current page at https://code.claude.com/docs/en/ before you answer. The full guide is at https://github.com/Dabendi/claude-code-best-practices-2027.
