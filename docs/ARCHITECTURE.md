# LIFE.EXE — Architecture

## Decisions
- **Engine:** Godot 4.7.2 stable, GDScript, GL Compatibility renderer.
- **UI:** one portrait shell, code-built Control hierarchy + a shared theme.
- **State:** one `GameState` dictionary wrapper. No system owns a second copy.
- **Money:** `EconomyService` is the only writer of wallet, savings, pending
  income, purchases, revenue, wages, and transaction history. Amounts are int64
  paise. No floats in financial math.
- **Simulation:** `SimulationEngine` owns deterministic actions, tick settlement,
  careers, skills, events, relationships, and achievements. It calls Economy for
  all money movement. It has no UI/frame dependency; `now_unix` and elapsed time
  are injected.
- **Persistence:** `SaveManager` writes versioned, checksummed JSON atomically to
  `user://saves/`, with two rotating backups. Loading validates, migrates, and
  falls back to backups on corruption.
- **Offline:** pending-income bucket + persisted `last_tick_unix`; settle once,
  persist immediately, show summary. Re-launch cannot replay the same interval.
- **Content:** read-only JSON validated by `ContentDB`; content is not embedded
  in UI scripts.
- **Goals/achievements:** deterministic, exactly-once rewards credited through
  EconomyService; daily UTC / weekly Monday resets.
- **Monetization boundary:** `AdService` exposes an unavailable-by-default mock
  provider; no real ad SDK, IDs or paid features are shipped.
- **Art direction:** asset-first isometric business dioramas composed from Kenney
  CC0 sprites, with original platform/lighting composition; employee portraits
  and ornate frames. The UI is native Godot Control nodes, no web views.
- **No backend, no network permission, no paid services, no LLM simulation.**

## Layers
```
UI (Control)  ->  Game (autoload facade)  ->  SimulationEngine
                                            ->  EconomyService
                                            ->  GameState
                                            ->  SaveManager
ContentDB (JSON) ---------------------------^
```
UI may only call public `Game` intents and read an immutable-ish snapshot/state
through accessors. UI never calls `EconomyService.add_money`.

## Directory map
```
project.godot
export_presets.cfg
scenes/main.tscn
scripts/game.gd              # autoload facade/lifecycle
scripts/core/game_state.gd
scripts/core/economy_service.gd
scripts/core/simulation_engine.gd
scripts/core/content_db.gd
scripts/core/save_manager.gd
scripts/platform/ad_service.gd # monetization interface, mock only
scripts/ui/*.gd, plot_backdrop.gd, sfx.gd
data/*.json
tests/*.gd
docs/*.md
assets/...
```

## Game facade API (integration contract)
Lifecycle/read:
- `new_life(name, background_id)`.
- `continue_session() -> {ok, summary}` — settle offline once.
- `has_save()`, `has_active_session()`.
- `tick(now_unix)` — called 1 Hz by `_process` and on resume/pause.
- `get_state()`, `get_content()`.
- `save_now()`, `reset_all_progress()`.
Intents:
- `perform_action(action_id)`, `work_shift()`, `train_skill(skill_id)`.
- `take_job(job_id)`.
- `buy_business(biz_id)`, `upgrade_business(biz_id)`, `hire_employee(biz_id, emp_id)`.
- `collect_pending()`, `deposit_savings(paise)`, `withdraw_savings(paise)`.
- `buy_property(prop_id)`.
- `relationship_action(action_id)`.
- `resolve_event(choice_index)`.
- `set_setting(key, value)`, `mark_tutorial_seen()`.
- Read helpers: `pending_event_view()`, `goal_views()`.

UI signals: `state_changed`, `life_started`, `offline_settled`, `event_opened`,
`achievement_unlocked`, `goal_completed`, `toast`, `save_status`.

## Simulation tick
`advance_to(now_unix)` computes `elapsed_real = clamp(now - last_tick, 0, 24h)`,
converts it to game seconds with
`game_seconds = elapsed_real * 86400 / seconds_per_game_day`, and:
1. advances `sim_seconds` and age;
2. regenerates energy using integer milli-energy + persisted remainder;
3. settles business/property net profit and savings interest into pending;
4. processes due delayed effects;
5. can queue one eligible event on a long return (player still chooses);
6. evaluates achievements;
7. sets `last_tick_unix = now`.
Game layer saves immediately after offline settlement and on every action.
All arithmetic is integer and deterministic. A backwards clock is treated as
zero elapsed, increments an anomaly counter, and awards nothing.

## Save schema
```
{
  "format": "life_exe_save",
  "schema_version": 1,
  "saved_at_unix": 0,
  "state": { "run": {}, "world": {}, "meta": {}, "clock": {} },
  "checksum": "<sha256 canonical state>"
}
```
Version 0 legacy is migrated (adds skills, savings, properties, relationship,
settings, clock defaults). Migration tests are mandatory.
Atomic write: temporary file + rename. Backup rotation: primary -> .bak1 -> .bak2.
Corrupt primary => try backup 1, then backup 2. If all are invalid, load returns
a clear failure and the UI offers a new life; no invalid state is applied.
The v0 migration test covers legacy saves.

## Determinism and tests
RNG is `RandomNumberGenerator` seeded with `run.seed`; event rolls hash event
attempt number/action count. Same state + action sequence => same hash.
Headless tests use a fake clock and in-memory save directory. Test categories:
economy integer math, purchases, business net profit, upgrades, employees,
savings interest, property, career requirements, skills, events, delayed effects,
relationships, achievements, offline cap, no duplicate payouts, clock rollback,
save round-trip, backup recovery, checksum, migration, determinism.

## Android
- `export_presets.cfg`: Android debug (arm64-v8a + x86_64) and release AAB
  (arm64-v8a), package `com.lifeexe.game`, portrait, immersive, OpenGL Compatibility.
- No INTERNET/network-state permission is requested.
- Local SDK/JDK under `.tools/`; build output under `build/android/`.
- Debug APK was installed and launched on a 1080×2400 Android 15 emulator, with
  actual gameplay screenshots captured.
- Release AAB uses a local throwaway verification key; owner signing material is
  not present and publication is explicitly out of scope.
- Art assets are addressed through `assets/kenney`, `assets/business_plots`, and
  `assets/ui`; provenance/licensing in `assets/ASSET_REGISTER.csv`.
