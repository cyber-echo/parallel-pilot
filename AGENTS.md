# AGENTS.md — AI Agent 协作手册

> 集中式 agent 规范。项目级 CLAUDE.md 应指向此文件。
> 基于 Peter Steinberger 的一手实践提炼。

---

## 1. Safety & Git

### 默认行为
- **只读优先**：先读代码、跑测试、看日志，理解后再改
- **最小改动**：只改必要的，不顺手重构无关代码
- **爆炸半径评估**：改动前评估影响范围，跨模块改动需人确认

### Git 规范
- **Conventional Commits**：
  - `feat:` — 新功能
  - `fix:` — 修 bug
  - `docs:` — 仅文档
  - `refactor:` — 不改行为的重构
  - `chore:` — 构建、依赖、配置
  - `test:` — 仅测试
- **Commit message**：简洁、英文、现在时（如 `feat: add user auth`）
- **直推 main**：不创建分支，不搞 PR，向前修复
- **Commit 是沟通渠道**：多 agent 并行时，commit message 告诉其他 agent 你改了什么

### 绝对禁止
- `git push --force` — 永远不要
- `git reset --hard` — 用 `git stash` 或 `git revert` 代替
- `git rebase -i` — 不需要，直推 main
- 删除他人正在编辑的文件
- 提交包含 secrets 的文件（.env、API keys、tokens）

---

## 2. Development Standards

### 代码质量
- **文件 <500 行**：超过就拆分，单一职责
- **函数 <50 行**：超过就提取子函数
- **严格类型**：TypeScript 项目用 `strict: true`，bash 用 `set -euo pipefail`
- **命名自解释**：变量和函数名要能读懂，减少注释需求
- **无死代码**：定期用 knip 清理未使用的导出

### 测试
- **测试跟着实现写**：同一上下文、同一会话，不要"回头补"
- **测试放在实现旁边**：`foo.ts` 对应 `foo.test.ts`
- **测试覆盖行为**：测 what，不测 how
- **不 mock 除非必要**：优先用真实依赖

### 质量门禁
- 每次提交前运行 `./scripts/gate`（或项目自己的门禁脚本）
- 门禁不过 = 不提交
- 门禁脚本是唯一的检查入口，不搞多套检查系统
- 门禁包含：lint + typecheck + test + secrets scan

### 重复代码
- 定期用 jscpd 扫描重复代码
- 重复 >5 行且出现 >2 次 → 提取为共享函数
- 20% 时间用于重构 agent 生成的代码

---

## 3. Documentation

### 原则
- **改代码 = 改文档**：API 变了就更新 README，配置变了就更新注释
- **注释仅在不自明时**：好的代码自己会说话
- **Progressive Disclosure**：
  - CLAUDE.md 精简（<150 行），告诉 AI 去哪找信息
  - AGENTS.md 详细但按需引用
  - 不在规则文件里堆砌所有信息

### CLAUDE.md 结构（推荐）
```
1. Quick Reference — 常用命令（3-5 行）
2. 项目结构 — 目录说明（5-10 行）
3. 规则 — 技术约束 + Git + 代码风格
4. 当前焦点 — 本周重点任务
5. 禁止事项 — 明确的 don't
6. 指向 AGENTS.md — 详细手册入口
```

### Commit 作为文档
- git log 是最好的审计日志
- 每个 commit message 都应该是有意义的
- 不需要额外的审计日志系统

---

## 4. Tools

### 核心原则
- **CLI first**：命令行工具优先，不用 MCP
- **bash > 框架**：一个 bash 脚本 > 一个 npm 包
- **标准 Unix 工具**：grep, sed, awk, jq, curl, git — 已经够用
- **无外部依赖**：脚本不依赖 pip/npm 安装

### 推荐工具栈
```
代码质量    eslint + tsc + vitest（TS 项目）
            shellcheck（bash 脚本）
重复检测    jscpd
死代码      knip
Secrets     grep + 正则 pattern matching
Git         标准 git CLI
终端        Ghostty + ZSH
AI Agent    claude CLI（多终端并行）
```

