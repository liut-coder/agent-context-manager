#!/bin/bash
# 一键部署脚本 - 用于推送更新到 GitHub

set -e

echo "╔════════════════════════════════════════════════════════════╗"
echo "║        Agent Context Manager - 一键部署脚本                ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 检查是否在项目根目录
if [ ! -f "agent-context.py" ]; then
    echo -e "${RED}❌ 错误: 请在项目根目录运行此脚本${NC}"
    exit 1
fi

# 1. 清理运行时文件
echo -e "${BLUE}▶ 步骤 1: 清理运行时文件${NC}"
rm -rf .agent-state src/__pycache__ *.pyc
echo -e "${GREEN}✅ 清理完成${NC}"
echo ""

# 2. 检查 Git 状态
echo -e "${BLUE}▶ 步骤 2: 检查 Git 状态${NC}"
if [ -z "$(git status --porcelain)" ]; then
    echo -e "${YELLOW}⚠️  没有需要提交的更改${NC}"
    echo ""
    read -p "是否继续推送? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "取消部署"
        exit 0
    fi
else
    echo -e "${GREEN}✅ 发现更改${NC}"
    git status --short
fi
echo ""

# 3. 添加所有更改
echo -e "${BLUE}▶ 步骤 3: 添加更改到暂存区${NC}"
git add -A
echo -e "${GREEN}✅ 已添加所有更改${NC}"
echo ""

# 4. 提交更改
echo -e "${BLUE}▶ 步骤 4: 提交更改${NC}"
if [ -z "$1" ]; then
    # 没有提供提交信息，使用默认信息
    COMMIT_MSG="chore: 更新项目文件 ($(date '+%Y-%m-%d %H:%M:%S'))"
else
    COMMIT_MSG="$1"
fi

echo "提交信息: $COMMIT_MSG"
git commit -m "$COMMIT_MSG" || {
    echo -e "${YELLOW}⚠️  没有需要提交的更改或提交失败${NC}"
}
echo ""

# 5. 推送到 GitHub
echo -e "${BLUE}▶ 步骤 5: 推送到 GitHub${NC}"
BRANCH=$(git branch --show-current)
echo "当前分支: $BRANCH"

git push origin $BRANCH
echo -e "${GREEN}✅ 推送成功${NC}"
echo ""

# 6. 显示远程仓库信息
echo -e "${BLUE}▶ 步骤 6: 部署完成${NC}"
REMOTE_URL=$(git remote get-url origin)
echo "远程仓库: $REMOTE_URL"
echo ""

# 7. 显示最新提交
echo -e "${BLUE}最新提交:${NC}"
git log -1 --oneline
echo ""

echo "╔════════════════════════════════════════════════════════════╗"
echo "║                    🎉 部署完成！                           ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📦 GitHub 仓库: https://github.com/liut-coder/agent-context-manager"
echo ""
echo "💡 在另一台服务器上使用:"
echo "   git clone git@github.com:liut-coder/agent-context-manager.git"
echo "   cd agent-context-manager"
echo "   ./scripts/init.sh"
echo ""
