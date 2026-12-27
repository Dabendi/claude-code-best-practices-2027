# 资料来源

指南和案例所依据的全部资料，读取于 2026 年 12 月 27 日。官方文档每周都在变，依赖某个细节之前，请先点开链接确认。

## 选择标准

- 这里列出的每个页面我们都打开读过，没有任何内容引自搜索结果摘要。
- 产品行为以官方文档为准。博客和文档不一致时，采用文档的说法。
- 不收录盘点类文章、“示意性”案例，以及没有说明方法的数字。
- Anthropic 的客户页面属于营销内容，我们只保留讲清楚团队实际做法的页面。

## 官方文档

| 页面 | 用途 |
|---|---|
| [最佳实践](https://code.claude.com/docs/en/best-practices) | 官方入门起点 |
| [Memory](https://code.claude.com/docs/en/memory) | `CLAUDE.md`、`AGENTS.md`、rules、自动记忆 |
| [Hooks](https://code.claude.com/docs/en/hooks) | 事件、退出码、`onFailure` |
| [权限](https://code.claude.com/docs/en/permissions) | 规则语法及其局限 |
| [权限模式](https://code.claude.com/docs/en/permission-modes) | 自动模式以及它会拦什么 |
| [沙箱](https://code.claude.com/docs/en/sandboxing) | 沙箱覆盖的范围 |
| [模型配置](https://code.claude.com/docs/en/model-config) | 默认模型、effort、压缩 |
| [提示词缓存](https://code.claude.com/docs/en/prompt-caching) | 什么会让缓存失效 |
| [Goal](https://code.claude.com/docs/en/goal) | 长时间运行的完成条件 |
| [Headless](https://code.claude.com/docs/en/headless) 和 [CLI 参考](https://code.claude.com/docs/en/cli-reference) | `claude -p`、参数、`--bare` |
| [Workflows](https://code.claude.com/docs/en/workflows) | 协调大量 agent |
| [Ship](https://code.claude.com/docs/en/ship-command) | pull request 全流程 |
| [大型代码库](https://code.claude.com/docs/en/large-codebases) 和 [代码智能](https://code.claude.com/docs/en/plugins/code-intelligence) | monorepo 与符号查找 |
| [命令](https://code.claude.com/docs/en/commands) | 全部斜杠命令 |
| [安全公告](https://github.com/anthropics/claude-code/security/advisories) | 各版本修复的漏洞 |

## Anthropic 及其客户

由厂商发布，客户数字均为自报。

| 来源 | 日期 | 要点 |
|---|---|---|
| [重新思考最佳实践](https://claude.dev/blog/rethinking-claude-code-best-practices/) | 2026 年 12 月 | 重点从提示词措辞转向环境配置 |
| [团队如何做验证](https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/) | 2026 年 11 月 | 改动不能修改评判自己的检查 |
| [给 agent 松绑](https://claude.dev/blog/unhobbling-agent-harnesses/) | 2026 年 12 月 | 旧的仪式只花钱，没有收益 |
| [Messages API 迁移到 Rust](https://www.anthropic.com/research/migrating-api-to-rust) | 2026 年 11 月 | 测试通过，输出却不对 |
| [自动模式成为默认](https://claude.com/resources/articles/auto-mode-default-in-claude-code) | 2026 年 8 月 | 人会漏掉大多数危险命令 |
| [Claude 5 的上下文工程](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/) | 2026 年 7 月 | 新模型需要的说明更少 |
| [我们如何使用 skill](https://claude.dev/blog/lessons-from-building-claude-code-how-we-use-skills/) | 2026 年 6 月 | “坑”和验证类 skill 最有用 |
| [四月事故复盘](https://www.anthropic.com/research/april-23-postmortem) | 2026 年 4 月 | 几个改动挨得太近，会掩盖原因 |
| [Bun 的 Rust 移植](https://bun.com/blog/bun-in-rust.md) | 2026 年 | 最多 64 个 agent 的大型移植 |
| [Optiver](https://claude.com/customers/optiver) | 未注明 | 先达到质量标准，再提速 |
| [Spotify 访谈](https://claude.com/customers/spotify-boris-office-hours) | 未注明 | 规模与配置；由 Anthropic 发布 |

## 独立实践

| 来源 | 日期 | 要点 |
|---|---|---|
| [Trail of Bits](https://tldrsec.com/p/how-we-made-trail-of-bits-ai-native-so-far) 及其[配置](https://github.com/trailofbits/claude-code-config) | 2026 年 3 月 | 安全优先的推广方式 |
| [Ladybird](https://ladybird.org/posts/adopting-rust/) | 2026 年 2 月 | 输出逐字节一致的移植 |
| [Spotify 谈反馈循环](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3) | 2025 年 12 月 | 通过检查才能创建 pull request |
| [InfoQ 对 Spotify 演讲的报道](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/) | 2026 年 3 月 | 评判模型被撤掉，审查成为瓶颈 |
| [Spotify 谈质量](https://engineering.atspotify.com/2026/9/ai-changed-how-spotify-builds-what-we-learned-and-fixed-about-quality-at-higher-velocity) | 2026 年 9 月 | 数量上升后出了哪些问题 |
| [InfoQ 对 Bun 的报道](https://www.infoq.com/news/2026/09/bun-ai-rewrite-zig-rust-4-months/) 和 [批评意见](https://www.theregister.com/devops/2026/07/14/zig-creator-calls-buns-claude-rust-rewrite-unreviewed-slop/5270743) | 2026 年 7–9 月 | Bun 故事的另一面 |
| [openvpn-install](https://stanislas.blog/2025/12/claude-code-opus-open-source-maintenance/) | 2025 年 12 月 | 先写测试，再清积压 |
| [一次产品迁移](https://dev.to/aws-builders/the-setup-is-the-strategy-how-i-orchestrated-a-product-migration-with-claude-code-b92) | 2026 年 4 月 | 成本、计划，以及会截断内容的工具 |
| [创业团队的 Spec Coding，中文](https://cloud.tencent.com/developer/article/2633434) | 2026 年 2 月 | 重流程和轻流程两条通道 |
| [incident.io](https://incident.io/blog/shipping-faster-with-claude-code-and-git-worktrees) | 2025 年 6 月 | 并行 worktree，部分功能现已内置 |

## 安全与失败

| 来源 | 日期 | 要点 |
|---|---|---|
| [Check Point](https://research.checkpoint.com/2026/rce-and-api-token-exfiltration-through-claude-code-project-files-cve-2025-59536/) | 2026 年 2 月 | 克隆来的仓库曾经可以执行代码 |
| [Comment and Control](https://oddguan.com/blog/comment-and-control-prompt-injection-credential-theft-claude-code-gemini-cli-github-copilot/) | 2026 年 4 月 | 一个 pull request 标题偷走 CI 密钥 |
| [Sonar 分析 Mini Shai-Hulud](https://www.sonarsource.com/blog/mini-shai-hulud-targets-ai-coding-agents/) | 2026 年 5 月 | 藏在 hook 里存活的蠕虫 |
| [真实环境中的恶意 skill](https://arxiv.org/abs/2602.06547) | 2026 年 | 98,380 个里有 157 个恶意 |
| [生产数据库丢失](https://alexeyondata.substack.com/p/how-i-dropped-our-production-database) | 2026 年 3 月 | 对着旧状态执行 `terraform destroy` |
| [Issue 93099](https://github.com/anthropics/claude-code/issues/93099)、[issue 49102](https://github.com/anthropics/claude-code/issues/49102)、[issue 37686](https://github.com/anthropics/claude-code/issues/37686) | 2026 年 | 单一报告：文件被删和意外账单 |

## 研究

| 来源 | 日期 | 发现 | 局限 |
|---|---|---|---|
| [Gloaguen 等，v3](https://arxiv.org/html/2602.11988v3) | 2026 年 9 月 | 上下文文件没有显著收益，成本高出 20% 以上 | 较旧的模型。第 1 版的结论比第 3 版所能支持的更强 |
| [Lulla 等](https://arxiv.org/abs/2601.20404) | 2026 年 3 月 | `AGENTS.md` 缩短运行时间，减少输出 token | 10 个仓库；成本结论与上一行相反 |
| [McMillan](https://arxiv.org/abs/2605.10039) | 2026 年 5 月 | 文件长度不影响规则遵守 | 一条简单规则，两个仓库 |
| [SkillsBench](https://arxiv.org/abs/2602.12670) | 2026 年 6 月 | 精选 skill 让通过率提高 16.6 个百分点 | 基准测试任务 |
| [真实环境中的 skill](https://arxiv.org/abs/2604.04323) | 2026 年 4 月 | 需要 agent 自己找 skill 时，收益缩小 | 基准测试任务 |
| [METR 谈可合并性](https://metr.org/notes/2026-03-10-many-swe-bench-passing-prs-would-not-be-merged-into-main/) | 2026 年 3 月 | 通过测试的改动约一半不会被合并 | 3 个仓库，没有迭代机会 |
| [METR 谈生产力](https://metr.org/blog/2026-02-24-uplift-update/) | 2026 年 2 月 | 倾向于变快 | METR 称数据不可靠 |
| [Agarwal 等](https://arxiv.org/abs/2601.13597) | 2026 年 1 月 | 引入 agent 后，警告和复杂度上升 | 开源项目，2025 年的工具 |
| [一项小型成本测试](https://devtoolpicks.com/blog/what-burns-your-claude-code-limit) | 2026 年 10 月 | 三个 subagent 的成本是 2.55 倍 | 每种设置只跑一两次 |

## 没有找到的

- 2026 年针对 Claude Code 的独立对照试验
- 在大型私有代码库中，对 hook、plan mode 或 `CLAUDE.md` 的对照研究
- 有实测数据的小型创业公司案例
- 国内大厂发布、方法可以核实的实践文章
