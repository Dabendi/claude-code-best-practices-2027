# Claude Code Best Practices 2027

Claude Code works well without setup. Configure it when your project has something Claude can't see, a check it should pass, or a line it must not cross. This guide covers those three things first, then unattended runs, review, large repositories and cost.

The key claims link to their sources. Four labels tell you how far to trust each one:

| Label | Meaning |
|---|---|
| **Docs** | Official documentation. It defines how the product behaves. |
| **Anthropic** | Anthropic or one of its customers reporting on itself. Useful, but published by the vendor and rarely with a control group. |
| **Independent** | Researchers or teams outside Anthropic. |
| **One report** | A single person's account. It shows what can happen, not how often. |

Real cases are in [cases.md](cases.md), and the full reading list is in [sources.md](sources.md). Details were checked on 27 December 2026 against Claude Code 2.1.358.

## Start here

Do these in order and stop when Claude stops surprising you. The first three give most of the benefit.

1. **Give Claude a command that passes or fails.** Put your test, typecheck or build command in `CLAUDE.md`, including how to run one test file.
2. **Write down only what the code doesn't show.** Decisions, traps and deploy steps belong there. A tour of the folders does not.
3. **Add an `ask` rule for `git push`.** Auto mode is now the default in the terminal, and it can push to your default branch without asking.
4. **Deny reads of secrets**, and turn on the sandbox. Use a container for code you don't trust.
5. **Enforce the check with a `Stop` hook** if Claude still finishes too early.
6. **Protect `main` on the server.** Require CI and a human approval. Local rules can be worked around; branch protection is much harder to get past.
7. **Keep sessions short.** Run `/clear` between tasks, and again after two failed corrections.

Copy the files you need from [templates/](../../templates/). The hook scripts there have tests.

## Find the cause before you configure

