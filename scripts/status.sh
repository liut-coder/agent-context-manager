#!/bin/bash
# 查看当前状态

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CONTEXT_FILE="$PROJECT_ROOT/.agent-state/context.json"

if [ ! -f "$CONTEXT_FILE" ]; then
    echo "❌ 未找到上下文文件，请先运行 ./scripts/init.sh"
    exit 1
fi

echo "📊 Agent Context Manager 状态"
echo "================================"
echo ""

# 基本信息
echo "🔧 基本信息:"
jq -r '"  版本: \(.version // "未知")\n  初始化: \(.initialized // false)\n  最后更新: \(.timestamp // "未知")"' "$CONTEXT_FILE"
echo ""

# 当前任务
echo "📋 当前任务:"
CURRENT_TASK=$(jq -r '.current_task // "无"' "$CONTEXT_FILE")
echo "  $CURRENT_TASK"
echo ""

# 工作目录
echo "📁 工作环境:"
jq -r '"  工作目录: \(.working_directory // "未设置")\n  Git 分支: \(.git_branch // "未知")"' "$CONTEXT_FILE"
echo ""

# 待处理操作
echo "⏳ 待处理操作:"
PENDING_COUNT=$(jq -r '.pending_operations | length' "$CONTEXT_FILE")
if [ "$PENDING_COUNT" -gt 0 ]; then
    jq -r '.pending_operations[] | "  - \(.type): \(.description // .file) [\(.status)]"' "$CONTEXT_FILE"
else
    echo "  无"
fi
echo ""

# 检查点统计
CHECKPOINT_COUNT=$(find "$PROJECT_ROOT/.agent-state/checkpoints" -name "checkpoint_*.json" 2>/dev/null | wc -l)
echo "💾 检查点: $CHECKPOINT_COUNT 个"
echo ""

# 日志统计
LOG_COUNT=$(find "$PROJECT_ROOT/.agent-state/logs" -name "*.jsonl" 2>/dev/null | wc -l)
echo "📝 日志文件: $LOG_COUNT 个"

# 今日操作数
TODAY_LOG="$PROJECT_ROOT/.agent-state/logs/$(date +%Y-%m-%d).jsonl"
if [ -f "$TODAY_LOG" ]; then
    TODAY_OPS=$(wc -l < "$TODAY_LOG")
    echo "  今日操作: $TODAY_OPS 次"
fi
echo ""
