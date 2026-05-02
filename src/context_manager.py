#!/usr/bin/env python3
"""
Agent Context Manager - 核心状态管理模块
"""

import json
import os
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional, Any


class ContextManager:
    """管理 Agent 上下文状态"""

    def __init__(self, state_dir: str = ".agent-state"):
        self.state_dir = Path(state_dir)
        self.context_file = self.state_dir / "context.json"
        self.ensure_directories()

    def ensure_directories(self):
        """确保所有必需的目录存在"""
        dirs = [
            self.state_dir,
            self.state_dir / "tasks",
            self.state_dir / "tasks" / "history",
            self.state_dir / "plans",
            self.state_dir / "plans" / "archive",
            self.state_dir / "checkpoints",
            self.state_dir / "logs"
        ]
        for d in dirs:
            d.mkdir(parents=True, exist_ok=True)

    def save_context(self, context: Dict[str, Any]):
        """保存当前上下文"""
        context["timestamp"] = datetime.now().isoformat()
        context["version"] = "1.0.0"

        with open(self.context_file, 'w', encoding='utf-8') as f:
            json.dump(context, f, indent=2, ensure_ascii=False)

    def load_context(self) -> Optional[Dict[str, Any]]:
        """加载上下文"""
        if not self.context_file.exists():
            return None

        with open(self.context_file, 'r', encoding='utf-8') as f:
            return json.load(f)

    def has_unfinished_work(self) -> bool:
        """检查是否有未完成的工作"""
        context = self.load_context()
        if not context:
            return False

        return (
            context.get("current_task") is not None or
            context.get("pending_operations") or
            context.get("interrupted", False)
        )
