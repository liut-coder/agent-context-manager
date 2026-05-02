#!/bin/bash
# 恢复 Agent 上下文

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CONTEXT_FILE="$PROJECT_ROOT/.agent-state/context.json"

if [ ! -f "$CONTEXT_FILE" ]; then
    echo "❌ 未找到上下文文件，请先运行 ./scripts/init.sh"
    exit 1
fi

echo "🔍 检查未完成的工作..."
echo ""

# 读取上下文
INTERRUPTED=$(jq -r '.interrupted // false' "$CONTEXT_FILE")
CURRENT_TASK=$(jq -r '.current_task // "null"' "$CONTEXT_FILE")
PENDING_OPS=$(jq -r '.pending_operations | length' "$CONTEXT_FILE")
TIMESTAMP=$(jq -r '.timestamp // "未知"' "$CONTEXT_FILE")

if [ "$INTERRUPTED" = "true" ] || [ "$CURRENT_TASK" != "null" ] || [ "$PENDING_OPS" -gt 0 ]; then
    echo "📋 发现未完成的工作："
    echo ""
    echo "  上次活动时间: $TIMESTAMP"

    if [ "$CURRENT_TASK" != "null" ]; then
        echo "  当前任务: $CURRENT_TASK"
    fi

    if [ "$PENDING_OPS" -gt 0 ]; then
        echo "  待处理操作: $PENDING_OPS 个"
        echo ""
        echo "  操作详情:"
        jq -r '.pending_operations[] | "    - \(.type): \(.description // .file)"' "$CONTEXT_FILE"
    fi

    echo ""
    echo "💡 建议："
    echo "  1. 查看详细状态: ./scripts/status.sh"
    echo "  2. 查看操作历史: ./scripts/history.sh"
    echo "  3. 查看检查点: ./scripts/checkpoints.sh"
    echo ""
else
    echo "✅ 没有未完成的工作"
    echo ""
fi

# 显示最近的日志
LOG_FILE="$PROJECT_ROOT/.agent-state/logs/$(date +%Y-%m-%d).jsonl"
if [ -f "$LOG_FILE" ]; then
    echo "📝 今日最近操作:"
    tail -n 5 "$LOG_FILE" | jq -r '"  [\(.timestamp | split("T")[1] | split(".")[0])] \(.type): \(.data.description // .data.file // "")"'
    echo ""
fi
