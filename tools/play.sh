#!/usr/bin/env bash
# Text play harness. Usage: tools/play.sh <player_id> ["fresh"] "tap <text|#n>" "nav <tab>" "scroll <px>" "name <text>" "away <min>" "view"
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PID="${1:?player id required}"; shift
export XDG_DATA_HOME="/tmp/life_players/${PID}/data"
mkdir -p "$XDG_DATA_HOME"
if [ "$#" -eq 0 ]; then set -- view; fi
timeout 40 "$ROOT/.tools/godot/godot" --headless --path "$ROOT" --script res://tests/play_cli.gd -- "$@" 2>&1 \
  | grep -v -E "^Godot Engine|ObjectDB|resources still in use|at: (cleanup|clear)|^\s*$"
