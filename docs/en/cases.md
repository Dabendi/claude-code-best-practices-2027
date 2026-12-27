# Real cases

What teams did, what happened, and what to copy. Numbers are the authors' own unless noted, and most compare before with after, without a control group. Labels are explained in the [guide](guide.md).

## Successes

### Ladybird: port a component, prove it byte for byte

**Independent** · open-source browser · [February 2026](https://ladybird.org/posts/adopting-rust/)

Andreas Kling ported Ladybird's JavaScript front end from C++ to Rust with Claude Code and Codex: about 25,000 lines in two weeks. He chose what to port and in which order, and steered with hundreds of small prompts. The rule was fixed from the start: both versions must give byte-for-byte identical output. More than 65,000 tests showed no regressions.

**Copy this:** choose a self-contained part with strong tests, and decide what "the same" means before you start.

### Bun: port everything, with an army of agents

**Anthropic** (Bun belongs to Anthropic) · [the author's account](https://bun.com/blog/bun-in-rust.md) · [independent report](https://www.infoq.com/news/2026/09/bun-ai-rewrite-zig-rust-4-months/)

Bun moved about 535,000 lines from Zig to Rust. Up to 64 Claudes worked at once, the merge came after 11 days, and the cost was about $165,000 at API prices. The release took about four months. The team wrote a rulebook first, tried it on three files, and fixed the process instead of the output.

It still introduced 19 known regressions, since fixed, although the test suite passed. Zig's creator called the result [unreviewed slop](https://www.theregister.com/devops/2026/07/14/zig-creator-calls-buns-claude-rust-rewrite-unreviewed-slop/5270743).

At first, agents in one checkout overwrote each other's work, so the team banned `git stash` and `git reset` and split them over four worktrees.

**Copy this:** a rulebook, a trial run, and clear rules for agents that share a checkout. **Don't assume:** that a green test suite means no regressions.

### Trail of Bits: roll out to skeptics

**Independent** · security consultancy, about 140 people · [March 2026](https://tldrsec.com/p/how-we-made-trail-of-bits-ai-native-so-far)

Only about 5% of the company was on board at the start. They chose one tool, wrote a handbook that explains the risks, ran hackathons, turned on sandboxing by default and vetted third-party skills. On suitable projects, bugs found went from about 15 to 200 a week, and a person validates each one.

**Copy this:** their [public settings](https://github.com/trailofbits/claude-code-config) are the best security example we found. Their README says hooks are guardrails, not a boundary.

### Spotify: checks first, then volume

**Anthropic customer** · [2,900 engineers](https://claude.com/customers/spotify-boris-office-hours) · [December 2025](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3) · [March 2026](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/) · [September 2026](https://engineering.atspotify.com/2026/9/ai-changed-how-spotify-builds-what-we-learned-and-fixed-about-quality-at-higher-velocity)

In Spotify's December 2025 setup, a background agent had to pass automatic checks, run from a `Stop` hook, before it could open a pull request. The checks later moved to a separate service. They rank failures: no pull request is minor, a failing one is worse, and one that passes CI but is wrong is the worst. In August 2026 they merged about 17,000 changes, up from 8,100 a year earlier. Complexity and pull request size are creeping up, and an automated dependency upgrade passed every check and still broke production. Their incident review didn't find AI-written code to be a major direct cause.

**Copy this:** make "passes but wrong" the failure you design against.

### openvpn-install: one maintainer clears the backlog

**Independent** · open source · [December 2025](https://stanislas.blog/2025/12/claude-code-opus-open-source-maintenance/)

Stanislas built end-to-end tests first, with more than 30 combinations running in Docker. Then he worked through 150 issues and 50 pull requests to zero in a few dozen hours, reviewing every change. His current `AGENTS.md` has [seven lines](https://raw.githubusercontent.com/angristan/openvpn-install/b330a02a1a3004a40698a9f3f98305e2b56dc75b/AGENTS.md).

**Copy this:** put the effort into the test matrix, not the instructions.

### Optiver: quality first, then speed

**Anthropic customer** · trading · [undated, 2026](https://claude.com/customers/optiver)

Connecting to a new exchange took one week instead of four. An early agent claimed success when it had failed, so the team checked output against captured network traffic and worked on speed only after the quality bar was met.

**Copy this:** compare with recorded reality, and never accept the agent's own verdict.

### A three-person startup: two lanes

**Independent** · China · [February 2026, in Chinese](https://cloud.tencent.com/developer/article/2633434)

Cao Jiang's team writes a spec for new business logic and architecture: requirements, design, tasks, then code, with a person reviewing each step. Bug fixes and small changes skip all that and start from an issue. The author reports no metrics.

**Copy this:** don't make small work pay for a big process.

### One engineer, one legacy migration

**Independent** · [April 2026](https://dev.to/aws-builders/the-setup-is-the-strategy-how-i-orchestrated-a-product-migration-with-claude-code-b92)

Karthik Subramanian moved four old repositories into two, with a new database and new framework versions, in about 15 working days for close to $5,000. Each ticket had a design and a plan that he approved. Shorter sessions saved the most money. The result was an internal proof of concept that stopped at the handoff to testing.

**Watch out:** an MCP tool silently cut off two large wiki pages. Check what a tool wrote, not only that it said yes.

## Failures

### Production deleted with `terraform destroy`

**One report** · [March 2026](https://alexeyondata.substack.com/p/how-i-dropped-our-production-database)

The Terraform state was on another laptop. During cleanup Claude unpacked an old copy of it and destroyed the live system, automated snapshots included. AWS recovered a snapshot a day later.

**Prevent it:** a person applies infrastructure changes, deletion protection is on, and backups are stored elsewhere.

### Home folders and worktrees deleted

**One report each** · [September 2026](https://github.com/anthropics/claude-code/issues/93099) · [April 2026](https://github.com/anthropics/claude-code/issues/49102)

In the first, Claude tested with a temporary `HOME`, switched back to the real one, then ran `rm -rf "$HOME"` to clean up. In the second, a wrong path removed about 40 worktrees, the repository behind them and about 40 other projects, although a memory file forbade such deletes.

**Prevent it:** run destructive tests in a container, never reuse `HOME` as a temporary variable, push your work, and keep backups.

### Secrets stolen through a pull request title

**Independent** · [April 2026](https://oddguan.com/blog/comment-and-control-prompt-injection-credential-theft-claude-code-gemini-cli-github-copilot/)

Researchers put instructions in a pull request title. Claude Code Security Review ran them and posted the repository's API key. Gemini CLI and GitHub Copilot's agent fell for similar text hidden in issues and comments.

**Prevent it:** keep untrusted text, secrets and tools out of the same job.

### A rewrite that passed its tests

**Anthropic** · [November 2026](https://www.anthropic.com/research/migrating-api-to-rust)

About 98% of tests passed on the Rust version of the Messages API, but only about a quarter of production inputs matched. The team then ran both versions on live traffic, grouped the differences and fixed each group. The finished version uses about 70% less CPU per request.

**Prevent it:** shadow production before you switch, and look for weakened assertions.

### An $1,800 surprise

**One report** · [March 2026](https://github.com/anthropics/claude-code/issues/37686)

Scheduled `claude -p` jobs used an API key from the environment instead of the user's subscription. Two days cost more than $1,800.

**Prevent it:** check which login a job uses, and set a budget limit.

### Three small changes that made Claude Code worse

**Anthropic** · [April 2026 postmortem](https://www.anthropic.com/research/april-23-postmortem)

A lower default effort, a caching bug and one extra line in the system prompt hit different users at different times. Together they looked like a vague drop in quality. The bug had passed reviews and tests.

**Copy this:** record the Claude Code version, model and effort with your results, and change one thing at a time.

## Repositories worth reading

These are real instruction files, linked at the version we read. None of the projects has published evidence that its file improves results.

| Repository | Lines | Why read it |
|---|---|---|
| [Ghostty](https://raw.githubusercontent.com/ghostty-org/ghostty/277bf810a6c08c4e8460c2afd7d2d00ce92bfb6d/AGENTS.md) | 40 | The best small model: exact commands and one trap that isn't obvious |
| [uv](https://raw.githubusercontent.com/astral-sh/uv/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md) | 55 | Only rules, no overview. Targets habits agents really have |
| [Transformers](https://raw.githubusercontent.com/huggingface/transformers/f49b28caecaa62d8ada68f639d06aad8b2aea7b6/AGENTS.md) | 48 | Protects reviewers' time from low-value pull requests |
| [PyTorch](https://raw.githubusercontent.com/pytorch/pytorch/40298dafa1fcb8c41e747b0f9503b154a8a681e0/CLAUDE.md) | 386 | A clear AI policy and excellent traps, but narrow rules load every time |
| [Next.js](https://raw.githubusercontent.com/vercel/next.js/cc5ee160b1c22088e4f2092b8277e603854b9e08/AGENTS.md) | 561 | Moves procedures into skills, but pays for a long folder tour on every request |

## What the cases agree on

1. **Decide how you will know it works before Claude starts.** Every strong migration above had a reference to compare with.
2. **Text advises, software enforces.** The worst losses happened where a rule existed only in words, or not at all.
3. **Keep irreversible actions with a person.**
4. **Review is the new limit.** Plan for it before you add agents.
5. **Setups expire.** Spotify removed its judge, and Anthropic says it [removed over 80%](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) of Claude Code's own system prompt for its newest models.

They disagree about scale. Ladybird used one person and hundreds of small prompts; Bun used up to 64 agents. Both worked because both had something exact to check against.
