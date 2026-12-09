# LIFE.EXE — Final Delivery Report

## Outcome
LIFE.EXE is a complete, playable, offline Android MVP in Godot 4.7.2/GDScript,
with an asset-first isometric Empire screen, a deterministic economy, versioned
recoverable saves, a headless regression suite, a verified debug APK, a
release-configured signed AAB, documentation and a store creative package.

The requested visual correction was addressed on **one screen first**: the
Freelance Agency card now uses one complete licensed isometric home-office
illustration (Pixabay Content License, Vilkasss), framed as a single scene. It
is not an assembled city environment. See
`store_listing/screenshots/03_empire.png` and `04_business_hq.png`, captured from
the Android app.

## Deliverables
| Artifact | Path | Status |
|---|---|---|
| Godot project/source | `project.godot`, `scripts/`, `data/`, `scenes/` | complete |
| Debug APK | `build/android/life-exe-debug.apk` | installed + launched at 1080x2400 and 720x1280 |
| Release AAB | `build/android/life-exe-release.aab` | release-configured, locally signed |
| Core tests | `tests/test_runner.gd` | 124/124 passing |
| Ad contract tests | `tests/test_ad_service.gd` | 8/8 passing |
| Store creative | `store_listing/` | 7 actual Android screenshots, 1024×500 feature graphic, 512 icon, copy |
| Documentation | `docs/`, `README.md` | design, architecture, economy, schema, build, testing, privacy, art, performance |
| Asset provenance | `docs/ASSET_REGISTER.csv`, `assets/ASSETS.md`, `assets/kenney/README.md` | 112 recorded entries |

## What is in the game
- 4 illustrated origins, start at 18, 7 attributes, 8 skills.
- 6 career paths and 18 roles; career XP, shifts, requirements, satisfaction.
- 3 businesses, 5 upgrades each, reputation-scaled demand, up to 3 employees each.
- 10 employees with portraits, wages and role restrictions.
- 5 property tiers; savings; net worth; bounded ledger.
- 20 authored events with triggers, choices, requirements, delayed effects.
- 14 achievements and daily/weekly directives with exactly-once rewards.
- Relationship arc with 4 actions, compatibility, affection/trust, 3 milestones.
- 24-hour offline cap, idempotent settlement, Welcome Back summary, pending vault.
- Versioned checksummed saves, two backups, corruption fallback, v0 migration.
- Native portrait UI, sound/music/haptics/reduced-motion settings, title/origin flow.
- No accounts, network permission, ads, analytics, purchases, LLM or backend.

## Visual correction: evidence
Acquired Kenney CC0 isometric buildings, city grounds, vehicles and toon characters;
acquired one complete licensed Freelance Agency home-office illustration (Pixabay Content License, Vilkasss) and prepared 15 business card images; Retail/Startup remain prototypes pending complete-illustration replacement;
original ornate frame, employee portrait medallions, street props and five-tier growth;
The Empire screen presents each business as a large illustrated object with:
- one complete isometric home-office illustration, no assembled city environment;
- distinct business identity and tier art;
- gold frame, layered depth, serif name, growth pips, staff portraits, profit;
- a Business HQ sheet with the same scene, financial breakdown, upgrade preview art
  and employee portraits.

The supplied reference images were **not copied**; only design principles were
used. Provenance and licenses are recorded in `docs/ASSET_REGISTER.csv`.

## Verification evidence
- Core suite: **PASS — 124 checks**; ad contract: **PASS — 8 checks**.
- Headless scene smoke capture at 720×1600: pass.
- Android 15 emulator, package `com.lifeexe.game`, activity
  `com.godot.game.GodotAppLauncher`: installed and launched.
- Cold start: **1.221 s** TotalTime.
- Manifest permissions: **none** (verified with `aapt2 dump permissions`).
- Release AAB: 35 MB, `jarsigner -verify` **jar verified**, self-signed local key.
- Debug APK: 64 MB, signed debug, both arm64-v8a and x86_64.
- SHA-256:
  - APK `e9ebdca5bce87ef277679283c367af5a5b927463943552265c9e663948915e5a`
  - AAB `0d3701783062fcdfe6aba7eacfea8162d5f60a2c8ca80b7f68effde497ac9a28`
- Save verification: 5,307-byte primary + 5,307/5,001-byte backups; survived
  force-stop and relaunch after an offline collect.
- Store screenshots are actual 1080×2400 Android captures from this build.

## Important caveats
- The AAB is signed with a **local throwaway verification key**, not an owner
  upload key. It is release-configured and structurally valid but **must not be
  published as-is**. No owner credentials were available or embedded.
- No physical Android device was available; the verification device is the local
  API 35 x86_64 emulator with software rendering.
- The host emulator is fragile (`swiftshader_indirect` segfaults; `-gpu off` hangs
  under memory pressure). `-gpu guest` is used in the build docs.
- Whole-tile artwork taps can be inconsistent; the visible **Manage** action
  reliably opens Business HQ. The UI copy points to Manage.
- Release publication, Play Console upload, remote git push and owner-key signing
  were not performed and require explicit owner action.
- Further post-MVP features (inheritance, stock market, family depth, monetization,
  cloud, notifications, localization) are intentionally deferred.

## Reproduce
```bash
tools/run_tests.sh
JAVA_HOME=$PWD/.tools/jdk17 .tools/godot/godot --headless --path . \
  --export-debug "Android Debug" build/android/life-exe-debug.apk
# AAB (local verification key; requires LIFE_EXE_RELEASE_PASSWORD)
LIFE_EXE_RELEASE_PASSWORD=... tools/export_release_aab.sh
```
See `docs/BUILD.md` for the emulator and full Gradle/AAB workflow.
