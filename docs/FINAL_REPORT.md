# LIFE.EXE — Final Delivery Report

## Outcome
LIFE.EXE is an offline Android life-and-empire simulator in Godot 4.7.2 /
GDScript. The visual mission replaced the mixed prototype plots with **15
unique, camera-locked isometric business dioramas**, six icon-led career keys,
crew badges, a new full-width HQ banner and a coherent responsive card system.
Economy, save schema, testing and the Android pipeline are preserved.

## Visual system
- **Businesses:** three families × five levels. Freelance Agency, Retail Store and
  Software Startup each use five different complete Kenney building objects,
  stage sizes, staff counts and props. Source: Kenney Isometric Tiles
  Buildings/City/Landscape, CC0 1.0. No roads, cars, streetlights or floating
  props are used on a business card.
- **Careers:** six paths keyed by one curated Delapouite / game-icons.net family
  (laptop, briefcase, chart, palette, coffee, rocket), CC BY 3.0.
- **People:** relationship portraits remain original editorial art; employee
  portraits are now initials crew badges, removing the cartoon/painterly clash.
- **Business HQ:** full-width scene with no overlaid text, a status row below the
  art, real next-tier thumbnail in NEXT EVOLUTION, crew badges and the same
  financial data as the authoritative economy.
- **Typography:** Instrument Serif, Space Grotesk and IBM Plex Mono; OFL texts
  shipped. Palette and gold/teal grammar retained.
- **Supporting art:** property/event/origin/hero vignettes remain the original
  flatter editorial family. This is the main remaining visual gap (see
  `docs/VISUAL_AUDIT.md`).

## Deliverables
| Artifact | Path | Status |
|---|---|---|
| Godot project/source | `project.godot`, `scripts/`, `data/`, `scenes/` | complete |
| Debug APK | `build/android/life-exe-debug.apk` | installed + launched at 1080×2400 and 720×1280 |
| Release AAB | `build/android/life-exe-release.aab` | release-configured, locally signed |
| Core tests | `tests/test_runner.gd` | 124/124 passing |
| Ad contract tests | `tests/test_ad_service.gd` | 8/8 passing |
| Visual audit | `docs/VISUAL_AUDIT.md` + `docs/visual_audit/` | contact sheets + findings |
| Visual QA | `docs/VISUAL_QA.md` | actual captures, issues, fixes |
| Store creative | `store_listing/` | 16 actual captures, 1024×500 graphic, 512 icon, copy |
| Asset provenance | `docs/ASSET_REGISTER.csv`, `assets/ASSETS.md` | 100 recorded entries |
| Package/performance | `docs/PERFORMANCE.md`, `docs/MEMORY_AND_BUILD_REPORT.md` | measured |

## Verification
- Core suite: **PASS — 124 checks**; ad contract: **PASS — 8 checks**.
- Android API 35 x86_64 emulator, package `com.lifeexe.game`; installed and
  launched; captures at 1080×2400 and 720×1280.
- Debug APK: **62 MB**; installed base APK measured **62 MB**.
- Release AAB: **33 MB**; `jarsigner -verify` → **jar verified**.
- Manifest permissions: **VIBRATE only** (normal, optional haptics). No INTERNET,
  no runtime permissions.
- SHA-256:
  - APK `853bea399d6e6e75aa7ef665e2732157953b15ad6d7f78e6776f9e9984cc7956`
  - AAB `329104e27375e218a5406568694cc3479657ed0ca6ec7ccb75bccdf6e5c78849`
- Peak process-tree RAM: import **823.7 MB** (earlier measured), debug build
  **943.7 MB**, AAB **2,132.4 MB** / 26.3 s.
- AAB excludes `store_listing/`, tests, tools, source packs and acquired source.
- 15 business WebPs have 15 unique content hashes; tiers change the building,
  stage, staff and props, not a tint.

## Important caveats
- AAB is signed with a **local throwaway verification key**, not an owner upload
  key. Do not publish as-is.
- No physical-device test; emulator with software rendering only.
- Property, event, origin and hero illustrations remain legacy flat art and are
  the next visual target. Replacing them with shop exteriors would be wrong.
- Kenney source sprites are 99–132 px and are upscaled 2.5–4×; a 3D render pass at
  high resolution is the next fidelity step.
- The 1080 Empire capture needs a scroll to show all three businesses; the
  720 card shows one card and a deliberate next-card scroll cue.
- No push, Play upload, monetization, cloud, ads or analytics was performed.

## Reproduce
```bash
tools/run_tests.sh
python3 tools/make_business_scenes.py
python3 tools/make_career_scenes.py
tools/build_debug_apk.sh
LIFE_EXE_RELEASE_PASSWORD=... tools/build_aab.sh
```
See `docs/BUILD.md`, `docs/ART_BIBLE.md`, `docs/VISUAL_AUDIT.md` and
`docs/VISUAL_QA.md`.
