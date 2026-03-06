# 质量门禁说明

> `scripts/gate` 的检查项目、适配方法和扩展指南。

---

## 门禁原则

- **一个脚本搞定所有检查**——不搞多套系统
- **门禁不过 = 不提交**——没有例外
- **自动检测项目类型**——无需手动配置
- **支持 `--strict` 模式**——CI 场景下首个失败即停

---

## 检查项一览

### 通用检查（所有项目）

| 检查 | 目的 | 检测方式 |
|------|------|---------|
| secrets-scan | 防止 API keys/passwords 泄露 | grep 正则匹配 secret patterns |
| no-env-files | 防止 .env 文件被提交 | find .env 文件（排除 .env.example） |
| shellcheck | Shell 脚本质量 | shellcheck 静态分析 |

### TypeScript 项目

| 检查 | 目的 | 工具 |
|------|------|------|
| eslint | 代码风格和潜在问题 | eslint（需项目内安装） |
| typecheck | 类型安全 | tsc --noEmit |
| test | 功能正确性 | vitest run 或 jest |

### Python 项目

| 检查 | 目的 | 工具 |
|------|------|------|
| ruff | Lint + 格式 | ruff check |
| mypy | 类型检查 | mypy |
| pytest | 测试 | pytest |

### Rust 项目

| 检查 | 目的 | 工具 |
|------|------|------|
| clippy | Lint | cargo clippy |
| test | 测试 | cargo test |

---

## 用法

```bash
# 标准模式：跑所有检查，最后汇总
./scripts/gate

# 严格模式：首个失败即停（适合 pre-commit hook）
./scripts/gate --strict
```

### 输出示例

```
================================
 Quality Gate
================================
检测到技术栈: typescript

[通用检查]
  secrets-scan        PASS
  no-env-files        PASS
  shellcheck          PASS

[typescript 检查]
  eslint              PASS
  typecheck           PASS
  test                PASS

================================
结果: 6/6 通过
所有检查通过！
```

---

## 项目类型自动检测

gate 脚本通过检查项目根目录的配置文件来判断技术栈：

| 文件 | 检测为 |
|------|--------|
| `tsconfig.json` 或 `package.json` | TypeScript |
| `pyproject.toml` 或 `requirements.txt` | Python |
| `Cargo.toml` | Rust |
| 以上都没有 | Shell（仅跑通用检查） |

---

## 添加项目特定检查

如果默认检查不够，可以在项目的 `scripts/gate` 中添加自定义检查：

```bash
# 在 gate 脚本的"技术栈特定检查"区域添加：

# 例：检查 TODO 数量不超过 20 个
run_check "todo-limit" "test $(grep -r 'TODO' src/ | wc -l) -lt 20"

# 例：检查没有 console.log
run_check "no-console-log" "! grep -rn 'console.log' src/ --include='*.ts' | grep -v '.test.ts'"

# 例：检查文件大小
run_check "file-size" "! find src/ -name '*.ts' -size +500l | head -1 | grep -q '.'"
```

---

## Pre-commit Hook

setup 脚本会自动安装 pre-commit hook，在每次 `git commit` 前运行 `./scripts/gate --strict`。

如果需要临时跳过（不推荐）：
```bash
git commit --no-verify -m "wip: temporary skip"
```

但请记住：**门禁是为了保护你**。跳过它意味着你承担了全部风险。

---

## 常见问题

### Q: 门禁太慢了怎么办？
- 大部分检查应该在 10 秒内完成
- 如果测试太慢，考虑只跑变动相关的测试
- `--strict` 模式会在首个失败时提前退出，更快

### Q: 某个检查误报怎么办？
- 先确认是不是真的误报
- 如果确认是误报，修改 gate 脚本排除特定 pattern
- 不要关掉整个检查

### Q: 怎么添加新技术栈支持？
在 gate 脚本的 `detect_stack()` 函数中添加检测逻辑，然后在 `case` 语句中添加对应的检查。
