# 项目结构

```
agent-context-manager/
│
├── agent-context.py              # 主程序入口
├── config.json                   # 配置文件
│
├── README.md                     # 项目概述
├── CLAUDE.md                     # Claude Agent 使用说明
├── QUICK_REFERENCE.md            # 快速参考
├── PROJECT_SUMMARY.md            # 项目总结
│
├── src/                          # 核心模块
│   ├── context_manager.py        # 上下文管理
│   ├── checkpoint_manager.py     # 检查点管理
│   └── operation_logger.py       # 操作日志
│
├── scripts/                      # 管理脚本
│   ├── init.sh                   # 初始化
│   ├── status.sh                 # 查看状态
│   ├── resume.sh                 # 恢复上下文
│   ├── history.sh                # 查看历史
│   └── checkpoints.sh            # 管理检查点
│
├── docs/                         # 文档
│   ├── usage.md                  # 使用指南
│   └── integration.md            # 集成指南
│
├── examples/                     # 示例
│   └── basic_usage.sh            # 基本使用示例
│
└── .agent-state/                 # 状态目录 (运行时生成)
    ├── context.json              # 当前上下文
    ├── tasks/                    # 任务追踪
    │   ├── current.json          # 当前任务
    │   └── history/              # 历史任务
    ├── plans/                    # 计划管理
    │   ├── active.md             # 当前计划
    │   └── archive/              # 历史计划
    ├── checkpoints/              # 检查点
    │   └── checkpoint_*.json     # 检查点文件
    └── logs/                     # 操作日志
        └── YYYY-MM-DD.jsonl      # 每日日志
```

## 文件说明

### 核心文件

| 文件 | 说明 |
|------|------|
| `agent-context.py` | 主程序，提供命令行接口 |
| `config.json` | 系统配置 |

### 核心模块 (src/)

| 模块 | 说明 |
|------|------|
| `context_manager.py` | 管理上下文的保存、加载和检测 |
| `checkpoint_manager.py` | 管理检查点的创建、列表和清理 |
| `operation_logger.py` | 管理操作日志的记录和查询 |

### 管理脚本 (scripts/)

| 脚本 | 说明 |
|------|------|
| `init.sh` | 初始化系统，创建必要目录和文件 |
| `status.sh` | 显示当前系统状态 |
| `resume.sh` | 检查并恢复未完成的工作 |
| `history.sh` | 查看操作历史 |
| `checkpoints.sh` | 管理检查点 |

### 文档 (docs/)

| 文档 | 说明 |
|------|------|
| `usage.md` | 详细的使用指南和命令参考 |
| `integration.md` | 与其他系统集成的方法 |

### 根目录文档

| 文档 | 说明 |
|------|------|
| `README.md` | 项目概述和快速开始 |
| `CLAUDE.md` | Claude Agent 专用说明 |
| `QUICK_REFERENCE.md` | 快速参考卡片 |
| `PROJECT_SUMMARY.md` | 项目完成总结 |

### 状态目录 (.agent-state/)

运行时生成的目录，存储所有状态信息：

| 路径 | 说明 |
|------|------|
| `context.json` | 当前工作上下文 |
| `tasks/current.json` | 当前任务列表 |
| `tasks/history/` | 历史任务归档 |
| `plans/active.md` | 当前活跃计划 |
| `plans/archive/` | 历史计划归档 |
| `checkpoints/` | 检查点快照 |
| `logs/` | 每日操作日志 |

## 数据流

```
用户操作
    ↓
agent-context.py (主程序)
    ↓
┌───────────────┬───────────────┬───────────────┐
│               │               │               │
ContextManager  CheckpointMgr   OperationLogger
│               │               │               │
↓               ↓               ↓               
context.json    checkpoints/    logs/
```

## 依赖关系

```
agent-context.py
    ├── src/context_manager.py
    ├── src/checkpoint_manager.py
    └── src/operation_logger.py

scripts/*.sh
    └── .agent-state/* (读写状态文件)
```

## 扩展点

1. **新增操作类型**: 在 `operation_logger.py` 中添加
2. **新增命令**: 在 `agent-context.py` 中添加子命令
3. **新增脚本**: 在 `scripts/` 目录添加新脚本
4. **新增集成**: 在 `docs/integration.md` 中记录

## 配置文件

### config.json

```json
{
  "version": "1.0.0",
  "auto_checkpoint": true,
  "checkpoint_interval": 300,
  "log_level": "info",
  "max_checkpoints": 10,
  "max_log_days": 30,
  "auto_resume": true,
  "state_dir": ".agent-state"
}
```

## 状态文件格式

### context.json

```json
{
  "version": "1.0.0",
  "timestamp": "2026-05-02T12:00:00",
  "current_task": "任务描述",
  "working_directory": "/path/to/project",
  "git_branch": "main",
  "pending_operations": [],
  "interrupted": false
}
```

### checkpoint_*.json

```json
{
  "id": "checkpoint_20260502_120000",
  "timestamp": "2026-05-02T12:00:00",
  "description": "检查点描述",
  "context": { /* 完整上下文 */ }
}
```

### logs/*.jsonl

```jsonl
{"timestamp": "2026-05-02T12:00:00", "type": "file_edit", "data": {"file": "main.py"}}
{"timestamp": "2026-05-02T12:01:00", "type": "checkpoint_create", "data": {"id": "checkpoint_xxx"}}
```
