# 快速参考

## 常用命令

### 初始化
```bash
./scripts/init.sh
```

### 保存上下文
```bash
python3 agent-context.py save --task "任务描述"
python3 agent-context.py save --task "任务描述" --interrupted  # 标记中断
```

### 恢复工作
```bash
./scripts/resume.sh
```

### 查看状态
```bash
./scripts/status.sh
```

### 创建检查点
```bash
python3 agent-context.py checkpoint --desc "检查点描述"
```

### 记录操作
```bash
python3 agent-context.py log <类型> --data '<JSON>'

# 示例
python3 agent-context.py log file_edit --data '{"file": "main.py", "description": "添加功能"}'
python3 agent-context.py log command_exec --data '{"command": "npm test", "exit_code": 0}'
```

### 查看历史
```bash
./scripts/history.sh           # 最近 7 天
./scripts/history.sh 30        # 最近 30 天
./scripts/history.sh 7 file_edit  # 过滤类型
```

### 管理检查点
```bash
./scripts/checkpoints.sh list              # 列出所有
./scripts/checkpoints.sh show <id>         # 查看详情
```

## 操作类型

| 类型 | 说明 | 示例 |
|------|------|------|
| `file_edit` | 文件编辑 | `{"file": "main.py", "description": "修改"}` |
| `file_create` | 文件创建 | `{"file": "new.py", "description": "创建"}` |
| `file_delete` | 文件删除 | `{"file": "old.py"}` |
| `command_exec` | 命令执行 | `{"command": "npm test", "exit_code": 0}` |
| `task_update` | 任务更新 | `{"task_id": "123", "status": "completed"}` |
| `git_commit` | Git 提交 | `{"message": "feat: add feature"}` |
| `checkpoint_create` | 检查点 | `{"id": "checkpoint_xxx", "description": "..."}` |

## 目录结构

```
.agent-state/
├── context.json              # 当前上下文
├── tasks/
│   ├── current.json          # 当前任务
│   └── history/              # 历史任务
├── plans/
│   ├── active.md             # 当前计划
│   └── archive/              # 历史计划
├── checkpoints/              # 检查点
│   └── checkpoint_*.json
└── logs/                     # 日志
    └── YYYY-MM-DD.jsonl
```

## 工作流程

### 开始新任务
```bash
python3 agent-context.py save --task "实现功能 X"
```

### 工作中
```bash
# 记录操作
python3 agent-context.py log file_edit --data '{"file": "main.py"}'

# 创建检查点
python3 agent-context.py checkpoint --desc "完成阶段 1"
```

### 完成任务
```bash
python3 agent-context.py save --task "功能 X 已完成"
```

### 中断恢复
```bash
# 中断时
python3 agent-context.py save --task "正在进行..." --interrupted

# 恢复时
./scripts/resume.sh
```

## 配置文件

### config.json
```json
{
  "auto_checkpoint": true,
  "checkpoint_interval": 300,
  "log_level": "info",
  "max_checkpoints": 10,
  "max_log_days": 30,
  "auto_resume": true
}
```

## 集成 Claude Code

### .claude/settings.json
```json
{
  "hooks": {
    "onStart": "/path/to/scripts/resume.sh",
    "onExit": "python3 /path/to/agent-context.py save --interrupted"
  }
}
```

## 故障排查

### 检查系统状态
```bash
./scripts/status.sh
```

### 验证 JSON 格式
```bash
jq '.' .agent-state/context.json
```

### 重新初始化
```bash
./scripts/init.sh
```

### 清理旧数据
```bash
# 清理 30 天前的日志
find .agent-state/logs -name "*.jsonl" -mtime +30 -delete

# 手动清理检查点
rm .agent-state/checkpoints/checkpoint_*.json
```

## 最佳实践

✅ 频繁保存上下文
✅ 关键节点创建检查点
✅ 记录详细的操作描述
✅ 定期查看状态和历史
✅ 定期清理旧数据

❌ 不要在检查点间隔太长
❌ 不要忽略中断标记
❌ 不要删除重要检查点
❌ 不要让日志文件过大

## 获取帮助

- 查看完整文档: `docs/usage.md`
- 查看集成指南: `docs/integration.md`
- 查看项目总结: `PROJECT_SUMMARY.md`
