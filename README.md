# Claude Code 最佳实践（2026）

> An unofficial, AI-generated Chinese summary of Anthropic's official Claude Code best practices (2026).
>
> 在线仓库：<https://github.com/Dabendi/claude-code-best-practices-2026>

> **AI 创作声明（AI-generated）**
>
> 本仓库的文档（PDF、HTML、README）与配套 skill 均由 **AI 创作**。内容基于 Anthropic 公开资料，但可能存在错误、遗漏或过时；使用前请核对官方文档与实际代码。本项目与 Anthropic 没有隶属、赞助或背书关系。

基于 Anthropic 官方文档与官方博客整理的精要、决策框架与落地清单。内容覆盖验证闭环、CLAUDE.md 与 rules、hooks 与权限、skills/subagents、会话引导、无人值守、大代码库，以及官方明确说“已经过时”的旧建议。

## 仓库结构

| 路径 | 说明 |
|---|---|
| `Claude-Code-Best-Practices-2026.pdf` | 16 页 AI 创作排版稿，适合阅读与分享 |
| `best-practices.html` | AI 创作的 PDF 源文件（HTML + CSS），可修改后重新渲染 |
| `skill/claude-code-best-practices/` | AI 创作的配套 skill：审查并改进项目的 harness |
| `LICENSE` | 代码部分：MIT |
| `LICENSE-CC-BY-4.0.txt` | 文档内容：CC BY 4.0 |

## 使用 PDF

直接下载或克隆后打开：

```bash
git clone https://github.com/Dabendi/claude-code-best-practices-2026.git
open claude-code-best-practices-2026/Claude-Code-Best-Practices-2026.pdf
```

## 重新生成 PDF

依赖 Google Chrome（macOS 路径如下；其他平台替换为对应 Chrome 可执行文件）：

```bash
cd claude-code-best-practices-2026
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --disable-gpu --no-pdf-header-footer \
  --user-data-dir=/tmp/cc-pdf-profile \
  --print-to-pdf="Claude-Code-Best-Practices-2026.pdf" \
  "file://$PWD/best-practices.html"
```

页面为 A4，正文使用 PingFang SC；修改 HTML 后重新执行即可。

## 安装配套 skill

把 `skill/claude-code-best-practices` 复制到个人 skills 目录：

```bash
mkdir -p ~/.claude/skills
cp -R skill/claude-code-best-practices ~/.claude/skills/
```

然后在任意仓库中运行：

```text
/claude-code-best-practices
```

它也支持自然语言触发，例如“审查这个项目的 Claude Code 配置”“精简 CLAUDE.md”“加一个 Stop hook”。

skill 会：

1. 用只读脚本收集仓库事实（CLAUDE.md 行数、验证命令、hooks、权限、rules、skills、生成目录等）；
2. 按 P0/P1/P2 给出最多 7 条高杠杆问题及证据；
3. 按“验证闭环 → 信息 → 护栏 → 作用域 → 成本”的顺序，在你确认后应用改动；
4. 用 `jq`、实际命令和 `git diff` 验证结果。

模式：

```text
/claude-code-best-practices quick    # 只审查报告，不改文件
/claude-code-best-practices apply    # 预授权后连续应用
/claude-code-best-practices global   # 只看 ~/.claude 的全局配置
```

## 许可证

本项目采用分许可：

- **代码**（HTML/CSS 结构、构建命令、`skill/` 中的脚本与配置模板）：[MIT](LICENSE)
- **文档内容**（README、PDF、HTML 中的正文）：[CC BY 4.0](LICENSE-CC-BY-4.0.txt)

CC BY 4.0 仅覆盖本仓库中的原创整理内容，**不覆盖** Anthropic 原始文档、商标或任何第三方材料。转载或改编时请保留署名、许可证链接，并注明是否修改。

建议署名：

> “Claude Code 最佳实践（2026）” by Jonah Wade, licensed under CC BY 4.0.
> Source: https://github.com/Dabendi/claude-code-best-practices-2026

## 免责声明

- 本文是**由 AI 创作的非官方整理资料**，与 Anthropic PBC 没有隶属、赞助或背书关系。
- 文中的命令、配置和行为描述请以官方文档与实际代码为准；官方更新后，本文可能滞后。
- “Claude”“Claude Code”及相关标识是 Anthropic PBC 的商标；原始文档版权归 Anthropic 所有。
- 欢迎通过 issue/PR 指出错误；如果你认为某处引用或表述不当，请开 issue，我们会调整或移除。

## 来源

- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Steering Claude Code: when to use CLAUDE.md, skills, hooks, rules, subagents and more](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)
- [How Claude Code works in large codebases](https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start)

## 贡献

欢迎提 issue 或 PR 修正事实、补充官方更新。请：

- 注明信息来源和访问日期；
- 一次 PR 只做一类改动；
- 不提交任何凭证、token 或私有配置。
