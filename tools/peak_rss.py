#!/usr/bin/env python3
"""Run a command while sampling the aggregate RSS of its process tree.

The result is an upper bound (shared pages are counted once per process), useful
for detecting build-time memory pressure on a 16 GB workstation.
"""
from __future__ import annotations

import argparse
import json
import os
import signal
import subprocess
import sys
import time
from pathlib import Path


def process_table() -> dict[int, tuple[int, int, str]]:
    try:
        out = subprocess.check_output(
            ["ps", "-eo", "pid=,ppid=,rss=,comm="], text=True, errors="replace"
        )
    except Exception:
        return {}
    table: dict[int, tuple[int, int, str]] = {}
    for line in out.splitlines():
        parts = line.split(None, 3)
        if len(parts) < 4:
            continue
        try:
            pid, ppid, rss = int(parts[0]), int(parts[1]), int(parts[2])
        except ValueError:
            continue
        table[pid] = (ppid, rss, parts[3].strip())
    return table


def descendants(root: int, table: dict[int, tuple[int, int, str]]) -> list[int]:
    children: dict[int, list[int]] = {}
    for pid, (ppid, _rss, _comm) in table.items():
        children.setdefault(ppid, []).append(pid)
    result: list[int] = []
    stack = [root]
    seen: set[int] = set()
    while stack:
        pid = stack.pop()
        if pid in seen:
            continue
        seen.add(pid)
        result.append(pid)
        stack.extend(children.get(pid, []))
    return result


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--label", default="command")
    ap.add_argument("--interval", type=float, default=0.25)
    ap.add_argument("cmd", nargs=argparse.REMAINDER)
    args = ap.parse_args()
    cmd = args.cmd
    if cmd and cmd[0] == "--":
        cmd = cmd[1:]
    if not cmd:
        ap.error("no command given")

    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    started = time.time()
    proc = subprocess.Popen(cmd, start_new_session=True)
    peak_rss = 0
    peak_pid = 0
    peak_comm = ""
    peak_at = 0.0
    samples = 0

    try:
        while proc.poll() is None:
            table = process_table()
            pids = descendants(proc.pid, table)
            total = sum(table[p][1] for p in pids if p in table)
            samples += 1
            if total > peak_rss:
                peak_rss = total
                peak_at = time.time() - started
                top = max(
                    ((table[p][1], p, table[p][2]) for p in pids if p in table),
                    default=(0, 0, ""),
                )
                peak_pid, peak_comm = top[1], top[2]
            time.sleep(args.interval)
    except KeyboardInterrupt:
        try:
            os.killpg(proc.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
        raise

    code = proc.wait()
    # Flush any final output before the summary.
    sys.stdout.flush()
    result = {
        "label": args.label,
        "command": cmd,
        "exit_code": code,
        "duration_seconds": round(time.time() - started, 1),
        "samples": samples,
        "peak_aggregate_rss_kb": peak_rss,
        "peak_aggregate_rss_mb": round(peak_rss / 1024.0, 1),
        "peak_process_pid": peak_pid,
        "peak_process_comm": peak_comm,
        "peak_at_seconds": round(peak_at, 1),
    }
    out.write_text(json.dumps(result, indent=2) + "\n")
    print(
        f"[peak_rss] {args.label}: {result['peak_aggregate_rss_mb']} MB "
        f"aggregate peak across process tree in {result['duration_seconds']}s "
        f"(exit {code})"
    )
    return code


if __name__ == "__main__":
    raise SystemExit(main())
