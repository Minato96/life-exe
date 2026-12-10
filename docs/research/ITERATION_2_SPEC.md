# LIFE.EXE — Iteration 2 Polish & Meta-Loop Discoverability Spec

> **Role:** Retention Psychologist  
> **Baseline Jump:** Iteration 1 took live playtesters from **2.0/10 → 8.5/10 (Dana, BitLife commuter — "HOOKED")** and **2.0/10 → 9.0/10 (Tom, Tycoon fan — "STAYED HOOKED")**.  
> **Goal:** Eliminate the last 6 friction points so both archetypes hit **9.5–10/10** with zero feature bloat. Offline-first Godot 4.x only.

---

## 1. Iteration 2 Specification (6 Surgical High-Impact Items)

### #1 [P0 — Meta-Loop Discovery] Surface `★ Retire & Claim +X LP` Card on Life Tab (Rank ≥ 4)
* **Player Evidence:** Tom reached **Rank 5 · City Tycoon** (₹10.28L, 3/3 businesses, Day 11), searched every tab and sheet, and never found Retire/Legacy (buried in Settings; `main.gd:1178` only showed `Retire & Score →` after Rank 6 Living Legend). He explicitly wrote: *"Give me visible Retire/Legacy prestige and I'm a 10/10 daily player."*
* **Code Touchpoints:** `scripts/core/simulation_engine.gd` (`legacy_report`, add `preview_legacy_points()`), `scripts/ui/main.gd` (`_build_life_tab()` around line 1195, add `_confirm_retire_modal()`).
* **Concrete Spec:**
  1. Add `preview_legacy_points() -> Dictionary` in `simulation_engine.gd` returning `{"lp_earned": lp, "total_lp_after": cur + lp, "bonus_pct_after": mini(500, (cur + lp) * 5), "grade": report["grade"], "ribbon": report["ribbon"]}` (pure read-only preview using the exact `_trigger_life_over()` LP formula).
  2. In `main.gd` (`_build_life_tab()`), whenever `int(rank.get("tier", 1)) >= 4` (Block Owner / ₹1L+ & 1+ business) and `not game.is_life_over()`:
     * Render a compact golden **Legacy & Rebirth Card** below the 2×2 Action Grid:
       * Overline: `★ LEGACY READY  ·  GRADE %s`
       * Body: `"Retiring now awards +%d Legacy Points (+%d%% permanent earnings next life)."`
       * Primary button: **`★ Retire & Claim +%d LP`** → opens a clean 1-tap confirmation modal (`"Retire & Start Next Life?"` with `"Claim +%d LP & Retire"` / `"Keep Playing"`) so players never retire by accident.
* **Acceptance Criteria:** Reaching Rank 4 (`Block Owner`) immediately surfaces the golden Legacy card on the Life tab showing live `+X LP`; tapping it shows confirmation → retires → persists LP into the next life.

---

### #2 [P0 — Economy Trust] Auto-Cover Living Bills from Savings + `Deposit 50%` Button
* **Player Evidence:** Tom tapped `Deposit All Cash` into 8% APY Savings, dropping Cash to ₹0, and immediately got hit with Debt & `-3 Mood` for ₹150 daily bills despite holding ₹16k in Savings and ₹1.4L in his Vault.
* **Code Touchpoints:** `scripts/core/simulation_engine.gd:472–480` (`advance_day()`), `scripts/ui/main.gd:2644–2655` (`_build_wealth_tab()`).
* **Concrete Spec:**
  1. In `simulation_engine.gd` `advance_day()` living-cost check:
     * `if economy.cash(state) >= living_cost:` spend from cash (existing).
     * `elif economy.savings(state) >= living_cost:` auto-withdraw `living_cost` via `economy.withdraw_savings(state, living_cost)`, then `economy.spend_cash(state, living_cost, "Daily living expenses (auto-covered from Savings)")`, set `run["broke_days"] = 0`, and append a neutral/helpful note `"Auto-covered ₹150 bills from Savings"`.
     * `else:` existing debt + `-3 Mood` branch.
  2. In `main.gd` `_build_wealth_tab()` (`sbtns` row around line 2644):
     * Replace the 2-button row with a 3-button row:
       * **`Deposit 50%`** (`SecondaryButton`, disabled if `cash_paise < 200`, deposits `cash_paise / 2`)
       * **`Deposit All`** (`GhostButton`, disabled if `cash_paise <= 0`)
       * **`Withdraw All`** (`GhostButton`, disabled if `savings_paise <= 0`)