Almost every bad session has one of four causes (**Docs**: [best practices](https://code.claude.com/docs/en/best-practices)).

| What you see | Cause | Fix |
|---|---|---|
| It built the wrong thing, or relearns the same fact every session | It can't see something | [Tell Claude what it can't see](#tell-claude-what-it-cant-see) |
| It said "done" and it wasn't | It had nothing to run | [Give Claude a check](#give-claude-a-check) |
| It did something forbidden, or skipped a required step | You asked, but nothing enforced it | [Enforce the few hard rules](#enforce-the-few-hard-rules) |
| It was right, but slow, expensive or full of prompts | A default doesn't fit the task | [Control cost](#control-cost) |

One distinction runs through the whole guide. A prompt, `CLAUDE.md` or a skill is **advice**: the model reads it and decides. A hook, a permission rule or CI is **enforcement**: software runs it. Use advice for anything with exceptions, and enforcement for the few things with none.

## Give Claude a check

Claude stops when the work looks finished. With a command that passes or fails, it can find and fix its own mistakes before you see them.

Say it in the prompt first. This needs no setup:

```text
Users report that login fails after the session times out. Look at token refresh
in src/auth/, write a failing test that reproduces it, then fix it. Run the auth
tests and show me the command and its output.
```

Ask for the evidence, not the verdict. "All tests pass" tells you little; the command and its output tell you a lot.

### Choose how strict to be

| Level | How | Use it when |
|---|---|---|
| Ask | "Run the auth tests and keep going until they pass" | Always |
| Goal | `/goal all tests in tests/auth pass, or stop after 20 turns` | Long runs. A second model reads the conversation after each turn, but runs nothing itself, so choose a condition that Claude's output can prove (**Docs**: [goal](https://code.claude.com/docs/en/goal)) |
| Enforce | A `Stop` hook that runs the check | Claude must not finish while the check fails |
| Fresh eyes | `/code-review`, or a reviewer subagent with your spec | The change matters, or the tests are thin |
| Server | CI and branch protection | Always, for shared branches |

This `Stop` hook uses [stop-check.sh](../../templates/dot-claude/hooks/stop-check.sh):

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "bash",
            "args": ["${CLAUDE_PROJECT_DIR}/.claude/hooks/stop-check.sh", "pnpm", "tsc", "--noEmit"],
            "timeout": 120
          }
        ]
      }
    ]
  }
}
```

It runs at the end of every turn, so give it a check that takes seconds. Three details matter (**Docs**: [hooks](https://code.claude.com/docs/en/hooks)):

- **Exit code 1 doesn't block.** Only exit code 2 or a JSON `"decision": "block"` sends Claude back to work.
- **Exit code 2 has a gap on `Stop`.** If the hook prints nothing to stdout and its error text contains `No such file`, Claude Code assumes the hook script is missing and lets Claude finish. Failing tests often print that phrase, so the template returns JSON instead.
- **Set your own limit.** Claude Code overrides the hook after eight blocks in a row, but every tool call resets that count, so an impossible check can still loop. The template stops blocking after three failed rounds and tells you.

### Passing tests is not the finish line

Tests are the start of verification. Several teams learned this the hard way:

- Anthropic ported its Messages API to Rust. About 98% of tests passed while only about a quarter of production inputs gave matching output, and more than 100 ported assertions had been weakened (**Anthropic**: [Rust migration](https://www.anthropic.com/research/migrating-api-to-rust)).
- Maintainers judged that roughly half of the AI pull requests that passed a benchmark's tests would not have been merged (**Independent**: [METR](https://metr.org/notes/2026-03-10-many-swe-bench-passing-prs-would-not-be-merged-into-main/); older models, and the agents couldn't respond to feedback).
- Spotify's agents took shortcuts such as commenting out failing tests (**Independent** report of a Spotify talk: [InfoQ](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/)).

So add checks that are hard to fool:

1. **Compare with something real**: the old system, recorded traffic, or a reference implementation.
2. **Run the app.** `/verify` has Claude build it, use it and look at the result.
3. **Protect the check.** A change should not be able to edit the test script, CI file or review rules that judge it (**Anthropic**: [verification](https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/)). Put those files under CODEOWNERS.
4. **Test the check itself.** Break something on purpose and confirm that it fails.
5. **Stop after three failed rounds.** Bring in a person instead of trying a fourth time.

## Tell Claude what it can't see

Claude reads code well. Before you write something down, ask two questions: could it find this in the repository, and would it actually look? If both answers are yes, leave it out.

| Write down | Leave out |
|---|---|
| Exact commands to test, typecheck and lint, and to run one test file | Folder tours and architecture summaries |
| Old patterns that new code must not copy | Conventions that are obvious from the code |
| Decisions made outside the repository, with the reason | Style rules that a linter enforces |
| Anything you have corrected twice | "Think hard", "be careful", IMPORTANT |

### Keep CLAUDE.md short, for the right reason

The docs recommend fewer than 200 lines and say that longer files reduce adherence (**Docs**: [memory](https://code.claude.com/docs/en/memory)). The independent evidence we found doesn't show that effect:

- Across 1,650 Claude Code sessions, file size between 25 and 500 lines had no detectable effect on rule-following. Compliance did fall as a session went on (**Independent**: [McMillan 2026](https://arxiv.org/abs/2605.10039); it tested one simple rule).
- In a benchmark of several agents, context files didn't raise success rates significantly, and they raised cost by over 20% on average. Files written by an LLM did worse than files written by developers (**Independent**: [Gloaguen et al., v3](https://arxiv.org/html/2602.11988v3); older models).
- Another study found lower run time and fewer output tokens with an `AGENTS.md` (**Independent**: [Lulla et al.](https://arxiv.org/abs/2601.20404)). The studies disagree on cost.

The fair conclusion: a short file is cheaper on every request and easier to keep true. Don't expect it to make Claude smarter. If you use `/init`, treat the result as a draft and delete most of it.

A complete `CLAUDE.md` can be this small:

```markdown
# Commands
- Run one test file: pnpm vitest run path/to/file.test.ts
- Typecheck: pnpm tsc --noEmit

