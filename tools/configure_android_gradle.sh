#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROPS="$ROOT/android/build/gradle.properties"
if [[ ! -f "$PROPS" ]]; then
  echo "Android build template not installed at $PROPS" >&2
  exit 1
fi
python3 - "$PROPS" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
text = p.read_text()
settings = {
    "org.gradle.parallel": "false",
    "org.gradle.workers.max": "2",
    "org.gradle.jvmargs": "-Xmx2g -XX:MaxMetaspaceSize=512m",
    "org.gradle.daemon": "false",
}
lines = text.splitlines()
for key, value in settings.items():
    found = False
    for i, line in enumerate(lines):
        if line.strip().startswith(key + "="):
            lines[i] = f"{key}={value}"
            found = True
            break
    if not found:
        lines.append(f"{key}={value}")
p.write_text("\n".join(lines) + "\n")
print(f"configured {p}: {', '.join(settings)}")
PY
