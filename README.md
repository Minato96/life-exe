# LIFE.EXE

**Your life. Your empire. Your legacy.**

LIFE.EXE is a native Godot 4.7.2 Android-first, single-player life simulation and
idle empire game. It works entirely offline, uses integer minor units for every
financial value, and ships with versioned, recoverable local saves.

![Empire screen](store_listing/screenshots/03_empire.png)

## The game
- Start at 18 with one of four illustrated origins and a randomized, seeded character.
- Build a career through 6 paths and 18 roles; develop 8 skills.
- Own 3 businesses with illustrated growth tiers, 5 upgrades each, reputation and staff.
- Buy 5 property tiers, save, collect passive net profit, and return to an offline summary.
- Resolve 20 authored events, pursue daily/weekly directives, and unlock 14 achievements.
- Build a simplified relationship with affection, trust, compatibility and three milestones.
- Offline production is capped at 24 hours and mathematically idempotent.

## Architecture
- One authoritative `GameState` and one `EconomyService`.
- Headless, deterministic `SimulationEngine`; UI only calls the `Game` facade.
- All currency is int64 paise; no float money.
- Versioned atomic saves with checksums, two rotating backups and v0 migration.
- Data-driven JSON content, validated at startup.
- Native Godot Control UI + original and CC0-licensed illustrated assets.
- No backend, network calls, LLM simulation, ads, purchases, analytics or accounts.

See [architecture](docs/ARCHITECTURE.md), [game design](docs/GAME_DESIGN.md),
[economy](docs/ECONOMY_DESIGN.md) and the [art bible](docs/ART_BIBLE.md).

## Build
Pinned toolchain lives under `.tools/` (ignored by git):
- Godot `4.7.2.stable`
- Temurin JDK `17.0.21.1+2`
- Android SDK 35/36, build-tools 36.0.0/36.1.0, emulator 37.3.10
- Android export templates 4.7.2

```bash
# debug APK
JAVA_HOME=$PWD/.tools/jdk17 .tools/godot/godot --headless --path . \
  --export-debug "Android Debug" build/android/life-exe-debug.apk

# headless tests
tools/run_tests.sh
```

Full instructions, emulator commands and release AAB steps are in
[docs/BUILD.md](docs/BUILD.md).

## Repository map
```
project.godot              Godot project (portrait, 720x1280 reference)
export_presets.cfg         Android debug APK + release AAB presets
data/                      Versioned content: careers, businesses, events, etc.
scripts/core/              State, economy, simulation, content, saves
scripts/ui/                Native portrait UI, theme, modals
assets/                    Original + CC0 art, fonts, audio, icons
tests/                     Headless deterministic regression suite
docs/                      Design, architecture, art, economy, build, policy
store_listing/             Actual Android screenshots + store copy
tools/                     Asset generators, demo save, export scripts
```

## Status
MVP 1.0 candidate. See the [final delivery report](docs/FINAL_REPORT.md),
[performance snapshot](docs/PERFORMANCE.md) and [known issues](docs/KNOWN_ISSUES.md).
