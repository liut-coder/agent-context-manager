#!/bin/bash
# 初始化 Agent Context Manager

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "🚀 初始化 Agent Context Manager..."

# 创建必要的目录
mkdir -p "$PROJECT_ROOT/.agent-state"/{tasks,plans,checkpoints,logs}
mkdir -p "$PROJECT_ROOT/.agent-state/tasks/history"
mkdir -p "$PROJECT_ROOT/.agent-state/plans/archive"

# 创建初始上下文
if [ ! -f "$PROJECT_ROOT/.agent-state/context.json" ]; then
    cat > "$PROJECT_ROOT/.agent-state/context.json" << 'EOF'
{
  "version": "1.0.0",
  "initialized": true,
  "timestamp": "",
  "current_task": null,
  "working_directory": "",
  "git_branch": "",
  "pending_operations": [],
  "interrupted": false
}
EOF
    echo "✅ 创建初始上下文文件"
fi

# 创建任务文件
if [ ! -f "$PROJECT_ROOT/.agent-state/tasks/current.json" ]; then
    echo '{"tasks": []}' > "$PROJECT_ROOT/.agent-state/tasks/current.json"
    echo "✅ 创建任务追踪文件"
fi

# 设置脚本可执行权限
chmod +x "$SCRIPT_DIR"/*.sh 2>/dev/null || true

echo ""
echo "✨ 初始化完成！"
echo ""
echo "下一步："
echo "  - 运行 ./scripts/status.sh 查看状态"
echo "  - 运行 ./scripts/resume.sh 恢复上下文"
echo ""
