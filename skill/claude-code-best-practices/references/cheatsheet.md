# Claude Code 最佳实践精要（2026）

来源：Anthropic 官方文档《Best practices for Claude Code》、官方博客《Steering Claude Code》与《How Claude Code works in large codebases》。需要引用时给出官方链接；本文是精要，不是译本。

## 核心转向

上下文不再是主要瓶颈（1M 窗口 + 自动压缩）。配置的价值集中在三件事：

1. 补上 Claude 读代码读不到的信息。
2. 给它一个能跑出 pass/fail 的检查。
3. 把零例外的规则交给 harness 强制执行。

## 四个失败模式

| 症状 | 根因 | 动作 |
|---|---|---|
| 做出来的不是你要的；每次重新发现同一事实 | 缺信息 | 告诉它读不到的事 |
| 说完成了，其实没完成 | 没有检查 | 给一个 pass/fail 检查 |
| 做了绝不该做的事，或跳过必须做的步骤 | 只靠提示词 | 确定性配置 |
| 做对了但太贵/太慢/弹窗太多 | 默认值不合适 | 改默认值 |

## 验证闭环（最高杠杆）

- 提示词：“实现 X；测试用例 A→true、B→false；跑测试。”
- 检查可以是测试、构建退出码、linter、fixture diff、浏览器截图。
- 已有测试时，CLAUDE.md 里最有价值的一行是跑它的命令。
- 强度递增：提示词 → `/goal` → Stop hook（`exit 2`）→ `/code-review`（独立上下文）。
- 验收要证据：命令 + 输出，或截图；“测试都过了”信息量很低。
- `/verify` 让 Claude 构建并运行应用，捕捉测试漏掉的问题。

## 只写它读不到的东西

两个问题：Claude 读代码能发现吗？它真的会去看吗？两个都是“是”就不要写。

该写：确切的 test/typecheck/lint 命令（含单文件测试）、有误导性的旧模式、不在仓库里的团队决策、你纠正过两次的事。

不该写：架构与文件布局、可推断的约定、长流程、为旧模型打的补丁。

- 根 CLAUDE.md ≤200 行（目标 50–80），每个任务都会加载。
- `/init` 生成初版，然后主要是删；`/doctor` 建议删可推断内容；`/doctor prompt-audit` 找过时/矛盾指令。
- 个人偏好放 `CLAUDE.local.md` 并 gitignore。
- 局部规则放 `.claude/rules/` + `paths:`，只在相关文件被触碰时加载。
- 流程放 `.claude/skills/<name>/SKILL.md`；会话开始只加载 name/description，正文按需加载。
- 有副作用的 skill 加 `disable-model-invocation: true`。
- 能 CLI 访问的系统优先 CLI（如 `gh`）；没有 CLI 再用 MCP；不用的 MCP server 在 `/mcp` 关掉。

## 确定性 vs 非确定性

- 非确定性：prompt、CLAUDE.md、skill——模型读了，但可以决定不照做。
- 确定性：hook、deny 规则、managed settings——harness 每次执行。
- 判断信号：反复加 IMPORTANT 仍被忽略的 CLAUDE.md 行，该变成 hook；为偏好写的 hook，该删掉。

| 维度 | 非确定性 | 确定性 |
|---|---|---|
| 做什么 | prompt、CLAUDE.md、自动匹配的 skill | hooks、只能手动启动的 skill |
| 能碰什么 | auto 模式分类器 | deny 规则、strict sandbox、managed settings |
| 何时完成 | 要求证据、`/goal`、`/code-review` | 测试、typecheck、Stop hook、CI |
| 花多少 | effort、模型节奏 | `--max-turns`、`--max-budget-usd` |
| 谁拍板 | Claude 的完成总结 | 分支保护、人工 merge |

## 七类指令通道

| 通道 | 加载时机 | 压缩后 | 适合 |
|---|---|---|---|
| 根 CLAUDE.md | 会话开始，全程 | 重读 | 命令、全局坑、团队规范 |
| 子目录 CLAUDE.md | 读到该目录文件时 | 丢失，再触碰时重载 | 子目录局部约定 |
| Rules | 无 paths 随会话；有 paths 按文件匹配 | 重新注入 | 具体约束；跨目录但只针对部分文件 |
| Skills | 只加载 name/description；正文按调用/匹配 | 已调用的按预算重注入 | 流程、清单、团队知识 |
| Subagents | 只加载名称/描述/工具；正文调用时 | 正文不进主会话，只回最终消息 | 隔离旁支任务、深搜、日志分析 |
| Hooks | 生命周期事件 | 绕过压缩 | 格式化、拦截、通知、备份 |
| Output styles / 追加 system prompt | 会话开始注入；后者仅本次 | 不压缩 | 输出风格、领域知识；权威最高但可能覆盖默认工程行为 |

