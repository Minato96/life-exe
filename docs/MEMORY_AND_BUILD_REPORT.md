# LIFE.EXE — Memory & Build Report

Host: Fedora, 16 GB RAM, Godot 4.7.2, JDK 17, Gradle Android build.
Builds are serialized: no emulator during Gradle/AAB.

| Stage | Peak process-tree RSS | Duration | Report |
|---|---|---|---|
| Godot import | 823.7 MB | measured earlier | import log |
| Debug APK | **943.7 MB** | 13.6 s | `build/reports/debug_peak_20261209-092540.json` |
| Release AAB | **2,132.4 MB** | 26.3 s | `build/reports/aab_peak_20261209-092801.json` |

## Package sizes
| Artifact | Size | Notes |
|---|---|---|
| Debug APK | **62 MB** | arm64-v8a + x86_64, debug runtime |
| Installed base APK | **62 MB** | measured on emulator |
| Release AAB | **33 MB** | arm64-v8a, locally signed |

## Resource discipline
- One Godot import at a time; one Android build at a time.
- Emulator stopped before the AAB/Gradle build.
- Source packs excluded from runtime; 2.6 MB of Kenney source and icon source
  files remain in the repository for reproducibility.
- No OOM observed. AAB peak is the Gradle/JVM process; it stays below the host
  ceiling with the existing 2 GB heap configuration.

## Verification
- APK installed and launched at 1080×2400 and 720×1280.
- AAB `jarsigner -verify`: **jar verified**.
- AAB contents checked for `store_listing/`, `tests/`, `tools/`, `assets/acquired/`
  and `assets/kenney/source/`: absent.
- Permissions: `android.permission.VIBRATE` only.
