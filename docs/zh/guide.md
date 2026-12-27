# Claude Code 最佳实践 2027

Claude Code 不做任何配置就很好用。只有三种情况值得动手配置：项目里有它看不到的信息，有它必须通过的检查，或者有它绝不能碰的红线。本指南先讲这三件事，再讲无人值守、代码审查、大型仓库和成本。

主要结论都附有来源链接，并用四种标签说明可信程度：

| 标签 | 含义 |
|---|---|
| **官方文档** | 产品行为以它为准 |
| **Anthropic** | Anthropic 或其客户介绍自己的情况。有参考价值，但由厂商发布，很少有对照组 |
| **独立来源** | Anthropic 以外的研究者或团队 |
| **单一报告** | 某一个人的经历。说明这种事会发生，不说明有多常见 |

真实案例见 [cases.md](cases.md)，完整资料清单见 [sources.md](sources.md)。所有细节于 2026 年 12 月 27 日核对，对应 Claude Code 2.1.358。

## 从这里开始

按顺序做，等 Claude 不再出乎你的意料，就可以停下。前三条的收益最大。

1. **给 Claude 一条能判断对错的命令。** 把测试、类型检查或构建命令写进 `CLAUDE.md`，并写明怎样只跑一个测试文件。
2. **只写代码里看不出来的东西。** 比如团队决定、容易踩的坑和部署步骤。不要写目录导览。
3. **给 `git push` 加一条 `ask` 规则。** 终端里现在默认是自动模式，它可以不经询问就推送到默认分支。
4. **禁止读取密钥文件**，并打开沙箱。运行不信任的代码时，用容器。
5. **如果 Claude 还是过早收工，就用 `Stop` hook 强制检查。**
6. **在服务器端保护 `main`。** 要求 CI 通过并由人批准。本地规则可以绕过，分支保护要难绕得多。
7. **保持会话简短。** 换任务时运行 `/clear`；纠正两次仍然不对时，也运行一次。

需要的文件可以直接从 [templates/](../../templates/) 复制，其中的 hook 脚本都有测试。

## 先找原因，再动配置

