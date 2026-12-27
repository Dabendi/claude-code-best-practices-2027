# Claude Code Best Practices 2027

**English** | [简体中文](README.zh-CN.md)

A practical guide to Claude Code: what to configure, what to leave alone, and what real teams learned. It covers 14 real cases, failures included, and links its key claims to their sources.

## Read it

| | Read online | PDF |
|---|---|---|
| English | [Guide](docs/en/guide.md) · [Cases](docs/en/cases.md) · [Sources](docs/en/sources.md) | [Download](Claude-Code-Best-Practices-2027-en.pdf) |
| 简体中文 | [指南](docs/zh/guide.md) · [案例](docs/zh/cases.md) · [资料来源](docs/zh/sources.md) | [下载](Claude-Code-Best-Practices-2027-zh.pdf) |

## The short version

1. **Give Claude a command that passes or fails.** It then fixes its own mistakes.
2. **Write down only what the code doesn't show.**
3. **Ask before pushing.** Auto mode is the default now, and it can push to your default branch.
4. **Deny secrets, and contain the rest.** The sandbox helps, but only a container isolates.
5. **Enforce few rules, and make them fail closed.**
6. **Keep a person on anything you can't undo.**
7. **Plan for review.** When code gets cheap, review becomes the limit.

## Use the templates

[templates/](templates/) holds files you can copy into your project:

| File | What it does |
|---|---|
| [CLAUDE.example.md](templates/CLAUDE.example.md) | A small starting point |
| [CLAUDE.with-agents-md.md](templates/CLAUDE.with-agents-md.md) | Use this if you already have `AGENTS.md` |
| [settings.json](templates/dot-claude/settings.json) | Permission rules and three hooks |
| [protect-paths.sh](templates/dot-claude/hooks/protect-paths.sh) | Blocks edits to folders you choose |
| [stop-check.sh](templates/dot-claude/hooks/stop-check.sh) | Sends Claude back to work while a check fails |
| [reviewer.md](templates/dot-claude/agents/reviewer.md) and [REVIEW.example.md](templates/REVIEW.example.md) | A read-only reviewer and its rules |
| [api.md](templates/dot-claude/rules/api.md) | A rule that loads only for API files |
| [release](templates/dot-claude/skills/release/SKILL.md) | An example skill that tags and pushes a release. Only you can start it |
| [.worktreeinclude](templates/.worktreeinclude) | Copies your `.env` files into new worktrees |
| [batch.sh](templates/scripts/batch.sh) | Runs one headless job per file |
| [settings.sandbox.json](templates/user/settings.sandbox.json) and [settings.auto-mode.json](templates/user/settings.auto-mode.json) | Personal settings for `~/.claude/settings.json` |

Copy the files you want from `dot-claude/` into your project's `.claude/`, and drop `.example` from the file names. (They are renamed here so that Claude doesn't load them while you work on this repository.) They assume pnpm and TypeScript, so change the commands to yours. If you already have a settings file, merge into it instead of replacing it. The hooks need `bash` and `jq`.

## Let Claude review your setup

The audit skill reads your configuration, reports up to seven findings with evidence, and changes nothing until you agree. Install one language:

```bash
git clone https://github.com/Dabendi/claude-code-best-practices-2027.git
cd claude-code-best-practices-2027
mkdir -p ~/.claude/skills
cp -R skill/claude-code-best-practices-en ~/.claude/skills/
```

If you installed the 2026 version, delete its folder in `~/.claude/skills/` first, so its outdated files don't stay behind. Then, in your project:

```text
/claude-code-best-practices-en quick    # report only
/claude-code-best-practices-en          # report, then fix what you approve
/claude-code-best-practices-en global   # review ~/.claude
```

## Contribute

Corrections are welcome. Link a source for each claim, say when you read it, and update both languages.

```bash
npm install
npm test
npm run check:links
npm run build
```

`npm test` runs the hook, audit and document checks. `npm run build` makes both PDFs and needs Chrome or Edge.

## About this guide

It was written with AI from public sources and may contain mistakes, so check the official docs before you rely on a detail. It isn't affiliated with or endorsed by Anthropic. "Claude" and "Claude Code" are trademarks of Anthropic PBC.

Code is under the [MIT license](LICENSE). Text is under [CC BY 4.0](LICENSE-CC-BY-4.0.txt); credit "Claude Code Best Practices 2027" by Jonah Wade. See the [changelog](CHANGELOG.md) for what changed since the 2026 edition.
