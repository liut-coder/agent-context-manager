# 使用指南

## 快速开始

### 1. 初始化

```bash
cd agent-context-manager
./scripts/init.sh
```

这会创建必要的目录结构和初始文件。

### 2. 开始工作

```bash
# 保存当前上下文
python3 agent-context.py save --task "实现用户登录功能"

# 记录操作
python3 agent-context.py log file_edit --data '{"file": "auth.py", "description": "添加登录逻辑"}'

# 创建检查点
python3 agent-context.py checkpoint --desc "完成登录接口"
```

### 3. 查看状态

```bash
# 查看当前状态
./scripts/status.sh

# 查看操作历史
./scripts/history.sh

# 查看检查点
./scripts/checkpoints.sh list
```

### 4. 恢复工作

```bash
# 检查未完成工作
./scripts/resume.sh

# 加载上下文
python3 agent-context.py load
```

## 命令参考

### Python 命令

#### save - 保存上下文

```bash
python3 agent-context.py save [选项]

选项:
  --task TEXT          当前任务描述
  --interrupted        标记为中断状态
```

示例：
```bash
python3 agent-context.py save --task "修复登录 bug"
python3 agent-context.py save --task "重构代码" --interrupted
```

#### load - 加载上下文

```bash
python3 agent-context.py load
```

显示当前保存的上下文信息。

#### checkpoint - 创建检查点

```bash
python3 agent-context.py checkpoint [选项]

选项:
  --desc TEXT          检查点描述
```

示例：
```bash
python3 agent-context.py checkpoint --desc "完成核心功能"
```

#### log - 记录操作

```bash
python3 agent-context.py log <类型> [选项]

参数:
  类型                 操作类型 (file_edit, command_exec, task_update 等)

选项:
  --data JSON          操作数据 (JSON 格式)
```

示例：
```bash
python3 agent-context.py log file_edit --data '{"file": "main.py", "description": "添加功能"}'
python3 agent-context.py log command_exec --data '{"command": "npm test", "exit_code": 0}'
python3 agent-context.py log task_update --data '{"task_id": "123", "status": "completed"}'
```

### Shell 脚本

#### init.sh - 初始化

```bash
./scripts/init.sh
```

创建必要的目录和初始文件。

#### status.sh - 查看状态

```bash
./scripts/status.sh
```

显示当前系统状态，包括：
- 基本信息
- 当前任务
- 工作环境
- 待处理操作
- 检查点统计
- 日志统计

#### resume.sh - 恢复上下文

```bash
./scripts/resume.sh
```

检查并显示未完成的工作，提供恢复建议。

#### history.sh - 查看历史

```bash
./scripts/history.sh [天数] [类型]

参数:
  天数                 查看最近 N 天的历史 (默认: 7)
  类型                 过滤特定操作类型 (可选)
```

示例：
```bash
./scripts/history.sh              # 查看最近 7 天
./scripts/history.sh 30           # 查看最近 30 天
./scripts/history.sh 7 file_edit  # 查看最近 7 天的文件编辑操作
```

#### checkpoints.sh - 管理检查点

```bash
./scripts/checkpoints.sh [命令] [参数]

命令:
  list                 列出所有检查点 (默认)
  show <id>            显示检查点详情
```

示例：
```bash
./scripts/checkpoints.sh list
./scripts/checkpoints.sh show checkpoint_20260502_143000
```

## 工作流程示例

### 场景 1: 开发新功能

```bash
# 1. 开始工作
python3 agent-context.py save --task "实现搜索功能"

# 2. 创建初始检查点
python3 agent-context.py checkpoint --desc "开始实现搜索功能"

# 3. 编辑文件
# ... 编辑代码 ...
python3 agent-context.py log file_edit --data '{"file": "search.py", "description": "创建搜索模块"}'

# 4. 运行测试
# ... 运行测试 ...
python3 agent-context.py log command_exec --data '{"command": "pytest", "exit_code": 0}'

# 5. 完成阶段性工作
python3 agent-context.py checkpoint --desc "完成基础搜索功能"

# 6. 继续开发
# ... 更多工作 ...

# 7. 完成任务
python3 agent-context.py save --task "搜索功能已完成"
```

### 场景 2: 中断恢复

```bash
# Agent 1 工作中断
python3 agent-context.py save --task "正在重构数据库层" --interrupted

# Agent 2 启动并恢复
./scripts/resume.sh
# 输出: 发现未完成的工作...

# 查看详细状态
./scripts/status.sh

# 查看最近操作
./scripts/history.sh 1

# 继续工作
python3 agent-context.py save --task "继续重构数据库层"
```

### 场景 3: 回滚到检查点

```bash
# 1. 查看可用检查点
./scripts/checkpoints.sh list

# 2. 查看特定检查点
./scripts/checkpoints.sh show checkpoint_20260502_100000

# 3. 手动恢复到该检查点的状态
# (根据检查点中的信息恢复文件和状态)
```

## 操作类型

建议使用以下标准操作类型：

- `file_edit` - 文件编辑
- `file_create` - 文件创建
- `file_delete` - 文件删除
- `command_exec` - 命令执行
- `task_update` - 任务更新
- `plan_change` - 计划变更
- `git_commit` - Git 提交
- `git_push` - Git 推送
- `test_run` - 测试运行
- `build` - 构建
- `deploy` - 部署
- `context_save` - 上下文保存
- `checkpoint_create` - 检查点创建

## 配置

编辑 `config.json` 自定义行为：

```json
{
  "auto_checkpoint": true,           // 自动创建检查点
  "checkpoint_interval": 300,        // 检查点间隔 (秒)
  "log_level": "info",               // 日志级别
  "max_checkpoints": 10,             // 最大检查点数
  "max_log_days": 30,                // 日志保留天数
  "auto_resume": true                // 自动恢复提示
}
```

## 故障排查

### 问题: 无法创建检查点

**解决方案**:
```bash
# 检查目录权限
ls -la .agent-state/checkpoints

# 手动创建目录
mkdir -p .agent-state/checkpoints
```

### 问题: 日志文件过大

**解决方案**:
```bash
# 清理旧日志
find .agent-state/logs -name "*.jsonl" -mtime +30 -delete

# 或使用配置中的 max_log_days
```

### 问题: 上下文加载失败

**解决方案**:
```bash
# 验证 JSON 格式
jq '.' .agent-state/context.json

# 重新初始化
./scripts/init.sh
```

## 最佳实践

1. **频繁保存**: 在关键操作前后保存上下文
2. **描述性日志**: 记录操作时提供清晰的描述
3. **定期检查点**: 每完成一个阶段创建检查点
4. **清理旧数据**: 定期清理不需要的检查点和日志
5. **测试恢复**: 定期测试恢复流程确保可用性
