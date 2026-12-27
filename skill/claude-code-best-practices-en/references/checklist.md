# Checklist

Report only what you can prove. **P0**: wrong results or real damage are likely. **P1**: regular rework or cost. **P2**: works, but could be better.

| # | Check | Passes when | Severity |
|---|---|---|---|
| 1 | A check exists | One command returns pass or fail, and it runs | P0 |
| 2 | The check is written down | The instruction file has the exact command, including how to run one test | P0 |
| 3 | Secrets are covered | `Read` deny rules match every secret file found, at any depth | P0 |
| 4 | Pushing asks first | `ask` rules for `git push`, and the shared branch is protected on the server | P1 |
| 5 | Guards fail closed | Blocking hooks exit 2 on unreadable input and set `onFailure: "block"` | P1 |
| 6 | Instructions load | `AGENTS.md` isn't hidden by a `CLAUDE.md`, and imports resolve | P1 |
| 7 | Instructions earn their place | No folder tours, linter rules or outdated workarounds; under 200 lines | P1 |
| 8 | Hard rules are enforced | "Never" and "always" lines without exceptions have a hook or rule behind them | P1 |
| 9 | Headless runs are limited | Tool list, `--max-turns` or `--max-budget-usd`, known credentials, human approval | P1 |
| 10 | CI is safe from its input | No job combines untrusted text, secrets and open tools | P0 |
| 11 | Third-party config is trusted | Project MCP servers, plugins and hooks are known and needed | P1 |
| 12 | Rules are in the right place | File-specific rules have `paths:`; procedures are skills; reviewers have limited `tools` | P2 |

## Details that are easy to get wrong

**Checks and the Stop hook (1, 2)**
- No tests? Use a build, typecheck, lint or smoke command. Don't write a test suite unasked.
- On `Stop`, exit code 1 doesn't block. Exit code 2 doesn't block either if stdout is empty and stderr contains `No such file`. Return `{"decision":"block","reason":"..."}`, as `assets/dot-claude/hooks/stop-check.sh` does.
- The hook runs after every turn, so a slow check belongs in CI.

**Permissions (3, 4)**
- `Read(**/.env)` matches at any depth below the start folder. `Read(./.env)` is documented as the current folder only.
- `Read` rules don't stop `grep -r` on the folder, scripts or MCP servers. `Write(path)` rules never match; use `Edit(path)`.
- `.claudeignore` has no effect.
- Rules in the root `.claude/settings.json` don't apply to a session started in a subfolder.
- Auto mode is the default in the terminal and can push to the default branch without asking.
- You can't see branch protection from the repository. Ask, don't guess.

**Hooks (5, 8)**
- A crash, a timeout or exit code 1 lets the action through unless `onFailure` is `"block"`. `onFailure` has no effect on `Stop`.
- `Edit|Write` hooks miss files changed by shell commands. Add an `Edit` deny rule.
- `prompt` and `agent` hooks ask a model, so they are advice.
- More than about ten enforced rules? Ask of each one whether it has exceptions.

**Instructions (6, 7, 12)**
- Rules with `paths:` and nested `CLAUDE.md` files don't survive compaction. They return when a matching file is touched.
- A rule without `paths:` loads in every session.
- `CLAUDE.local.md` and `.claude/settings.local.json` belong in `.gitignore`.

**Unattended runs and CI (9, 10)**
- `--allowedTools` approves tools; `--tools` limits them.
- `--bare` skips hooks, so a `Stop` hook doesn't protect a bare run.
- `claude -p` shows no trust prompt, but project hooks and `.mcp.json` servers still run.
- An `ANTHROPIC_API_KEY` in the environment can bill a different account than the user expects.
- In CI, look for triggers that outsiders control: pull request titles, issue text, comments, bot accounts.

**Third-party config (11)**
- `enableAllProjectMcpServers: true` approves every server a repository adds. It is a poor default outside a trusted team.
- Look for hooks nobody recognizes, especially `SessionStart`. Malware has used them to survive a package removal.
