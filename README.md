# Claude Code Best Practices (2026)

**English** | [简体中文](README.zh-CN.md)

> An AI-generated, unofficial summary of Anthropic's official Claude Code best practices (2026).
>
> Repository: <https://github.com/Dabendi/claude-code-best-practices-2026>

> **AI-generated disclosure**
>
> The documents (PDF, HTML, README) and the bundled skills in this repository were **created by AI**. They are based on Anthropic's public material but may contain errors, omissions, or outdated information. Always verify commands and behavior against the official documentation and your actual code. This project is not affiliated with, sponsored by, or endorsed by Anthropic.

A summary, decision framework, and rollout checklist based on Anthropic's official documentation and blog posts. It covers verification loops, CLAUDE.md and path-scoped rules, hooks and permissions, skills and subagents, session steering, unattended runs, large codebases, and the advice that no longer applies.

## What's inside

| Path | Description |
|---|---|
| `Claude-Code-Best-Practices-2026-en.pdf` | 18-page English edition |
| `Claude-Code-Best-Practices-2026-zh.pdf` | 16-page Chinese edition |
| `best-practices-en.html` | HTML source for the English PDF |
| `best-practices-zh.html` | HTML source for the Chinese PDF |
| `skill/claude-code-best-practices-en/` | English skill: audit and improve a repository's harness |
| `skill/claude-code-best-practices/` | Chinese version of the same skill |
| `scripts/build-pdfs.sh` | Rebuild both PDFs from the HTML sources |
| `LICENSE` | MIT, for code |
| `LICENSE-CC-BY-4.0.txt` | CC BY 4.0, for documentation content |

## Read or download

- [English PDF](Claude-Code-Best-Practices-2026-en.pdf)
- [Chinese PDF](Claude-Code-Best-Practices-2026-zh.pdf)

Or clone and open locally:

```bash
git clone https://github.com/Dabendi/claude-code-best-practices-2026.git
cd claude-code-best-practices-2026
open Claude-Code-Best-Practices-2026-en.pdf
```

## Rebuild the PDFs

Both editions are generated from their HTML files with headless Chrome.

```bash
./scripts/build-pdfs.sh
```

If Chrome is not in the default macOS location, pass it explicitly:

```bash
CHROME=/path/to/chrome ./scripts/build-pdfs.sh
```

The Chinese edition uses PingFang SC with Noto Sans CJK fallbacks; the English edition uses the system sans-serif stack.

## Install the skills

The two skills are standalone. Install the language you use — or both:

```bash
mkdir -p ~/.claude/skills
cp -R skill/claude-code-best-practices-en ~/.claude/skills/
cp -R skill/claude-code-best-practices ~/.claude/skills/   # optional Chinese edition
```

Invoke them explicitly:

```text
/claude-code-best-practices-en
/claude-code-best-practices
```

> If you install both, their trigger descriptions overlap. Invoke the one you want by its slash command, or install only one language to keep automatic matching unambiguous.

Each skill:

1. Runs a read-only audit of the repository (CLAUDE.md size, verification commands, hooks, permissions, rules, skills, generated directories).
2. Reports at most seven high-leverage findings with severity, evidence, and whether the fix is deterministic.
3. Applies changes in order — verification loop → information → guardrails → scoping → cost — after you confirm them.
4. Verifies with `jq`, the project's actual commands, and `git diff`.

Modes:

```text
/claude-code-best-practices-en quick    # report only; change nothing
/claude-code-best-practices-en apply    # apply after pre-authorization
/claude-code-best-practices-en global   # review ~/.claude configuration only
```

The same modes work for the Chinese skill.

## License

This project uses split licensing:

- **Code** — HTML/CSS structure, the build script, and the scripts/templates in `skill/`: [MIT](LICENSE)
- **Documentation content** — README, PDFs, and the prose in the HTML files: [CC BY 4.0](LICENSE-CC-BY-4.0.txt)

CC BY 4.0 covers only the original summary in this repository. It does **not** grant rights to Anthropic's original documentation, trademarks, or any third-party material. When reusing or adapting the content, keep attribution, link to the license, and indicate whether changes were made.

Suggested attribution:

> “Claude Code Best Practices (2026)” by Jonah Wade, licensed under CC BY 4.0.
> Source: https://github.com/Dabendi/claude-code-best-practices-2026

## Disclaimer

- This is an **AI-generated, unofficial summary**, not affiliated with Anthropic PBC.
- Verify commands, configuration, and behavior against the official documentation and your actual code. AI-generated content can be wrong or out of date.
- “Claude”, “Claude Code”, and related marks are trademarks of Anthropic PBC. The original documentation is copyrighted by Anthropic.
- Corrections are welcome via issues and pull requests.

## Sources

- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Steering Claude Code: when to use CLAUDE.md, skills, hooks, rules, subagents and more](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)
- [How Claude Code works in large codebases](https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start)

## Contributing

Issues and pull requests are welcome. Please:

- cite the source and access date;
- keep one type of change per pull request;
- never commit credentials, tokens, or private configuration.
