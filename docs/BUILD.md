# LIFE.EXE — Build & Android Verification

## Pinned toolchain
The workspace uses a local, approval-free toolchain. Nothing is installed system-wide.

| Component | Version / path |
|---|---|
| Godot | 4.7.2.stable.official.ed1daf0bf — `.tools/godot/godot` |
| JDK | Temurin 17.0.21.1+2 — `.tools/jdk17` |
| Android SDK | `.tools/android-sdk` |
| Build tools | 35.0.0, 36.0.0, 36.1.0 |
| Platforms | android-35, android-36 |
| Emulator | 37.3.10, x86_64 Android 15 (API 35) |
| Export templates | `~/.local/share/godot/export_templates/4.7.2.stable` |
| AVD | `.tools/avd/life_exe_test` (Pixel 7, 1080×2400) |
| Debug keystore | `~/.config/godot/keystores/debug.keystore` |
| Godot editor settings | `~/.config/godot/editor_settings-4.7.tres` |

## Debug APK
Use the serialized, memory-guarded builder:
```bash
tools/build_debug_apk.sh
```
It uses `flock` to allow only one build, refuses to run below 3.5 GB available,
records a peak process-tree RSS report and writes the log under `build/reports/`.
The underlying command is still:
```bash
export JAVA_HOME="$PWD/.tools/jdk17"
export ANDROID_HOME="$PWD/.tools/android-sdk"
$PWD/.tools/godot/godot --headless --path . \
  --export-debug "Android Debug" build/android/life-exe-debug.apk
```

The debug preset includes `arm64-v8a` and `x86_64`. Output lives in
`build/android/` (git-ignored). It is signed with the local debug key.

## Emulator
The host needs `-gpu off` or `-gpu guest`; `swiftshader_indirect` segfaults on
this machine. The emulator is memory-sensitive, so do not run heavy Godot/asset
jobs while it is booting.

```bash
export ANDROID_HOME="$PWD/.tools/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export ANDROID_AVD_HOME="$PWD/.tools/avd"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

emulator -avd life_exe_test -memory 2048 -cores 2 -no-window -no-audio \
  -no-boot-anim -gpu guest -accel on -no-snapshot -no-snapshot-load \
  -no-snapshot-save -no-metrics &

adb wait-for-device
adb shell getprop sys.boot_completed   # wait for 1
adb install -r build/android/life-exe-debug.apk
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell am start -n com.lifeexe.game/com.godot.game.GodotAppLauncher
```

The manifest resolves to `com.lifeexe.game/com.godot.game.GodotAppLauncher`
on the verified emulator. A different package/activity name in other templates
can be checked with `adb shell cmd package resolve-activity --brief com.lifeexe.game`.

## Release AAB
Do not commit signing material. A release-configured `Android Release AAB`
preset is committed with blank keystore fields. `tools/export_release_aab.sh`
injects a local key temporarily, builds, and restores the preset.

Use the controlled builder:
```bash
# stop emulator first; the script refuses if adb sees a device
LIFE_EXE_RELEASE_PASSWORD=... tools/build_aab.sh
```
It serializes, checks headroom, patches `android/build/gradle.properties` to
`parallel=false`, `workers.max=2`, `jvmargs=-Xmx2g -XX:MaxMetaspaceSize=512m`
and `daemon=false`, records peak RSS, and stops Gradle afterwards. See
`docs/MEMORY_AND_BUILD_REPORT.md`.

Manual equivalent:
```bash
export JAVA_HOME="$PWD/.tools/jdk17"
export ANDROID_HOME="$PWD/.tools/android-sdk"
$PWD/.tools/godot/godot --headless --path . --install-android-build-template
LIFE_EXE_RELEASE_PASSWORD=... tools/export_release_aab.sh
```

The generated AAB is signed with a **local throwaway verification key**, not the
owner's upload key, and must not be published as-is. The local Android build
template (`android/`) is generated and git-ignored.

Gradle template requirements observed: compileSdk 36, build-tools 36.1.0, JDK 17,
Gradle 8.11.1, AGP 8.6.1. The first build downloads the Gradle wrapper and
dependencies.

### AAB signing fallback (observed on Godot 4.7.2)
The Gradle `signStandardReleaseBundle` task can fail with `!zip.isFile()` after
producing a valid unsigned bundle at
`android/build/build/outputs/bundle/standardRelease/build-standard-release.aab`.
`tools/export_release_aab.sh` detects this and signs that bundle with `jarsigner`
using the injected local verification key. This is a local-only artifact; the
owner's upload key remains absent.


## Resource rules
- One Godot editor/import and one Android build at a time.
- Stop the emulator before the Gradle AAB build.
- Do not run asset conversion concurrently with import or build.
- Never increase the Gradle heap to work around an OOM; inspect the process tree
  and `journalctl -k` first.
- Assets stay at display-sized resolutions (960×640 scenes, 320×320 portraits).
