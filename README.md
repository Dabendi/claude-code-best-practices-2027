# Claude Code 最佳实践（2026）

基于 Anthropic 官方文档与官方博客整理的精要、决策框架与落地清单。

## 文件

| 文件 | 说明 |
|---|---|
| `Claude-Code-Best-Practices-2026.pdf` | 16 页排版稿，适合阅读与分享 |
| `best-practices.html` | PDF 的源文件（HTML + CSS），可修改后重新渲染 |

## 重新生成 PDF

```bash
cd ~/Documents/claude-code-best-practices
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --disable-gpu --no-pdf-header-footer \
  --user-data-dir=/tmp/cc-pdf-profile \
  --print-to-pdf="Claude-Code-Best-Practices-2026.pdf" \
  "file://$PWD/best-practices.html"
```

页面为 A4，正文使用 PingFang SC；修改 HTML 后重新执行即可。

## 配套 skill

路径：`~/.claude/skills/claude-code-best-practices/`

在任意仓库中运行：

```text
/claude-code-best-practices
```

它会：

1. 用只读脚本收集仓库事实（CLAUDE.md 行数、验证命令、hooks、权限、rules、skills、生成目录等）；
2. 按 P0/P1/P2 给出最多 7 条高杠杆问题及证据；
3. 按“验证闭环 → 信息 → 护栏 → 作用域 → 成本”的顺序，在你确认后应用改动；
4. 用 `jq`、实际命令和 `git diff` 验证结果。

也可以直接用自然语言触发，例如“帮我审查这个项目的 Claude Code 配置”“精简 CLAUDE.md”“加一个 Stop hook”。

## 来源

- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices)
- [Steering Claude Code: when to use CLAUDE.md, skills, hooks, rules, subagents and more](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more)
- [How Claude Code works in large codebases](https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start)

## 说明

- 本文是官方资料的精要整理，不是官方译本；具体行为以官方文档为准。
- 仓库与 PDF 不包含任何凭证、token 或私有配置。
