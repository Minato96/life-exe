#!/usr/bin/env bash
set -euo pipefail
ROOT="/home/charan/Projects/life.exe"
GODOT="$ROOT/.tools/godot/godot"
OUT="$ROOT/docs/visual_after"
mkdir -p "$OUT"

cap() {
  local name="$1"; shift
  local w="${CAP_W:-720}"
  local h="${CAP_H:-1600}"
  "$GODOT" --path "$ROOT" res://tests/capture_scene.tscn -- --demo --clean --width="$w" --height="$h" --out="$OUT/${name}.png" "$@" >/dev/null 2>&1
  echo "Captured ${name}.png (${w}x${h})"
}

cap "01_title" --title
cap "02_life" --tab=life
cap "03_career" --tab=career
cap "04_empire" --tab=business --tier=1
cap "05_empire_scroll" --tab=business --tier=3 --scroll=660
cap "06_business_hq" --tab=business --tier=2 --modal=hq --biz=freelance_agency
cap "07_offline" --tab=life --modal=offline
cap "08_wealth" --tab=wealth --scroll=520
cap "09_people" --tab=relationships
cap "10_awards" --tab=life --modal=awards
cap "14_origin" --tab=life --modal=creation
cap "15_event" --tab=life --modal=event

# All 5 Freelance Agency upgrade levels (mandatory deliverable!)
for lv in 1 2 3 4 5; do
  cap "agency_l${lv}" --tab=business --tier="${lv}"
done

# Compact 720x1280 check for Empire & HQ
CAP_W=720 CAP_H=1280 cap "11_empire_720" --tab=business --tier=3
CAP_W=720 CAP_H=1280 cap "12_hq_720" --tab=business --tier=3 --modal=hq --biz=freelance_agency
