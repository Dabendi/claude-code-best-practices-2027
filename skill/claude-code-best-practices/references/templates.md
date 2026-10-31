# 可复制模板

所有 JSON 片段都要**合并**到已有 `.claude/settings.json` 的对应事件数组里，不要整体替换。写完后用 `jq . .claude/settings.json` 验证。

## CLAUDE.md 骨架

控制在 50–80 行；只保留 Claude 读代码读不到的事实。

```markdown
# Commands
- Install: pnpm install
- Run one test file: pnpm vitest run path/to/file.test.ts
- Typecheck: pnpm tsc --noEmit
- Lint: pnpm eslint .
# 如果仓库没有测试，用真实存在的 build / lint / smoke 命令替代，不要编造。

# Conventions
- Use the error helpers in src/lib/errors.ts, never throw raw strings
- src/legacy/ is still live but don't copy its patterns into new code

# Gotchas
- Integration tests need DATABASE_URL set, see .env.example
- Deploys go through CI only; never publish from a laptop
```

不要写：架构综述、文件布局、通用编码常识、超过 10 行的操作步骤。

## Stop hook：完成前必须通过检查

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "pnpm tsc --noEmit 1>&2 || exit 2" }
        ]
      }
    ]
  }
}
```

- `exit 2` 阻止结束；stderr 会回灌给 Claude。
- 连续 8 次拦截且中间无工具调用时 harness 会放行；用 `CLAUDE_CODE_STOP_HOOK_BLOCK_CAP` 调整。
- 如果检查很慢，考虑只在改动相关包时运行（用 `git diff --name-only` 判断），否则每个回合都跑一次。

## PostToolUse：每次编辑后格式化

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "npx prettier --write --ignore-unknown \"$(jq -r '.tool_input.file_path')\"" }
        ]
      }
    ]
  }
}
```

## PreToolUse：保护目录（零例外）

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "path=$(jq -r '.tool_input.file_path // empty'); case \"$path\" in *migrations/*) echo 'migrations/ is protected; ask a human to change it' >&2; exit 2;; esac"
          }
        ]
      }
    ]
  }
}
```

## 权限规则：敏感路径与常用只读命令

```json
{
  "permissions": {
    "allow": ["Bash(pnpm tsc --noEmit)", "Bash(pnpm vitest run *)"],
    "ask": ["Bash(git push *)"],
    "deny": ["Read(./.env)", "Read(./.env.*)", "Read(./secrets/**)", "Edit(./src/gen/**)"]
  }
}
```

- deny 在 auto 和 `bypassPermissions` 下都生效。
- Read 规则能拦 `cat .env`，但拦不住脚本内部打开文件；安全敏感项目加 `/sandbox`。
- 生成目录优先用 deny + ignore 文件，避免 Claude 编辑产物。

## 路径规则

`.claude/rules/api.md`：

```markdown
---
paths:
  - "src/api/**/*.ts"
  - "**/*.handler.ts"
---
- Validate request bodies with the zod schemas in src/api/schemas/, don't hand-roll checks
- Every new endpoint needs an entry in openapi.yaml; CI fails without it
```

没有 `paths:` 的 rule 等价于 CLAUDE.md，只适合真正全局的约束。

## Skill 骨架

`.claude/skills/release/SKILL.md`：

```markdown
---
name: release
description: Cut a new release. Bumps the version, writes the changelog entry, tags it and pushes the tag so CI can publish.
disable-model-invocation: true
---
1. Make sure you're on main with a clean tree. If not, stop and ask.
2. Run `pnpm changeset version` and commit the result.
3. Summarize the PRs merged since the last tag into CHANGELOG.md, one line each, user-facing changes only.
4. Tag `v<new version>` and push the tag. CI publishes from there, never publish from your machine.
```

- `disable-model-invocation: true` 让 Claude 不能自己发版，只能由用户 `/release` 触发。
- description 写清“什么时候用”，这是唯一常驻上下文的部分。

## Reviewer subagent

`.claude/agents/reviewer.md`：

```markdown
---
name: reviewer
description: Reviews changed files against the spec they were built from. Use after implementing a feature, before opening the PR.
tools: Read, Grep, Glob
model: sonnet
---
You're reviewing code you didn't write. Compare the changed files against the spec you're given,
check that every requirement is implemented and the listed edge cases have tests,
and report only the gaps that affect correctness. Skip style.
```

- `tools` 由 harness 强制，不是提示词请求。
- 简单收集任务用 `model: haiku`。
- 要求返回短摘要，否则二十条结果会重新填满主上下文。

## Headless 批量脚本

```bash
for file in $(cat files.txt); do
  claude --bare -p "Migrate $file to the new logger API and commit. Reply OK or FAIL." \
    --allowedTools "Read,Edit,Bash(git add *),Bash(git commit *)" \
    --permission-mode dontAsk \
    --max-turns 20
done
```

- `--bare` 跳过 hooks/skills/plugins/MCP/CLAUDE.md，保证环境一致，也不会碰 claude.ai 登录。
- 先拿 3 个文件试跑，修 prompt，再批量。
- 需要预算上限时加 `--max-budget-usd`。

## 并行 worktree

```bash
claude -w feature-auth
```

`.worktreeinclude`（语法同 `.gitignore`，只放小文件）：

```text
.env
.env.local
config/dev-credentials.json
```

大目录用 `worktree.symlinkDirectories`，或在 CLAUDE.md 里写安装命令让 Claude 在新 checkout 里自己跑。

## 审查报告模板

```markdown
## 结论
<一句话：配置是否够用；最大风险是什么>

| 严重度 | 发现 | 证据 | 建议 | 确定性 |
|---|---|---|---|---|
| P0 | ... | file:line / 命令输出 | ... | hook/权限 或 prompt/skill |

## 先做这三件
1. ...
2. ...
3. ...

## 改动（应用后）
- 修改：...
- 新增：...
- 未改：...

## 验证
$ <命令>
<关键输出>
```
