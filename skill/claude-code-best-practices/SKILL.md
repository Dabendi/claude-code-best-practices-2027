---
name: claude-code-best-practices
description: 审查并改进一个仓库（或用户全局）的 Claude Code 配置，依据 Anthropic 2026 官方最佳实践。当用户要求为项目配置 Claude Code、编写或精简 CLAUDE.md、添加 hooks/rules/skills/subagents/permissions、降低 token 成本或权限弹窗、配置无人值守/headless 运行，或提到“Claude Code 最佳实践 / 配置审查 / harness”时使用。
---

# Claude Code Harness 审查

目标：让仓库的配置**刚好够用**——Claude 知道它读不到的事、能自己验证、无法越过硬边界。不是把官方文档全配一遍。

## 硬性约束

- 先读后写。修改前展示将要改的文件和 diff；`~/.claude/`、managed settings、仓库外文件必须先征得同意。
- 绝不读取、打印、复制或提交凭证。settings 里已有的 token 原样保留。
- 不在 `$HOME` 或仓库父目录初始化 git。
- 强制规则最多约 10 条；优先编辑现有文件，不新建空文件。
- 仓库没有测试时，建议最小的真实检查（build / typecheck / lint / smoke），不要凭空造测试套件。
- 不往 CLAUDE.md 加 IMPORTANT / 全大写、架构描述、长流程。
- 如果检查下来已经符合，直接说“已经符合”并停止，不要为了交差制造改动。

## 第 0 步：确定范围与模式

- 默认只改当前 git 仓库；用户明确要求时才看 `~/.claude/`。
- 记录 `git status --short`，区分用户已有改动和本次改动。
- 模式：
  - 默认：审查 → 报告 → 逐项确认 → 应用。
  - `quick` / “只检查”：只做到第 3 步报告，不改任何文件。
  - `apply` / “直接改”：用户已预授权时，展示计划后可连续应用，但每个文件仍先给 diff。
  - `global`：只审查 `~/.claude/CLAUDE.md`、personal skills、settings 的**键**；不读取 env 值，不自动修改 `~/.claude/settings.json`。
- 用一句话说明本次范围，然后开始收集事实。

## 第 1 步：收集事实（不要猜）

运行捆绑的只读脚本：

```bash
bash "$HOME/.claude/skills/claude-code-best-practices/scripts/audit.sh"
```

如果路径不存在，按 `references/audit-commands.md` 手动执行。补充只读查看：

- 根 `CLAUDE.md`、`.claude/settings.json`、`.claude/settings.local.json`
- `.claude/rules/`、`.claude/skills/`、`.claude/agents/`
- `package.json` scripts / `Makefile` / `pyproject.toml` / `go.mod` / `Cargo.toml`
- `.github/workflows/` 或其他 CI 配置

**不要读 `.env`、密钥、凭据文件的内容**，只记录路径。不要执行脚本里没有的写操作。

## 第 2 步：按杠杆评分

完整判定标准见 `references/checklist.md`。至少检查这 10 项：

| # | 检查 | 通过标准 | 缺失严重度 |
|---|---|---|---|
| 1 | 验证命令 | 仓库有一条可运行的 pass/fail 命令，并能跑单个测试 | P0 |
| 2 | CLAUDE.md 存在且精简 | 存在，≤200 行（目标 50–80），只写读不到的事实 | P1 |
| 3 | 验证命令已入库 | 第 1 项的命令写在 CLAUDE.md 里 | P0 |
| 4 | 完成由 harness 把关 | 有 Stop hook 跑 typecheck/lint/测试，或有明确理由不做 | P1 |
| 5 | 敏感与生成文件 | deny 规则覆盖 `.env*`、`secrets/**`、生成目录 | P0 |
| 6 | “每次 X 后做 Y” | 是 hook，不是 CLAUDE.md 里的祈使句 | P1 |
| 7 | 局部规则已限定 | 只影响部分文件的规则使用 `.claude/rules/` + `paths:` | P2 |
| 8 | 流程已外置 | 超过约 10 行的操作流程在 skill 里，不在 CLAUDE.md | P2 |
| 9 | 子代理受限 | reviewer/探索型 subagent 限制 `tools:`，简单任务用 haiku | P2 |
| 10 | 无人值守有上限 | headless 运行带 `--allowedTools`、`dontAsk`、`--max-turns` 或预算 | P1 |

配置卫生（不计入七条报告，但要在结论里提一句）：hooks 是合并而非覆盖、个人路径没有提交进仓库、配置在最近 3–6 个月复审过。

## 第 3 步：报告

用用户的语言输出，先结论后细节。表格字段：

`严重度 | 发现 | 证据（file:line 或命令输出） | 建议改法 | 确定性？`

规则：

