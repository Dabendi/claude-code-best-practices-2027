# Claude Code best practices (2026) — condensed

Sources: Anthropic's official “Best practices for Claude Code”, “Steering Claude Code”, and “How Claude Code works in large codebases”. This is a summary, not a translation. Cite the official links when precision matters.

## The 2026 shift

Context is no longer the main bottleneck (1M windows plus automatic compaction). Configuration pays off on three things:

1. Supply information Claude cannot read from the code.
2. Give it a check that returns pass or fail.
3. Make zero-exception rules deterministic.

## Four failure modes

| Symptom | Root cause | Action |
|---|---|---|
| It built something different; rediscovers the same fact every session | Missing information | Tell it what it can't see |
| It said “done” but wasn't | No runnable check | Give it a pass/fail check |
| It did something that must never happen, or skipped a required step | Only prompts | Deterministic configuration |
| It got there but cost too much time, tokens, or prompting | Defaults don't fit | Change a default |

## The verification loop (highest leverage)

- Prompt: “Implement X; cases A→true, B→false; run the tests.”
- The check can be a test, build exit code, linter, fixture diff, or browser screenshot.
- If the repo has tests, the most valuable line in CLAUDE.md is the command that runs them.
- Escalation: prompt → `/goal` → Stop hook (`exit 2`) → `/code-review` (fresh context).
- Ask for evidence: command + output, or a screenshot. “All tests pass” tells you little.
- `/verify` builds and runs the app to catch what tests miss.

## Write only what it can't see

Two questions: could Claude discover this by reading the code? Would it actually look? If both yes, leave it out.

Write: exact test/typecheck/lint commands (including one test file), misleading legacy patterns, team decisions not in the repo, things you have corrected twice.

Don't write: architecture and file layout, inferable conventions, long procedures, workarounds for older models.

- Root CLAUDE.md ≤200 lines (target 50–80), loaded on every task.
- `/init` generates a starter; then mostly delete. `/doctor` suggests cuts; `/doctor prompt-audit` finds outdated or contradictory instructions.
- Personal preferences: `CLAUDE.local.md`, gitignored.
- Local rules: `.claude/rules/` + `paths:`, loaded only when matching files are touched.
- Procedures: `.claude/skills/<name>/SKILL.md`; only name/description load at start, body on demand.
- Side-effect skills: `disable-model-invocation: true`.
- Prefer a CLI over MCP when one exists (e.g. `gh`); disable unused MCP servers in `/mcp`.

## Deterministic vs non-deterministic

- Non-deterministic: prompt, CLAUDE.md, skill — the model reads it but may decide not to follow it.
- Deterministic: hook, deny rule, managed settings — the harness executes it every time.
- Signal: a CLAUDE.md line that keeps getting ignored despite IMPORTANT should become a hook; a hook for a preference should be deleted.

| Dimension | Non-deterministic | Deterministic |
|---|---|---|
| What to do | Prompt, CLAUDE.md, auto-matched skill | Hooks, skills only you can start |
| What it can touch | Auto-mode classifier | Deny rules, strict sandbox, managed settings |
| When done | Request for evidence, `/goal`, `/code-review` | Tests, typecheck, Stop hook, CI |
| How much it spends | Effort, model pace | `--max-turns`, `--max-budget-usd` |
| Who decides | Claude's completion summary | Branch protection, human merge |

## Seven instruction channels

| Channel | Loads | After compaction | Best for |
|---|---|---|---|
| Root CLAUDE.md | Session start, stays | Re-read | Commands, global gotchas, team norms |
| Subdirectory CLAUDE.md | When a file there is read | Lost until touched again | Local conventions |
| Rules | Unscoped at start; path-scoped on match | Re-injected | Specific constraints; cross-cutting rules |
| Skills | Name/description only; body on invocation | Invoked skills re-injected within a budget | Procedures, checklists, team knowledge |
| Subagents | Name/description/tools; body on call | Body never enters the parent; final message only | Isolated side tasks, deep search, log analysis |
| Hooks | Lifecycle events | Bypass compaction | Formatting, blocking, notifications, backups |
| Output styles / appended system prompt | Start of session; one invocation for the latter | Never compacted | Output style, domain knowledge; highest authority, use with care |

## Steering the session

