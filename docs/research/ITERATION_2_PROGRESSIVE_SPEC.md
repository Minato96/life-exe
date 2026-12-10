# Iteration 2 Behavioral & Progressive UX Spec (`LIFE.EXE`)

**Diagnosis from Blind Playtests (Maya & Karan):** Both testers loved the zero-wall launch, Day 1 choice, and Rank 2 dopamine hit, but three psychological failures broke immersion:
1. **The 60% Empty Beige Void (Stages 0–1):** Radical subtraction without a *Living Life Feed* or *Goal Gradient* made the screen feel "barebones / one-button clicker."
2. **Narrative Drought & Art Mismatch:** After Day 1's hook, players felt button-grinding without guaranteed early turning points; `A Small Rush Job` (`freelance_gig`) displayed a pillared courthouse (`event_training.webp`).
3. **Trust-Destroying Friction:** The `250ms` event tap-guard silently dropped Karan's tap (Uninstall Risk `→ 60%`), floating pills overlapped `TODAY'S STORY` text, and `Welcome Back` interrupted play after 1 minute for `₹5.98`.

---

## 1. Kill the Stage 0–1 Beige Void (Goal Gradient + Living Life Feed)
*Principle: Fill the main stage with story and direction, never dashboard chrome.*

### 1A. Always-Visible Chapter / Next-Unlock Strip (Stage 0+)
- **`scripts/ui/main.gd` (`_build_life_tab`, line 1178):** Remove `if stage >= 3:` so the Milestone/Chapter strip renders from **Stage 0**.
- **`scripts/core/simulation_engine.gd` (`next_milestone` / `scripts/game.gd:get_next_milestone`):** Return stage-aware Chapter goals before the existing Freelance Agency chain:
  - **Stage 0 (`actions_taken == 0`):** Overline `CHAPTER 1 · FIRST PAYCHECK` · Label `"Tap Work Shift to earn your first pay & unlock + DAY"` · `pct = 20`, `ready = false`.
  - **Stage 1 (`actions_taken >= 1`, `day == 0`):** Overline `CHAPTER 2 · UNLOCK TOMORROW` · Label `"Tap + DAY below to rest & unlock Career, Workout & Self-Study"` · `pct = 100`, `ready = true` (gold card highlight).
  - **Stage 2 (`day == 1`):** Overline `CHAPTER 3 · BUILD YOUR EMPIRE` · Label `"Reach Day 3 or ₹10,000 cash to unlock the Empire tab"` · `pct = clampi(maxi(day * 50, cash * 100 / 1000000), 25, 100)`.
  - **Stage 3+:** Keep existing milestone chain (`Freelance Agency` → `Living Legend`).
- Remove the redundant Stage 1 `whisper` box (`main.gd:1238-1241`) — the gold Chapter 2 strip replaces it cleanly.

### 1B. Richer BitLife-Style Living Life Feed
- **`scripts/ui/main.gd` (`_build_live_chronicle_card`, lines 1482–1525):**
  - Show up to **5 recent entries** (up from 3) with `10px` row separation and `18px` card padding so the autobiography naturally anchors the middle viewport.
  - Render **inline colored outcome pills** (`+₹500`, `Rank Up!`, `+5 XP`, `Day 2`) right-aligned or wrapped beneath the latest 2 feed entries using an optional `badges: Array` field on feed dicts (populated in `simulation_engine.gd:_feed()`).
  - **Seed 2 opening feed entries** on Day 1 start: (1) Origin birth/arrival beat (*"Age 18 · [Origin] — Stepping out with ₹X and a point to prove."*), (2) Day 1 intro choice outcome with its `+₹500` / `Hired` badge. Result: Stage 0 starts with a living 2-card story + Chapter 1 strip + Hero Stage + Giant Work Shift CTA (~80% viewport density, zero clutter).

---

## 2. Guaranteed Early Narrative Choices (Session 1 Pacing)
*Principle: Variable-ratio dopamine + narrative agency must land every 2–3 taps in Minute 1.*

- **`scripts/core/simulation_engine.gd` (`advance_day`, lines 522–530):**
  - Define an early-life relatable pool: `const EARLY_EVENT_IDS := ["chai_stall_tip", "freelance_gig", "mentor_coffee", "old_friend", "street_festival", "gym_bro_bet"]`.
  - On **Day 2 (`life_days() == 1`)** and **Day 3 (`life_days() == 2`)**, if `pending_event` is empty, **force-trigger (`chance = 100%`, bypass `event_cooldown`)** an unseen event from `EARLY_EVENT_IDS` (falling back to `_roll_event(10000)`).
  - In `work_shift()` / `perform_action()`: on **Day 1, Action #2 (`life_days() == 0 and actions_taken == 2`)**, if no event has fired yet this run, trigger 1 guaranteed event from `EARLY_EVENT_IDS` so players who work two shifts get an instant story beat before Day 2.
- **`scripts/ui/main.gd` (`EVENT_ART`, lines 52–85):**
  - Fix mismatched courthouse art: change `"freelance_gig"` from `"res://assets/illustrations/events/event_training.webp"` → `"res://assets/business_plots/business_agency_l1.webp"` (modern workspace).
  - Audit all `EVENT_ART` entries: restrict `event_training.webp` strictly to `"course_discount"`; map modern work/gig/hustle events to `business_agency_l1.webp`, `career_tech.webp`, or `event_opportunity.webp`.

---

## 3. Zero Silent Tap-Drops, Zero Overlap, Zero Interrupt Spam
*Principle: Broken input destroys trust instantly; visual collisions break polish.*

- **Kill the `250ms` Silent Tap-Drop (`scripts/ui/main.gd`, line 3491):**
  - In `_choose_event(index: int)`, **remove** `Time.get_ticks_msec() - _event_opened_msec < 250` (or cap strictly at `< 50` ms). Never silently discard a visible button press.
  - Instead, in `_show_event()`, play a crisp `0.10s` ease-out scale/alpha entrance on the modal card while keeping choice buttons immediately responsive.
- **Zero Text Overlap on Floating Stat Pills (`scripts/ui/main.gd`, lines 4573–4621):**
  - Change `var base_y := 320.0` → **`var base_y := 185.0`** (anchoring pills cleanly over the top Hero Scene Banner, well above `TODAY'S STORY`).
  - Tighten vertical step from `42.0` → **`34.0`** and cap stacks at `3` per column (`left_stack < 3`, `right_stack < 3`) so pills never drift down into the story card.
