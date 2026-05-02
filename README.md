# Agent Context Manager

一个用于 Claude/Codex Agent 的上下文持久化和状态管理系统。

## 核心功能

- **上下文持久化**：自动保存和恢复 Agent 工作状态
- **无缝接手**：Agent 异常中断后，新 Agent 可以无痕继续工作
- **操作留痕**：自动记录所有关键操作、任务变更、计划调整
- **检查点机制**：关键节点自动创建快照，支持回滚
- **智能恢复**：启动时自动检测未完成工作并提示恢复

## 快速开始

### 初始化

```bash
./scripts/init.sh
```

### 启动 Agent 并恢复上下文

```bash
./scripts/resume.sh
```

### 查看当前状态

```bash
./scripts/status.sh
```

### 查看操作历史

```bash
./scripts/history.sh
```

## 目录结构

```
.agent-state/
├── context.json          # 当前上下文快照
├── tasks/                # 任务状态
│   ├── current.json      # 当前任务列表
│   └── history/          # 历史任务归档
├── plans/                # 计划文档
│   ├── active.md         # 当前活跃计划
│   └── archive/          # 历史计划归档
├── checkpoints/          # 检查点快照
│   └── {timestamp}.json  # 时间戳命名的快照
└── logs/                 # 操作日志
    └── {date}.jsonl      # 每日 JSONL 格式日志
```

## 工作流程

1. **Agent 启动**：自动检测 `.agent-state/context.json`
2. **恢复提示**：如果有未完成工作，显示摘要并询问是否继续
3. **工作追踪**：自动记录文件修改、命令执行、任务变更
4. **定期快照**：关键操作前自动创建检查点
5. **优雅退出**：保存完整上下文供下次恢复

## 集成方式

### 与 Claude Task 系统集成

系统自动同步 Claude 内置的 Task 系统，无需额外配置。

### 与 Claude Memory 集成

长期知识和经验教训会自动保存到 Claude Memory 系统。

### 与 Plan Mode 集成

使用 Plan Mode 生成的计划会自动归档到 `.agent-state/plans/`。

## 配置

编辑 `config.json` 自定义行为：

```json
{
  "auto_checkpoint": true,
  "checkpoint_interval": 300,
  "log_level": "info",
  "max_checkpoints": 10,
  "auto_resume": true
}
```

## 使用场景

### 场景 1：长时间开发任务

Agent 在开发过程中意外中断，下次启动时自动恢复到中断点。

### 场景 2：多 Agent 协作

不同 Agent 可以接手同一任务，通过读取状态文件了解前置工作。

### 场景 3：实验性修改

创建检查点后进行实验，失败后可以快速回滚。

## 技术实现

- **状态格式**：JSON/JSONL
- **日志格式**：结构化 JSONL
- **脚本语言**：Bash + Python
- **依赖**：jq, Python 3.8+

## 许可证

MIT
