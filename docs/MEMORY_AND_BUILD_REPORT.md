# LIFE.EXE — Memory & Build Discipline Report

## Host
- Fedora Linux, 16 GB physical RAM (14 GiB visible), 8 GB zram swap.
- One user workstation also running a browser, editor and desktop session.
- Builds must leave 3–4 GB for Fedora and normal applications.

## What went wrong before the controls
Earlier iterations ran, at the same time:
- the Android emulator (≈2 GB),
- a Godot editor/import/export process (≈0.6–0.8 GB),
- a Gradle daemon launched with `org.gradle.jvmargs=-Xmx4536m` (≈1.2 GB RSS),
- the normal desktop workload (≈6–8 GB).

At 21:05 the host reported only **581 MB available** while an export was running.
The emulator/SystemUI subsequently ANR'd and the emulator disappeared. Kernel
logs did **not** contain an OOM kill line (`journalctl -k | grep -Ei 'oom|killed process'`
was empty); this was severe pressure/ANR, not a recorded kernel OOM. The root cause
was concurrency plus an oversized Gradle heap, not a leak in the game.

## Controls now enforced
| Control | Implementation |
|---|---|
| One build at a time | `flock /tmp/life_exe_build.lock` in `tools/build_debug_apk.sh` and `tools/build_aab.sh` |
| Minimum headroom | abort below **3.5 GB** `MemAvailable` |
| One Gradle build / no parallel | `org.gradle.parallel=false`, `org.gradle.workers.max=2` |
| Conservative Gradle heap | `org.gradle.jvmargs=-Xmx2g -XX:MaxMetaspaceSize=512m` |
| No abandoned daemon | `org.gradle.daemon=false`; `gradlew --stop` before/after AAB |
| No emulator during AAB | `build_aab.sh` refuses if `adb devices` shows a device |
| One Godot import at a time | Import is run as its own process; no editor + export overlap |
| Peak process-tree memory | `tools/peak_rss.py` samples `/proc` at 4 Hz and stores JSON |
| Asset sizes | scenes 960×640 WebP; portraits 320×320 WebP; no oversized sources shipped |

## Measured peaks (this workstation)
| Operation | Peak aggregate RSS | Duration | Log/report |
|---|---:|---:|---|
| Godot import of 15 business scenes | **823.7 MB** | 3.2 s | `build/reports/import_peak_*.json` |
| Debug APK export (prebuilt template) | **982.1 MB** | 9.1 s | `build/reports/debug_peak_*.json` |
| Release AAB (Gradle, 2 GB heap) | **2,131.6 MB** | 30.4 s | `build/reports/aab_peak_20261209-083849.json` |

Aggregate RSS sums the process tree; shared pages are counted per process, so it
is a conservative upper bound. The measurements were taken with no emulator
running, at least 3.5 GB available before the build.

## Package sizes
| Artifact | Size | Notes |
|---|---:|---|
| Debug APK | **65 MB** | arm64-v8a + x86_64; debug runtime |
| Release AAB | **35 MB** | arm64-v8a; Gradle release bundle |
| Store screenshots | 6 × 1080×2400 | actual Android captures |
| Texture assets | 15 scenes, 4 portraits | WebP, small runtime footprint |

Installed size is measured on the emulator after the final install. It includes
the APK plus extracted native libraries; the AAB delivered download will be
smaller than the AAB because Play delivers only the arm64 split.

## Reproduce
```bash
# one import, measured
python3 tools/peak_rss.py --label "import" --out build/reports/import_peak.json -- \
  .tools/godot/godot --headless --path . --editor --quit

# one debug APK, measured
tools/build_debug_apk.sh

# stop the emulator first; one AAB, measured
LIFE_EXE_RELEASE_PASSWORD=... tools/build_aab.sh
```

## Remaining caveats
- The AAB uses a local throwaway verification key, not an owner upload key.
- No physical device is available; measurements are from the API 35 x86_64
  emulator with software rendering.
- Android emulator stability on this host remains sensitive to total system
  pressure; stop the emulator for Gradle builds and keep the serialized scripts.
