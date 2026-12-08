# LIFE.EXE — Testing Report

## how to run
```bash
tools/run_tests.sh
```
Runs:
1. `tests/test_runner.gd` — core simulation/economy/persistence/content suite.
2. `tests/test_ad_service.gd` — monetization boundary contract.

## Last run
- **Core suite:** 124 checks, 0 failures. `RESULT: PASS — 124 checks passed`
- **Ad-service contract:** 8 checks, 0 failures. `RESULT: PASS — 8 ad checks`
- Godot headless scene smoke: main scene loads and runs with no script errors.
- Android: debug APK installed and launched on a 1080×2400 Android 15 emulator;
  Life, Career, Empire, HQ and offline screenshots captured from the running app.

## Coverage highlights
### Content validation
- 4 origins, 8 skills, 6 career paths, 18 roles, 3 businesses, 10 employees, 5 properties,
  20 events, 14 achievements, 4 origins, daily/weekly goals and relationship content validate.
- Referenced skills, employees, businesses and effects resolve.

### Economy (integer paise)
- Earn/spend exactly once; overspend and negative spend rejected.
- Deposit/withdraw round trip; no negative balances.
- All three business types purchase/upgrade/hire.
- Business purchase, duplicate purchase rejection, upgrade, employee hire,
  duplicate role rejection, wages/revenue/net rates.
- Reputation scales demand; net worth reconciles cash, savings, pending, book value,
  property and liabilities.
- Savings interest at 8% annual for a full simulated year.
- Bounded ledger (100 entries) and feed (30 entries).

### Simulation
- Energy gating; cash-cost gating.
- Side hustle, work shifts, salary, career XP, job requirement gating, skill courses.
- Business passive income, offline cap at 24h, identical settlement for identical
  elapsed intervals, same-timestamp re-settlement pays zero (idempotency).
- Clock rollback produces no income and increments the anomaly count.
- Relationship meet/spend/commit milestones and romance achievement.
- Event trigger/choice resolution, event counter, pending event cleared.
- Identical seeds + actions + durations produce identical state hashes.
- Offline-eligible events queue for player resolution.
- Currency display switch; UTC daily directive reset.
- Daily goal completion and exactly-once goal rewards.
- Achievement unlock and no double reward.

### Persistence
- Save/load checksum equality and state hash equality.
- Atomic save, second save rotates backup, corrupt primary falls back to backup.
- v0 migration adds skills, goals, clock fields.
- Save envelope contains no credentials/personal data.
- Backup recovery is flagged.

### UI smoke
- Captured 720×1280 and 720×1600 reference layouts, plus 1080×2400 Android captures.
- Verified tall-screen layouts after finding and fixing safe-area width overflow.

## Manual Android checks
- First-run title → origin flow → name → Begin Life.
- Continue an existing local save.
- Offline summary after 2h and after longer gaps.
- Collect button moves pending to cash exactly once.
- Empire tile opens Business HQ via Manage; upgrade/hire actions operate on real state.
- Bottom navigation across all five tabs.
- No network permission; app works in airplane-mode-equivalent local environment.

## Not automated / not claimed
- Multi-day retention, closed beta, monetization and store upload are not in scope.
- No physical-device test was possible; verification used the local API 35 x86_64 emulator.
- Clock tampering cannot be made fully secure offline; the game handles rollback and
  caps and does not claim tamper-proof time.

## Final Android save check
After the offline modal fix, the app settled an offline interval, wrote a
5,307-byte primary save plus 5,307-byte and 5,001-byte backups, survived
`am force-stop`, relaunched, and continued the same life. This closes the
persistence path on Android beyond the desktop/headless tests.

## Final artifact verification
- Debug APK: 64 MB, `aapt2 dump permissions` reports **no permissions**.
- Release AAB: 35 MB, `jarsigner -verify` → **jar verified**; self-signed local
  verification key (not an owner upload key).
- AAB contents contain `BundleConfig.pb`, the base manifest, native libraries and
  no store screenshots/source-art/tool/doc payloads.
