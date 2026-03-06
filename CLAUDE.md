# CLAUDE.md — parallel-pilot

> 可移植的 AI 开发工作流工具包。基于 Peter Steinberger 的一手实践。

## Quick Reference

```bash
./scripts/gate          # 质量门禁（lint + typecheck + test + secrets scan）
./scripts/gate --strict # 首个失败即停
./scripts/setup <path>  # 引导新项目
./scripts/metrics . 7   # 最近 7 天 git 统计
```

## 项目结构

```
scripts/    — 质量门禁、项目引导、指标脚本（纯 bash）
templates/  — 可复制到任意项目的模板文件
zsh/        — ZSH 终端管理函数（pp 系列命令）
docs/       — 工作流、并行执行、门禁说明
```

## 规则

### 技术约束

- **Bash-only**：所有脚本仅用 bash + 标准 Unix 工具，无外部依赖
- **文件 <500 行**：超过就拆分
- **ShellCheck 通过**：所有 bash 脚本必须通过 shellcheck

### Git 规范

- Conventional Commits：`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`
- 直推 main，不分支，向前修复
- 禁止 `--force push`、`reset --hard`、`rebase -i`

### 代码风格

- 脚本：bash strict mode（`set -euo pipefail`）
- 变量：`UPPER_CASE` 用于常量，`lower_case` 用于局部变量
- 函数：`verb_noun` 命名（如 `check_secrets`、`run_tests`）
- 每个函数加简短注释说明用途

### 文档

- 改代码必更新对应文档
- 注释仅在逻辑不自明时添加
- README 保持可一键上手

## 当前焦点

初始实现阶段。所有脚本和模板需要保持简单、可移植、无依赖。

## 详细手册

完整的 agent 协作规范请参阅 [AGENTS.md](./AGENTS.md)。

## 禁止事项

- 不引入 Python/Node.js 依赖
- 不使用 MCP
- 不搞子进程编排并行
- 不搞任务管理系统
- 不搞 RAG/向量数据库
- 不搞分支/PR 工作流