* **Acceptance Criteria:** Depositing all cash into Savings and pressing `+ DAY` auto-covers ₹150 from Savings with **0 debt** and **0 mood penalty**; `Deposit 50%` deposits half of liquid cash cleanly.

---

### #3 [P1 — Polish & Trust] Fix 4 Copy & State Mismatches Reported by Both Testers
* **Player Evidence:** Both Dana & Tom independently caught the first 3; Dana caught #4. Fixing all 4 removes every "beta roughness" crack.
* **Concrete Spec:**
  1. **Empire Offline Footer (`scripts/ui/main.gd:2169`):**
     * Replace hardcoded `"up to 24 hours offline."` with:
       `"Every real minute simulates one day. Net profits collect in your vault automatically, including up to %d real hours offline (%d%% vault rate)." % [int(content.balance.get("offline_cap_hours", 6)), int(content.balance.get("offline_efficiency_bps", 3500)) / 100]`
  2. **Business HQ Stage Off-by-One (`scripts/ui/main.gd:2427, 2501, 2513, 2520`):**
     * Base owned business (`level == 0`) is Stage 1; `ups.size()` upgrades take it to Stage `ups.size() + 1` (6).
     * Line 2427: `var current_stage := level + 1` and `var total_stages := ups.size() + 1` → `"STAGE %d OF %d  ·  %s" % [current_stage, total_stages, _current_tier_name(biz, level).to_upper()]`.
     * Line 2513: `"NEXT EVOLUTION  ·  STAGE %d" % (current_stage + 1)`.
     * Line 2520: `"Expand to Stage %d  ·  %s" % [current_stage + 1, Money.format(...)]`.
  3. **Stale Onboarding Cue (`scripts/core/simulation_engine.gd:863` & `scripts/ui/main.gd:1198`):**
     * In `simulation_engine.gd` `buy_business()`: set `state.world()["onboarding_step"] = 3` on successful purchase.
     * In `main.gd:1198`: guard `if ob_step < 3 and game.economy.owned_business_count(state) == 0:` so existing saves immediately clear the stale tip.
  4. **Trait vs. Skill Disambiguation (`scripts/core/simulation_engine.gd:746–762` `requirements_for_job()`):**
     * When a skill ID collides with an attribute name (`ContentDB.REQUIRED_ATTRIBUTES.has(skill_id)`, i.e. `creativity`), format skill as `"%s (Skill) %d/%d"` and attribute (`content.skill_by_id.has(key)`) as `"%s (Trait) %d/%d"`. Non-colliding requirements stay clean (e.g., `"Programming 15/30"`).
* **Acceptance Criteria:** Empire footer reads `6 real hours offline (35% vault rate)`; newly bought Freelance Agency reads `STAGE 1 OF 6` with button `Expand to Stage 2`; onboarding banner vanishes immediately upon buying any business; Creative Director displays `Creativity (Trait)` vs `Creativity (Skill)`.

---

### #4 [P1 — Pacing & Misclick Prevention] Event Cadence Tuning + 250ms Choice Input Guard
* **Player Evidence:** Dana loved the Turning Points but noted they fired slightly too often during rapid taps — *"twice I accidentally picked a choice mid-tap while grinding Career/People."*
* **Code Touchpoints:** `data/game_balance.json`, `scripts/core/simulation_engine.gd:1125–1157` (`_roll_event`), `scripts/ui/main.gd` (`_show_event`).
* **Concrete Spec:**
  1. **Cadence Tuning:**
     * `data/game_balance.json`: `events.chance_bps`: `3000 → 2400` (**24%**), `events.cooldown_actions`: `2 → 3` (minimum 3 uninterrupted taps between Turning Points).
     * `simulation_engine.gd`: pity step `1500 → 1200` (**+12%/miss**, cap `8500`); `+ DAY` override `4500 → 4000` (**40%**). Keep FTUE action #2 guaranteed (`10000`).
  2. **250ms Accidental-Tap Guard (`scripts/ui/main.gd` `_show_event()`):**
     * Record `_event_opened_msec = Time.get_ticks_msec()` when `_show_event()` builds the choice buttons.
     * In each choice button's `pressed` handler: `if Time.get_ticks_msec() - _event_opened_msec < 250: return` (silently ignores buffered mid-grind taps during the first 250ms while keeping buttons visually crisp).
* **Acceptance Criteria:** Rapidly tapping actions never triggers back-to-back events with <3 actions between them, and a tap within 250ms of modal open never accidentally commits a choice.

---

