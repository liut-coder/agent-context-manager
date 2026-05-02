#!/bin/bash
# 完整功能演示

set -e

echo "╔════════════════════════════════════════════════════════════╗"
echo "║     Agent Context Manager - 完整功能演示                  ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

step() {
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${GREEN}▶ $1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

pause() {
    echo ""
    echo -e "${YELLOW}按 Enter 继续...${NC}"
    read
}

# 1. 初始化
step "步骤 1: 初始化系统"
./scripts/init.sh
pause

# 2. 开始第一个任务
step "步骤 2: 开始第一个任务 - 实现用户认证"
python3 agent-context.py save --task "实现用户认证功能"
echo "✅ 任务已保存"
pause

# 3. 模拟文件操作
step "步骤 3: 记录文件操作"
python3 agent-context.py log file_create --data '{"file": "src/auth.py", "description": "创建认证模块"}'
python3 agent-context.py log file_edit --data '{"file": "src/auth.py", "description": "实现登录逻辑"}'
python3 agent-context.py log file_edit --data '{"file": "src/auth.py", "description": "添加密码验证"}'
echo "✅ 已记录 3 个文件操作"
pause

# 4. 创建第一个检查点
step "步骤 4: 创建检查点 - 完成登录功能"
python3 agent-context.py checkpoint --desc "完成登录功能"
echo "✅ 检查点已创建"
pause

# 5. 继续工作
step "步骤 5: 继续工作 - 实现注册功能"
python3 agent-context.py log file_edit --data '{"file": "src/auth.py", "description": "添加注册功能"}'
python3 agent-context.py log command_exec --data '{"command": "pytest tests/test_auth.py", "exit_code": 0}'
echo "✅ 已记录更多操作"
pause

# 6. 创建第二个检查点
step "步骤 6: 创建检查点 - 完成注册功能"
python3 agent-context.py checkpoint --desc "完成注册功能"
echo "✅ 检查点已创建"
pause

# 7. 查看当前状态
step "步骤 7: 查看当前状态"
./scripts/status.sh
pause

# 8. 查看操作历史
step "步骤 8: 查看操作历史"
./scripts/history.sh 1
pause

# 9. 查看检查点列表
step "步骤 9: 查看检查点列表"
./scripts/checkpoints.sh list
pause

# 10. 模拟中断
step "步骤 10: 模拟工作中断"
python3 agent-context.py save --task "正在实现密码重置功能" --interrupted
echo "✅ 已标记为中断状态"
pause

# 11. 模拟恢复
step "步骤 11: 模拟 Agent 恢复工作"
./scripts/resume.sh
pause

# 12. 继续工作
step "步骤 12: 继续完成任务"
python3 agent-context.py save --task "密码重置功能已完成"
python3 agent-context.py checkpoint --desc "完成所有认证功能"
echo "✅ 任务完成"
pause

# 13. 最终状态
step "步骤 13: 查看最终状态"
./scripts/status.sh
echo ""
echo "📊 统计信息:"
echo "  - 检查点数量: $(ls -1 .agent-state/checkpoints/checkpoint_*.json 2>/dev/null | wc -l)"
echo "  - 今日操作数: $(wc -l < .agent-state/logs/$(date +%Y-%m-%d).jsonl 2>/dev/null || echo 0)"
echo ""

# 完成
echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                    演示完成！                              ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📚 接下来你可以："
echo "  1. 查看详细文档: cat docs/usage.md"
echo "  2. 查看快速参考: cat QUICK_REFERENCE.md"
echo "  3. 查看项目总结: cat PROJECT_SUMMARY.md"
echo "  4. 查看检查点详情: ./scripts/checkpoints.sh show <checkpoint_id>"
echo ""