## 会话引导

- `Esc` 停止并保留已完成工作。
- `/rewind`（空提示下两次 Esc）回滚代码/对话/两者。
- 同一问题纠正两次还错 → `/clear` + 一条吸收经验的新 prompt；第三次纠正只会堆失败尝试。
- `/clear <name>` 命名离开；`/rename` + `claude --resume <name>` 跨天接续。
- `/compact <focus>` 带焦点压缩；`/btw` 问旁支问题不写历史。
- checkpoint 只覆盖文件工具修改；纯 Bash 改的文件不恢复，不能替代 git。

## 提示词

- 说清它读不到的东西：文件名、症状、“修好”是什么样。
- 已有材料直接递：`@文件`、截图、`cat error.log | claude -p "..."`。
- `think step by step` / `be thorough` 只是普通文本；强度用 `/effort`（low/medium/high/xhigh/max）；`ultrathink` 只作用于下一条消息。
- 不知道要什么：让它采访你并写 `SPEC.md`，然后开新会话按 spec 实现。
- 想要完整版而不是最小实现：说 `be ambitious` 并列出范围。

## 无人值守五问

1. 它知道“完成”长什么样吗？（goal、SPEC、失败测试）
2. 它能自己检查吗？（测试、Stop hook、review）
3. 它被允许碰什么？（权限、dontAsk、sandbox、worktree、可推分支）
4. 什么能叫停它？（`--max-turns`、预算）
5. 结果去哪、谁签字？（PR、评论；人工 merge/approve）

脚本化：`--bare`、`--append-system-prompt`、`--mcp-config`、`--settings`、`--allowedTools` + `--permission-mode dontAsk`、`--output-format json`、`--max-turns` / `--max-budget-usd`。先跑 3 个样本。

并行：`claude -w <name>`、`/batch`（5–30 单元，各 worktree + PR）、`/loop`（同会话重复）、`/schedule`（云端定时，需保护 main）。

## 大代码库

- 用 agentic search，不用 RAG/向量索引：索引会滞后，返回已改名/删除的代码。
- 起点上下文必须好，否则大规模搜索耗尽窗口。
- 分层 CLAUDE.md；从子目录启动，Claude 向上遍历加载沿途所有 CLAUDE.md。
- 按子目录限定 test/lint；排除生成代码、构建产物、第三方代码（ignore + 提交的 deny 规则）。
- 目录混乱时写代码地图（根目录一级目录 + 一句话；按需分层）。
- 编译型/多语言仓库上 LSP（按符号跳转，避免 grep 常见名返回几千条）。
- 探索与编辑分开：只读子代理摸底并写文件，主代理拿全貌再改。
- 配置每 3–6 个月复审；重大模型发布后复审；删旧模型补丁。
- 指定 owner/DRI；纯 bottom-up 会碎片化。

## 已过时的建议

| 旧建议 | 为什么停 |
|---|---|
| 上下文是主要瓶颈，拼命省 | 1M + 自动压缩；`/clear` 仍值得，因为更聚焦更便宜 |
| 反复忽略就加 IMPORTANT/全大写 | 现代模型平实表述即可；堆强调会过度应用 |
| 用 subagent 保护上下文 | 上下文很少是问题；subagent 仍适合并行/隔离噪声/独立审查，但多花 token |
| 丢给 subagent 能得到更好答案 | 不会；独立 reviewer 有价值是因为没见过你的推理 |
| `think hard` / `be thorough` | 用 `/effort`；这些词只微调不抬档 |
| “keep going / don't be lazy” | 现在通常会自己推进；容易过度工作；用 `/goal` 或 Stop hook |
| 在 CLAUDE.md 描述架构和文件布局 | Claude 自己会读 |

## 成本

- 先看 `/usage`：按 skill/subagent/plugin/MCP 拆分；某项 >10% 会标出。
- `/clear` 无关任务；`/compact` 带焦点；注意后台 `/loop`、goal、subagent 持续发请求。
- 缓存：订阅约 1 小时；API key/云厂商约 5 分钟；subagent 默认 5 分钟。
- 超过约 200K token 的会话空闲到缓存快过期会被压缩；不需要历史就开新会话。
- 默认 Opus 5.5 + medium；`high/xhigh` 用于难边界；`low` 用于快速来回；`max` 留给无人值守硬问题。
- subagent 省钱：`model: haiku`、短摘要、只读工具限制。

## 官方链接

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
