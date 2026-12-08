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
if pgrep -af 'GradleDaemon|bundleStandardRelease' >/dev/null 2>&1; then
  echo "Refusing to build: a Gradle build is already active." >&2
  pgrep -af 'GradleDaemon|bundleStandardRelease' | head >&2
  exit 1
fi
if adb devices 2>/dev/null | grep -q 'device$'; then
  echo "An Android device/emulator is connected. Stop it before the AAB build so the host has headroom." >&2
  exit 1
fi
export JAVA_HOME="$ROOT/.tools/jdk17"
export ANDROID_HOME="$ROOT/.tools/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
tools/configure_android_gradle.sh
# Stop any stale daemon before the single controlled build.
if [[ -x android/build/gradlew ]]; then android/build/gradlew --stop >/dev/null 2>&1 || true; fi
LOG="build/reports/aab_build_${STAMP}.log"
REPORT="build/reports/aab_peak_${STAMP}.json"
echo "Building AAB; log: $LOG"
LIFE_EXE_RELEASE_PASSWORD="${LIFE_EXE_RELEASE_PASSWORD:?set LIFE_EXE_RELEASE_PASSWORD}" \
python3 tools/peak_rss.py --label "release AAB export" --out "$REPORT" -- \
  "$ROOT/tools/export_release_aab.sh" >"$LOG" 2>&1
if [[ -x android/build/gradlew ]]; then android/build/gradlew --stop >/dev/null 2>&1 || true; fi
echo "Peak report: $REPORT"
python3 - "$REPORT" <<'PY'
import json,sys
d=json.load(open(sys.argv[1]))
print(f"peak_process_tree_rss_mb={d['peak_aggregate_rss_mb']} duration_s={d['duration_seconds']} exit={d['exit_code']}")
PY
ls -lh build/android/life-exe-release.aab
