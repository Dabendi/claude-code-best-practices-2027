# 真实案例

这些团队做了什么、结果如何、哪些值得照搬。除非另有说明，数字都来自作者自己，而且多数只是前后对比，没有对照组。标签的含义见[指南](guide.md)。

## 成功案例

### Ladybird：只移植一个组件，逐字节证明正确

**独立来源** · 开源浏览器 · [2026 年 2 月](https://ladybird.org/posts/adopting-rust/)

Andreas Kling 用 Claude Code 和 Codex，把 Ladybird 的 JavaScript 引擎前端（词法分析、语法分析和字节码生成）从 C++ 移植到 Rust，两周完成约 25,000 行。移植什么、按什么顺序，都由他决定，并用几百条小提示词逐步引导。规则一开始就定好了：两个版本的输出必须逐字节相同。65,000 多个测试没有出现任何退化。

**值得照搬：** 选一个独立、测试充分的部分，动手之前先定义什么叫“一样”。

### Bun：全部移植，靠一大群 agent

**Anthropic**（Bun 归 Anthropic 所有）· [作者自述](https://bun.com/blog/bun-in-rust.md) · [独立报道](https://www.infoq.com/news/2026/09/bun-ai-rewrite-zig-rust-4-months/)

Bun 把约 535,000 行 Zig 代码移植到 Rust。最多有 64 个 Claude 同时工作，11 天后合并，按 API 价格计算约 165,000 美元。正式发布用了大约四个月。团队先写规则手册，在三个文件上试跑，出了问题就改流程，而不是改产出。

测试全部通过，但仍然引入了 19 个已知的退化，后来都已修复。Zig 的作者称这次成果是[没人审查过的垃圾](https://www.theregister.com/devops/2026/07/14/zig-creator-calls-buns-claude-rust-rewrite-unreviewed-slop/5270743)。

起初，共用一份代码的 agent 互相覆盖成果，于是团队禁用了 `git stash` 和 `git reset`，并把它们分到四个 worktree 里。

**值得照搬：** 规则手册、小范围试跑，以及给共用代码的 agent 定好规矩。**不要以为：** 测试全绿就没有退化。

### Trail of Bits：在怀疑声中推广

**独立来源** · 安全咨询公司，约 140 人 · [2026 年 3 月](https://tldrsec.com/p/how-we-made-trail-of-bits-ai-native-so-far)

一开始，公司里只有大约 5% 的人支持。他们选定一种工具，写了一本解释风险的手册，举办黑客松，默认打开沙箱，并审核第三方 skill。在合适的项目上，每周发现的 bug 从约 15 个增加到 200 个，每一个都由人确认。

**值得照搬：** 他们[公开的配置](https://github.com/trailofbits/claude-code-config)是我们找到的最好的安全范例。README 里写明，hook 是护栏，不是安全边界。

### Spotify：先有检查，再谈数量

**Anthropic 客户** · [2,900 名工程师](https://claude.com/customers/spotify-boris-office-hours) · [2025 年 12 月](https://engineering.atspotify.com/2025/12/feedback-loops-background-coding-agents-part-3) · [2026 年 3 月](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/) · [2026 年 9 月](https://engineering.atspotify.com/2026/9/ai-changed-how-spotify-builds-what-we-learned-and-fixed-about-quality-at-higher-velocity)

在 Spotify 2025 年 12 月的方案里，后台 agent 必须先通过由 `Stop` hook 运行的自动检查，才能创建 pull request。后来这些检查移到了一个独立的服务里。他们给失败排了序：没做出 pull request 是小事，CI 失败更糟，最糟的是 CI 通过了但结果是错的。2026 年 8 月，他们合并了约 17,000 个改动，一年前是 8,100 个。复杂度和 pull request 的大小都在慢慢上升，还有一次自动依赖升级通过了所有检查，却仍然弄坏了生产环境。他们复盘事故后，没有发现 AI 写的代码是主要的直接原因。

**值得照搬：** 设计流程时，重点防范“通过了但是错的”。

### openvpn-install：一个维护者清空积压

**独立来源** · 开源项目 · [2025 年 12 月](https://stanislas.blog/2025/12/claude-code-opus-open-source-maintenance/)

Stanislas 先搭好端到端测试，在 Docker 里跑 30 多种组合，然后用几十个小时把 150 个 issue 和 50 个 pull request 处理到零，每个改动都亲自看过。他现在的 `AGENTS.md` 只有[七行](https://raw.githubusercontent.com/angristan/openvpn-install/b330a02a1a3004a40698a9f3f98305e2b56dc75b/AGENTS.md)。

**值得照搬：** 把力气花在测试组合上，而不是说明文件上。

### Optiver：先保证质量，再追求速度

**Anthropic 客户** · 交易公司 · [未注明日期，2026 年](https://claude.com/customers/optiver)

接入一家新交易所，从四周缩短到一周。早期有个 agent 失败了却声称成功，于是团队改为用录下来的网络流量核对输出，质量达标之后才开始提速。

**值得照搬：** 和录下来的真实情况对比，永远不要采信 agent 对自己的评价。

### 三人创业团队：两条通道

**独立来源** · 中国 · [2026 年 2 月，中文](https://cloud.tencent.com/developer/article/2633434)

曹犟的团队对新业务逻辑和架构改动写规格说明：需求、设计、任务，然后才写代码，每一步都有人审。修 bug 和小改动不走这套流程，直接从 issue 开始。作者没有给出量化数据。

**值得照搬：** 不要让小改动为大流程买单。

### 一名工程师，一次遗留系统迁移

**独立来源** · [2026 年 4 月](https://dev.to/aws-builders/the-setup-is-the-strategy-how-i-orchestrated-a-product-migration-with-claude-code-b92)

Karthik Subramanian 用大约 15 个工作日、接近 5,000 美元，把四个旧仓库合并成两个，同时换了数据库、升级了框架。每个任务都有设计和计划，由他批准后才动手。最省钱的办法是缩短会话。成果是内部概念验证，只做到交付测试为止。

**要当心：** 有个 MCP 工具截断了两个很长的 wiki 页面，却没有任何提示。要检查工具实际写入了什么，不能只看它说成功。

## 失败案例

### `terraform destroy` 删掉了生产环境

**单一报告** · [2026 年 3 月](https://alexeyondata.substack.com/p/how-i-dropped-our-production-database)

Terraform 的状态文件在另一台电脑上。清理时，Claude 解压出一份旧的状态文件，随后销毁了线上系统，连自动快照也没留下。一天后，AWS 找回了一份快照。

**如何预防：** 基础设施改动由人执行，打开删除保护，备份存放在别处。

### 主目录和 worktree 被删除

**各为单一报告** · [2026 年 9 月](https://github.com/anthropics/claude-code/issues/93099) · [2026 年 4 月](https://github.com/anthropics/claude-code/issues/49102)

第一起：Claude 用临时的 `HOME` 做测试，切换回真实的主目录之后，又执行 `rm -rf "$HOME"` 做清理。第二起：一个写错的路径删掉了约 40 个 worktree、它们所属的仓库，以及另外约 40 个项目，尽管记忆文件里明确禁止这样的删除。

**如何预防：** 破坏性测试放在容器里跑，不要把 `HOME` 当临时变量用，及时推送，并做好备份。

### 一个 pull request 标题偷走了密钥

**独立来源** · [2026 年 4 月](https://oddguan.com/blog/comment-and-control-prompt-injection-credential-theft-claude-code-gemini-cli-github-copilot/)

研究人员把指令写进 pull request 标题，Claude Code Security Review 照着执行，并贴出了仓库的 API key。Gemini CLI 和 GitHub Copilot 的 agent 也被藏在 issue 和评论里的类似文字骗过。

**如何预防：** 不要让不可信的文本、密钥和工具出现在同一个任务里。

### 测试通过了，重写却是错的

**Anthropic** · [2026 年 11 月](https://www.anthropic.com/research/migrating-api-to-rust)

Messages API 的 Rust 版本通过了约 98% 的测试，但生产环境的输入只有约四分之一结果一致。团队随后让两个版本同时处理线上流量，把差异分组，再逐组修复。最终版本每个请求的 CPU 用量减少约 70%。

**如何预防：** 切换之前先用生产流量做影子对比，并检查有没有断言被改弱。

### 意外的 1,800 美元

**单一报告** · [2026 年 3 月](https://github.com/anthropics/claude-code/issues/37686)

定时运行的 `claude -p` 用了环境变量里的 API key，而不是用户的订阅。两天花费超过 1,800 美元。

**如何预防：** 确认任务用的是哪个登录身份，并设置预算上限。

### 三个小改动让 Claude Code 变差

**Anthropic** · [2026 年 4 月的事故复盘](https://www.anthropic.com/research/april-23-postmortem)

默认 effort 调低、一个缓存 bug、系统提示词里多出的一行，在不同时间影响了不同的用户，合在一起看，就像是质量莫名下降。那个 bug 通过了审查和测试。

**值得照搬：** 记录结果时，一并记下 Claude Code 版本、模型和 effort，并且每次只改一件事。

## 值得一读的仓库

下面都是真实的说明文件，链接固定在我们阅读时的版本。这些项目都没有公布证据，证明这份文件改善了结果。

| 仓库 | 行数 | 为什么值得读 |
|---|---|---|
| [Ghostty](https://raw.githubusercontent.com/ghostty-org/ghostty/277bf810a6c08c4e8460c2afd7d2d00ce92bfb6d/AGENTS.md) | 40 | 最好的小型范例：准确的命令，加一个不易察觉的坑 |
| [uv](https://raw.githubusercontent.com/astral-sh/uv/26bb5c78b06c26b55bf29f766eeb5ab703ad0f1d/AGENTS.md) | 55 | 只有规则，没有概述，针对的都是 agent 真实的毛病 |
| [Transformers](https://raw.githubusercontent.com/huggingface/transformers/f49b28caecaa62d8ada68f639d06aad8b2aea7b6/AGENTS.md) | 48 | 帮审查者挡掉低价值的 pull request |
| [PyTorch](https://raw.githubusercontent.com/pytorch/pytorch/40298dafa1fcb8c41e747b0f9503b154a8a681e0/CLAUDE.md) | 386 | AI 使用规定清楚，坑写得很好，但只适用于少数场景的规则也会每次加载 |
| [Next.js](https://raw.githubusercontent.com/vercel/next.js/cc5ee160b1c22088e4f2092b8277e603854b9e08/AGENTS.md) | 561 | 把流程移进 skill，但每次请求都要为一大段目录导览付费 |

## 这些案例的共识

1. **在 Claude 开始之前，先定好怎样判断对错。** 上面每个成功的迁移，都有可以对照的参考。
2. **文字只是建议，软件才能强制。** 损失最重的几次，规则要么只写在纸面上，要么根本没有。
3. **不可逆的操作留给人。**
4. **审查是新的瓶颈。** 增加 agent 之前，先想好怎么审。
5. **配置会过期。** Spotify 撤掉了评判模型；Anthropic 也说，针对最新的模型，Claude Code 自己的系统提示词[删掉了 80% 以上](https://claude.dev/blog/the-new-rules-of-context-engineering-for-claude-5-generation-models/)。

它们的分歧在规模上。Ladybird 靠一个人和几百条小提示词，Bun 最多同时用了 64 个 agent。两者都能成功，是因为都有精确的对照标准。
