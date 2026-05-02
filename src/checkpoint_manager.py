#!/usr/bin/env python3
"""
检查点管理模块
"""

import json
import shutil
from datetime import datetime
from pathlib import Path
from typing import Dict, List, Optional, Any


class CheckpointManager:
    """管理检查点和快照"""

    def __init__(self, state_dir: str = ".agent-state"):
        self.state_dir = Path(state_dir)
        self.checkpoint_dir = self.state_dir / "checkpoints"
        self.checkpoint_dir.mkdir(parents=True, exist_ok=True)

    def create_checkpoint(self, context: Dict[str, Any], description: str = "") -> str:
        """创建检查点"""
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        checkpoint_id = f"checkpoint_{timestamp}"

        checkpoint_data = {
            "id": checkpoint_id,
            "timestamp": datetime.now().isoformat(),
            "description": description,
            "context": context
        }

        checkpoint_file = self.checkpoint_dir / f"{checkpoint_id}.json"
        with open(checkpoint_file, 'w', encoding='utf-8') as f:
            json.dump(checkpoint_data, f, indent=2, ensure_ascii=False)

        self.cleanup_old_checkpoints()
        return checkpoint_id

    def list_checkpoints(self) -> List[Dict[str, Any]]:
        """列出所有检查点"""
        checkpoints = []
        for file in sorted(self.checkpoint_dir.glob("checkpoint_*.json"), reverse=True):
            with open(file, 'r', encoding='utf-8') as f:
                data = json.load(f)
                checkpoints.append({
                    "id": data["id"],
                    "timestamp": data["timestamp"],
                    "description": data.get("description", "")
                })
        return checkpoints

    def load_checkpoint(self, checkpoint_id: str) -> Optional[Dict[str, Any]]:
        """加载指定检查点"""
        checkpoint_file = self.checkpoint_dir / f"{checkpoint_id}.json"
        if not checkpoint_file.exists():
            return None

        with open(checkpoint_file, 'r', encoding='utf-8') as f:
            return json.load(f)

    def cleanup_old_checkpoints(self, max_keep: int = 10):
        """清理旧检查点"""
        checkpoints = sorted(self.checkpoint_dir.glob("checkpoint_*.json"))
        if len(checkpoints) > max_keep:
            for old_checkpoint in checkpoints[:-max_keep]:
                old_checkpoint.unlink()
