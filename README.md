# parallel-pilot

可移植的 AI 开发工作流工具包。基于 [Peter Steinberger](https://steipete.com) 的一手实践提炼。

**核心理念**：别搞框架，别搞编排系统。多开几个终端，写好规则文件，跑质量门禁，然后 "just talk to it"。

## 快速开始

### 1. 安装 ZSH 函数

```bash
cd ~/Projects/parallel-pilot
source zsh/install.zsh
```

### 2. 引导一个项目

```bash
# 方式一：用 setup 脚本
./scripts/setup ~/Projects/my-app

# 方式二：用 ZSH 快捷命令
cd ~/Projects/my-app
pp-setup
```

这会在目标项目中创建：

- `CLAUDE.md` — AI 协作规则（从模板生成）
- `AGENTS.md` — 完整 agent 手册（symlink 或复制）
- `.claude/settings.local.json` — Claude Code 权限配置
- `scripts/gate` — 质量门禁脚本
- `.git/hooks/pre-commit` — 自动跑门禁的 hook

### 3. 开始工作

```bash
# 启动一个 agent 会话
pp "实现用户登录"

# 或者并行启动多个
pp-parallel 3

# 查看状态
pp-status

# 跑门禁
pp-gate

# 查看指标
pp-metrics
```

## 核心组件

| 组件                     | 说明                                               |
| ------------------------ | -------------------------------------------------- |
| `AGENTS.md`              | 集中式 agent 协作手册（~400行，7大章节）           |
| `scripts/gate`           | 质量门禁（lint + typecheck + test + secrets scan） |
| `scripts/setup`          | 一键引导项目（生成规则文件 + 安装 hook）           |
| `scripts/metrics`        | 基于 git log 的开发指标                            |
| `zsh/parallel-pilot.zsh` | 终端管理函数（pp 系列命令）                        |
| `templates/`             | 可复制到任意项目的模板文件                         |

## 设计原则

| 原则                   | 实现方式                           |
| ---------------------- | ---------------------------------- |
| Bash-only，无外部依赖  | 所有脚本仅用 bash + 标准 Unix 工具 |
| 文件 <500 行           | 每个脚本 60-100 行                 |
| CLI > MCP              | 纯 CLI 工具，不使用 MCP            |
| 真正的并行 = 多终端    | ZSH 函数管理多个独立 claude 会话   |
| 质量门禁 = 一个脚本    | `scripts/gate` 替代所有复杂检查    |
| 直推 main，向前修复    | 不分支，不搞 PR 流程               |
| Progressive Disclosure | CLAUDE.md 精简，AGENTS.md 详细     |

## 文档

- [日常工作流 SOP](docs/workflow.md)
- [并行 Agent 执行指南](docs/parallel-execution.md)
- [质量门禁说明](docs/quality-gates.md)

## 刻意不做的事

| 不做             | 原因                 |
| ---------------- | -------------------- |
| 任务管理系统     | "Just talk to it"    |
| 审计日志         | git log 就是审计日志 |
| Python/Node 依赖 | Bash 更便携          |
| 子进程编排       | 多终端 > subprocess  |
| 分支/PR 工作流   | 直推 main，向前修复  |
| RAG/向量数据库   | 模型搜索能力已足够   |

## 灵感来源

- [Peter Steinberger: Shipping at Inference Speed](https://steipete.com/archive/2025/11/22/shipping-at-inference-speed-my-current-workflow/)
- [Peter Steinberger: Just Talk to It](https://steipete.com/archive/2025/10/27/just-talk-to-it/)
- [Peter's AGENTS.md Gist](https://gist.github.com/steipete/37fdf29f0f1753d571fb89ef399c8ea5)

## License

MIT