- **最多 7 条**，按杠杆排序；不要罗列所有小问题。
- “证据”必须是实际读到的内容，不要写“可能”。
- “确定性？”填 `hook/权限` 或 `prompt/skill`，让用户知道这条能不能被强制执行。
- 表格后给 **“先做这三件”**，每件一行，说明预期收益。
- 如果第 1 项（验证命令）缺失，它永远是第一条。

## 第 4 步：按顺序应用

一次只做一步，每步先给 diff。用户已预授权时才直接写。

1. **验证闭环**：把真实可运行的命令写进 CLAUDE.md；如果用户同意，再加 Stop hook。不要编造不存在的测试命令；先运行确认它能跑。
2. **敏感边界**：在 `.claude/settings.json` 的 `permissions.deny` 中加入 `.env*`、`secrets/**`、生成目录；建议安全敏感项目再开 `/sandbox`。
3. **CLAUDE.md 精简**：保留用户原有措辞，只删“Claude 读代码就能知道”的内容；目标 50–80 行，硬上限 200。先展示删除清单。
4. **确定性护栏**：把“每次编辑后格式化”“禁止改 migrations”等零例外规则改成 PostToolUse / PreToolUse hook，并从 CLAUDE.md 删掉对应句子。
5. **作用域**：把只影响部分目录的规则移到 `.claude/rules/` 并加 `paths:`。
6. **流程与旁支任务**：长流程写成 `.claude/skills/<name>/SKILL.md`；reviewer 写成 `.claude/agents/reviewer.md`，限制 `tools: Read, Grep, Glob`。
7. **成本与自动化**：只在这几项确实造成浪费时才改模型/effort；headless 脚本补 `--allowedTools`、`--permission-mode dontAsk`、`--max-turns`。

实施规则：

- **JSON 必须合并，不能替换**。已有 `.claude/settings.json`（尤其 Otty 等工具注入的 hooks）先读，再按事件名追加数组项。写完后 `jq .` 验证。
- 不要覆盖已有的 `CLAUDE.md`，用编辑而非重写；保留用户写的团队事实。
- 不要自动写 `~/.claude/settings.json` 或 managed settings。
- 新建 skill 时用 `references/templates.md` 的骨架，并给 `disable-model-invocation: true`（如果流程有副作用）。
- 不要用 `bypassPermissions` 作为“减少弹窗”的方案；优先 allow 列表或 auto 模式。

## 第 5 步：验证并汇报

逐项运行并在最终回复中给出命令与关键输出：

```bash
jq . .claude/settings.json
```

- 运行 CLAUDE.md 里记录的检查命令，确认它真的存在且能跑。
- 验证 Stop hook：制造一个类型错误或失败测试，确认回合被拦（不要提交这个临时改动）。
- 验证 deny 规则：确认 `.env` 路径命中规则；提醒用户 Read 规则拦不住脚本内打开文件，安全场景要配合 sandbox。
- 用 `git diff` 展示本次改动，确认没有动用户原有改动。
- 汇报：改了哪些文件、验证结果、**故意没改什么**、下一步建议（最多 3 条）。

## 决策表

| 用户想要 | 放到哪里 |
|---|---|
| 命令、坑、团队决策等事实 | 根 `CLAUDE.md`（≤200 行） |
| 只影响一个目录的约定 | `.claude/rules/*.md` + `paths:` |
| 可复用的操作流程 | `.claude/skills/<name>/SKILL.md` |
| 隔离的搜索/审查/旁支任务 | `.claude/agents/<name>.md`，限制 tools/model |
| 零例外的护栏 | hook / `permissions.deny` / managed settings |
| 组织级安全策略 | managed settings（不要写进项目文件） |

## 反模式

- 在 CLAUDE.md 里写架构、文件布局、测试框架用法——Claude 自己会读。
- 用 IMPORTANT、全大写、“think harder”解决遵循问题——规则零例外就改 hook，否则让模型判断。
- 为偏好写 hook；为“几乎总是”写死规则。判断标准是**有没有例外**。
- 一次加十几条 deny 规则或 hook；每个都会误触发并需要维护。
- 在共享仓库里用 `bypassPermissions`。
- 先建 MCP / plugin，再补 CLAUDE.md 和验证命令。
- 把个人路径、token、`.env` 内容写进提交的配置。

## 参考文件

- `references/checklist.md` — 每项检查的判定标准、验证方法、修复通道
- `references/templates.md` — CLAUDE.md、hooks、deny、rules、skill、subagent、headless 的可复制模板
- `references/cheatsheet.md` — 官方指南精要（含七类指令通道与“已过时建议”）
- `references/audit-commands.md` — 无法运行脚本时的手动检查命令
- `scripts/audit.sh` — 只读事实收集脚本

需要解释“为什么”或用户问到官方依据时，再读 `references/cheatsheet.md`；不要一开始就把整份参考加载进上下文。

## 输出风格

中文；简洁；先结论后细节；能用表格就用表格；不要复述整份最佳实践文档。最终回复必须包含：**改动文件、验证命令与结果、未改动的部分**。
