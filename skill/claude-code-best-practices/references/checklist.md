# 检查细则

每项给出：**通过标准 / 怎么验证 / 不通过时改在哪里 / 严重度**。
只报告实际有证据的问题；不要因为“理论上可能”就列一条。

## 1. 验证命令（P0）

**通过标准**：仓库里至少有一条真实可运行的 pass/fail 命令，能检查改动的正确性；并且能只跑单个测试文件。

**验证**：
- 从 `package.json` scripts、`Makefile`、`pyproject.toml`、`go.mod`、`Cargo.toml` 或 CI 配置里找 test / lint / typecheck / build 命令。
- 实际运行一次（或至少 `--help` / dry-run），确认命令存在。
- 检查 CLAUDE.md 是否记录了它。

**修复**：把命令写进 CLAUDE.md 的 `# Commands`；若希望强制，加 Stop hook。没有测试就选 build / typecheck / lint / 一个 smoke 脚本，**不要新建测试套件**。

## 2. CLAUDE.md 存在且精简（P1）

**通过标准**：根 CLAUDE.md 存在，≤200 行（目标 50–80）；只包含 Claude 读代码读不到的事实；没有架构综述、文件布局、通用编码常识。

**验证**：
- `wc -l` 每个 CLAUDE.md。
- 逐段问两个问题：Claude 读代码能发现吗？它真的会去看吗？两个都是“是”就是可删内容。
- 是否出现“本项目采用 MVC 架构”“目录结构如下”这类描述。
- 是否出现长流程（超过约 10 行步骤）。

**修复**：先给删除清单，再改；保留用户原有措辞和团队事实。个人偏好移到 `CLAUDE.local.md` 并 gitignore。

## 3. 验证命令已入库（P0）

**通过标准**：第 1 项找到的命令出现在 CLAUDE.md 里，且是可直接复制的形式（不是“跑一下测试”）。

**修复**：加到 `# Commands`，包含单文件测试的写法。

## 4. 完成由 harness 把关（P1）

**通过标准**：有 Stop hook 跑 typecheck/lint/关键测试，退出码 2 阻止结束；或用户明确选择不做，并有其他强制检查（CI、pre-commit）。

**验证**：
- 读 `.claude/settings.json` / `.claude/settings.local.json` 的 `hooks.Stop`。
- 检查命令是否真的会失败（不是永远 `exit 0`）。
- 是否把编译器输出重定向到 stderr（否则 Claude 看不到原因）。

**修复**：用 `references/templates.md` 的 Stop hook 模板；合并进现有 hooks，不覆盖。CI 不能替代会话内闭环，但可以作为最后一层。

## 5. 敏感与生成文件（P0）

**通过标准**：`permissions.deny` 覆盖 `.env*`、`secrets/**`、密钥文件、生成目录（如 `src/gen/**`、`dist/**`）。

**验证**：
- `jq '.permissions.deny' .claude/settings.json`。
- 仓库里是否存在这些路径（`audit.sh` 只列名字）。
- 是否只依赖 CLAUDE.md 里的“不要读 .env”——那是非确定性。

**修复**：加 deny 规则；安全敏感项目建议同时开 `/sandbox`。提醒：Read 规则拦不住脚本内打开文件，sandbox 才是 OS 级边界。

## 6. “每次 X 后做 Y”（P1）

**通过标准**：格式化、lint、license header 等“每次编辑后必须发生”的动作由 PostToolUse hook 执行，而不是 CLAUDE.md 里的祈使句。

**验证**：在 CLAUDE.md 搜索 always / every time / 每次 / 必须；检查 hooks 是否覆盖。

**修复**：加 `PostToolUse` matcher `Edit|Write` 的 command hook；从 CLAUDE.md 删除对应句子。

## 7. 局部规则已限定（P2）

**通过标准**：只影响部分目录/文件类型的规则在 `.claude/rules/*.md` 中，带 `paths:` 过滤；不是常驻 CLAUDE.md。

**验证**：读 rules frontmatter；没有 `paths:` 的 rule 等价于 CLAUDE.md，只适合真正全局的约束。

**修复**：加 `paths:`；跨目录的横切约束也优先用 path-scoped rule，而不是多个子目录 CLAUDE.md。

## 8. 流程已外置（P2）

**通过标准**：发版、事故处理、review 流程等超过约 10 行的步骤在 `.claude/skills/<name>/SKILL.md`；有副作用的流程设置 `disable-model-invocation: true`。

**验证**：CLAUDE.md 里是否有编号步骤；`.claude/skills/` 是否存在；skill frontmatter 是否合理。

**修复**：迁移到 skill，保留触发条件在 description；CLAUDE.md 只留一句“发版见 /release skill”之类的指路（可选）。

## 9. 子代理受限（P2）

**通过标准**：reviewer / 探索型 subagent 只给必要工具（通常 `Read, Grep, Glob`）；简单任务指定 `model: haiku`；要求返回短摘要。

**验证**：读 `.claude/agents/*.md` frontmatter 的 `tools:`、`model:`。

**修复**：限制工具和模型；把“只读”从提示词请求变成 harness 强制。

## 10. 无人值守有上限（P1）

**通过标准**：`claude -p` 脚本带 `--allowedTools`、`--permission-mode dontAsk`、`--max-turns` 或 `--max-budget-usd`；有明确的完成条件与人工审批点。

**验证**：搜索仓库里的 `claude -p`、CI 任务、`/schedule` 配置；检查是否有裸跑。

**修复**：补参数；先拿 3 个样本试跑；给不可逆动作加人工 merge/approve。

## 配置卫生

- **hooks 合并**：已有事件数组是否被整个替换？新 hook 是否只是追加？
- **个人配置未提交**：`.claude/settings.local.json`、`CLAUDE.local.md` 是否在 `.gitignore`。
- **凭证**：提交的配置里是否出现 token、API key、`.env` 内容。发现即停止并告知用户，不要复制。
- **复审周期**：配置是否超过 3–6 个月没动；是否还在为旧模型能力打补丁（例如“每次重构必须拆成单文件”）。
- **强制集合规模**：hook + deny 规则是否超过约 10 条；超过时逐条问“有没有例外”，有例外的移回 CLAUDE.md。

## 评分口径

- **P0**：缺了会让 Claude 交出错误结果或越过安全边界。
- **P1**：会显著增加返工、token 或人工干预。
- **P2**：结构不理想，但当前可用。

报告最多 7 条；P0 必须全部出现，其余按杠杆取。
