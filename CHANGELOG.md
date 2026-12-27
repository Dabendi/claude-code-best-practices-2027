# Changelog

## 2027 edition (27 December 2026)

Renamed from `claude-code-best-practices-2026`. Checked against Claude Code 2.1.358.

### Corrected

The 2026 edition was wrong or out of date on these points:

- **The sandbox is not a security boundary.** The old skill told you to rely on it as one. Use a container or VM for real isolation.
- **The Stop hook could let failing tests through.** Exit code 2 doesn't block when the output contains `No such file` and stdout is empty. The template now returns JSON.
- **The migrations hook failed open.** It allowed the edit when it couldn't read its input.
- **`--bare` also turns off hooks and subagents**, so it can't be combined with a Stop hook.
- **`--allowedTools` approves tools; it doesn't restrict them.** `--max-budget-usd` can be overshot by one response plus running subagents.
- **Subagents nest three levels by default**, not five.
- **Rules with `paths:` don't survive compaction.** They return when a matching file is touched.
- **Ignore files don't hide code from Claude.** Use `Read` deny rules.
- **`CLAUDE.md` length.** The docs say long files reduce adherence, but independent tests didn't show it. The guide now argues for short files on cost and upkeep.
- **Default models**, and auto mode as the default start.

### Added

- Real cases, including failures, with links and limits
- Independent research, including results that contradict common advice
- Chapters on containment, CI, code review and parallel work
- Templates as real files, with tests for the hook scripts
- `AGENTS.md` support in the guide and the audit script
- A source list with dates, and a check for links and English/Chinese parity

### Changed

- The guide is now Markdown, in English and Chinese. Both PDFs are built from it.
- `audit.sh` reads comma-separated `paths:`, rules in subfolders, `ask` rules, package settings, MCP server names and headless calls. It shortens saved `allow` rules and masks common key formats.

### Removed

- The hand-written HTML editions and the 2026 PDFs. They remain in the git history.

## 2026 edition (1 November 2026)

First release: a summary of Anthropic's official guidance, with PDFs and two audit skills.
