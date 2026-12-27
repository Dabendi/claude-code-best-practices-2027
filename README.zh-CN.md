# Claude Code 最佳实践 2027

[English](README.md) | **简体中文**

一份实用的 Claude Code 指南：该配置什么，哪些不用管，以及真实团队学到了什么。收录 14 个真实案例，包括失败的案例，主要结论都附有来源链接。

## 阅读

| | 在线阅读 | PDF |
|---|---|---|
| 简体中文 | [指南](docs/zh/guide.md) · [案例](docs/zh/cases.md) · [资料来源](docs/zh/sources.md) | [下载](Claude-Code-Best-Practices-2027-zh.pdf) |
| English | [Guide](docs/en/guide.md) · [Cases](docs/en/cases.md) · [Sources](docs/en/sources.md) | [Download](Claude-Code-Best-Practices-2027-en.pdf) |

## 简短版

1. **给 Claude 一条能判断对错的命令。** 它就能自己改正错误。
2. **只写代码里看不出来的东西。**
3. **推送前先问一声。** 自动模式现在是默认，它可以推送到你的默认分支。
4. **禁止读取密钥，再限制其余的访问。** 沙箱有帮助，但只有容器才能真正隔离。
5. **强制规则要少，而且出错时要拦截，不能放行。**
6. **不可逆的操作一定要由人来做。**
7. **提前准备好审查。** 写代码变便宜之后，审查就成了瓶颈。

## 使用模板

[templates/](templates/) 里的文件可以直接复制到你的项目：

| 文件 | 作用 |
|---|---|
| [CLAUDE.example.md](templates/CLAUDE.example.md) | 一个精简的起点 |
| [CLAUDE.with-agents-md.md](templates/CLAUDE.with-agents-md.md) | 已经有 `AGENTS.md` 时用这个 |
| [settings.json](templates/dot-claude/settings.json) | 权限规则和三个 hook |
| [protect-paths.sh](templates/dot-claude/hooks/protect-paths.sh) | 禁止修改你指定的目录 |
| [stop-check.sh](templates/dot-claude/hooks/stop-check.sh) | 检查不通过时，让 Claude 继续干活 |
| [reviewer.md](templates/dot-claude/agents/reviewer.md) 和 [REVIEW.example.md](templates/REVIEW.example.md) | 只读审查者和它的规则 |
| [api.md](templates/dot-claude/rules/api.md) | 只在处理 API 文件时加载的规则 |
| [release](templates/dot-claude/skills/release/SKILL.md) | 示例 skill：打标签并推送发布，只有你能启动 |
| [.worktreeinclude](templates/.worktreeinclude) | 把 `.env` 文件复制到新的 worktree |
| [batch.sh](templates/scripts/batch.sh) | 对每个文件运行一次无人值守任务 |
| [settings.sandbox.json](templates/user/settings.sandbox.json) 和 [settings.auto-mode.json](templates/user/settings.auto-mode.json) | 个人设置，写入 `~/.claude/settings.json` |

从 `dot-claude/` 里挑出需要的文件，复制到项目的 `.claude/`，并去掉文件名里的 `.example`。（在本仓库里改了名字，是为了避免你在这里工作时 Claude 把它们加载进来。）模板以 pnpm 和 TypeScript 为例，请换成你自己的命令。如果已有设置文件，请合并进去，不要整个替换。hook 需要 `bash` 和 `jq`。

## 让 Claude 审查你的配置

审查 skill 会读取你的配置，最多报告七个问题并附上证据，在你同意之前不会做任何修改。选一种语言安装：

```bash
git clone https://github.com/Dabendi/claude-code-best-practices-2027.git
cd claude-code-best-practices-2027
mkdir -p ~/.claude/skills
cp -R skill/claude-code-best-practices ~/.claude/skills/
```

如果装过 2026 版，请先删除 `~/.claude/skills/` 里的旧目录，以免留下过时的文件。然后在你的项目里运行：

```text
/claude-code-best-practices quick    # 只出报告
/claude-code-best-practices          # 出报告，再修复你同意的问题
/claude-code-best-practices global   # 审查 ~/.claude
```

## 参与贡献

欢迎指正。每个结论请附上来源链接，注明阅读日期，并同时更新两种语言。

```bash
npm install
npm test
npm run check:links
npm run build
```

`npm test` 运行 hook、审查脚本和文档的检查。`npm run build` 生成两份 PDF，需要 Chrome 或 Edge。

## 关于本指南

本指南由 AI 根据公开资料撰写，可能有错，依赖某个细节之前请先查官方文档。它与 Anthropic 没有隶属或背书关系。“Claude”和“Claude Code”是 Anthropic PBC 的商标。

代码采用 [MIT 许可证](LICENSE)，文字采用 [CC BY 4.0](LICENSE-CC-BY-4.0.txt)，署名请写 Jonah Wade 的 “Claude Code Best Practices 2027”。与 2026 版的差别见[更新记录](CHANGELOG.md)。
