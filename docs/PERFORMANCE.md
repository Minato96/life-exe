# LIFE.EXE — Performance & Size Snapshot

Measured on the local Android 15 x86_64 emulator (1080×2400, 2 GB RAM,
`-gpu guest`, software/near-software rendering). These are verification numbers,
not physical-device benchmarks.

| Metric | Result |
|---|---|
| Cold launch (`am start -W`, final debug APK) | **1.221 s** TotalTime / 1.240 s WaitTime |
| App process memory after launch | **162,766 KB PSS**, 261,280 KB RSS |
| Native heap | 83,512 KB |
| Java heap | 10,356 KB |
| Debug APK | **65 MB** (arm64-v8a + x86_64, debug symbols/template) |
| Release AAB | **35 MB** (arm64-v8a) |
| Save file | demo state 4,286 bytes; earlier offline collect 5,307 bytes + backups |
| Runtime `files/` total | 1.4 MB in the test session |
| Android permissions | **VIBRATE only** (normal, haptics) |
| Reference viewport | 720×1280 portrait; tested 720×1600 and 1080×2400 |
| Simulation tick | 1 Hz; math is not frame-dependent |
| Offline cap | 24 real hours |
| Asset payload | isometric plots, portraits, illustrations, fonts, OGG audio, icons |

## Notes
- The debug APK is large because it contains both Android ABIs and Godot debug
  runtime; the release AAB is the store artifact.
- Software rendering on the emulator is slower than a physical GPU. The UI is
  built from native Control nodes and has no WebView or runtime browser.
- No network calls exist, so there is no network latency or backend dependency.
- The 0-byte save files observed once after an interrupted emulator session were
  not reproducible after a clean load: the final flow wrote a 5,307-byte primary
  plus backups, survived force-stop/relaunch, and loaded correctly. Backup and
  corruption tests remain green.
