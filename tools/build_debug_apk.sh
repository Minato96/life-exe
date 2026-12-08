#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p build/reports
STAMP="$(date +%Y%m%d-%H%M%S)"
LOCK="/tmp/life_exe_build.lock"
exec 9>"$LOCK"
if ! flock -n 9; then
  echo "Another LIFE.EXE build is already running (lock $LOCK)." >&2
  exit 1
fi
AVAIL_KB="$(awk '/MemAvailable/ {print $2}' /proc/meminfo)"
if (( AVAIL_KB < 3500000 )); then
  echo "Refusing to build: only $((AVAIL_KB/1024)) MB available; need >= 3.5 GB." >&2
  exit 1
fi
if pgrep -af 'GradleDaemon|bundleStandardRelease|Godot.*--export' >/dev/null 2>&1; then
  echo "Refusing to build: another Gradle/Godot build process is active." >&2
  pgrep -af 'GradleDaemon|bundleStandardRelease|Godot.*--export' | head >&2
  exit 1
fi
export JAVA_HOME="$ROOT/.tools/jdk17"
export ANDROID_HOME="$ROOT/.tools/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
# The debug export uses the prebuilt template, not Gradle. No emulator stop needed,
# but keep it serialized and record the peak process-tree RSS.
LOG="build/reports/debug_build_${STAMP}.log"
REPORT="build/reports/debug_peak_${STAMP}.json"
echo "Building debug APK; log: $LOG"
python3 tools/peak_rss.py --label "debug APK export" --out "$REPORT" -- \
  "$ROOT/.tools/godot/godot" --headless --path "$ROOT" \
  --export-debug "Android Debug" "$ROOT/build/android/life-exe-debug.apk" \
  >"$LOG" 2>&1
echo "Peak report: $REPORT"
python3 - "$REPORT" <<'PY'
import json,sys
d=json.load(open(sys.argv[1]))
print(f"peak_process_tree_rss_mb={d['peak_aggregate_rss_mb']} duration_s={d['duration_seconds']} exit={d['exit_code']}")
PY
ls -lh build/android/life-exe-debug.apk
