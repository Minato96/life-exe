#!/usr/bin/env bash
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PID="${1:?player id required}"; shift
OUT="${1:?out png path required}"; shift
export XDG_DATA_HOME="/tmp/life_players/${PID}/data"
mkdir -p "$XDG_DATA_HOME" "$(dirname "$OUT")"
if [ "$#" -eq 0 ]; then set -- view; fi
timeout 30 "$ROOT/.tools/godot/godot" --path "$ROOT" res://tests/play_visual.tscn -- "--out=${OUT}" "$@" 2>&1 \
  | grep -E "^(SCREEN_SAVED|TAPPED|TAP_MISS|FATAL|SCRIPT ERROR)"
