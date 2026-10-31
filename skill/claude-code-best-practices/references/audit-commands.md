# 手动审查命令

当 `scripts/audit.sh` 无法运行时，按顺序执行这些只读命令。不要读取 `.env`、密钥或凭据文件的内容。

## 仓库与改动

```bash
root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$root"
git rev-parse --abbrev-ref HEAD
git status --short
git log --oneline -5
```

## Claude 配置

```bash
find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name 'CLAUDE.md' -o -name 'CLAUDE.local.md' \) -print

for f in $(find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name 'CLAUDE.md' -o -name 'CLAUDE.local.md' \) -print); do
  echo "$(wc -l < "$f") lines  $f"
done

find .claude -maxdepth 4 -type f 2>/dev/null | sort
```

## 设置与 hooks（只输出键和规则，不输出 env 值）

```bash
for f in .claude/settings.json .claude/settings.local.json; do
  [ -f "$f" ] || continue
  echo "--- $f"
  jq -r 'keys | join(", ")' "$f" 2>/dev/null || echo "INVALID JSON"
  jq -r '(.hooks // {}) | keys | join(", ")' "$f" 2>/dev/null
  jq -r '(.permissions.deny // [])[]' "$f" 2>/dev/null
  jq -r '(.permissions.allow // [])[]' "$f" 2>/dev/null
done
```

## 项目命令

```bash
jq -r '.scripts // {} | to_entries[] | "\(.key): \(.value)"' package.json 2>/dev/null
rg -n 'pytest|vitest|jest|go test|cargo test|tsc|eslint|ruff|black' \
  package.json pyproject.toml Makefile 2>/dev/null | head -30
ls Makefile pyproject.toml go.mod Cargo.toml pnpm-workspace.yaml turbo.json nx.json 2>/dev/null
find .github/workflows -maxdepth 1 -type f 2>/dev/null
```

## 路径与敏感文件（只看名字）

```bash
find . -maxdepth 4 \( -path './.git' -o -path '*/node_modules' \) -prune -o \
  \( -name '.env' -o -name '.env.*' -o -name '*.pem' -o -name '*.key' \
     -o -name 'secrets' -o -name 'secrets.*' \) -print

for d in dist build out target coverage .next vendor src/gen gen; do
  [ -d "$d" ] && echo "generated: $d"
done
```

## Rules 的 paths

```bash
for f in .claude/rules/*.md; do
  [ -f "$f" ] || continue
  echo "--- $f"
  sed -n '1,12p' "$f"
done
```

## 用户级配置（只看键，避免泄露 token）

```bash
jq -r 'keys | join(", ")' "$HOME/.claude/settings.json" 2>/dev/null
jq -r '(.hooks // {}) | keys | join(", ")' "$HOME/.claude/settings.json" 2>/dev/null
```

## 建议的额外检查

- CLAUDE.md 是否包含“目录结构 / 架构 / 技术栈介绍” → 可删。
- CLAUDE.md 是否包含编号流程超过 10 行 → 移到 skill。
- 是否有“always / every time / 每次 / 必须”这类句子，但没有对应 hook → 判断有没有例外。
- `.claude/settings.json` 是否提交了个人绝对路径或 token → 立即停止并告知用户。
- hook 命令是否会真实失败（不是 `exit 0`）。
- Stop hook 是否把输出重定向到 stderr。
