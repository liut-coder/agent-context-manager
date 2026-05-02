#!/usr/bin/env python3
"""
操作日志模块
"""

import json
from datetime import datetime
from pathlib import Path
from typing import Dict, Any, List, Optional


class OperationLogger:
    """记录所有操作日志"""

    def __init__(self, state_dir: str = ".agent-state"):
        self.state_dir = Path(state_dir)
        self.log_dir = self.state_dir / "logs"
        self.log_dir.mkdir(parents=True, exist_ok=True)

    def log(self, operation_type: str, data: Dict[str, Any]):
        """记录操作"""
        log_entry = {
            "timestamp": datetime.now().isoformat(),
            "type": operation_type,
            "data": data
        }

        log_file = self.log_dir / f"{datetime.now().strftime('%Y-%m-%d')}.jsonl"
        with open(log_file, 'a', encoding='utf-8') as f:
            f.write(json.dumps(log_entry, ensure_ascii=False) + '\n')

    def get_today_logs(self) -> List[Dict[str, Any]]:
        """获取今天的日志"""
        log_file = self.log_dir / f"{datetime.now().strftime('%Y-%m-%d')}.jsonl"
        if not log_file.exists():
            return []

        logs = []
        with open(log_file, 'r', encoding='utf-8') as f:
            for line in f:
                if line.strip():
                    logs.append(json.loads(line))
        return logs

    def get_logs_by_date(self, date: str) -> List[Dict[str, Any]]:
        """获取指定日期的日志"""
        log_file = self.log_dir / f"{date}.jsonl"
        if not log_file.exists():
            return []

        logs = []
        with open(log_file, 'r', encoding='utf-8') as f:
            for line in f:
                if line.strip():
                    logs.append(json.loads(line))
        return logs

    def search_logs(self, operation_type: Optional[str] = None,
                   days: int = 7) -> List[Dict[str, Any]]:
        """搜索日志"""
        from datetime import timedelta

        logs = []
        today = datetime.now().date()

        for i in range(days):
            date = (today - timedelta(days=i)).strftime('%Y-%m-%d')
            day_logs = self.get_logs_by_date(date)

            if operation_type:
                day_logs = [log for log in day_logs if log["type"] == operation_type]

            logs.extend(day_logs)

        return logs
