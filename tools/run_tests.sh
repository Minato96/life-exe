#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${ROOT}/.tools/godot/godot"
timeout 25 "$GODOT" --headless --path "$ROOT" --script res://tests/test_runner.gd
timeout 25 "$GODOT" --headless --path "$ROOT" --script res://tests/test_ad_service.gd
timeout 25 "$GODOT" --headless --path "$ROOT" --script res://tests/test_ui_interaction.gd