### #5 [P1 — Emotional Stickiness] Living Partner Dialogue on the People Hero Card
* **Player Evidence:** Dana loved meeting Noor (86% compatibility) and seeing *"Noor felt ignored"*, but felt repeating `"Spend Time"` / `"Heart-to-Heart"` needed short partner dialogue snippets to feel alive.
* **Code Touchpoints:** `scripts/core/simulation_engine.gd` (add `partner_dialogue() -> String`), `scripts/ui/main.gd` (`_build_relationships_tab()` around line 2835).
* **Concrete Spec:**
  1. Add `partner_dialogue() -> String` in `simulation_engine.gd` returning a warm, context-aware 1-sentence quote from the partner:
     * **Neglected (`days_since_rel >= 2`):** 3 cute nudge lines (e.g., *"\"Three unread memes and zero coffee dates? I'm starting to think your spreadsheet loves you more.\""*).
     * **High-momentum / Business owner (`owned_business_count >= 1` & `affection >= 50`, rotating):** 3 proud lines (e.g., *"\"Look at you running a real business — just promise you'll still split street momos with me.\""*).
     * **Stage-specific pools (Stages 0–3: Acquaintance, Friend, Dating, Partner):** 3–4 distinct witty, warm lines per stage (16+ lines total), rotated deterministically by `(life_days() + int(run.get("actions_taken", 0))) % lines.size()` so every interaction or new day brings a fresh line!
  2. In `main.gd` `_build_relationships_tab()`: render a subtle warm quote strip (`PanelSunken` with italic/muted text `"💬 %s"`) right inside the Partner card above the Affection/Trust meters.
* **Acceptance Criteria:** Opening People tab shows a contextual quote from Noor/Maya that visibly updates across stages, interactions, and neglect states.

---

### #6 [P2 — Late-Game Active Loop] Executive Dividend on `Work Shift` Once Empire Grows
* **Player Evidence:** Tom noted that once his Empire earned ₹30k–₹69k/day, tapping `Work Shift (+₹700)` felt like pocket change.
* **Code Touchpoints:** `scripts/core/simulation_engine.gd` (`work_shift()`, add `effective_shift_pay_paise()`), `scripts/ui/main.gd` (`_work_shift_tile()` around line 1435).
* **Concrete Spec:**
  1. Add `effective_shift_pay_paise() -> Dictionary` in `simulation_engine.gd`:
     * Base salary × `(100 + streak_bonus_pct)` / `100` × `(100 + legacy_bonus_pct)` / `100`.
     * **Executive Dividend:** When `economy.owned_business_count(state) >= 1`, add `var exec_bonus := economy.passive_per_day(state) * 15 / 100` (**+15% of daily Empire passive net** per active shift, representing founder/executive hands-on boosts).
     * *Result check:* At ₹69,000/day passive, each Work Shift pays `salary + ₹10,350` (3 shifts = +₹31k active burst on top of passive!), making active play rewarding even at Rank 5–6 without breaking the 3/day cap.
  2. Use `effective_shift_pay_paise()` in BOTH `work_shift()` (payout + feed line `"incl. +%s Exec Bonus"`) AND `_work_shift_tile()` in `main.gd` so the tile displays the exact upgraded payout!
* **Acceptance Criteria:** Owning a business increases `Work Shift` displayed & paid cash by `+15%` of `passive_per_day`, scaling smoothly from early Freelance Agency (+₹405/shift) to late 3-business Empire (+₹10,350/shift).

---

## 2. Iteration 2 Verification Checklist (Target: 9.5–10/10)
1. **Tom Prestige Check:** Reach Rank 4/5 → verify `★ Retire & Claim +X LP` card appears on Life tab → confirm retire → start new life → verify `+X%` Legacy bonus active on Day 1.
2. **Tom Savings Check:** Tap `Deposit All` (₹0 cash, ₹10k savings) → press `+ DAY` → verify ₹150 auto-covered from Savings with **0 debt** and **0 mood loss**; verify `Deposit 50%` works.
3. **Copy/State Sweep:** Verify Empire footer says `6 real hours offline (35% vault rate)`, Business HQ reads `STAGE 1 OF 6` / `Expand to Stage 2`, onboarding tip clears on `buy_business()`, and Creative Director shows `(Trait)` vs `(Skill)`.
4. **Dana Cadence & People Check:** Rapid-tap 10 actions → verify ≥3-action breathing room between events and 250ms misclick guard; open People tab → verify Noor/Maya's contextual quote updates across interactions.
5. **Late-Game Shift Check:** With 1+ business owned, verify `Work Shift` pays & displays `salary + 15% passive_per_day`.
