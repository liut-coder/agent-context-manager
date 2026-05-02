# 快速安装指南

## 在新服务器上安装

### 方式 1: 使用 SSH (推荐)

```bash
# 1. 克隆仓库
git clone git@github.com:liut-coder/agent-context-manager.git

# 2. 进入目录
cd agent-context-manager

# 3. 初始化
./scripts/init.sh

# 4. 测试
./scripts/status.sh
```

### 方式 2: 使用 HTTPS

```bash
# 1. 克隆仓库
git clone https://github.com/liut-coder/agent-context-manager.git

# 2. 进入目录
cd agent-context-manager

# 3. 初始化
./scripts/init.sh

# 4. 测试
./scripts/status.sh
```

## 依赖检查

确保系统已安装以下工具：

```bash
# 检查 Python
python3 --version  # 需要 3.8+

# 检查 jq (JSON 处理工具)
jq --version

# 如果没有 jq，安装它
# Ubuntu/Debian
sudo apt-get install jq

# CentOS/RHEL
sudo yum install jq

# macOS
brew install jq
```

## 快速测试

```bash
# 运行完整演示
./demo.sh

# 或者手动测试
python3 agent-context.py save --task "测试任务"
./scripts/status.sh
```

## 配置 SSH 密钥 (如果使用 SSH 方式)

如果你还没有配置 GitHub SSH 密钥：

```bash
# 1. 生成 SSH 密钥
ssh-keygen -t ed25519 -C "your_email@example.com"

# 2. 查看公钥
cat ~/.ssh/id_ed25519.pub

# 3. 将公钥添加到 GitHub
# 访问: https://github.com/settings/keys
# 点击 "New SSH key"
# 粘贴公钥内容

# 4. 测试连接
ssh -T git@github.com
```

## 集成到项目

### 方式 1: 直接使用

```bash
# 在你的项目目录中
cd /path/to/your/project

# 克隆到子目录
git clone git@github.com:liut-coder/agent-context-manager.git .agent-manager

# 初始化
.agent-manager/scripts/init.sh

# 使用
python3 .agent-manager/agent-context.py save --task "你的任务"
```

### 方式 2: 符号链接

```bash
# 克隆到全局位置
cd ~
git clone git@github.com:liut-coder/agent-context-manager.git

# 在项目中创建符号链接
cd /path/to/your/project
ln -s ~/agent-context-manager/agent-context.py .
ln -s ~/agent-context-manager/scripts .agent-scripts

# 使用
python3 agent-context.py save --task "你的任务"
```

### 方式 3: 添加到 PATH

```bash
# 克隆到全局位置
cd /opt
sudo git clone git@github.com:liut-coder/agent-context-manager.git

# 添加到 PATH
echo 'export PATH="/opt/agent-context-manager:$PATH"' >> ~/.bashrc
source ~/.bashrc

# 在任何目录使用
agent-context.py save --task "你的任务"
```

## 配置 Claude Code 集成

在你的项目中创建 `.claude/settings.json`：

```json
{
  "hooks": {
    "onStart": "/path/to/agent-context-manager/scripts/resume.sh",
    "onExit": "python3 /path/to/agent-context-manager/agent-context.py save --interrupted"
  }
}
```

## 更新到最新版本

```bash
cd agent-context-manager
git pull origin main
```

## 卸载

```bash
# 删除项目目录
rm -rf agent-context-manager

# 如果添加了 PATH，从 ~/.bashrc 中删除相关行
```

## 故障排查

### 问题: 权限错误

```bash
# 确保脚本有执行权限
chmod +x scripts/*.sh agent-context.py
```

### 问题: jq 命令未找到

```bash
# 安装 jq
sudo apt-get install jq  # Ubuntu/Debian
sudo yum install jq      # CentOS/RHEL
brew install jq          # macOS
```

### 问题: Python 版本过低

```bash
# 检查版本
python3 --version

# 如果低于 3.8，需要升级 Python
```

## 获取帮助

- 查看文档: `cat README.md`
- 快速参考: `cat QUICK_REFERENCE.md`
- 使用指南: `cat docs/usage.md`
- 测试报告: `cat TEST_REPORT.md`
- GitHub Issues: https://github.com/liut-coder/agent-context-manager/issues