- `Esc` stops and keeps completed work.
- `/rewind` (Esc twice on an empty prompt) rolls back code, conversation, or both.
- After two failed corrections, `/clear` plus a better prompt; a third correction mostly piles up failed attempts.
- `/clear <name>` names the session you leave; `/rename` + `claude --resume <name>` resumes it across days.
- `/compact <focus>` compacts with a focus; `/btw` answers a side question without polluting history.
- Checkpoints cover file-tool edits only; Bash-only changes are not restored, and checkpoints do not replace git.

## Prompts

- Say what it cannot see: file names, symptoms, what “fixed” looks like.
- Hand over material: `@file`, a screenshot, `cat error.log | claude -p "..."`.
- `think step by step` / `be thorough` are ordinary text; use `/effort` (low/medium/high/xhigh/max); `ultrathink` deepens one message.
- Don't know what you want: ask Claude to interview you and write `SPEC.md`, then start a fresh session to build from it.
- Want the fuller version instead of the minimum: say `be ambitious` and list the scope.

## Unattended runs: five questions

1. Does it know what done looks like? (goal, SPEC, failing test)
2. Can it check its own work? (tests, Stop hook, review)
3. What is it allowed to touch? (permissions, dontAsk, sandbox, worktree, one branch)
4. What stops it? (`--max-turns`, budget)
5. Where does the result go, who signs off? (PR/comment; human merge/approve)

Scripting: `--bare`, `--append-system-prompt`, `--mcp-config`, `--settings`, `--allowedTools` + `--permission-mode dontAsk`, `--output-format json`, `--max-turns` / `--max-budget-usd`. Try three samples first.

Parallel: `claude -w <name>`, `/batch` (5–30 units, each a worktree + PR), `/loop` (same session), `/schedule` (cloud timer; protect main).

## Large codebases

- Use agentic search, not RAG/vector indexes: indexes go stale and return renamed or deleted code.
- Starting context must be good, or broad searches exhaust the window.
- Layer CLAUDE.md; start in a subdirectory and Claude walks up, loading every CLAUDE.md.
- Scope test/lint per subdirectory; exclude generated code, build artifacts, and third-party code (ignore + committed deny rules).
- For unclear layouts, write a codebase map (top-level folders plus one-line descriptions; layer as needed).
- Use LSP for compiled/multi-language repos (search by symbol, not string).
- Split exploration from editing: a read-only subagent maps the subsystem and writes findings to a file.
- Review configuration every 3–6 months and after major model releases; remove workarounds for older models.
- Assign an owner/DRI; pure bottoms-up adoption fragments configuration.

## Obsolete advice

| Old advice | Why it's gone |
|---|---|
| Context is the main constraint; manage it aggressively | 1M + automatic compaction; `/clear` is still useful for focus and cost |
| Add IMPORTANT / ALL CAPS to ignored instructions | Current models follow plain wording; emphasis causes over-application |
| Use subagents to protect context | Context is rarely the problem; subagents still help with parallelism, noisy output, and independent review, but cost tokens |
| Delegate to a subagent for a better answer | It isn't smarter; an independent reviewer helps because it hasn't seen your reasoning |
| `think hard` / `be thorough` | Use `/effort`; those phrases nudge within a level, not across levels |
| “Keep going / don't be lazy” | Current models usually carry on; such lines cause over-work; use `/goal` or a Stop hook |
| Describe architecture and file layout in CLAUDE.md | Claude reads the repo itself |

## Cost

- Start with `/usage`: breakdown by skill/subagent/plugin/MCP; anything above 10% is flagged.
- `/clear` between unrelated tasks; `/compact` with a focus; watch background `/loop`, goals, and subagents.
- Cache: about 1 hour on a subscription; about 5 minutes on an API key/cloud provider; subagents default to 5 minutes.
- A session past ~200K tokens that sits idle is compacted near cache expiry; a fresh session may be cheaper.
- Default Opus 5.5 + medium; use high/xhigh for hard boundaries, low for quick back-and-forth, max for unattended hard problems.
- Subagent savings: `model: haiku`, short summaries, read-only tool restrictions.

## Official links

- https://code.claude.com/docs/en/best-practices
- https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more
- https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start
- https://code.claude.com/docs/en/memory
- https://code.claude.com/docs/en/skills
- https://code.claude.com/docs/en/hooks-guide
- https://code.claude.com/docs/en/sub-agents
- https://code.claude.com/docs/en/permission-modes
- https://code.claude.com/docs/en/sandboxing
- https://code.claude.com/docs/en/headless
- https://code.claude.com/docs/en/costs
