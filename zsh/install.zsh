#!/usr/bin/env zsh
# 一键安装 parallel-pilot ZSH 函数到 ~/.zshrc
set -euo pipefail

SCRIPT_DIR="${0:a:h}"
PP_ROOT="${SCRIPT_DIR:h}"
SOURCE_LINE="source \"${PP_ROOT}/zsh/parallel-pilot.zsh\""
EXPORT_LINE="export PP_ROOT=\"${PP_ROOT}\""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "================================"
echo " parallel-pilot ZSH 安装"
echo "================================"

# 检查是否已安装
if grep -q "parallel-pilot.zsh" ~/.zshrc 2>/dev/null; then
  echo -e "${YELLOW}已安装，跳过${NC}"
  echo "如需重新安装，请先从 ~/.zshrc 中删除相关行"
  return 0 2>/dev/null || exit 0
fi

# 添加到 .zshrc
{
  echo ""
  echo "# parallel-pilot: AI 开发工作流"
  echo "$EXPORT_LINE"
  echo "$SOURCE_LINE"
} >> ~/.zshrc

echo -e "${GREEN}已添加到 ~/.zshrc${NC}"
echo ""
echo "可用命令："
echo "  pp <task>           — 启动 claude 会话"
echo "  pp-parallel <n>     — 并行启动 N 个 agent"
echo "  pp-gate [--strict]  — 运行质量门禁"
echo "  pp-metrics [days]   — 查看 git 指标"
echo "  pp-setup            — 引导当前项目"
echo "  pp-commit <type> <msg> — Conventional Commit"
echo "  pp-status           — 查看 claude 进程"
echo ""
echo "运行以下命令立即生效："
echo "  source ~/.zshrc"

# 如果在交互式 shell 中直接 source，立即加载
if [[ -o interactive ]] 2>/dev/null; then
  source "${PP_ROOT}/zsh/parallel-pilot.zsh"
  echo -e "\n${GREEN}已加载，可以直接使用 pp 系列命令${NC}"
fi
