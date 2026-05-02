# Agent Context Manager

这是一个用于 Claude/Codex Agent 的上下文持久化和状态管理系统。

## 项目目标

实现 Agent 工作状态的持久化，使得：
1. Agent 可以随时保存和恢复工作上下文
2. Agent 异常中断后，新 Agent 可以无缝接手
3. 所有操作自动留痕，便于追溯和审计
4. 支持检查点机制，可以回滚到任意历史状态

## 快速使用

### 初始化
```bash
./scripts/init.sh
```

### 保存当前工作状态
```bash
python3 agent-context.py save --task "当前任务描述"
```

### 恢复工作
```bash
./scripts/resume.sh
```

### 查看状态
```bash
./scripts/status.sh
```

## 核心功能

### 1. 上下文管理
- 自动保存工作目录、Git 分支、当前任务等信息
- 支持标记中断状态
- 启动时自动检测未完成工作

### 2. 检查点系统
- 关键节点创建快照
- 支持查看和恢复历史检查点
- 自动清理旧检查点

### 3. 操作日志
- 所有操作以 JSONL 格式记录
- 支持按日期、类型搜索
- 便于审计和问题追踪

### 4. 任务追踪
- 与 Claude Task 系统集成
- 自动同步任务状态
- 支持任务历史归档

## 目录结构

```
.agent-state/
├── context.json          # 当前上下文
├── tasks/
│   ├── current.json      # 当前任务
│   └── history/          # 历史任务
├── plans/
│   ├── active.md         # 当前计划
│   └── archive/          # 历史计划
├── checkpoints/          # 检查点快照
└── logs/                 # 操作日志
```

## 集成方式

### 与 Claude Code 集成

在 `.claude/settings.json` 中配置 hooks：

```json
{
  "hooks": {
    "onStart": "/root/agent-context-manager/scripts/resume.sh",
    "onExit": "python3 /root/agent-context-manager/agent-context.py save --interrupted"
  }
}
```

### 手动使用

在工作流程中手动调用：

```bash
# 开始工作
python3 agent-context.py save --task "实现功能 X"

# 记录操作
python3 agent-context.py log file_edit --data '{"file": "main.py", "description": "添加功能"}'

# 创建检查点
python3 agent-context.py checkpoint --desc "完成阶段 1"

# 完成工作
python3 agent-context.py save --task "功能 X 已完成"
```

## 工作流程示例

### 场景 1: 正常开发流程

```bash
# 1. 开始新任务
python3 agent-context.py save --task "实现用户认证"

# 2. 工作中创建检查点
python3 agent-context.py checkpoint --desc "完成登录接口"

# 3. 记录关键操作
python3 agent-context.py log file_edit --data '{"file": "auth.py"}'

# 4. 完成任务
python3 agent-context.py save --task "用户认证已完成"
```

### 场景 2: 中断恢复

```bash
# Agent 1 工作中断
python3 agent-context.py save --task "正在重构代码" --interrupted

# Agent 2 启动
./scripts/resume.sh
# 输出: 发现未完成的工作...

# 继续工作
python3 agent-context.py save --task "继续重构代码"
```

## 文档

- [使用指南](docs/usage.md) - 详细的命令和使用说明
- [集成指南](docs/integration.md) - 与其他系统集成的方法
- [README](README.md) - 项目概述

## 技术栈

- Python 3.8+
- Bash
- jq (JSON 处理)

## 许可证

MIT
