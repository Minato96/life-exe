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
scripts/core/event_engine.gd?  (kept inside simulation for MVP)
scripts/ui/*.gd
data/*.json
tests/*.gd
docs/*.md
assets/...
```

## Game facade API (integration contract)
Lifecycle/read:
- `start_new_life(name, background_id, seed_override=-1)`
- `load_existing() -> bool`
- `has_save() -> bool`
- `tick(now_unix)` — called 1 Hz and on resume/pause.
- `state()` / `snapshot()` — read only.
- `continue_session() -> OfflineSummary` — settle offline once.
- `save_now()`.
Intents:
- `perform_action(action_id) -> ActionResult`
- `take_job(job_id) -> ActionResult`
- `train_skill(skill_id) -> ActionResult`
- `buy_business(business_id) -> ActionResult`
- `upgrade_business(business_id) -> ActionResult`
- `hire_employee(business_id, employee_id) -> ActionResult`
- `collect_pending()`.
- `deposit_savings(amount_paise)` / `withdraw_savings(amount_paise)`
- `buy_property(property_id)`.
- `relationship_action(action_id)`.
- `resolve_event(event_id, choice_index)`.
- `set_setting(key, value)`.
- `dismiss_offline()`.

## Simulation tick
`advance(now_unix)` computes `elapsed_real = clamp(now - last_tick, 0, cap)`, converts
to game seconds (`elapsed_real * seconds_per_game_day`? See implementation) and:
1. settles business net profit + savings interest + property rent into pending;
2. regenerates energy (integer milli-energy, capped);
3. advances sim time and age;
4. processes scheduled delayed effects;
5. updates achievements;
6. persists `last_tick_unix` immediately after offline settlement.
All arithmetic is integer and deterministic. A backwards clock is treated as
zero elapsed and recorded as a clock anomaly (no reward).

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
Corrupt primary => try backups; if all fail, offer new life but preserve a
quarantined copy for diagnostics.

## Determinism and tests
RNG is `RandomNumberGenerator` seeded with `run.seed`; event rolls hash event
attempt number/action count. Same state + action sequence => same hash.
Headless tests use a fake clock and in-memory save directory. Test categories:
economy integer math, purchases, business net profit, upgrades, employees,
savings interest, property, career requirements, skills, events, delayed effects,
relationships, achievements, offline cap, no duplicate payouts, clock rollback,
save round-trip, backup recovery, checksum, migration, determinism.

## Android
- `export_presets.cfg`: Android debug, arm64-v8a + x86_64, package
  `com.lifeexe.game`, portrait, immersive, OpenGL Compatibility.
- Local SDK/JDK under `.tools/`; build output under `build/android/`.
- Verified on an Android emulator with `adb install` + launch + screenshot.