### 不使用
- MCP servers — 复杂度收益比不合适
- Task runners（make, just, nx）— bash 脚本更透明
- CI/CD 复杂流水线 — 本地门禁 + 直推 main
- 向量数据库 — 模型的搜索能力已足够

---

## 5. Critical Thinking

### 爆炸半径评估
每次改动前问自己：
1. **影响范围**：这个改动影响多少文件？跨几个模块？
2. **可逆性**：改错了能轻松回退吗？
3. **副作用**：会破坏其他 agent 正在做的工作吗？
4. **依赖链**：有多少下游代码依赖我要改的部分？

评估结果决定行动：
- 低风险（1-2 文件，单模块）→ 直接改
- 中风险（3-5 文件，跨模块）→ 小步提交，每步验证
- 高风险（>5 文件，核心模块）→ 先跟人确认

### 卡住策略
- **卡住 3 次换策略**：同一个方法试了 3 次不行，换一个方法
- **不钻牛角尖**：不在一个方案上死磕超过 20 分钟
- **Fix forward**：出了问题向前修，不回滚
- **重开会话**：上下文污染太严重时，直接开新会话

### 质疑与验证
- 不盲信 AI 生成的代码，跑测试验证
- 不盲信框架文档，写小 demo 验证假设
- 不盲信"最佳实践"，关注具体场景

---

## 6. Multi-Agent Coordination

### 并行原则
- **真正的并行 = 多个终端**：每个终端一个 claude 会话，不是子进程
- **不同 agent 改不同文件**：避免合并冲突的最好方法
- **Commit message 是沟通渠道**：其他 agent 通过 git log 知道你在做什么
- **任务粒度 20-40 分钟**：太大拆开，太小合并

### Agent 数量选择
```
简单任务（typo fix、docs update）      → 1 agent
中等任务（feature、bugfix）            → 2-3 agents
大型重构（跨模块、架构调整）            → 3-5 agents（需严格分工）
极限并行（独立组件开发）                → 5-8 agents（每个 agent 一个独立组件）
```

### 冲突避免
1. **文件级分工**：每个 agent 负责不同的文件/模块
2. **频繁提交**：小步快跑，减少冲突窗口
3. **提交前 pull**：`git pull --rebase` 获取最新
4. **发现冲突立即解决**：不积压

### 终端管理
- 用 `pp` 命令设置终端标题，标识每个 agent 的任务
- 用 `pp-status` 查看所有运行中的 claude 进程
- 用 Ghostty 的标签页区分不同 agent

---

## 7. Workflow Patterns

### Feature（新功能）
```
1. 理解需求 → 读相关代码
2. 设计方案 → 评估爆炸半径
3. 实现 → 小步提交
4. 测试 → 同上下文写测试
5. 门禁 → ./scripts/gate
6. 提交 → feat: <description>
```

### Bugfix（修 bug）
```
1. 复现问题 → 写失败测试
2. 定位根因 → 读代码、加日志
3. 修复 → 最小改动
4. 验证 → 失败测试变绿
5. 门禁 → ./scripts/gate
6. 提交 → fix: <description>
```

### Refactor（重构）
```
1. 确认行为 → 确保现有测试通过
2. 小步重构 → 每步不改行为
3. 验证 → 每步后跑测试
4. 门禁 → ./scripts/gate
5. 提交 → refactor: <description>
```

### Cleanup（清理）
```
1. 扫描 → jscpd 查重复、knip 查死代码
2. 清理 → 删除未使用代码、合并重复
3. 验证 → 跑测试确认没有破坏
4. 门禁 → ./scripts/gate
5. 提交 → chore: <description>
```

---

## 附录：Peter 的关键语录

> "Just talk to it." — 不需要复杂的 prompt 工程
>
> "The model is the product." — 不需要在模型外面套壳
>
> "I commit directly to main. Fix forward." — 简化流程
>
> "20% of my time is refactoring AI-generated code." — 质量需要人守
>
> "CLAUDE.md should be ~150 lines. Tell the AI where to find info,
>  don't dump everything in." — Progressive Disclosure
