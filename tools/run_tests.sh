#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${ROOT}/.tools/godot/godot"
"$GODOT" --headless --path "$ROOT" --script res://tests/test_runner.gd
"$GODOT" --headless --path "$ROOT" --script res://tests/test_ad_service.gd
"$GODOT" --headless --path "$ROOT" --script res://tests/test_ui_interaction.gd
