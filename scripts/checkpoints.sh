#!/bin/bash
# 管理检查点

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CHECKPOINT_DIR="$PROJECT_ROOT/.agent-state/checkpoints"

ACTION=${1:-list}

case "$ACTION" in
    list)
        echo "💾 检查点列表"
        echo "================================"
        echo ""

        if [ ! -d "$CHECKPOINT_DIR" ] || [ -z "$(ls -A "$CHECKPOINT_DIR" 2>/dev/null)" ]; then
            echo "  暂无检查点"
            exit 0
        fi

        for checkpoint in $(ls -t "$CHECKPOINT_DIR"/checkpoint_*.json); do
            ID=$(jq -r '.id' "$checkpoint")
            TIMESTAMP=$(jq -r '.timestamp' "$checkpoint")
            DESC=$(jq -r '.description // "无描述"' "$checkpoint")

            echo "📌 $ID"
            echo "   时间: $TIMESTAMP"
            echo "   描述: $DESC"
            echo ""
        done
        ;;

    show)
        CHECKPOINT_ID=$2
        if [ -z "$CHECKPOINT_ID" ]; then
            echo "❌ 请指定检查点 ID"
            echo "用法: ./scripts/checkpoints.sh show <checkpoint_id>"
            exit 1
        fi

        CHECKPOINT_FILE="$CHECKPOINT_DIR/$CHECKPOINT_ID.json"
        if [ ! -f "$CHECKPOINT_FILE" ]; then
            echo "❌ 检查点不存在: $CHECKPOINT_ID"
            exit 1
        fi

        echo "📌 检查点详情: $CHECKPOINT_ID"
        echo "================================"
        jq '.' "$CHECKPOINT_FILE"
        ;;

    *)
        echo "用法: ./scripts/checkpoints.sh [list|show] [checkpoint_id]"
        echo ""
        echo "命令:"
        echo "  list          列出所有检查点"
        echo "  show <id>     显示检查点详情"
        ;;
esac
