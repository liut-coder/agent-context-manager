#!/bin/bash
# 查看操作历史

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
LOG_DIR="$PROJECT_ROOT/.agent-state/logs"

# 参数
DAYS=${1:-7}
TYPE=${2:-""}

echo "📜 操作历史 (最近 $DAYS 天)"
echo "================================"
echo ""

# 获取日期范围
for i in $(seq 0 $((DAYS - 1))); do
    if [[ "$OSTYPE" == "darwin"* ]]; then
        DATE=$(date -v-${i}d +%Y-%m-%d)
    else
        DATE=$(date -d "$i days ago" +%Y-%m-%d)
    fi

    LOG_FILE="$LOG_DIR/$DATE.jsonl"

    if [ -f "$LOG_FILE" ]; then
        echo "📅 $DATE"
        echo "---"

        if [ -n "$TYPE" ]; then
            # 过滤特定类型
            jq -r "select(.type == \"$TYPE\") | \"  [\(.timestamp | split(\"T\")[1] | split(\".\")[0])] \(.type): \(.data.description // .data.file // \"\")\"" "$LOG_FILE"
        else
            # 显示所有
            jq -r '"  [\(.timestamp | split("T")[1] | split(".")[0])] \(.type): \(.data.description // .data.file // "")"' "$LOG_FILE"
        fi

        echo ""
    fi
done

echo ""
echo "💡 提示:"
echo "  - 查看更多天数: ./scripts/history.sh 30"
echo "  - 过滤操作类型: ./scripts/history.sh 7 file_edit"
echo ""
