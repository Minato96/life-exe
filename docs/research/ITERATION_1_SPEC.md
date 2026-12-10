# LIFE.EXE — Iteration 1 Retention & Core-Loop Specification

> **Role:** Retention Psychologist  
> **Inputs Synthesized:** `MARKETING_REPORT.md`, `DESIGN_REVERSE_ENGINEERING.md`, `DATA_MINING_REPORT.md`, Live Baseline Player Reports (**Dana**, BitLife commuter — 2/10; **Tom**, Tycoon fan — 2/10), and direct code audit of `scripts/game.gd`, `scripts/core/simulation_engine.gd`, `scripts/core/economy_service.gd`, `scripts/ui/main.gd`, and `data/*.json`.  
> **Design Constraint:** 100% offline-first Godot 4.x Android mechanics. Zero servers, zero ad-network SDKs, zero dark patterns, zero paywalls.

---

## 1. Psychological Diagnosis: Why Both Testers Loved Minute 1 — Then Scored 2/10

Both Dana and Tom validated the **Session 1 Hook** (first 90 seconds):
* **Endowed Progress & Clear Next Step:** `NEXT GOAL: Save ₹12,500 for Freelance Agency (84%)`, witty Turning Point writing, floating cash/stat deltas, and momentum streaks worked immediately.
* **Why retention collapsed to 0% on Session 2 (D1):**
  1. **Catastrophic Trust Break (Save Soft-Lock):** Closing and reopening the app with a `pending_event` active hides the popup and permanently locks every action (`Resolve the active life event first`). In mobile games, a broken save on Return #1 is an instant uninstall.
  2. **Inverted Return Loop (Punishment Instead of Reward):** Idle/sim return sessions rely on **time-release gratification** ("Welcome Back!"). Instead, sleeping 10h (`away 600`) silently aged both testers **600 game days (~1.64 years)** for **₹0** with no Welcome Back screen — while for players who *did* own a business, 24h @ 100% efficiency collapsed the entire ₹50L endgame overnight.
  3. **Broken Variable-Ratio Heartbeat:** `MAX_EVENT_HISTORY = 40` against a 20-event pool permanently exhausts all narrative events within ~30–60 minutes, killing the BitLife-style variable-ratio anticipation loop.
  4. **Hidden Constraints & Invisible Micro-Feedback:** Hidden `3/3` daily shift cap caused wasted taps and error buzzers (Tom); `+1..+3` stat actions barely moved 0–100 bars; flat ₹300–₹1,500 goals became irrelevant by minute 10.
  5. **Zero Meta-Loop (D7/D30 Cliff):** Retiring or Game Over yields a Grade (`F`–`S`) with 0% mechanical carryover, eliminating the "Live Another Life" prestige pull.

---

## 2. Ruthless Scope Filter (What We Dropped)

| Dropped From Research | Reason |
| :--- | :--- |
| Rewarded video ads / IAP ("Pro Permit", "Watch ad to 2×") | Requires ad SDK / store billing; out of scope for offline Iteration 1. |
| Server-driven LiveOps / seasonal events / co-op contracts | Violates offline-first Android architecture. |
| Android local push notifications | Medium OS-plugin effort; meaningless until the return loop itself is fixed (Iteration 2). |
| 25-level business overhaul + 5 new businesses + 30-day login calendar | Too large for Iteration 1; save for Iteration 2 once core loop & prestige are rock-solid. |
| Loss-aversion dark patterns (energy paywalls, punishing streak resets) | Contradicts Egg, Inc. (4.7★) fair-feeling design ethos. |

---

## 3. Iteration 1 Specification (8 Ranked High-Impact Items)

