# LIFE.EXE — Architecture

## Layers
```
UI (Control scripts)
  -> Game (autoload facade: session lifecycle, save, signals)
      -> SimulationService (life actions, events, jobs, prestige)
          -> EconomyService (wallet, pending income, purchases)
          -> GameState (single authoritative mutable state)
      -> SaveManager (versioned atomic JSON + rotating backups)
  -> ContentDB (read-only validated JSON content)
```
UI never mutates state or money directly. UI calls `Game.<intent>()` methods.
Core services have no dependency on Control nodes, scenes, frame rate, or input.

## Authoritative state
`GameState` wraps one dictionary containing:
- `run`: per-life values (age, stats, cash, businesses, job, action history).
- `meta`: persistent values (Legacy, upgrades, achievements, settings, runs).
- `clock`: persisted timestamps for income and energy accrual.
- `log`: short player-facing history.

Services operate on this single object. Serialization lives only in `GameState`.

## Determinism
- All randomness uses `RandomNumberGenerator` seeded from `run.seed` plus a
  deterministic counter (`actions_taken`). No RNG state is left implicit.
- Time is injected into service calls as Unix seconds. Tests pass a fake clock.
- Passive income is a pure function of elapsed time and business levels.
- Actions have no frame-based deltas; an action is one atomic transaction.
- The same starting state + same action list produces the same state hash.

## Save format
```json
{
  "format": "life_exe_save",
  "schema_version": 1,
  "saved_at": 1760000000,
  "state": { "run": {}, "meta": {}, "clock": {}, "log": [] },
  "checksum": "<sha256 of canonical state JSON>"
}
```
Writes use a temp file + rename. Primary save plus two rotating backups.
Load order: primary, backup 1, backup 2. Corrupt or incompatible files fall back.
Migrations are explicit functions keyed by source schema version.

## Offline progression / no duplicate payouts
`last_income_unix` and `last_energy_unix` are persisted. On startup:
1. Load state.
2. Compute `elapsed = clamp(now - last_income_unix, 0, 8h)`.
3. Add `elapsed * income_rate` to `pending_income`.
4. Set `last_income_unix = now`.
5. Regenerate energy using the same bounded elapsed interval.
6. Persist immediately.
7. Present an offline summary; the pending cash still requires an explicit Collect.

Because the clock advances before presentation and is saved, relaunching cannot
re-award the interval. While active, the same clock is advanced at 1 Hz.

## Content and validation
`data/*.json` is loaded once. `ContentDB.validate()` checks required fields,
unique IDs, numeric ranges, and referential integrity. Tests fail on invalid data.

## Testing
Headless Godot test runner exercises pure services with a fake clock:
economy, action gating, career, events, business escalation, offline cap,
double-settlement prevention, save round-trip, backup recovery, checksum failure,
schema migration, prestige, and deterministic state hashes.

## Android
- GL Compatibility renderer for broad device support.
- Portrait orientation, immersive mode, safe-area offsets.
- Only local storage (`user://`), no network permissions requested by the game.
- Export preset builds a signed debug APK for local installation.
