#!/bin/bash
# 示例：基本使用流程

set -e

echo "🎯 Agent Context Manager 使用示例"
echo "================================"
echo ""

# 1. 初始化
echo "步骤 1: 初始化系统"
./scripts/init.sh
echo ""

# 2. 保存上下文
echo "步骤 2: 保存当前上下文"
python3 agent-context.py save --task "实现用户认证功能"
echo ""

# 3. 创建检查点
echo "步骤 3: 创建检查点"
python3 agent-context.py checkpoint --desc "完成登录接口"
echo ""

# 4. 记录操作
echo "步骤 4: 记录文件修改操作"
python3 agent-context.py log file_edit --data '{"file": "src/auth.py", "description": "添加登录验证"}'
echo ""

# 5. 查看状态
echo "步骤 5: 查看当前状态"
./scripts/status.sh
echo ""

# 6. 查看历史
echo "步骤 6: 查看操作历史"
./scripts/history.sh 1
echo ""

# 7. 恢复上下文
echo "步骤 7: 模拟恢复场景"
./scripts/resume.sh
echo ""

echo "✨ 示例完成！"
