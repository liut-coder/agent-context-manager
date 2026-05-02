#!/usr/bin/env python3
"""
Agent Context Manager - 主入口
"""

import sys
import argparse
from pathlib import Path

# 添加 src 到路径
sys.path.insert(0, str(Path(__file__).parent / "src"))

from context_manager import ContextManager
from checkpoint_manager import CheckpointManager
from operation_logger import OperationLogger


def main():
    parser = argparse.ArgumentParser(description="Agent Context Manager")
    subparsers = parser.add_subparsers(dest="command", help="命令")

    # save 命令
    save_parser = subparsers.add_parser("save", help="保存当前上下文")
    save_parser.add_argument("--task", help="当前任务")
    save_parser.add_argument("--interrupted", action="store_true", help="标记为中断")

    # load 命令
    subparsers.add_parser("load", help="加载上下文")

    # checkpoint 命令
    checkpoint_parser = subparsers.add_parser("checkpoint", help="创建检查点")
    checkpoint_parser.add_argument("--desc", help="检查点描述")

    # log 命令
    log_parser = subparsers.add_parser("log", help="记录操作")
    log_parser.add_argument("type", help="操作类型")
    log_parser.add_argument("--data", help="操作数据 (JSON)")

    args = parser.parse_args()

    cm = ContextManager()
    ckm = CheckpointManager()
    logger = OperationLogger()

    if args.command == "save":
        import os
        import subprocess

        context = {
            "current_task": args.task,
            "working_directory": os.getcwd(),
            "interrupted": args.interrupted,
            "pending_operations": []
        }

        # 获取 git 信息
        try:
            branch = subprocess.check_output(
                ["git", "branch", "--show-current"],
                stderr=subprocess.DEVNULL
            ).decode().strip()
            context["git_branch"] = branch
        except:
            context["git_branch"] = "unknown"

        cm.save_context(context)
        print("✅ 上下文已保存")

        # 记录日志
        logger.log("context_save", context)

    elif args.command == "load":
        context = cm.load_context()
        if context:
            print("📋 已加载上下文:")
            import json
            print(json.dumps(context, indent=2, ensure_ascii=False))
        else:
            print("❌ 未找到上下文")

    elif args.command == "checkpoint":
        context = cm.load_context() or {}
        checkpoint_id = ckm.create_checkpoint(context, args.desc or "")
        print(f"✅ 检查点已创建: {checkpoint_id}")

        # 记录日志
        logger.log("checkpoint_create", {"id": checkpoint_id, "description": args.desc})

    elif args.command == "log":
        import json
        data = json.loads(args.data) if args.data else {}
        logger.log(args.type, data)
        print("✅ 日志已记录")

    else:
        parser.print_help()


if __name__ == "__main__":
    main()
