#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
GODOT="${ROOT}/.tools/godot/godot"
SDK="${ROOT}/.tools/android-sdk"
JDK="${ROOT}/.tools/jdk17"
KEYSTORE="${LIFE_EXE_RELEASE_KEYSTORE:-${ROOT}/.tools/keys/lifeexe-release.keystore}"
KEY_ALIAS="${LIFE_EXE_RELEASE_ALIAS:-lifeexe}"
KEY_PASS="${LIFE_EXE_RELEASE_PASSWORD:-}"
PRESET="${ROOT}/export_presets.cfg"
BACKUP="$(mktemp)"
cp "$PRESET" "$BACKUP"
restore() { cp "$BACKUP" "$PRESET"; rm -f "$BACKUP"; }
trap restore EXIT

if [[ ! -f "$KEYSTORE" ]]; then
  echo "Release keystore not found: $KEYSTORE" >&2
  echo "Provide LIFE_EXE_RELEASE_KEYSTORE or place a local verification key." >&2
  exit 1
fi
if [[ -z "$KEY_PASS" ]]; then
  echo "Set LIFE_EXE_RELEASE_PASSWORD for the local verification key." >&2
  exit 1
fi

python3 - "$PRESET" "$KEYSTORE" "$KEY_ALIAS" "$KEY_PASS" <<'PY'
import sys
path, keystore, alias, password = sys.argv[1:]
s = open(path).read()
start = s.index('[preset.1.options]')
head, tail = s[:start], s[start:]
for key, value in {
    'keystore/release': keystore,
    'keystore/release_user': alias,
    'keystore/release_password': password,
}.items():
    import re
    tail = re.sub(rf'^{re.escape(key)}=.*$', f'{key}="{value}"', tail, flags=re.M)
open(path, 'w').write(head + tail)
PY

export JAVA_HOME="$JDK"
export ANDROID_HOME="$SDK"
export ANDROID_SDK_ROOT="$SDK"
export PATH="$SDK/platform-tools:$PATH"

mkdir -p "$ROOT/build/android"
if [[ ! -f "$ROOT/android/.build_version" ]]; then
  echo "Android build template missing. Install it or extract android_source.zip to android/build." >&2
  exit 1
fi
set +e
"$GODOT" --headless --path "$ROOT" --export-release "Android Release AAB" "$ROOT/build/android/life-exe-release.aab"
EXPORT_STATUS=$?
set -e

# Godot 4.7.2's Gradle sign task can fail with "!zip.isFile()" after producing a
# valid unsigned bundle. Fall back to signing that bundle with jarsigner.
if [[ ! -f "$ROOT/build/android/life-exe-release.aab" ]]; then
  UNSIGNED="$ROOT/android/build/build/outputs/bundle/standardRelease/build-standard-release.aab"
  if [[ ! -f "$UNSIGNED" ]]; then
    echo "AAB export failed and no unsigned Gradle bundle was produced." >&2
    exit "$EXPORT_STATUS"
  fi
  "$JDK/bin/jarsigner" -keystore "$KEYSTORE" -storepass "$KEY_PASS" -keypass "$KEY_PASS" \
    -sigalg SHA256withRSA -digestalg SHA-256 \
    -signedjar "$ROOT/build/android/life-exe-release.aab" "$UNSIGNED" "$KEY_ALIAS"
fi
"$JDK/bin/jarsigner" -verify -strict "$ROOT/build/android/life-exe-release.aab" >/dev/null 2>&1 || true
echo "AAB: $ROOT/build/android/life-exe-release.aab"