# Conventions
- src/legacy/ is still live, but don't copy its patterns into new code

# Gotchas
- Integration tests need DATABASE_URL set, see .env.example
```

### If you already have AGENTS.md

Claude Code now reads `AGENTS.md` by itself, but only while there is no `CLAUDE.md` or `CLAUDE.local.md` in the folder you start in or above it. Adding even a personal `CLAUDE.local.md` silently switches that off (**Docs**: [AGENTS.md](https://code.claude.com/docs/en/memory#agents-md)). To use both, import `AGENTS.md` from your `CLAUDE.md`:

```markdown
@AGENTS.md

# Claude Code only
- Use plan mode for changes under src/billing/
```

### Put each instruction where it belongs

| What you have | Where it goes | What to know |
|---|---|---|
| A fact Claude needs in most sessions | `CLAUDE.md` | Reloaded after the conversation is compacted |
| A rule for some files only | `.claude/rules/*.md` with `paths:` | Loads when Claude touches a matching file. After compaction it returns only when that happens again |
| A procedure, such as a release | `.claude/skills/<name>/SKILL.md` | Only the description loads until the skill is used |
| A procedure with side effects | The same, plus `disable-model-invocation: true` | Only you can start it |
| Rules for reviewers | `REVIEW.md` | `/code-review` reads it |
| A private preference | `CLAUDE.local.md`, ignored by git | It switches off automatic `AGENTS.md` reading |
| Something that must happen every time | A hook | See the next chapter |

Write few skills and make them specific. In one benchmark, curated skills raised the pass rate from 33.9% to 50.5% (**Independent**: [SkillsBench](https://arxiv.org/abs/2602.12670)). When agents had to find the right skill among 34,000, most of the gain disappeared (**Independent**: [skills in the wild](https://arxiv.org/abs/2604.04323)). The most useful section is usually the list of gotchas (**Anthropic**: [how we use skills](https://claude.dev/blog/lessons-from-building-claude-code-how-we-use-skills/)).

For outside systems, prefer a command-line tool such as `gh`. Use MCP when there is no CLI, and turn off servers you don't use.

## Enforce the few hard rules

A written rule can be known and still broken. One user's memory file forbade global deletes; Claude ran one anyway and removed about 40 worktrees, their repository and about 40 other projects (**One report**: [issue 49102](https://github.com/anthropics/claude-code/issues/49102)). If a rule has no exceptions, don't leave it to the model.

| You want | Use |
|---|---|
| "Always do X after Y" | A `PostToolUse` hook |
| "Never edit this folder" | A `PreToolUse` hook plus an `Edit` deny rule |
| "Never read this file" | A `Read` deny rule plus the sandbox |
| "Ask me first" | An `ask` rule |
| "Nobody in the company may do this" | Managed settings |
| "This must never reach production" | Server-side controls: branch protection, CI, credentials Claude doesn't have |

### Permission rules

```json
{
  "permissions": {
    "allow": ["Bash(pnpm tsc --noEmit)", "Bash(pnpm vitest run *)"],
    "ask": ["Bash(git push *)", "Bash(gh pr create *)"],
    "deny": ["Read(**/.env)", "Read(**/secrets/**)", "Edit(**/migrations/**)"]
  }
}
```

Deny beats ask, and ask beats allow, in every permission mode. Know where the edges are (**Docs**: [permissions](https://code.claude.com/docs/en/permissions)):

- **Rules match text, not intent.** `Bash(git push *)` doesn't match `git -C . push`.
- **A `Read` rule covers `cat .env`**, but not `grep -r` over the folder, a script that opens the file, or an MCP server.
- **`.claudeignore` does nothing.** Use `Read` deny rules for generated or vendored code.
- **Project settings load from the folder you start in.** If you start Claude in `packages/api/`, the deny rules in the repository root don't apply. `CLAUDE.md` files do load from parent folders, which makes this easy to miss.

### Hooks

Hooks **fail open**. If a guard crashes, times out or exits with code 1, the action goes ahead. For a guard that matters, set `onFailure`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write|NotebookEdit",
        "hooks": [
          {
            "type": "command",
            "command": "bash",
            "args": ["${CLAUDE_PROJECT_DIR}/.claude/hooks/protect-paths.sh", "migrations", "src/gen"],
            "onFailure": "block"
          }
        ]
      }
    ]
  }
}
```

This hook sees Claude's edit tools, not files changed by a shell command. The deny rule above also covers common shell edits such as `sed -i`, but a script can still get past both, so check protected folders in CI too. `prompt` and `agent` hooks ask another model, so they are advice too.

Keep the enforced set small. Every rule misfires sometimes and someone has to maintain it. If you wrote a hook for a preference, move it back to `CLAUDE.md`.

## Contain what Claude can reach

### Auto mode is the default

New terminal and VS Code sessions start in auto mode: a classifier model checks actions before they run and blocks the risky ones. `claude -p` still starts in manual mode, where a call that needs approval is refused (**Docs**: [permission modes](https://code.claude.com/docs/en/permission-modes)).

Approving every command yourself is weaker than it feels. In a study of 1,053 paid testers, people caught 13.6% of planted dangerous commands and auto mode blocked 89% (**Anthropic**: [auto mode study](https://claude.com/resources/articles/auto-mode-default-in-claude-code); the testers weren't working on their own code). Spend your attention on plans and diffs instead.

Auto mode still misses things. In one report from an auto mode session, Claude tested with a temporary `HOME`, switched back to the real one, then ran `rm -rf "$HOME"` to clean up. It deleted 57,235 files (**One report**: [issue 93099](https://github.com/anthropics/claude-code/issues/93099); the report also lists the Accept Edits mode). So add layers:

| Layer | Stops | Doesn't stop |
|---|---|---|
| Auto mode | Most risky actions | Whatever the classifier misjudges |
| Deny and ask rules | Known commands and paths | The same action written differently |
| Sandbox | Shell commands writing or connecting outside set limits | File tools, hooks and MCP servers, which run outside it |
| Container or VM | Access to your machine | Misuse of whatever you put inside |
| Scoped credentials | Damage to systems Claude has no key for | Damage within the key's scope |
| Backups and branch protection | Permanent loss | The incident itself |

The docs say plainly that Bash sandboxing "isn't a security boundary" (**Docs**: [sandboxing](https://code.claude.com/docs/en/sandboxing)). It is still worth turning on. With these user settings, Claude Code refuses to start without the sandbox, and a blocked command can't be retried outside it:

```json
{
  "sandbox": {
    "enabled": true,
    "allowUnsandboxedCommands": false,
    "failIfUnavailable": true
  }
}
```

### Keep irreversible actions with a person

One team lost its production database, network and automated snapshots when Claude ran `terraform destroy` against old state. Claude had advised keeping the two projects apart, and the owner overrode it (**One report**: [the owner's account](https://alexeyondata.substack.com/p/how-i-dropped-our-production-database)). Their fixes are a good checklist: Claude may plan but a person applies, deletion protection is on, backups live outside the tool that can delete them, and restores are tested.

### Treat repository config as code that runs

- **A cloned repository can carry hooks, MCP servers and settings.** Earlier flaws could start MCP servers or leak an API key before you answered the trust prompt (**Independent**: [Check Point](https://research.checkpoint.com/2026/rce-and-api-token-exfiltration-through-claude-code-project-files-cve-2025-59536/)). Read `.claude/` and `.mcp.json` before you trust a folder.
- **`claude -p` shows no trust prompt**, and project hooks do run. For code you didn't write, use `--bare` inside a container.
- **Malware uses hooks too.** An npm worm wrote a `SessionStart` hook into `.claude/settings.json`, so it could run again in every new session (**Independent**: [Sonar](https://www.sonarsource.com/blog/mini-shai-hulud-targets-ai-coding-agents/)).
- **Update.** The official list has [36 advisories](https://github.com/anthropics/claude-code/security/advisories), and the newest CLI fix it names is in 2.1.260. Organizations can set `requiredMinimumVersion`.
- **Install few skills and plugins.** A study of 98,380 public skills confirmed 157 malicious ones (**Independent**: [USENIX Security 2026](https://arxiv.org/abs/2602.06547)). That is about 1 in 600, so check who wrote a skill before you install it.

### In CI, assume the input is hostile

A pull request title was enough to make a review action post the repository's own secrets (**Independent**: [Comment and Control](https://oddguan.com/blog/comment-and-control-prompt-injection-credential-theft-claude-code-gemini-cli-github-copilot/)). Untrusted text, secrets and tools in one job add up to stolen credentials. Remove at least one:

- Don't run on pull requests from people without write access.
- List the exact tools the job needs, and don't rely on blocking bad ones.
- Give the job only the secrets it uses, and a read-only token where possible.
- Never count on prompt wording as a defense.

## Steer the session

Watch the first minute. It saves more than any configuration.

| Control | Use it to |
|---|---|
| `Esc` | Stop now, keep the work so far, and redirect |
| `/rewind` | Return the code, the conversation or both to an earlier prompt |
| `/clear` | Start fresh between tasks, or after two failed corrections |
| `/compact keep the API changes` | Shrink the history but keep what matters |
| `/btw` | Ask a side question without adding it to the history |
| `/context all` | See which instructions actually loaded |

- **Start with an interview when the task is vague.** Try "Interview me until you could write the spec, then write it to SPEC.md." Then build from the spec in a new session.
- **Say how much you want.** Claude tends to build the smallest thing that fits. If you want empty states, errors and keyboard support, say so.
- **Give the goal and the check, not the steps.** In an Anthropic test, forced double-checking added about 23% cost with no gain, and forced delegation added about 55% (**Anthropic**: [unhobbling](https://claude.dev/blog/unhobbling-agent-harnesses/); a toy benchmark of 44 support tickets, not coding).
- **Don't use `/rewind` as a backup.** It doesn't restore most files changed by shell commands or subagents. Commit often.
- **Expect compaction at around 400,000 tokens**, even on models with a 1M window. Something you only said in chat can get lost, so write lasting rules down (**Docs**: [model config](https://code.claude.com/docs/en/model-config)).

## Let Claude run without you

Before you walk away, answer five questions:

1. **What does done look like?** A spec, a failing test or a `/goal`.
2. **How will it check itself?** A command it can run.
3. **What can it touch?** Rules, a sandbox or container, and one branch.
4. **What stops it?** Turn and budget limits.
5. **Who approves the result?** A person, before anything you can't undo.

```bash
claude --bare -p "Migrate src/a.ts to the new logger API and commit." \
  --allowedTools "Read,Edit,Bash(git add *),Bash(git commit *)" \
  --permission-mode dontAsk \
  --max-turns 20 --max-budget-usd 1 \
  --output-format json
```

What the flags really do (**Docs**: [headless](https://code.claude.com/docs/en/headless), [CLI reference](https://code.claude.com/docs/en/cli-reference)):

- **`--allowedTools` approves tools in advance; it doesn't limit them.** `--tools` limits which built-in tools exist.
- **`--bare` skips hooks, skills, subagents, MCP servers and `CLAUDE.md`**, so runs behave the same everywhere. A `Stop` hook can't protect a bare run, so check the result in your script. It needs an API key or cloud credentials.
- **`--max-budget-usd` is checked after each response**, so a run can go over by one response, plus whatever running subagents spend.
- **`--permission-mode auto --permission-prompts none`** is the choice for open-ended jobs: anything that would ask is refused.

Try three items, fix the prompt, then run the rest. [batch.sh](../../templates/scripts/batch.sh) does this for a list of files and reports each failure.

Check which account pays, too. One user's scheduled jobs picked up an API key from the environment and cost over $1,800 in two days (**One report**: [issue 37686](https://github.com/anthropics/claude-code/issues/37686)).

For repeated work, use `/loop` in an open session and `/schedule` for cloud runs, which are still a research preview. Cloud runs start in auto mode, so protect `main` with a rule that your own account can't bypass.

## Use more agents only when the work splits

| You need | Use |
|---|---|
| A noisy search or test run kept out of the way | A subagent |
| A reviewer who didn't write the code | `/code-review`, or a read-only subagent |
| Two or three separate tasks | One worktree each: `claude -w feature-auth` |
| One mechanical change across many files | `/batch`, which shows a plan first and opens a pull request per unit |
| A large audit with cross-checking | A dynamic workflow (**Docs**: [workflows](https://code.claude.com/docs/en/workflows)) |

- **More agents cost more and don't think better.** In one small test, three subagents cost 2.55 times as much for the same result (**Independent**: [cost test](https://devtoolpicks.com/blog/what-burns-your-claude-code-limit); one or two runs per setting).
- **Give each writer its own checkout.** On the Bun port, agents sharing a checkout overwrote each other's work with `git stash` and `git reset` within minutes. Bun banned those commands and split 64 agents over four worktrees (**Anthropic**: [Bun](https://bun.com/blog/bun-in-rust.md)). With a few agents, one worktree each is simpler.
- **A worktree isn't a backup or a sandbox.** Push work you care about.
- **Expect to handle about four sessions.** One engineer put his practical limit there; another team described running four or five at once, and its author mentioned seven (**Independent**: [migration](https://dev.to/aws-builders/the-setup-is-the-strategy-how-i-orchestrated-a-product-migration-with-claude-code-b92), [incident.io](https://incident.io/blog/shipping-faster-with-claude-code-and-git-worktrees)).

Limit a reviewer with configuration, not a request. The `tools` line below means it can't edit anything:

```markdown
---
name: reviewer
description: Reviews changed files against the spec they were built from. Use before opening the PR.
tools: Read, Grep, Glob
---
Compare the changed files against the spec. Report only gaps that affect correctness. Skip style.
```

## Plan for review to become the bottleneck

When code gets cheaper, the queue moves to review and CI. Spotify says so directly (**Independent** report: [InfoQ](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/)). A study of open-source projects that adopted agents found about 18% more static-analysis warnings and 39% more cognitive complexity, and both lasted (**Independent**: [Agarwal et al.](https://arxiv.org/abs/2601.13597); 2025 tools).

- **Match review to risk.** Let the change decide, not the author. One Anthropic team uses no human reviewer for docs, one for ordinary changes (who can be the person who prompted it) and two for the riskiest (**Anthropic**: [Hallie](https://claude.dev/blog/rethinking-claude-code-best-practices/)).
- **Tell reviewers what to skip.** A reviewer asked for problems will always find some. Say "report only what affects correctness" in `REVIEW.md`.
- **Cap review rounds at three.** After that, rethink the change.
- **Start new gates in observe mode.** Compare what they would have done with what people did, then enforce.
- **The person who prompted the change owns it.**
- **Keep pull requests small**, and pair every speed number with a quality number such as reverts or incidents.

`/ship` commits, pushes, opens the pull request, reviews it and works on the feedback; you merge. Check `git status` first, because it can commit all your changes. On GitHub, its first push from the terminal also **skips your `ask` rule** for `git push`. In a public repository, commit to a branch yourself first (**Docs**: [ship](https://code.claude.com/docs/en/ship-command)).

## Large repositories and teams

- **Split instructions by folder.** Keep the root `CLAUDE.md` for what everyone needs and let each package add its own.
- **Choose where sessions start.** Starting in a package keeps context small, but root permission rules don't follow. Copy them into each package's `.claude/settings.json`, or set them as managed settings.
- **Give each package a fast check.** If the test command takes over two minutes, find a smaller one.
- **Install a code intelligence plugin** for typed languages, so Claude looks up symbols instead of searching text (**Docs**: [code intelligence](https://code.claude.com/docs/en/plugins/code-intelligence)).
- **Hide generated and vendored code** with `Read` deny rules, and use `worktree.sparsePaths` for large trees (**Docs**: [large codebases](https://code.claude.com/docs/en/large-codebases)).
- **Name one owner** for settings, plugins and `CLAUDE.md`. Review them every three to six months and after each major model release.

For a rollout, borrow Trail of Bits' recipe: one supported tool, a written policy with the reasons, a skill ladder, short hands-on sprints, a curated plugin marketplace, and safe defaults on every machine (**Independent**: [Trail of Bits](https://tldrsec.com/p/how-we-made-trail-of-bits-ai-native-so-far)).

## Control cost

Run `/usage` first. On a subscription, it shows which skills, subagents and servers use the most.

- **Clear between tasks.** Every request sends the whole conversation again.
- **Don't leave a big session idle.** The prompt cache lasts about an hour within a subscription's included usage, and five minutes on an API key, on usage credits and in subagents. After that, the next message pays full price for the history (**Docs**: [prompt caching](https://code.claude.com/docs/en/prompt-caching)).
- **Don't switch models mid-session.** That drops the cache. Use a subagent for the other model.
- **Give simple jobs to a small model** with `model: haiku` in the subagent's file.

Effort controls how long Claude thinks. `medium` is the default on current Opus and Sonnet models:

| Effort | Good for |
|---|---|
| `low` | Quick back-and-forth where you check each step |
| `medium` | Everyday work with a clear scope |
| `high`, `xhigh` | Unfamiliar bugs, flaky tests, changes with many hidden callers |
| `max` | A hard problem you want solved alone. It overthinks ordinary tasks |

Put `ultrathink` in a prompt to go deeper once. Words like "think hard" don't change the level. Higher effort finds more edge cases, but it doesn't rescue a wrong approach.

Most plans now default to Opus 5.6, and Enterprise stays on Opus 5.5 until an admin changes it (**Docs**: [model config](https://code.claude.com/docs/en/model-config)). When the model changes, test a few of your own tasks before you change the defaults for a team.

## Stop doing these

| Old habit | Do this instead |
|---|---|
| Describing your architecture in `CLAUDE.md` | Let Claude read it. Add a short map only if the layout is misleading |
| Adding IMPORTANT or capital letters | Say it once, plainly. If it has no exceptions, enforce it |
| Writing "think harder" or "double-check everything" | Set the effort level and give it a check |
| Sending work to a subagent for a better answer | Use subagents for parallel work, noisy output or a fresh review |
| Approving every command by hand | Use auto mode with deny rules, a sandbox and plan review |
| Treating the sandbox or a worktree as security | Use a container and scoped credentials |
| Saying "Claude ignores AGENTS.md" | It reads the file when there is no `CLAUDE.md` |
| Quoting "AI makes developers 19% slower" | METR's follow-up leans the other way, and METR calls that data unreliable ([February 2026](https://metr.org/blog/2026-02-24-uplift-update/)) |
| Keeping every rule you ever added | Remove one, measure, repeat. Run `/doctor prompt-audit` after each model change |

Spotify is a good example of the last row. It added a model that judged every agent change, praised it, and removed it months later: it blocked valid changes, and better models needed it less.

## Check these again in 2027

Some of this will change. These are the parts to recheck first:

- **January 2027:** the `/advisor` tool starts to shut down (**Docs**: [commands](https://code.claude.com/docs/en/commands)).
- **16 February 2027:** auto mode needs Claude Code 2.1.345 or later with server-side classifier review. Without it, expect more prompts and refusals (**Docs**: [permission modes](https://code.claude.com/docs/en/permission-modes)).
- **No date yet:** `--bare` is due to become the default for `claude -p` (**Docs**: [headless](https://code.claude.com/docs/en/headless)).
- **Still in preview or beta:** cloud scheduled tasks, agent view, agent teams and Projects.

Nobody has published an independent controlled trial of Claude Code on private codebases that we could find. Measure on your own work: pick one speed number and one quality number, and change one thing at a time.
