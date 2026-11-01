# Claude Code 最佳实践（2026）

[English](README.md) | **简体中文**

> 由 AI 创作的 Anthropic Claude Code 官方最佳实践中文精要（2026）。
>
> 在线仓库：<https://github.com/Dabendi/claude-code-best-practices-2026>

> **AI 创作声明**
>
> 本仓库的文档（PDF、HTML、README）与配套 skill 均由 **AI 创作**。内容基于 Anthropic 公开资料，但可能存在错误、遗漏或过时；使用前请核对官方文档与实际代码。本项目与 Anthropic 没有隶属、赞助或背书关系。

基于 Anthropic 官方文档与官方博客整理的精要、决策框架与落地清单。内容覆盖验证闭环、CLAUDE.md 与 path-scoped rules、hooks 与权限、skills/subagents、会话引导、无人值守、大代码库，以及官方明确说“已经过时”的旧建议。

## 仓库内容

| 路径 | 说明 |
|---|---|
| `Claude-Code-Best-Practices-2026-zh.pdf` | 16 页中文版 |
| `Claude-Code-Best-Practices-2026-en.pdf` | 18 页英文版 |
| `best-practices-zh.html` | 中文 PDF 源文件 |
| `best-practices-en.html` | 英文 PDF 源文件 |
| `skill/claude-code-best-practices/` | 中文 skill：审查并改进项目的 harness |
| `skill/claude-code-best-practices-en/` | 英文版 skill |
| `scripts/build-pdfs.sh` | 从 HTML 重新生成两版 PDF |
| `LICENSE` | 代码部分：MIT |
| `LICENSE-CC-BY-4.0.txt` | 文档内容：CC BY 4.0 |

## 阅读或下载

- [中文 PDF](Claude-Code-Best-Practices-2026-zh.pdf)
- [英文 PDF](Claude-Code-Best-Practices-2026-en.pdf)

或者克隆后本地打开：

```bash
git clone https://github.com/Dabendi/claude-code-best-practices-2026.git
cd claude-code-best-practices-2026
open Claude-Code-Best-Practices-2026-zh.pdf
```

## 重新生成 PDF

两版都由 HTML 通过 headless Chrome 渲染：

```bash
./scripts/build-pdfs.sh
```

如果 Chrome 不在 macOS 默认路径：

```bash
CHROME=/path/to/chrome ./scripts/build-pdfs.sh
```

中文版使用 PingFang SC，并以 Noto Sans CJK 兜底；英文版使用系统无衬线字体栈。

## 安装 skill

两个 skill 相互独立。安装你需要的语言版本，或两个都装：

```bash
mkdir -p ~/.claude/skills
cp -R skill/claude-code-best-practices ~/.claude/skills/
cp -R skill/claude-code-best-practices-en ~/.claude/skills/   # 可选英文版
```

显式调用：

```text
/claude-code-best-practices
/claude-code-best-practices-en
```

> 如果两个都安装，它们的触发描述会重叠。建议用 slash command 显式调用，或只安装常用语言，避免自动匹配歧义。

每个 skill 会：

1. 用只读脚本审查仓库（CLAUDE.md 行数、验证命令、hooks、权限、rules、skills、生成目录等）；
2. 按 P0/P1/P2 给出最多 7 条高杠杆问题，附证据，并标注修复是确定性还是提示词；
3. 按“验证闭环 → 信息 → 护栏 → 作用域 → 成本”的顺序，在你确认后应用改动；
4. 用 `jq`、项目实际命令和 `git diff` 验证结果。

模式：

```text
/claude-code-best-practices quick    # 只报告，不改文件
/claude-code-best-practices apply    # 预授权后连续应用
/claude-code-best-practices global   # 只审查 ~/.claude 全局配置
```

英文版支持同样的模式。

## 许可证

本项目采用分许可：

- **代码**（HTML/CSS 结构、构建脚本、`skill/` 中的脚本与配置模板）：[MIT](LICENSE)
- **文档内容**（README、PDF、HTML 中的正文）：[CC BY 4.0](LICENSE-CC-BY-4.0.txt)

CC BY 4.0 仅覆盖本仓库中的原创整理内容，**不覆盖** Anthropic 原始文档、商标或任何第三方材料。转载或改编时请保留署名、许可证链接，并注明是否修改。

建议署名：

> “Claude Code 最佳实践（2026）” by Jonah Wade, licensed under CC BY 4.0.
> Source: https://github.com/Dabendi/claude-code-best-practices-2026

## 免责声明

- 本文是**由 AI 创作的非官方整理资料**，与 Anthropic PBC 没有隶属、赞助或背书关系。
- 文中的命令、配置和行为描述请以官方文档与实际代码为准；AI 创作内容可能出错或过时。
- “Claude”“Claude Code”及相关标识是 Anthropic PBC 的商标；原始文档版权归 Anthropic 所有。
- 欢迎通过 issue/PR 指出错误；如果你认为某处引用或表述不当，请开 issue，我们会调整或移除。

## 来源

- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Steering Claude Code: when to use CLAUDE.md, skills, hooks, rules, subagents and more](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)
- [How Claude Code works in large codebases](https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start)

## 贡献

欢迎提 issue 或 PR。请：

- 注明信息来源和访问日期；
- 一次 PR 只做一类改动；
- 不提交任何凭证、token 或私有配置。