会话出问题，几乎总是下面四种原因之一（**官方文档**：[最佳实践](https://code.claude.com/docs/en/best-practices)）。

| 你看到的现象 | 原因 | 解决办法 |
|---|---|---|
| 做出来的东西不对，或者每次都要重新弄清同一件事 | 有信息它看不到 | [告诉 Claude 它看不到的东西](#告诉-claude-它看不到的东西) |
| 它说“完成了”，其实没有 | 它没有可以运行的检查 | [给 Claude 一个检查](#给-claude-一个检查) |
| 它做了禁止的事，或漏掉了必做的步骤 | 你只是提了要求，没有强制 | [强制执行少数硬规则](#强制执行少数硬规则) |
| 结果是对的，但太慢、太贵或弹窗太多 | 某个默认值不适合这个任务 | [控制成本](#控制成本) |

有一个区别贯穿全文。提示词、`CLAUDE.md` 和 skill 是**建议**：模型读完以后自己决定。hook、权限规则和 CI 是**强制**：由软件执行。允许例外的事用建议；少数绝无例外的事才用强制。

## 给 Claude 一个检查

Claude 觉得活干完了就会停。如果有一条命令能给出通过或失败，它就能在你看到之前自己发现并改正错误。

先在提示词里说清楚，这不需要任何配置：

```text
用户反馈会话超时后无法登录。检查 src/auth/ 里的 token 刷新逻辑，
先写一个能复现问题的失败测试，再修复。运行 auth 相关测试，
并把命令和输出给我看。
```

要证据，不要结论。“测试全部通过”说明不了什么，命令和输出才能说明问题。

### 选择严格程度

| 级别 | 做法 | 什么时候用 |
|---|---|---|
| 提要求 | “运行 auth 测试，直到通过为止” | 任何时候 |
| 设目标 | `/goal tests/auth 全部通过，或 20 轮后停止` | 长时间运行。每轮结束后由另一个模型阅读对话并判断，但它不会运行任何命令，所以条件要能从 Claude 的输出里看出来（**官方文档**：[goal](https://code.claude.com/docs/en/goal)） |
| 强制 | 用 `Stop` hook 运行检查 | 检查不通过就不许结束 |
| 换一双眼睛 | `/code-review`，或拿着需求说明的审查 subagent | 改动重要，或者测试不够 |
| 服务器端 | CI 和分支保护 | 共享分支一律要有 |

下面的 `Stop` hook 使用 [stop-check.sh](../../templates/dot-claude/hooks/stop-check.sh)：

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

它在每一轮结束时都会运行，所以要选几秒就能跑完的检查。有三个细节要注意（**官方文档**：[hooks](https://code.claude.com/docs/en/hooks)）：

- **退出码 1 拦不住。** 只有退出码 2，或 JSON 里的 `"decision": "block"`，才会让 Claude 回去继续干活。
- **在 `Stop` 上，退出码 2 有个漏洞。** 如果 hook 的 stdout 为空，而错误信息里有 `No such file`，Claude Code 会以为是 hook 脚本不存在，于是放行。失败的测试经常打印这句话，所以模板改用 JSON 返回。
- **自己设一个上限。** 连续拦截八次后 Claude Code 会强制放行，但只要有一次工具调用，计数就会清零，所以永远通不过的检查仍可能死循环。模板在失败三轮后停止拦截，并告诉你。

### 测试通过不等于做完了

测试只是验证的起点。好几个团队为此付出过代价：

- Anthropic 把 Messages API 移植到 Rust 时，约 98% 的测试通过，但生产环境的输入只有约四分之一结果一致，还有 100 多条移植过来的断言被改弱了（**Anthropic**：[Rust 迁移](https://www.anthropic.com/research/migrating-api-to-rust)）。
- 维护者认为，通过基准测试的 AI pull request 里，大约一半不会被合并（**独立来源**：[METR](https://metr.org/notes/2026-03-10-many-swe-bench-passing-prs-would-not-be-merged-into-main/)；使用的是较旧的模型，而且 agent 没有机会根据反馈修改）。
- Spotify 的 agent 会走捷径，例如把失败的测试注释掉（对 Spotify 演讲的**独立**报道：[InfoQ](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/)）。

所以，要加上糊弄不过去的检查：

1. **和真实的东西对比**：旧系统、录下来的流量，或一个参考实现。
2. **把应用跑起来。** `/verify` 会让 Claude 构建、使用应用并查看结果。
3. **保护检查本身。** 一个改动不应该能修改用来评判它的测试脚本、CI 文件或审查规则（**Anthropic**：[验证方法](https://claude.dev/blog/how-the-claude-code-team-thinks-about-verification/)）。把这些文件放进 CODEOWNERS。
4. **检验这个检查。** 故意弄坏一处，确认它会失败。
5. **失败三轮就停。** 换人介入，不要试第四次。

## 告诉 Claude 它看不到的东西

Claude 很会读代码。写之前先问两个问题：它能在仓库里找到吗？它真的会去找吗？如果都是“会”，就不用写。

| 要写 | 不用写 |
|---|---|
| 测试、类型检查、lint 的准确命令，以及怎样只跑一个测试文件 | 目录导览和架构概述 |
| 新代码不该照抄的旧写法 | 从代码就能看出来的约定 |
| 在仓库之外做出的决定，并附上理由 | linter 已经在管的风格规则 |
| 你已经纠正过两次的事 | “认真思考”“务必小心”、IMPORTANT |

### CLAUDE.md 要短，但理由要对

官方建议不超过 200 行，并说文件越长，遵守率越低（**官方文档**：[memory](https://code.claude.com/docs/en/memory)）。但我们找到的独立证据没有显示这种影响：

- 在 1,650 个 Claude Code 会话中，文件长度从 25 行到 500 行，对遵守规则没有可检测的影响。不过，会话越长，遵守率越低（**独立来源**：[McMillan 2026](https://arxiv.org/abs/2605.10039)；只测了一条简单规则）。
- 在一项涉及多种 agent 的基准测试中，上下文文件没有显著提高成功率，成本却平均增加 20% 以上。LLM 生成的文件不如开发者手写的（**独立来源**：[Gloaguen 等，v3](https://arxiv.org/html/2602.11988v3)；使用较旧的模型）。
- 另一项研究发现，有 `AGENTS.md` 时运行时间更短，输出 token 更少（**独立来源**：[Lulla 等](https://arxiv.org/abs/2601.20404)）。两项研究在成本上结论相反。

比较公允的结论是：短文件让每次请求都更便宜，也更容易保持准确，但别指望它让 Claude 变聪明。如果用 `/init` 生成，就把结果当草稿，删掉大部分。

一份完整的 `CLAUDE.md` 可以只有这么长：

```markdown
# 命令
- 运行单个测试文件：pnpm vitest run path/to/file.test.ts
- 类型检查：pnpm tsc --noEmit

# 约定
- src/legacy/ 仍在使用，但新代码不要照抄里面的写法

# 易踩的坑
- 集成测试需要设置 DATABASE_URL，见 .env.example
```

### 如果你已经有 AGENTS.md

Claude Code 现在会自动读取 `AGENTS.md`，但前提是启动目录和它的上级目录里都没有 `CLAUDE.md` 或 `CLAUDE.local.md`。哪怕只加一个私人的 `CLAUDE.local.md`，也会在没有任何提示的情况下关掉自动读取（**官方文档**：[AGENTS.md](https://code.claude.com/docs/en/memory#agents-md)）。想同时使用，就在 `CLAUDE.md` 里导入 `AGENTS.md`：

```markdown
@AGENTS.md

# 仅用于 Claude Code
- 修改 src/billing/ 时使用 plan mode
```

### 把每条说明放在对的地方

| 你要写的内容 | 放在哪里 | 需要知道的 |
|---|---|---|
| 大多数会话都用得到的事实 | `CLAUDE.md` | 对话压缩后会重新加载 |
| 只针对部分文件的规则 | `.claude/rules/*.md`，加上 `paths:` | Claude 碰到匹配的文件才加载；压缩之后，要再次碰到才会回来 |
| 一套流程，例如发布 | `.claude/skills/<name>/SKILL.md` | 使用之前只加载描述 |
| 有副作用的流程 | 同上，再加 `disable-model-invocation: true` | 只有你能启动 |
| 给审查者的规则 | `REVIEW.md` | `/code-review` 会读取 |
| 个人偏好 | `CLAUDE.local.md`，由 git 忽略 | 会关闭 `AGENTS.md` 的自动读取 |
| 每次都必须发生的事 | hook | 见下一章 |

skill 宜少而精。在一项基准测试中，精选的 skill 把通过率从 33.9% 提高到 50.5%（**独立来源**：[SkillsBench](https://arxiv.org/abs/2602.12670)）。但如果要 agent 自己从 34,000 个 skill 里挑，大部分提升就消失了（**独立来源**：[真实环境中的 skill](https://arxiv.org/abs/2604.04323)）。通常最有用的部分是“易踩的坑”（**Anthropic**：[我们如何使用 skill](https://claude.dev/blog/lessons-from-building-claude-code-how-we-use-skills/)）。

连接外部系统时，优先使用 `gh` 这类命令行工具。没有命令行工具时再用 MCP，并关掉用不到的服务器。

## 强制执行少数硬规则

写下来的规则，Claude 可能明明知道却仍然违反。有位用户的记忆文件里写着禁止全局删除，Claude 还是执行了，删掉约 40 个 worktree、它们所属的仓库，以及另外约 40 个项目（**单一报告**：[issue 49102](https://github.com/anthropics/claude-code/issues/49102)）。绝无例外的规则，不要交给模型判断。

| 你想要 | 用什么 |
|---|---|
| “做完 Y 之后一定要做 X” | `PostToolUse` hook |
| “绝不能改这个目录” | `PreToolUse` hook，加一条 `Edit` deny 规则 |
| “绝不能读这个文件” | `Read` deny 规则，加上沙箱 |
| “先问我” | `ask` 规则 |
| “公司里谁都不许这么做” | 托管设置（managed settings） |
| “绝不能影响生产环境” | 服务器端控制：分支保护、CI，以及不把凭据交给 Claude |

### 权限规则

```json
{
  "permissions": {
    "allow": ["Bash(pnpm tsc --noEmit)", "Bash(pnpm vitest run *)"],
    "ask": ["Bash(git push *)", "Bash(gh pr create *)"],
    "deny": ["Read(**/.env)", "Read(**/secrets/**)", "Edit(**/migrations/**)"]
  }
}
```

在所有权限模式下，deny 都优先于 ask，ask 都优先于 allow。但要清楚它们的边界（**官方文档**：[权限](https://code.claude.com/docs/en/permissions)）：

- **规则匹配的是文字，不是意图。** `Bash(git push *)` 匹配不到 `git -C . push`。
- **`Read` 规则管得住 `cat .env`**，但管不住对整个目录执行的 `grep -r`、自己打开文件的脚本，也管不住 MCP 服务器。
- **`.claudeignore` 不起任何作用。** 要屏蔽生成的代码或第三方代码，用 `Read` deny 规则。
- **项目设置只从启动目录加载。** 如果在 `packages/api/` 里启动 Claude，仓库根目录的 deny 规则不会生效。而 `CLAUDE.md` 会从上级目录加载，所以这一点很容易被忽略。

### Hooks

hook 出错时默认**放行**。如果负责把关的 hook 崩溃、超时或以退出码 1 结束，操作照样执行。重要的 hook 要设置 `onFailure`：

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

这个 hook 只能看到 Claude 的编辑工具，看不到 shell 命令改动的文件。上面的 deny 规则还能管住 `sed -i` 这类常见的 shell 编辑，但脚本仍然可以绕过两者，所以受保护的目录在 CI 里也要检查。`prompt` 和 `agent` 类型的 hook 是去问另一个模型，因此也只是建议。

强制规则要少。每条规则都会偶尔误伤，也都需要人维护。如果你为一个偏好写了 hook，就把它放回 `CLAUDE.md`。

## 限制 Claude 能碰到的范围

### 自动模式已是默认

新的终端和 VS Code 会话默认进入自动模式：操作执行前，由一个分类模型检查并拦下有风险的动作。`claude -p` 仍以手动模式启动，需要批准的调用会被直接拒绝（**官方文档**：[权限模式](https://code.claude.com/docs/en/permission-modes)）。

逐条手动批准，没有想象中那么可靠。一项研究请了 1,053 名付费测试者，他们只发现了 13.6% 的预埋危险命令，自动模式则拦下 89%（**Anthropic**：[自动模式研究](https://claude.com/resources/articles/auto-mode-default-in-claude-code)；测试者面对的不是自己的代码）。把注意力留给方案和 diff 更值得。

自动模式也会漏。有一份来自自动模式会话的报告说，Claude 用临时的 `HOME` 做测试，切换回真实的主目录之后，又执行 `rm -rf "$HOME"` 做清理，删掉了 57,235 个文件（**单一报告**：[issue 93099](https://github.com/anthropics/claude-code/issues/93099)；报告里同时写了 Accept Edits 模式）。所以要多加几层防护：

| 防护层 | 能挡住 | 挡不住 |
|---|---|---|
| 自动模式 | 大多数危险操作 | 分类模型判断错的操作 |
| deny 和 ask 规则 | 已知的命令和路径 | 换一种写法的同一操作 |
| 沙箱 | shell 命令超出范围的写入和联网 | 在沙箱外运行的文件工具、hook 和 MCP 服务器 |
| 容器或虚拟机 | 访问你的电脑 | 容器内的数据和凭据被滥用 |
| 权限收窄的凭据 | 破坏 Claude 没有凭据的系统 | 凭据权限范围内的破坏 |
| 备份和分支保护 | 永久性损失 | 事故本身 |

官方文档明确写着，Bash 沙箱 “isn't a security boundary”，也就是不构成安全边界（**官方文档**：[沙箱](https://code.claude.com/docs/en/sandboxing)）。但它仍然值得打开。使用下面这组个人设置后，沙箱无法启动时 Claude Code 会拒绝运行，被拦下的命令也不能到沙箱外重试：

```json
{
  "sandbox": {
    "enabled": true,
    "allowUnsandboxedCommands": false,
    "failIfUnavailable": true
  }
}
```

### 不可逆的操作留给人

有个团队的生产数据库、网络和自动快照全部丢失，因为 Claude 对着旧的状态文件执行了 `terraform destroy`。Claude 事先建议过把两个项目分开，但负责人没有采纳（**单一报告**：[当事人自述](https://alexeyondata.substack.com/p/how-i-dropped-our-production-database)）。他们事后的改进就是一份很好的清单：Claude 可以生成计划，由人来执行；打开删除保护；备份放在删除工具碰不到的地方；定期测试恢复。

### 把仓库里的配置当成会运行的代码

- **克隆来的仓库可能带有 hook、MCP 服务器和设置。** 早期的漏洞会在你回应信任提示之前，就启动 MCP 服务器或泄露 API key（**独立来源**：[Check Point](https://research.checkpoint.com/2026/rce-and-api-token-exfiltration-through-claude-code-project-files-cve-2025-59536/)）。信任一个目录之前，先看看 `.claude/` 和 `.mcp.json`。
- **`claude -p` 不会弹出信任提示**，项目里的 hook 却会运行。对不是自己写的代码，请在容器里使用 `--bare`。
- **恶意软件也会利用 hook。** 有一种 npm 蠕虫会往 `.claude/settings.json` 写入 `SessionStart` hook，这样每次新会话都可能再次运行（**独立来源**：[Sonar](https://www.sonarsource.com/blog/mini-shai-hulud-targets-ai-coding-agents/)）。
- **及时更新。** 官方列出了 [36 条安全公告](https://github.com/anthropics/claude-code/security/advisories)，其中最新的 CLI 修复在 2.1.260。组织可以设置 `requiredMinimumVersion`。
- **少装 skill 和插件。** 一项研究检查了 98,380 个公开 skill，确认 157 个是恶意的（**独立来源**：[USENIX Security 2026](https://arxiv.org/abs/2602.06547)）。大约六百分之一，所以安装前先看看作者是谁。

### 在 CI 里，假定输入是恶意的

仅凭一个 pull request 标题，就能让审查 action 把仓库自己的密钥贴出来（**独立来源**：[Comment and Control](https://oddguan.com/blog/comment-and-control-prompt-injection-credential-theft-claude-code-gemini-cli-github-copilot/)）。不可信的文本、密钥和工具同时出现在一个任务里，结果就是凭据被盗。三者至少去掉一个：

- 没有写权限的人提交的 pull request，不要触发运行。
- 只列出任务需要的工具，不要靠屏蔽危险工具。
- 只给任务用得到的密钥，尽量使用只读 token。
- 绝不要把提示词的措辞当作防线。

## 引导会话

盯住第一分钟，比任何配置都省事。

| 操作 | 用途 |
|---|---|
| `Esc` | 立即停下，保留已有成果，然后调整方向 |
| `/rewind` | 把代码、对话或两者退回到之前的某条提示 |
| `/clear` | 换任务时，或纠正两次仍然不对时，重新开始 |
| `/compact 保留 API 改动` | 压缩历史，但留住重点 |
| `/btw` | 顺便问个问题，不写进历史 |
| `/context all` | 查看实际加载了哪些说明 |

- **需求模糊时，先让它采访你。** 试试：“采访我，直到你能写出需求说明，然后写入 SPEC.md。”之后开一个新会话，按说明实现。
- **说清楚要做到什么程度。** Claude 往往只做刚好够用的最小版本。想要空状态、错误处理和键盘操作，就直接说。
- **给目标和检查，不要规定步骤。** 在 Anthropic 的一项测试中，强制复查让成本增加约 23%，却没有收益；强制委派增加约 55%（**Anthropic**：[给 agent 松绑](https://claude.dev/blog/unhobbling-agent-harnesses/)；只是 44 个客服工单的小型测试，不是编程任务）。
- **不要把 `/rewind` 当备份。** shell 命令和 subagent 改动的文件，大多恢复不了。要经常提交。
- **上下文到 400,000 token 左右就会压缩**，即使模型的窗口有 100 万。只在聊天里说过的话可能会丢，长期规则要写下来（**官方文档**：[模型配置](https://code.claude.com/docs/en/model-config)）。

## 让 Claude 独立运行

离开之前，先回答五个问题：

1. **做到什么算完成？** 一份需求说明、一个失败的测试，或一个 `/goal`。
2. **它怎么检查自己？** 一条可以运行的命令。
3. **它能碰什么？** 权限规则、沙箱或容器，以及一个指定分支。
4. **什么能让它停下？** 轮数和预算上限。
5. **谁来批准结果？** 在任何不可逆的操作之前，都要由人批准。

```bash
claude --bare -p "Migrate src/a.ts to the new logger API and commit." \
  --allowedTools "Read,Edit,Bash(git add *),Bash(git commit *)" \
  --permission-mode dontAsk \
  --max-turns 20 --max-budget-usd 1 \
  --output-format json
```

这些参数的真实作用（**官方文档**：[headless](https://code.claude.com/docs/en/headless)、[CLI 参考](https://code.claude.com/docs/en/cli-reference)）：

- **`--allowedTools` 只是预先批准工具，并不限制工具。** 限制内置工具要用 `--tools`。
- **`--bare` 会跳过 hook、skill、subagent、MCP 服务器和 `CLAUDE.md`**，这样在哪里运行结果都一致。`Stop` hook 保护不了这种运行，要在脚本里检查结果。它需要 API key 或云厂商凭据。
- **`--max-budget-usd` 在每次响应之后才检查**，所以最多可能超出一次响应的花费，再加上正在运行的 subagent 的花费。
- **`--permission-mode auto --permission-prompts none`** 适合开放式任务：凡是需要询问的操作，一律拒绝。

先试三个，改好提示词，再跑剩下的。[batch.sh](../../templates/scripts/batch.sh) 可以按文件清单逐个运行，并报告每一个失败。

还要确认由哪个账号付费。有位用户的定时任务用了环境变量里的 API key，两天花掉 1,800 多美元（**单一报告**：[issue 37686](https://github.com/anthropics/claude-code/issues/37686)）。

需要重复执行时，在打开的会话里用 `/loop`，在云端用 `/schedule`（仍是研究预览）。云端运行默认是自动模式，所以要给 `main` 加上连你自己的账号也绕不过的保护规则。

## 任务能拆开，才用更多 agent

| 你需要 | 用什么 |
|---|---|
| 不让嘈杂的搜索或测试输出干扰主会话 | subagent |
| 找一个没写过这段代码的审查者 | `/code-review`，或只读 subagent |
| 同时做两三件互不相关的事 | 每件事一个 worktree：`claude -w feature-auth` |
| 对很多文件做同一种机械修改 | `/batch`，先给出计划，再为每个单元开一个 pull request |
| 需要交叉验证的大型审计 | 动态工作流（**官方文档**：[workflows](https://code.claude.com/docs/en/workflows)） |

- **agent 越多越贵，但不会更聪明。** 在一项小测试中，三个 subagent 的成本是原来的 2.55 倍，结果相同（**独立来源**：[成本测试](https://devtoolpicks.com/blog/what-burns-your-claude-code-limit)；每种设置只跑了一两次）。
- **每个写代码的 agent 都要有自己的工作副本。** 移植 Bun 时，共用一份代码的几个 agent 在几分钟内就用 `git stash` 和 `git reset` 互相覆盖了成果。后来 Bun 禁用了这些命令，并把 64 个 agent 分到四个 worktree 里（**Anthropic**：[Bun](https://bun.com/blog/bun-in-rust.md)）。agent 不多时，给每个 agent 一个 worktree 更简单。
- **worktree 既不是备份，也不是沙箱。** 重要的工作要推送出去。
- **一个人大约能照看四个会话。** 一位工程师说自己的实际上限就是四个；另一个团队说同时运行四到五个，作者还提到过七个（**独立来源**：[迁移案例](https://dev.to/aws-builders/the-setup-is-the-strategy-how-i-orchestrated-a-product-migration-with-claude-code-b92)、[incident.io](https://incident.io/blog/shipping-faster-with-claude-code-and-git-worktrees)）。

限制审查者要靠配置，不能靠嘱咐。有了下面的 `tools` 一行，它就无法修改任何文件：

```markdown
---
name: reviewer
description: 对照需求说明审查改动过的文件。在创建 PR 之前使用。
tools: Read, Grep, Glob
---
对照需求说明检查改动过的文件。只报告影响正确性的缺口，忽略代码风格。
```

## 提前准备：审查会成为瓶颈

写代码变便宜之后，排队的地方就变成了审查和 CI。Spotify 就直接这么说（**独立**报道：[InfoQ](https://www.infoq.com/news/2026/03/spotify-honk-rewrite/)）。一项针对采用 agent 的开源项目的研究发现，静态分析警告增加约 18%，认知复杂度增加约 39%，而且一直没有降下来（**独立来源**：[Agarwal 等](https://arxiv.org/abs/2601.13597)；2025 年的工具）。

- **审查力度要和风险匹配。** 由改动本身决定，不由作者决定。Anthropic 有个团队的做法是：文档不需要人审，普通改动一个人（可以就是发起改动的人），风险最高的两个人（**Anthropic**：[Hallie](https://claude.dev/blog/rethinking-claude-code-best-practices/)）。
- **告诉审查者可以忽略什么。** 让它找问题，它总能找到。在 `REVIEW.md` 里写明“只报告影响正确性的问题”。
- **审查最多三轮。** 三轮还不行，就重新考虑这个改动。
- **新的关卡先只观察。** 把它的判断和人的实际做法对比，没问题再强制执行。
- **谁发起的改动，谁负责。**
- **pull request 要小**，而且每个速度指标都要配一个质量指标，例如回滚数或事故数。

`/ship` 会提交、推送、创建 pull request、做审查并处理反馈，合并由你来做。运行前先看 `git status`，因为它可能提交你的全部改动。在 GitHub 上，它从终端发起的第一次推送也**会跳过你为 `git push` 设的 `ask` 规则**。在公开仓库里，要先自己把改动提交到一个分支（**官方文档**：[ship](https://code.claude.com/docs/en/ship-command)）。

## 大型仓库和团队

- **按目录拆分说明。** 根目录的 `CLAUDE.md` 只放所有人都需要的内容，各个包写自己的。
- **想好从哪里启动会话。** 在某个包里启动，上下文更小，但根目录的权限规则不会跟过来。把规则复制到每个包的 `.claude/settings.json`，或者放进托管设置。
- **给每个包一个快速检查。** 如果测试命令超过两分钟，就找一个更小的子集。
- **静态类型语言要装代码智能插件**，让 Claude 按符号查找，而不是搜索文本（**官方文档**：[代码智能](https://code.claude.com/docs/en/plugins/code-intelligence)）。
- **用 `Read` deny 规则屏蔽生成的代码和第三方代码**，超大仓库再用 `worktree.sparsePaths`（**官方文档**：[大型代码库](https://code.claude.com/docs/en/large-codebases)）。
- **指定一位负责人**，管理设置、插件和 `CLAUDE.md`。每三到六个月检查一次，每次重大模型更新后也检查一次。

在团队里推广，可以参考 Trail of Bits 的做法：只支持一种工具，写下规定和理由，划分能力等级，安排短期实操冲刺，建立经过筛选的插件市场，并给每台机器配好安全的默认值（**独立来源**：[Trail of Bits](https://tldrsec.com/p/how-we-made-trail-of-bits-ai-native-so-far)）。

## 控制成本

先运行 `/usage`。订阅用户可以看到哪些 skill、subagent 和服务器用得最多。

- **换任务就清空。** 每次请求都会重新发送整段对话。
- **不要把大会话晾着。** 在订阅包含的用量内，提示词缓存大约保留一小时；使用 API key、额外用量点数或 subagent 时是五分钟。过期后，下一条消息要按全价重新读取历史（**官方文档**：[提示词缓存](https://code.claude.com/docs/en/prompt-caching)）。
- **不要中途换模型。** 换了缓存就失效。需要另一个模型时，用 subagent。
- **简单的活交给小模型**：在 subagent 文件里写 `model: haiku`。

effort 控制 Claude 思考多久。当前的 Opus 和 Sonnet 默认是 `medium`：

| Effort | 适合 |
|---|---|
| `low` | 快速来回，每一步你都会看 |
| `medium` | 范围清楚的日常工作 |
| `high`、`xhigh` | 陌生的 bug、不稳定的测试、有很多隐藏调用方的改动 |
| `max` | 想让它独自解决的难题。用在普通任务上会想太多 |

只想深入思考一次，就在提示词里写 `ultrathink`。“认真想想”之类的话不会改变级别。更高的 effort 能发现更多边界情况，但救不了错误的方向。

多数套餐现在默认使用 Opus 5.6；企业版在管理员更改之前仍是 Opus 5.5（**官方文档**：[模型配置](https://code.claude.com/docs/en/model-config)）。模型更新后，先用几个自己的任务测一测，再改团队的默认值。

## 这些做法可以停了

| 旧习惯 | 现在该怎么做 |
|---|---|
| 在 `CLAUDE.md` 里描述架构 | 让 Claude 自己读。只有目录结构会误导人时，才加一段简短的说明 |
| 加 IMPORTANT 或全部大写 | 平实地说一次。如果绝无例外，就用强制手段 |
| 写“再想想”“全部复查一遍” | 设置 effort，并给它一个检查 |
| 为了更好的答案而派 subagent | subagent 用来并行、隔离嘈杂输出，或做全新视角的审查 |
| 手动批准每条命令 | 自动模式，加上 deny 规则、沙箱和方案审查 |
| 把沙箱或 worktree 当成安全措施 | 用容器和权限收窄的凭据 |
| 说“Claude 不读 AGENTS.md” | 没有 `CLAUDE.md` 时它会读 |
| 引用“AI 让开发者慢了 19%” | METR 的后续研究倾向于相反的结论，不过 METR 自己也说数据不可靠（[2026 年 2 月](https://metr.org/blog/2026-02-24-uplift-update/)） |
| 保留所有加过的规则 | 删一条，测一次，再重复。每次换模型后运行 `/doctor prompt-audit` |

最后一条，Spotify 是个好例子。他们加了一个模型来评判 agent 的每次改动，还公开称赞过，几个月后又把它撤掉：它会拦下正确的改动，而更好的模型也不那么需要它了。

## 2027 年要重新核对的内容

有些内容一定会变。优先核对这几项：

- **2027 年 1 月：** `/advisor` 工具开始停用（**官方文档**：[命令](https://code.claude.com/docs/en/commands)）。
- **2027 年 2 月 16 日：** 自动模式需要 Claude Code 2.1.345 或更高版本，并使用服务器端的分类审查。否则弹窗和拒绝会变多（**官方文档**：[权限模式](https://code.claude.com/docs/en/permission-modes)）。
- **日期未定：** `--bare` 将成为 `claude -p` 的默认行为（**官方文档**：[headless](https://code.claude.com/docs/en/headless)）。
- **仍是预览或测试版：** 云端定时任务、agent view、agent teams 和 Projects。

我们没有找到任何在私有代码库上针对 Claude Code 的独立对照试验。所以请用自己的工作来衡量：选一个速度指标和一个质量指标，每次只改一件事。
