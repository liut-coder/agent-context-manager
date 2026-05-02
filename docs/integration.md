# 集成指南

## 与 Claude Code 集成

### 方式 1: 使用 Hooks

在项目的 `.claude/settings.json` 中配置 hooks：

```json
{
  "hooks": {
    "beforeToolCall": "python3 /path/to/agent-context.py log tool_call --data '{\"tool\": \"$TOOL_NAME\"}'",
    "afterToolCall": "python3 /path/to/agent-context.py checkpoint --desc 'After $TOOL_NAME'",
    "onStart": "/path/to/scripts/resume.sh",
    "onExit": "python3 /path/to/agent-context.py save --interrupted"
  }
}
```

### 方式 2: 手动调用

在 Agent 工作流程中手动调用脚本：

```bash
# 开始工作前
./scripts/resume.sh

# 完成任务后
python3 agent-context.py save --task "任务描述"

# 关键节点创建检查点
python3 agent-context.py checkpoint --desc "完成核心功能"
```

## 与 Claude Memory 集成

将重要的状态信息同步到 Claude Memory：

```python
# 在 src/context_manager.py 中添加
def sync_to_memory(self, context):
    """同步到 Claude Memory"""
    memory_dir = Path.home() / ".claude/projects/-root/memory"

    # 保存项目状态
    project_memory = {
        "name": "agent_context_state",
        "description": f"Agent 工作状态: {context.get('current_task')}",
        "type": "project"
    }

    # 写入 memory 文件
    # ...
```

## 与 Git 集成

自动追踪 Git 状态变化：

```bash
# 在 git commit 前创建检查点
git config --local core.hooksPath .git/hooks
cat > .git/hooks/pre-commit << 'EOF'
#!/bin/bash
python3 agent-context.py checkpoint --desc "Before commit: $(git log -1 --pretty=%B)"
EOF
chmod +x .git/hooks/pre-commit
```

## 与 Task 系统集成

同步 Claude Task 状态：

```python
# 监听 Task 变更
def sync_tasks(self):
    """同步 Claude Task 到本地"""
    # 读取 Claude Task 状态
    # 保存到 .agent-state/tasks/current.json
    pass
```

## 自动化工作流

### 场景 1: 每日工作开始

```bash
#!/bin/bash
# daily_start.sh

# 1. 恢复上下文
./scripts/resume.sh

# 2. 查看昨日工作
./scripts/history.sh 1

# 3. 显示当前状态
./scripts/status.sh
```

### 场景 2: 长时间任务

```bash
#!/bin/bash
# long_task.sh

TASK_NAME=$1

# 1. 保存初始状态
python3 agent-context.py save --task "$TASK_NAME"

# 2. 定期创建检查点 (每 30 分钟)
while true; do
    sleep 1800
    python3 agent-context.py checkpoint --desc "Auto checkpoint"
done &

# 3. 执行任务
# ...

# 4. 完成后保存
python3 agent-context.py save --task "$TASK_NAME (完成)"
```

### 场景 3: 异常恢复

```bash
#!/bin/bash
# recover.sh

# 1. 检查中断状态
if ./scripts/resume.sh | grep -q "未完成"; then
    echo "检测到未完成工作，准备恢复..."

    # 2. 加载最近的检查点
    LATEST_CHECKPOINT=$(ls -t .agent-state/checkpoints/checkpoint_*.json | head -1)
    echo "从检查点恢复: $LATEST_CHECKPOINT"

    # 3. 显示待处理操作
    jq '.context.pending_operations' "$LATEST_CHECKPOINT"

    # 4. 继续工作
    # ...
fi
```

## API 使用

### Python API

```python
from context_manager import ContextManager
from checkpoint_manager import CheckpointManager
from operation_logger import OperationLogger

# 初始化
cm = ContextManager()
ckm = CheckpointManager()
logger = OperationLogger()

# 保存上下文
context = {
    "current_task": "实现功能 X",
    "working_directory": "/path/to/project",
    "pending_operations": [
        {"type": "edit", "file": "main.py", "status": "pending"}
    ]
}
cm.save_context(context)

# 创建检查点
checkpoint_id = ckm.create_checkpoint(context, "完成阶段 1")

# 记录操作
logger.log("file_edit", {
    "file": "main.py",
    "description": "添加新功能"
})

# 加载上下文
loaded_context = cm.load_context()

# 检查未完成工作
if cm.has_unfinished_work():
    print("有未完成的工作")
```

## 最佳实践

1. **定期创建检查点**：在关键操作前后创建检查点
2. **详细的操作日志**：记录足够的信息以便追溯
3. **清理旧数据**：定期清理过期的检查点和日志
4. **备份重要状态**：将关键状态同步到 Claude Memory
5. **测试恢复流程**：定期测试从检查点恢复的流程
