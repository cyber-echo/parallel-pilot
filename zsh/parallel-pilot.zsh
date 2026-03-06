#!/usr/bin/env zsh
# parallel-pilot ZSH 函数集
# 用法: source parallel-pilot.zsh
# 提供 pp, pp-parallel, pp-gate, pp-metrics, pp-setup, pp-commit, pp-status

# parallel-pilot 安装路径
PP_ROOT="${PP_ROOT:-$HOME/Projects/parallel-pilot}"

# === pp: 启动 claude 会话 ===
# 设置终端标题，启动 claude CLI
# 用法: pp "任务描述"
pp() {
  local task="${1:-agent}"

  # 设置终端标题（兼容多种终端）
  printf '\033]0;🤖 %s\007' "$task"

  # Ghostty 特定标题设置
  if [[ -n "${GHOSTTY_RESOURCES_DIR:-}" ]]; then
    printf '\033]2;🤖 %s\007' "$task"
  fi

  echo "启动 claude 会话: $task"
  echo "---"

  # 启动 claude CLI
  if command -v claude &> /dev/null; then
    claude
  else
    echo "错误: 未找到 claude CLI"
    echo "请先安装: npm install -g @anthropic-ai/claude-code"
    return 1
  fi
}

# === pp-parallel: 并行启动多个 agent ===
# 在 Ghostty 中开新窗口/标签页
# 用法: pp-parallel <count> [task-prefix]
pp-parallel() {
  local count="${1:-3}"
  local prefix="${2:-agent}"

  if [[ $count -lt 1 ]] || [[ $count -gt 10 ]]; then
    echo "错误: agent 数量应在 1-10 之间"
    return 1
  fi

  echo "启动 $count 个并行 agent..."

  for i in $(seq 1 "$count"); do
    local title="${prefix}-${i}"

    if [[ -n "${GHOSTTY_RESOURCES_DIR:-}" ]]; then
      # Ghostty：使用 CLI 开新标签页
      # ghostty 通过 keybinding 或 shell integration 管理标签
      # 这里用 osascript 作为跨终端方案
      osascript -e "
        tell application \"Ghostty\"
          activate
          tell application \"System Events\"
            keystroke \"t\" using command down
            delay 0.3
            keystroke \"printf '\\\\033]0;🤖 ${title}\\\\007' && claude\"
            key code 36
          end tell
        end tell
      " 2>/dev/null && echo "  [$i] $title — 已启动 (Ghostty)" && continue
    fi

    if command -v osascript &> /dev/null; then
      # macOS 通用方案：用默认终端开新窗口
      osascript -e "
        tell application \"Terminal\"
          activate
          do script \"cd $(pwd) && printf '\\033]0;🤖 ${title}\\007' && claude\"
        end tell
      " 2>/dev/null && echo "  [$i] $title — 已启动 (Terminal)" && continue
    fi

    # 降级方案：后台启动（不推荐）
    echo "  [$i] $title — 请手动在新终端中运行: pp \"$title\""
  done

  echo ""
  echo "提示: 用 pp-status 查看所有运行中的 claude 进程"
}

# === pp-gate: 运行质量门禁 ===
# 用法: pp-gate [--strict]
pp-gate() {
  if [[ -f "./scripts/gate" ]]; then
    ./scripts/gate "$@"
  elif [[ -f "$PP_ROOT/scripts/gate" ]]; then
    "$PP_ROOT/scripts/gate" "$@"
  else
    echo "错误: 未找到 scripts/gate"
    echo "请先运行 pp-setup 引导项目"
    return 1
  fi
}

# === pp-metrics: 查看开发指标 ===
# 用法: pp-metrics [days]
pp-metrics() {
  local days="${1:-7}"
  if [[ -f "$PP_ROOT/scripts/metrics" ]]; then
    "$PP_ROOT/scripts/metrics" "." "$days"
  else
    echo "错误: 未找到 $PP_ROOT/scripts/metrics"
    return 1
  fi
}

# === pp-setup: 引导当前项目 ===
# 用法: pp-setup [--copy-agents]
pp-setup() {
  if [[ -f "$PP_ROOT/scripts/setup" ]]; then
    "$PP_ROOT/scripts/setup" "$(pwd)" "$@"
  else
    echo "错误: 未找到 $PP_ROOT/scripts/setup"
    return 1
  fi
}

# === pp-commit: Conventional Commit 快捷方式 ===
# 用法: pp-commit <type> <message>
# 例如: pp-commit feat "add user login"
pp-commit() {
  if [[ $# -lt 2 ]]; then
    echo "用法: pp-commit <type> <message>"
    echo "类型: feat, fix, docs, refactor, chore, test"
    return 1
  fi

  local type="$1"
  shift
  local msg="$*"

  # 验证 commit 类型
  case "$type" in
    feat|fix|docs|refactor|chore|test|style|perf|ci|build) ;;
    *)
      echo "错误: 无效的 commit 类型 '$type'"
      echo "有效类型: feat, fix, docs, refactor, chore, test, style, perf, ci, build"
      return 1
      ;;
  esac

  git add -A
  git commit -m "${type}: ${msg}"
}

# === pp-status: 查看运行中的 claude 进程 ===
# 用法: pp-status
pp-status() {
  echo "================================"
  echo " Claude 进程状态"
  echo "================================"

  local procs
  procs=$(ps aux | grep -E '[c]laude' | grep -v 'grep' || true)

  if [[ -z "$procs" ]]; then
    echo "  当前没有运行中的 claude 进程"
  else
    local count
    count=$(echo "$procs" | wc -l | tr -d ' ')
    echo "  运行中: $count 个进程"
    echo ""
    echo "$procs" | awk '{printf "  PID: %-8s CPU: %-6s MEM: %-6s\n", $2, $3, $4}'
  fi

  echo ""
}
