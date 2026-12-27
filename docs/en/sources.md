# Sources

Everything the guide and cases rely on, read on 27 December 2026. The docs change weekly, so follow the link before you depend on a detail.

## How we chose

- We opened every page listed here. Nothing is cited from a search result.
- Official docs decide how the product behaves. Where a blog post and the docs disagree, the docs win.
- We left out listicles, "illustrative" case studies and numbers with no method.
- Anthropic's customer pages are marketing. We kept the ones that describe what the team actually did.

## Official documentation

| Page | Use it for |
|---|---|
| [Best practices](https://code.claude.com/docs/en/best-practices) | The official starting point |
| [Memory](https://code.claude.com/docs/en/memory) | `CLAUDE.md`, `AGENTS.md`, rules, auto memory |
| [Hooks](https://code.claude.com/docs/en/hooks) | Events, exit codes, `onFailure` |
| [Permissions](https://code.claude.com/docs/en/permissions) | Rule syntax and its limits |
| [Permission modes](https://code.claude.com/docs/en/permission-modes) | Auto mode and what it blocks |
| [Sandboxing](https://code.claude.com/docs/en/sandboxing) | What the sandbox covers |
| [Model configuration](https://code.claude.com/docs/en/model-config) | Default models, effort, compaction |
| [Prompt caching](https://code.claude.com/docs/en/prompt-caching) | What breaks the cache |
| [Goal](https://code.claude.com/docs/en/goal) | Conditions for long runs |
| [Headless](https://code.claude.com/docs/en/headless) and [CLI reference](https://code.claude.com/docs/en/cli-reference) | `claude -p`, flags, `--bare` |
| [Workflows](https://code.claude.com/docs/en/workflows) | Coordinating many agents |
| [Ship](https://code.claude.com/docs/en/ship-command) | The pull request loop |
| [Large codebases](https://code.claude.com/docs/en/large-codebases) and [code intelligence](https://code.claude.com/docs/en/plugins/code-intelligence) | Monorepos and symbol search |
| [Commands](https://code.claude.com/docs/en/commands) | Every slash command |
| [Security advisories](https://github.com/anthropics/claude-code/security/advisories) | Fixed vulnerabilities by version |

## Anthropic and its customers

Published by the vendor. Customer numbers are self-reported.

| Source | Date | Main point |
|---|---|---|
| [Rethinking best practices](https://claude.dev/blog/rethinking-claude-code-best-practices/) | Dec 2026 | Practice moved from prompt wording to setup |
| [How the team verifies](https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/) | Nov 2026 | A change must not edit its own check |
| [Unhobbling agent harnesses](https://claude.dev/blog/unhobbling-agent-harnesses/) | Dec 2026 | Old rituals cost money and add nothing |
| [Migrating the Messages API to Rust](https://www.anthropic.com/research/migrating-api-to-rust) | Nov 2026 | Passing tests, wrong output |
| [Auto mode by default](https://claude.com/resources/articles/auto-mode-default-in-claude-code) | Aug 2026 | People miss most dangerous commands |
| [Context engineering for Claude 5](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) | Jul 2026 | Newer models need fewer instructions |
| [How we use skills](https://claude.dev/blog/lessons-from-building-claude-code-how-we-use-skills/) | Jun 2026 | Gotchas and verification skills help most |
| [April postmortem](https://www.anthropic.com/research/april-23-postmortem) | Apr 2026 | Several changes close together hide the cause |
| [Bun in Rust](https://bun.com/blog/bun-in-rust.md) | 2026 | A large port with up to 64 agents |
| [Optiver](https://claude.com/customers/optiver) | Undated | Quality bar before speed |

## Independent practice

| Source | Date | Main point |
|---|---|---|
| [Trail of Bits](https://tldrsec.com/p/how-we-made-trail-of-bits-ai-native-so-far) and [its config](https://github.com/trailofbits/claude-code-config) | Mar 2026 | A security-first rollout |
| [Ladybird](https://ladybird.org/posts/adopting-rust/) | Feb 2026 | A port with byte-identical output |
| [Spotify on feedback loops](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3) | Dec 2025 | Checks before a pull request can open |
| [Spotify talk, reported by InfoQ](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/) | Mar 2026 | The judge was removed; review is the limit |
| [Spotify interview](https://claude.com/customers/spotify-boris-office-hours) | Undated | Size and setup; published by Anthropic |
| [Spotify on quality](https://engineering.atspotify.com/2026/9/ai-changed-how-spotify-builds-what-we-learned-and-fixed-about-quality-at-higher-velocity) | Sep 2026 | What higher volume broke |
| [Bun, reported by InfoQ](https://www.infoq.com/news/2026/09/bun-ai-rewrite-zig-rust-4-months/) and [the critique](https://www.theregister.com/devops/2026/07/14/zig-creator-calls-buns-claude-rust-rewrite-unreviewed-slop/5270743) | Jul–Sep 2026 | The other side of the Bun story |
| [openvpn-install](https://stanislas.blog/2025/12/claude-code-opus-open-source-maintenance/) | Dec 2025 | Tests first, then the backlog |
| [A product migration](https://dev.to/aws-builders/the-setup-is-the-strategy-how-i-orchestrated-a-product-migration-with-claude-code-b92) | Apr 2026 | Costs, plans and a truncating tool |
| [Spec coding in a startup, in Chinese](https://cloud.tencent.com/developer/article/2633434) | Feb 2026 | A heavy lane and a light lane |
| [incident.io](https://incident.io/blog/shipping-faster-with-claude-code-and-git-worktrees) | Jun 2025 | Parallel worktrees; now partly built in |

## Security and failures

| Source | Date | Main point |
|---|---|---|
| [Check Point](https://research.checkpoint.com/2026/rce-and-api-token-exfiltration-through-claude-code-project-files-cve-2025-59536/) | Feb 2026 | Cloned repositories could run code |
| [Comment and Control](https://oddguan.com/blog/comment-and-control-prompt-injection-credential-theft-claude-code-gemini-cli-github-copilot/) | Apr 2026 | A pull request title stole CI secrets |
| [Sonar on Mini Shai-Hulud](https://www.sonarsource.com/blog/mini-shai-hulud-targets-ai-coding-agents/) | May 2026 | A worm that survives in a hook |
| [Malicious skills in the wild](https://arxiv.org/abs/2602.06547) | 2026 | 157 malicious among 98,380 |
| [Production database lost](https://alexeyondata.substack.com/p/how-i-dropped-our-production-database) | Mar 2026 | `terraform destroy` on old state |
| [Issue 93099](https://github.com/anthropics/claude-code/issues/93099), [issue 49102](https://github.com/anthropics/claude-code/issues/49102), [issue 37686](https://github.com/anthropics/claude-code/issues/37686) | 2026 | Single reports: deleted files and a surprise bill |

## Research

| Source | Date | Finding | Limits |
|---|---|---|---|
| [Gloaguen et al., v3](https://arxiv.org/html/2602.11988v3) | Sep 2026 | Context files: no significant gain, over 20% more cost | Older models. Version 1 said more than version 3 supports |
| [Lulla et al.](https://arxiv.org/abs/2601.20404) | Mar 2026 | `AGENTS.md` cut run time and output tokens | 10 repositories; conflicts with the row above on cost |
| [McMillan](https://arxiv.org/abs/2605.10039) | May 2026 | File length didn't affect rule-following | One simple rule, two repositories |
| [SkillsBench](https://arxiv.org/abs/2602.12670) | Jun 2026 | Curated skills raised pass rates by 16.6 points | Benchmark tasks |
| [Skills in the wild](https://arxiv.org/abs/2604.04323) | Apr 2026 | The gain shrinks when agents must find the skill | Benchmark tasks |
| [METR on mergeability](https://metr.org/notes/2026-03-10-many-swe-bench-passing-prs-would-not-be-merged-into-main/) | Mar 2026 | About half of passing changes wouldn't be merged | 3 repositories, no iteration |
| [METR on productivity](https://metr.org/blog/2026-02-24-uplift-update/) | Feb 2026 | Leans towards a speed-up | METR calls the data unreliable |
| [Agarwal et al.](https://arxiv.org/abs/2601.13597) | Jan 2026 | More warnings and complexity after agents arrive | Open source, 2025 tools |
| [A small cost test](https://devtoolpicks.com/blog/what-burns-your-claude-code-limit) | Oct 2026 | Three subagents cost 2.55 times as much | One or two runs per setting |

## What we couldn't find

- An independent controlled trial of Claude Code from 2026
- A controlled study of hooks, plan mode or `CLAUDE.md` in large private codebases
- A measured case from a small startup
- A write-up from a large Chinese technology company with a method we could check
