# LIFE.EXE — Performance & Package Size

Measured on the Fedora 16 GB host, API 35 x86_64 emulator, debug build.

| Metric | Result |
|---|---|
| Debug APK | **62 MB** (arm64-v8a + x86_64) |
| Installed base APK | **62 MB** (`/data/app/.../base.apk`) |
| Release AAB | **33 MB** (arm64-v8a) |
| Delivered AAB target | **< 100 MB** (33 MB) |
| Installed target | **< 150 MB** (62 MB base APK) |
| Android permissions | **VIBRATE only** (normal; optional haptics) |
| Core tests | 124/124 |
| Ad tests | 8/8 |
| Runtime network | none |
| Asset payload | 15 business WebPs, 6 career WebPs, 6 avatars, 14 achievement medallions, 9 events, 5 properties, 4 origins, 1 hero; ~1.3 MB WebP |

Peak process-tree RSS:

| Stage | Peak | Duration |
|---|---|---|
| Godot import | 823.7 MB | earlier measured |
| Debug APK build | **943.7 MB** | 13.6 s |
| Release AAB (Gradle) | **2,132.4 MB** | 26.3 s |

The source Kenney packs and icon sources are excluded from the Android export;
only the composed WebP results ship. No runtime 3D renderer, network, ads,
analytics or LLM dependency was added.