### #1 [P0 — Soft-Lock Killer] Auto-Reopen Persisted `pending_event` & Self-Healing Guard
* **Retention Impact:** Saves **100%** of returning sessions that paused on a Turning Point (fixes Dana & Tom's #1 blocker).
* **Root Cause in Code:**
  * `scripts/game.gd:123` (`continue_session()`) never checks `simulation.pending_event_view()` or emits `event_opened`.
  * `scripts/game.gd:149` (`resume_from_background()`) never emits `event_opened` if a `pending_event` exists or rolled during `advance_to()`.
  * `scripts/ui/main.gd:4347` (`_flush_pending_modals()`) only checks the in-memory `_pending_event_view` (which is `{}` on fresh launch) and never falls back to `game.pending_event_view()`.
* **Concrete Spec:**
  1. In `scripts/game.gd` `continue_session()` and `resume_from_background()`: after `advance_to()` and `save()`, check `var pev := simulation.pending_event_view()`. If `not pev.is_empty()`, emit `event_opened.emit(pev)` (note: `main.gd` already defers it behind `_modal_kind == "offline"` if Welcome Back is open, and `_show_offline` calls `_show_pending_event_if_any()` on close).
  2. In `scripts/ui/main.gd` `_flush_pending_modals()`:
     * If `_pending_offline` is non-empty → show offline modal and return.
     * Else if `_pending_event_view` is non-empty → consume and show it.
     * **Fallback:** Else call `_show_pending_event_if_any()` (which queries `game.pending_event_view()` directly from persisted state).
  3. **Self-Healing Guard** in `scripts/game.gd` `_handle_outcome()`: whenever `not outcome.get("ok", false)` and `not simulation.pending_event_view().is_empty()`, immediately emit `event_opened.emit(simulation.pending_event_view())` so no player can ever be stuck seeing `"Resolve the active life event first"` without the modal opening.
* **Acceptance Criteria:** Trigger any Turning Point → quit/reopen (`continue_session`) → Turning Point modal opens immediately (or right after Welcome Back closes). Tapping any action while `pending_event` is set re-opens the modal instead of soft-locking.

---

### #2 [P0 — Return-Loop Killer] Decoupled Offline Vault (6h Cap @ 35%) + Employed Stipend & Guaranteed Welcome Back
* **Retention Impact:** Fixes **D1 return loop** (Dana & Tom's #2 blocker) AND **overnight endgame collapse** (`DATA_MINING_REPORT.md` Flag #1). Research shows time-capped offline earnings (4–8h @ 25–50%, e.g., Egg, Inc.'s 6h @ 50%) create a natural 2–3×/day check-in rhythm without skipping the game.
* **Root Cause in Code:**
  * `scripts/core/simulation_engine.gd:314–321` (`advance_to()`): converts up to 24 real hours (`86,400s`) directly into `world["sim_seconds"] += 1,440 game days` (~4 years!), aging the player 600 days during a 10h sleep while paying **₹0** if they own no businesses, and **₹5.4 Cr** if they own a Startup.
  * `scripts/ui/main.gd:3426` hardcodes `"Offline earnings cap at 24 real hours."`
* **Concrete Spec:**
  1. **Add to `data/game_balance.json`:**
     ```json
     "offline_cap_hours": 6,
     "offline_efficiency_bps": 3500,
     "offline_seconds_per_game_day": 900,
     "offline_summary_min_seconds": 300,
     "offline_unemployed_stipend_paise_per_hour": 10000
     ```
  2. **Stop Silent Offline Aging (`scripts/core/simulation_engine.gd` `advance_to()`):**
     * Define `var is_offline_gap := elapsed >= 60` (1+ real minute away; active foreground `_process` ticks every `1s`).
     * **Foreground ticks (`elapsed < 60`):** keep existing live clock (`sim_seconds += elapsed * DAY_SECONDS / seconds_per_day`, passive accrual at 100%, energy regen).
     * **Offline gaps (`elapsed >= 60`):**
       * **Do NOT age `world["sim_seconds"]`!** (Add `0` to `sim_seconds` during offline gaps — your life ages only when you actively play or tap `+ DAY`. Never wake up 2 years older!)
       * Cap `var capped_seconds := mini(elapsed, offline_cap_hours * 3600)` (6 real hours = `21,600s`; set `capped = elapsed > cap_seconds`).
       * **Energy Restore:** Restore energy proportionally up to 100% (`energy_gain = max_energy * capped_seconds / 1800` → full 100% recharge in 30 real min away).
       * **Business/Property/Savings Vault (35% efficiency):** Convert `capped_seconds` into offline vault days using `offline_seconds_per_game_day = 900` (15 real min = 1 vault day → 6h = 24 vault days) multiplied by `offline_efficiency_bps / 10000` (**35%** → max **8.4 effective days** of passive net at 6h cap).
         * *Result check:* Freelance Agency (₹2,700/day) yields **₹5,670** in 1.5h and **₹22,680** at 6h cap (exciting windfall, ~45% toward Retail Store, no endgame collapse). Software Startup (₹37,500/day) yields **₹3,15,000** at 6h cap (rewarding, doesn't skip ₹50L Living Legend).
       * **Employed / Hustle Offline Stipend (when `owned_business_count == 0`):**
         * If employed (`not job.is_empty()`): accrue `stipend = salary_paise_per_day * 35 / 100 * capped_seconds / 3600` (35% of 1 shift per real hour away, capped at 6h). Example: Barista (₹700/day) earns **₹367** in 1.5h and **₹1,470** at 6h cap. Credit via `economy.add_pending(state, stipend, "Offline shift stipend")` and include `"offline_stipend_paise"` in `summary`.
         * If unemployed (`job.is_empty()` and 0 businesses): accrue `stipend = offline_unemployed_stipend_paise_per_hour * capped_seconds / 3600` (**₹100/hr**, capped at **₹600** for 6h) labeled `"Side-Hustle Tips"`.
  3. **Welcome Back Modal (`scripts/ui/main.gd` `_show_offline()`):**
     * Set `summary["offline_relevant"] = elapsed >= offline_summary_min_seconds` (**5 real minutes / 300s**, or `summary_threshold_seconds` when explicitly passed lower by tests) AND `(net_pending_paise > 0 or energy_gained_milli > 0 or not delayed_notes.is_empty())`.
     * Display `"While You Were Away"` duration in **real hours/minutes** (e.g., `"6h 0m (capped)"` or `"1h 30m"`), NEVER `"600 days"`.
     * Add `"Auto-Shift Stipend"` (or `"Side-Hustle Tips"`) row to the receipt when `offline_stipend_paise > 0`.
     * Replace hardcoded `"24 real hours"` cap notice with `"Offline vault caps at %d real hours (%d%% rate)." % [cap_hours, eff_pct]`.
* **Acceptance Criteria:**
  * `away 600` (10h) with a Barista job and 0 businesses: Age increases by **0 days**; **Welcome Back!** opens with **+₹1,470** (`Auto-Shift Stipend`) + full Energy + `"6h 0m (capped)"`.
  * `away 600` with Freelance Agency: Age increases by **0 days**; **Welcome Back!** opens with **+₹22,680** (35% × 6h cap) — never ₹5.4 Crore!

---

### #3 [P0 — Narrative Heartbeat] Event Pool Recycling (`40 → 8`), Pity Timer (`+15%/miss`), & 12 New Punchy Life Events
* **Retention Impact:** Keeps **variable-ratio reinforcement** alive indefinitely (fixes `DATA_MINING_REPORT.md` Flag #2 and `DESIGN_REVERSE_ENGINEERING.md` Priority #1).
* **Root Cause in Code:**
  * `scripts/core/simulation_engine.gd:10`: `const MAX_EVENT_HISTORY := 40` while `data/events.json` only has **20** events → permanent 0-event drought after ~30–60 min.
  * `_roll_event()` has no pity timer → players can hit 5–8 consecutive silent days.
* **Concrete Spec:**
  1. **Lower History Cap:** Change `const MAX_EVENT_HISTORY := 8` in `scripts/core/simulation_engine.gd:10` (so at least 8 other events must occur before any event can repeat, and a 32-event pool stays fresh forever).
  2. **Pity Timer (`world["event_miss_streak"]`):**
     * Add `event_miss_streak: 0` to `world` defaults in `create_life()` and `ensure_defaults()`.
     * In `_roll_event(chance_override_bps: int = -1)`:
       * **FTUE Guarantee:** If `int(run.get("actions_taken", 0)) == 2 and int(run.get("event_count", 0)) == 0 and base_chance > 0`: set `chance = 10000` (guarantees first witty Turning Point within ≤45s!).
       * **Pity Bonus:** `var pity_bps := int(world.get("event_miss_streak", 0)) * 1500` (**+15% per consecutive eligible miss**); `chance = mini(9500, chance + pity_bps)` (unless FTUE-guaranteed `10000`).
       * On failed roll: `world["event_miss_streak"] = int(world.get("event_miss_streak", 0)) + 1`.
       * On successful trigger: `world["event_miss_streak"] = 0`.
  3. **Author 12 New Punchy, Funny Life Events in `data/events.json`** (expanding pool **20 → 32**; every event uses existing `icon` values and maps to existing `EVENT_ART` keys in `main.gd` — or a fallback in `EVENT_ART` — with at least one free/no-requirement choice so cash-poor players are never locked):
     1. `chai_stall_tip` *(Early, no req)* — **"The Chai-Wallah's Stock Tip"**: Your neighborhood chai guy whispers a "guaranteed" penny-stock tip while pouring your cutting chai. *(Bet ₹2,000 [delayed 15d: +₹5,000 or ₹0] / Ask him about business instead [+3 Intel, +2 Rep] / Just pay ₹20 for the chai [+2 Mood])*
     2. `wifi_outage` *(Early, has_job)* — **"Wi-Fi Died Mid-Presentation"**: Your router blinks red right as the client asks for the Q3 numbers. *(Hotspot & wing it [+4 Charisma, +6 XP, -8 EN] / Blame "bandwidth optimization" [+2 Creativity, +2 Rep] / Reschedule calmly [+3 Mood])*
     3. `wedding_invite` *(Early/Mid, min_cash 500000)* — **"Third Cousin's Destination Wedding"**: You haven't spoken since 2016, yet you're invited to a 3-day palace wedding. *(Go & network hard [-₹5,000, +6 Charisma, +5 Rep, +4 Mood] / Send a classy envelope [-₹1,500, +3 Rep] / Fake a work deadline [+2 Discipline, -2 Mood])*
     4. `gym_bro_bet` *(Early, no req)* — **"The 30-Day Push-Up Bet"**: A hyper-caffeinated acquaintance bets ₹1,000 you can't beat their plank record. *(Accept the challenge [-10 EN, +5 Health, +₹1,000, +3 Discipline] / Spot them & laugh [+3 Mood, +2 Charisma] / Politely walk toward the smoothie bar [+2 Mood])*
     5. `office_fridge_thief` *(Mid, has_job)* — **"The Lunchbox Bandit"**: Someone ate your homemade biryani from the office fridge. Again. *(Leave a decoy ghost-pepper trap [+5 Mood, +3 Creativity, -2 Rep] / Host a "mystery" Slack poll [+4 Charisma, +4 XP] / Order delivery & move on [-₹500, +2 Mood])*
     6. `side_hustle_viral_reel` *(Early/Mid, min_actions 5)* — **"Accidental Viral Reel"**: Your 12-second rant about terrible coffee just hit 180K views overnight. *(Drop a link to your services [+₹4,000, +6 Rep, +3 Marketing] / Post a humble follow-up [+5 Charisma, +4 Mood] / Mute notifications & touch grass [+4 Health, +3 Discipline])*
     7. `angel_elevator_pitch` *(Mid, min_cash 1000000)* — **"Stuck in an Elevator with an Investor"**: The lift stalls between floors 7 and 8 with a famous angel investor staring at their watch. *(Deliver a 60-second pitch [-8 EN, +5 Charisma, +4 Negotiation, delayed 10d: +₹15,000] / Share your spare mints & chat human-to-human [+6 Rep, +3 Mood] / Pretend to inspect your shoes [+1 Mood])*
     8. `tax_season_panic` *(Mid/Late, has_business)* — **"Shoebox of Unfiled Receipts"**: Your accountant sends a single-word email: *"Really?"* *(Hire a pro to clean it up [-₹8,000, +6 Business Rep, +3 Finance] / Pull an all-nighter with spreadsheets [-18 EN, +4 Discipline, +4 Finance] / Negotiate an extension [+3 Negotiation, -2 Mood])*
     9. `intern_breaks_prod` *(Mid/Late, has_business, employee_count_min 1)* — **"Intern Dropped the Live Database"**: At 4:58 p.m. on a Friday, your newest hire whispers, *"So… how good are our backups?"* *(Fix it together & mentor them [-12 EN, +6 Leadership, +5 Business Rep] / Pay emergency contractor [-₹10,000, +3 Business Rep] / Order pizza & laugh through the pain [-₹1,500, +6 Mood, +3 Charisma])*
     10. `neighbor_startup_rival` *(Mid/Late, has_business)* — **"Copycat Across the Street"**: A rival opens with your exact tagline — minus one vowel. *(Launch a cheeky counter-campaign [-₹6,000, +8 Business Rep, +4 Marketing] / Invite them for coffee & split the niche [+5 Charisma, +5 Rep] / Ignore them & ship faster [+4 Discipline, +3 Business Rep])*
     11. `midnight_street_food` *(Any, relationship_active true)* — **"2 A.M. Street-Food Craving"**: Your partner texts: *"Hypothetically, how fast can you put on shoes?"* *(Sprint out for chaat & kulfi [-₹400, -5 EN, +8 Affection, +5 Mood] / Cook instant noodles together [+5 Affection, +4 Trust, +3 Mood] / Promise brunch tomorrow [+2 Health, -2 Affection])*
     12. `mentor_award_nomination` *(Late, reputation_min 35)* — **"Local '30 Under 30' Nomination"**: A city magazine wants to feature you — for a "modest sponsorship fee." *(Decline the pay-to-play & write an honest essay [+8 Rep, +5 Integrity/Mood, +4 Creativity] / Buy the glossy spread [-₹15,000, +10 Business Rep, +4 Charisma] / Nominate your team instead [+6 Leadership, +6 Rep, +4 Mood])*
* **Acceptance Criteria:** Playing 50 consecutive actions/days never runs dry (`eligible` stays non-empty); no more than 4 consecutive eligible rolls pass without an event; first event triggers on action #2 of a new life.

---

### #4 [P1 — Action Clarity & Tactile Juice] Visible `shifts_today` Counter (`2/3` / `Done 3/3 · Tap + DAY`) + Chunky Stat Gains (`+4..+6`)
* **Retention Impact:** Eliminates wasted taps & confusion (Tom's #2 UX complaint) and makes self-improvement taps visibly rewarding on the chunky candy bars (`DATA_MINING_REPORT.md` Flag #6).
* **Root Cause in Code:**
  * `scripts/ui/main.gd:1437`: Work Shift tile always reads `"Work Shift"` regardless of `shifts_today` (`0`, `1`, `2`, or capped `3`).
  * `data/actions.json`: `self_study` (`+2 Intel`), `exercise` (`+3 Health`), `network` (`+2 Charisma`), `volunteer` (`+3 Rep`) barely budge 0–100 meters.
* **Concrete Spec:**
  1. **Work Shift Tile (`scripts/ui/main.gd` around line 1431):**
     * Read `var shifts_today := int(run.get("shifts_today", 0))`.
     * If `shifts_today >= 3`:
       * `title_text = "Done 3/3 · Tap + DAY"`
       * `tag_text = "All shifts complete today"`
       * Dim tile (`btn.modulate = Color(1, 1, 1, 0.58)`).
       * On tap: pulse `_dock_day_btn` (or `_next_day_btn`) and show a gentle info toast (`"3/3 shifts done today — tap + DAY to rest & reset!"`, `"info"`) instead of an error buzzer!
     * Else (`shifts_today < 3`):
       * `title_text = "Work Shift (%d/3)" % shifts_today`
       * Keep existing pay + energy `tag_text`.
  2. **Chunky Stat Action Gains (`data/actions.json` + `_action_flavor()` in `simulation_engine.gd`):**
     * `self_study` (14 EN): `+5 Intelligence`, `+2 Discipline`
     * `exercise` (16 EN): `+6 Health`, `+3 Happiness`, `+2 Discipline`
     * `network` (14 EN, ₹250): `+5 Charisma`, `+3 Reputation`, `+2 Happiness`, `+2 Communication`
     * `volunteer` (14 EN, ₹100): `+6 Reputation`, `+4 Happiness`, `+2 Communication`
     * Update `_action_flavor()` text strings in `simulation_engine.gd:1770–1797` so feed lines match the new `+5/+6` values.
* **Acceptance Criteria:** Work Shift tile updates `Work Shift (0/3)` → `(1/3)` → `(2/3)` → `Done 3/3 · Tap + DAY`, then resets to `(0/3)` on `+ DAY`. Tapping Study/Exercise visibly shifts the stat bar by 5–6%.

---

### #5 [P1 — D7/D30 Meta-Loop] Real Prestige / Legacy Points (LP) & Permanent Next-Life Earnings Multiplier
* **Retention Impact:** Highest **D7 & D30** driver in idle/sim games (`MARKETING_REPORT.md` Hook #5, `DESIGN_REVERSE_ENGINEERING.md` Priority #2, `DATA_MINING_REPORT.md` Flag #3). Gives players a compelling reason to retire, experiment with new careers/backgrounds, and "Live Another Life".
* **Root Cause in Code:**
  * `scripts/core/simulation_engine.gd:1672` (`_trigger_life_over()`) and `legacy_report()` compute a Grade (`F`–`S`) and score (`0–100`) with **zero** persisted reward.
  * `scripts/game.gd:110` (`new_life()`) overwrites `state` from scratch without preserving `meta` from the previous life.
* **Concrete Spec:**
  1. **Persist `meta["legacy"]` across lives:**
     ```json
     "legacy": {
       "legacy_points": 0,
       "lifetime_lp_earned": 0,
       "lives_completed": 0,
       "best_grade": "",
       "best_net_worth_paise": 0,
       "ribbons_unlocked": []
     }
     ```
     * In `scripts/game.gd` `new_life()`: before calling `simulation.create_life()`, extract `prev_meta` from `state.meta()` (if loaded) else from `save_manager.load_state()` (if `has_save()`). Pass `prev_meta` into `simulation.create_life(..., prev_meta)` so `meta["legacy"]` and user settings (`currency`, `sound`, `music`, `haptics`, `reduced_motion`) carry into the new run. Only `reset_all_progress()` clears `meta["legacy"]`.
  2. **LP Award Formula (in `_trigger_life_over()` — awarded once per life via `run["lp_awarded"]` guard):**
     * `var report := legacy_report()`
     * `var lp_earned := maxi(1, floori(sqrt(float(peak_net_worth_paise) / 1000000.0)) + int(report["score"]) / 20)`
       * *Curve check:* Early C-grade run (₹10k NW, score 30) = `1 + 1 = 2 LP` (**+10%** next life). Mid B-grade run (₹1L NW, score 50) = `3 + 2 = 5 LP` (**+25%**). A-grade City Tycoon (₹10L NW, score 75) = `10 + 3 = 13 LP` (**+65%**). S-grade Living Legend (₹50L NW, score 90) = `22 + 4 = 26 LP` (**+130%**).
     * Increment `meta["legacy"]["legacy_points"] += lp_earned`, `lifetime_lp_earned += lp_earned`, `lives_completed += 1`, update `best_grade` & `best_net_worth_paise`, append `report["ribbon"]` to `ribbons_unlocked` if new.
     * Store `run["lp_earned_this_life"] = lp_earned` and return `lp_earned`, `total_lp`, and `legacy_bonus_pct` (`total_lp * 5`) inside `legacy_report()`.
  3. **Permanent Multiplier (`+5%` per LP, capped at `+500%` / 100 LP for sanity):**
     * Add helper `legacy_bonus_pct(target: GameState = null) -> int`: `return mini(500, int(s.meta().get("legacy", {}).get("legacy_points", 0)) * 5)`.
     * Apply `(100 + legacy_bonus_pct) / 100` to: `work_shift` salary, `perform_action` (`side_hustle`) earnings, `economy.business_revenue_for()` (pass `state` or `legacy_bonus_pct`), and `_grant_goal` rewards.
  4. **UI Visibility (`scripts/ui/main.gd`):**
     * On `_show_life_over_modal()`: display a golden Legacy pill right above `"Live Another Life"`: **`★ +%d Legacy Points  ·  Next Life: +%d%% All Earnings`**.
     * On Title Screen (`_show_title()`) & Life header when `total_lp > 0`: show compact badge **`★ %d LP (+%d%%)`**.
* **Acceptance Criteria:** Retiring a life awards ≥1 LP, persists across `new_life()`, visibly displays `+X%` Legacy bonus on the new run, and boosts Barista shift pay by `legacy_bonus_pct%`.

---

### #6 [P1 — Mid-Game Economy & Goals] Income-Scaled Goal Rewards (`1.5×–3×`) + Career→Business Synergy (`+20%`)
* **Retention Impact:** Keeps daily/weekly goals exciting past minute 10 and makes Career & Empire reinforce each other instead of Careers becoming dead weight (`DATA_MINING_REPORT.md` Flags #4 & #6).
* **Root Cause in Code:**
  * `scripts/core/simulation_engine.gd:1258` (`_grant_goal()`): pays flat `₹300–₹1,500` even when earning `₹50,000/day`.
  * `scripts/core/economy_service.gd:118–136`: `business_revenue_for()` ignores the player's active career `path_id`.
* **Concrete Spec:**
  1. **Income-Scaled Goal Rewards (`simulation_engine.gd`):**
     * Add helper `daily_income_reference() -> int`:
       `var passive := economy.passive_per_day(state)`
       `var job_day := int(current_job().get("salary_paise_per_day", 0)) * 3`
       `return maxi(passive, maxi(job_day, 50000))` (floor ₹500).
     * Add helper `scaled_goal_reward(goal: Dictionary, is_weekly: bool) -> int`:
       * Daily: `maxi(int(goal.get("reward_paise", 0)), daily_income_reference() * 15 / 10)` (**1.5×** daily income).
       * Weekly: `maxi(int(goal.get("reward_paise", 0)), daily_income_reference() * 3)` (**3.0×** daily income).
       * Apply `legacy_bonus_pct()`.
     * Use `scaled_goal_reward()` in BOTH `_grant_goal()` AND `_goal_view()` so the Goals UI displays the exact live payout.
  2. **Career → Business Synergy (`+20%` business net when employed in matching `path_id`):**
     * Define mapping in `EconomyService` (const `CAREER_BUSINESS_SYNERGY`):
       * `freelance_agency`: `["creative", "entrepreneurship"]`
       * `retail_store`: `["service", "business", "finance"]`
       * `software_startup`: `["technology", "entrepreneurship", "finance"]`
     * Add `has_career_synergy(state: GameState, biz_id: String) -> bool` in `EconomyService`.
     * In `passive_rates()` / `business_net_for()`: if `has_career_synergy(state, biz_id)` and net > 0, multiply that business's net (or revenue bonus equivalent) by `120 / 100` (**+20% net**).
     * In `scripts/ui/main.gd` (Empire business card): show a crisp green pill **`⚡ +20% Career Synergy`** when active, or subtle hint `"Synergy: Tech / Finance / Entrep."` when unowned/unmatched.
* **Acceptance Criteria:** A player earning ₹2,700/day passive sees Daily Goals paying **₹4,050** (1.5×) and Weekly Goals paying **₹8,100** (3×). Holding a `technology` job increases `software_startup` net by exactly **+20%**.

---

### #7 [P2 — First-Impression Polish] Instant Cash Header Sync on Launch & Continue
* **Retention Impact:** Fixes Dana's third bug report (Cash vs Net Worth display lag on start), eliminating first-frame visual jitter that makes the HUD feel buggy.
* **Root Cause in Code:** `scripts/ui/main.gd:628, 962, 983` — `_header_cash` initializes to `"₹0"` and can tween/lag behind `cash_paise` on initial shell open or after intro/achievement grants.
* **Concrete Spec:**
  * In `_show_game_shell()`, right after building/showing the header, snap `_display_cash_value = float(cash_paise)` and `_header_cash.text = Money.format(cash_paise, currency, rates)` synchronously.
  * In `_refresh_header()`, if `_snap_cash_paise < 0` (first paint of a session), bypass `_cash_tween` and write `_header_cash.text` directly. Keep the 0.32s count-up tween strictly for active in-session deltas.
* **Acceptance Criteria:** On `new_life` and `continue_session`, `_header_cash.text` matches `economy.cash(state)` on frame 1 with zero `₹0` flicker.

---

### #8 [P2 — Mobile Choice Clarity] Reigns-Style Stat-Touch Pills on Turning Point Choices
* **Retention Impact:** Reduces reading friction on mobile commuters (Dana's archetype) and increases perceived agency (`DESIGN_REVERSE_ENGINEERING.md` Section 3 — François Alliot GDC / Em Short).
* **Root Cause in Code:** `pending_event_view()` exposes choice `text`, `description`, and `requirements`, but not which stats/resources a choice affects.
* **Concrete Spec:**
  * In `simulation_engine.gd` `pending_event_view()`: for each choice, compute an `affects: Array[String]` tag list from its `effects` keys (e.g., `"Cash"`, `"Energy"`, `"Health"`, `"Mood"`, `"Rep"`, `"Skills"`, `"Delayed"` — direction/magnitude intentionally hidden to preserve surprise!).
  * In `scripts/ui/main.gd` `_show_event()`: render a compact single-line muted tag row below each choice description (e.g., `Touches: Cash · Rep · Delayed`) so players can scan options in 1 second on a moving train.
* **Acceptance Criteria:** Every Turning Point choice displays its touched stat/resource tags without spoiling exact numbers or outcomes.

---

## 4. Iteration 1 QA & Regression Verification Checklist

Before shipping Iteration 1 to live playtesters (Dana & Tom re-test), verify all 6 automated/scripted checks:
1. **Dana Soft-Lock Test:** Trigger Turning Point → save & quit → `continue_session()` → verify Turning Point modal opens immediately and resolves cleanly.
2. **Dana/Tom 10h Sleep Test (`away 600`):**
   * *Employed, 0 businesses:* Age delta = **0 days**, Welcome Back opens with **+₹1,470** (Barista) + Energy 100%, cap label says `6 real hours (35% rate)`.
   * *Owns Freelance Agency:* Age delta = **0 days**, Welcome Back opens with **+₹22,680** (NOT ₹5.4Cr!).
3. **Tom Shift Cap Test:** Tap Work Shift 3× → verify tile shows `(0/3)` → `(1/3)` → `(2/3)` → `Done 3/3 · Tap + DAY`, then resets to `(0/3)` after `+ DAY`.
4. **Event Pity & Pool Test:** Run 40 consecutive actions/days → verify event #1 fires on action #2, zero gaps >5 eligible rolls, and events continue firing past event #20 without exhausting.
5. **Prestige Loop Test:** Retire a life → verify LP awarded (`≥1 LP`) → start `new_life()` → verify `meta.legacy.legacy_points` persists and Barista shift pay increases by `+5% × LP`.
6. **Scaled Goals & Synergy Test:** Buy Freelance Agency + hold Creative/Entrepreneurship job → verify `+20%` business net and Daily Goal reward = `1.5×` daily income.