- **Raise `Welcome Back` Threshold to `>= 5 Minutes` (`scripts/core/simulation_engine.gd`, lines 279 & 418):**
  - Change default parameter `summary_threshold_seconds: int = 300` (was `60`).
  - Fix line 418 bug: replace `mini(summary_threshold_seconds, ...)` with **`maxi(300, int(content.balance.get("offline_summary_min_seconds", 300)))`**.
  - Require meaningful reward before popping the modal: `var meaningful := int(summary["net_pending_paise"]) >= 5000 or elapsed >= 600 or not delayed_notes.is_empty()`. Short `<5m` background switches still credit silently with zero modal interruption.

---

## 4. Celebratory, Non-Blocking Unlock Beats
*Principle: Progressive disclosure only feels rewarding when every unlock is celebrated as an earned toy.*

- **`scripts/ui/main.gd` (`_last_unlock_stage`, lines 4831–4838 + `_build_life_tab` + `_refresh_nav`):**
  - Track `var _unseen_unlock_banner: Dictionary = {}` and `var _unseen_tabs: Array[String] = []`.
  - When `new_stage > _last_unlock_stage`:
    - **Stage 2:** Set banner `{"title": "★ CAREER & SELF-CARE UNLOCKED!", "body": "Workout, Self-Study & the Career tab are now open.", "tab": "career", "cta": "Open Career →"}`, add `"career"` to `_unseen_tabs`, and append a gold unlock entry to the Life Feed.
    - **Stage 3:** Set banner `{"title": "★ EMPIRE UNLOCKED!", "body": "Side Hustle & your Business Empire are now open.", "tab": "business", "cta": "Explore Empire →"}`, add `"business"` to `_unseen_tabs`.
    - **Stage 4:** Set banner `{"title": "★ FULL LIFE UNLOCKED!", "body": "People, Socialize & Trophies are now open.", "tab": "relationships", "cta": "Meet People →"}`, add `"relationships"` to `_unseen_tabs`.
  - Render `_unseen_unlock_banner` as a **non-blocking inline gold card** (`UITheme.GOLD` border, dismisses on tap or next stage) right above the Action Grid in `_build_life_tab()`, and play `Sfx.play("achievement")` + `Sfx.haptic(22)`.
  - In `_refresh_nav()`, highlight any tab in `_unseen_tabs` with a warm gold pill + pulsing scale (`_pulse_control(btn, 1.06)`) and `"NEW"` dot until the player taps that tab (`_switch_tab()` removes `tab_id` from `_unseen_tabs`).

---

## Verification Checklist for Iteration 2 Blind Playtest
- [ ] **Stage 0 & 1:** Viewport has zero empty beige void; Chapter 1/2 Goal Strip + 2–5 entry Living Life Feed with inline badges fill the stage cleanly.
- [ ] **Floating Pills:** Stat pills spawn at `y=185` over the hero banner and never touch `TODAY'S STORY` text.
- [ ] **Narrative Pacing:** Day 1 Shift 2, Day 2, and Day 3 each deliver a relatable 2–3 choice event with matched modern art (no courthouse on `freelance_gig`).
- [ ] **Input & Interrupts:** Event choice taps register 100% of the time immediately; 1-minute app switches never trigger `Welcome Back`.
- [ ] **Unlock Beats:** Reaching Stage 2 & 3 shows an inline gold Unlock Banner + glowing dock tab until visited.
