# Design Reverse Engineering: BitLife, Reigns, Idle Games → LIFE.EXE

**Evidence quality note.** Candywriter has published no postmortem or GDC talk on BitLife; internals (event weights, cooldowns) are NOT public. Items marked **[SOURCED]** come from web-search summaries of public pages (BitLife Fandom wiki, touchtapplay.com, Game Developer/Gamasutra, Em Short's blog, Kongregate/AdVenture Capitalist wiki & Steam/Reddit community math, GDC talk "The Casual (but Regal) Swipe" by F. Alliot). The search tool returned redirect URLs, so I could not open the primary pages myself. Items marked **[INFERRED]** are my analysis from play-pattern knowledge; **[EST]** are estimates. No statistic here should be quoted as fact beyond that labelling. Verify before using externally.

Our current baseline (read from repo): `data/game_balance.json` → 60 s per game day, 24 h offline cap, events `chance_bps 3000` (30%) with `cooldown_actions 2`, stats 0–100, energy 100000 milli; `simulation_engine.gd` has `_roll_event`, `_event_trigger_matches`, `resolve_event` (choices with requirements/effects/delayed `schedule`), `_evaluate_achievements`, goals (daily/weekly), `life_rank`, `legacy_report`, `retire_now`, `_evaluate_life_end_conditions`, `advance_to` (offline). So many pieces exist; the gaps are listed per section.

---
## 1. Core loop and the "Age Up" lever
- **[SOURCED]** One tap on Age Up = 1 year. It applies stat drift, ages family, may spawn a popup event, and unlocks life stages (school, driving, college, career). Moving age 5→50 takes minutes of tapping.
- **[INFERRED]** The loop is: tap → text feed lines appear (the "result") → ~30–60% of taps stop on a decision popup → continue. Reward is variable-ratio (you don't know whether the next year brings a pregnancy, a lottery win, or cancer). Between taps the player has optional "spend-time" actions (Occupation, Assets, Relationships, Activities) that are free to ignore; these are the *agency* layer on top of the *passive* layer.
- **LIFE.EXE translation:** our clock is real-time (60 s/day), which is the idle-game analogue of Age Up. Add an **optional "Skip ahead / Live the day now"** button that spends the day instantly (consumes remaining energy, advances `advance_day`) so impatient players get the BitLife tap-rhythm and patient players get idle. Cap manual skips (e.g. 1 free per 10 min, extra via rewarded ad) to protect pacing. Every skip must always output ≥1 feed line (never a silent tap).

## 2. How events are chosen
- **[SOURCED/INFERRED]** Events come from categorized pools filtered by hard prerequisites (age, country, job, criminal record, relationships, stats), then a random roll. Example: mob/hit-man offers need criminal/mafia status. No public weights.
- **[INFERRED]** Practical structure that matches observed behaviour: (a) *mandatory milestone* events at fixed ages (start school, graduation, retirement) – deterministic; (b) *ambient* flavour lines that need no decision; (c) *decision popups* ~1 per 1–3 years; (d) *rare big events* (lottery, death, major illness) with low single-digit % chance modulated by stats (Health lowers disease/death chance).
- **Ours:** already `weight`, `trigger` (e.g. `min_cash_paise`), 30% chance, 2-action cooldown. Gaps and concrete fixes:
  1. **Per-event cooldown / once-per-life flags** (`cooldown_days`, `once_per_life`) so the same card never repeats within N days – the #1 immersion breaker in event-driven games. 
  2. **Pity timer:** if no decision event in K=4 actions, raise chance +10 pp per miss; reset on event. Keeps felt frequency ≈ 1 event per 3 actions while preserving randomness.
  3. **Stage-gated pools:** tag events with `stage` (early/mid/late) so unlock feels like BitLife's life stages.
  4. **Stat-tilted weights:** `weight_mod: {health: -0.5}` etc., so choices in stat-building change future decks (feedback loop the player can feel).
  5. **Chain events:** a choice can set a `flag` that unlocks a follow-up card days later (we already have `schedule`; add `sets_flag` / `requires_flag`).

## 3. Choice → consequence structure
- **[SOURCED]** Binary/ternary choices that immediately alter core stats; Reigns uses binary swipe with 4 bars and a *preview* of which bars will move (without direction/size) – Em Short blog, GDC talk.
- **BitLife trick [INFERRED]:** many choices are *gambles* ("Try to bribe – 40%") with visible risk text; outcome text is the reward, even failures are funny/shareable.
- **Ours:** choices have `requirements` and `effects` plus delayed `schedule` (good – delayed consequences are richer than BitLife's). Add: (a) **risk % label** on gamble choices, (b) **Reigns-style dots** showing which stats a choice touches (not magnitudes) to reduce analysis paralysis on mobile, (c) every choice yields at least one 1-line outcome in the feed, (d) always include a free/"do nothing" choice so cash-poor players are never soft-locked.

## 4. Stat model and death/failure
- **[SOURCED]** BitLife: Happiness, Health, Smarts, Looks (0–100) + money/relationships. Death mostly from Health reaching 0 or random events; age raises risk. Reigns: 4 bars, death on **either extreme** (0 or max), which forces balancing rather than maximizing; death leads to heir/dynasty so failure is content, not a stop.
- **[INFERRED]** BitLife's death is soft-telegraphed (red health bar, doctor visits) – "fair" failure.
- **Ours:** `danger_warning()` and `_evaluate_life_end_conditions` exist. Recommendations: (1) show a **2-stage warning** (amber <35, red <20) with one-tap remedy action; (2) offer a **"second wind" rewarded ad** or consumable once per life on lethal event (BitLife-style revive); (3) consider one Reigns-style "too much" failure (e.g. Burnout at stress>90, or Reputation>95 → scandal event) to make balancing interesting; (4) death screen must lead straight to a **next-life CTA** with inherited bonus.

## 5. First minute
- **[SOURCED/INFERRED]** BitLife: open → (optional) name/country/gender randomizer, a single "Born" screen, then the Age Up button immediately; the tutorial is a few tooltips pointing at Age Up and the tab icons. There is no forced multi-screen onboarding. Time to first decision popup ≈ 10–20 s [EST]. The randomized character ("Play" with auto-roll, plus "redo" for ad/time) reduces choice overload.
- **Ours:** `apply_intro_choice`, `mark_tutorial_seen`, `complete_onboarding` exist. Target: **first meaningful reward ≤ 15 s, first decision event ≤ 45 s, first goal complete ≤ 90 s, first "number go up" offline-return teaser before first quit.** Concretely: guarantee event on action #2 of a new life (override 30% chance), pre-complete one daily goal at 80% so the first tap finishes it, and show a "come back in 4 h for ₹X" toast at first quit-intent (back button/pause).

## 6. Progression / unlock gating
- **[SOURCED]** BitLife gates by age and by prior choices (driving 16, college 18, careers by education/Smarts, mafia/cult via specific events), plus paid packs (Boss Mode, Job Pack, etc.).
- **Idle genre [SOURCED]:** AdVenture Capitalist: business cost = base × coeff^owned with coeff 1.07–1.15 (Lemonade 1.07 up to Newspaper 1.15 [sourced via Kongregate wiki/StackExchange summary]). Rule of thumb: production grows ~linearly per unit, cost exponentially, creating natural "wait states". 1.15^5≈2.01, 1.15^20≈16.4 (arithmetic, verifiable).
- **Ours:** `businesses.json`, `properties.json`, `careers.json`, `skills.json`. Check each purchasable’s cost curve with a spreadsheet: target **time-to-next-purchase 5–15 s at the start, ramping to 5–30 min by mid-game, a ~2–4 h wall that invites rebirth** [genre heuristic, EST]. Use coefficient 1.07 for cheap early tiers, 1.12–1.15 for late tiers. Unlock one new *system* (not just bigger numbers) at fixed intervals: ~day 3 job, ~day 7 relationships, ~day 14 business, ~day 30 property (EST; tune with data).

## 7. Ribbons / achievements and meta-loop between lives
- **[SOURCED]** BitLife wiki: **40 regular + 4 secret = 44 ribbons** at death (e.g. Couch Potato, Wicked, Rich, Hero, Jailbird). Hidden criteria encourage a "try different life next" loop; the death screen is a scorecard and a challenge board. Challenges (community) and bloodlines/generations (Bitizen) extend it.
- **Reigns [SOURCED]:** death → heir, narrative of previous reign; "Dynasty" continuity.
- **Ours:** `life_rank`, `legacy_report`, achievements.json. Add: (a) **Epitaph/ribbon** chosen from priority-ordered rules on final stats (e.g. peak cash, jobs held, relationships, crimes) – ~20–30 ribbons, ~4 secret; show 1 "closest unearned ribbon" hint on the death screen; (b) each ribbon grants a **small permanent legacy point (LP)**; (c) **rebirth/prestige**: LP formula in the AdVenture Capitalist style: `LP = floor(k × sqrt(lifetime_earnings / C))` [sourced pattern: 150×√(lifetime/1e15); +2% profit per angel]; give +1–2% income per LP, and choose C so the first rebirth yields 5–10 LP at ~30–60 min play [genre heuristic: first prestige 30–60 min; EST]. Guard: never spend >25% of the pool on one upgrade (community rule) – not needed for us unless we add LP shops. (d) Inheritance: carry over one trait/heirloom, a % of wealth (e.g. 10%), and relationship "family" NPC – this is BitLife's bloodline and Reigns' heir.

## 8. Ads / IAP touchpoints
- **[SOURCED]** BitLife: free with ads; Bitizen one-time purchase (≈$4.99–9.99 depending on era/region) removes ads/unlocks features; later separate packs (Boss Mode, Job Pack, Mafia, etc.). Rewarded ads are tied to *frustration points*: reroll/redo birth, free stat bump, get out of jail, extra Wheel spins, revive. Complaints exist about paywalling previously free features.
- **[INFERRED]** Interstitials appear between lives/age-ups at a low rate; rewarded offers appear exactly when the player has just failed or been blocked. 
- **Ours (offline, privacy-first; see `docs/PRIVACY_AND_POLICY.md`)**: restrict to **opt-in rewarded ads only**, at 5 anchors: (1) offline earnings ×2 on return popup, (2) revive/second-wind on death, (3) reroll an event outcome / refill energy, (4) double daily goal reward, (5) skip build timer. No interstitials during decisions. One IAP: "Premium (no ads + 2× offline cap + cosmetic)" ~₹199–299 [EST; align with psychologist/market analysts]. Show the "watch ad" button only when it's a clear gain; cap at ~6 offers/day.

## 9. Notification strategy
- **[INFERRED/genre]** Idle games notify on: (a) offline cap reached / "your business is full", (b) timer complete (build/upgrade), (c) daily-goal/streak about to break, (d) lapse (D2/D5/D14). BitLife itself uses very few (daily reminders, events).
- **Ours:** use Android local notifications (no server needed): (1) at `offline_cap_hours`−0.5 h "Your earnings are about to cap", (2) at timer completion, (3) streak risk at ~20 h since last claim, (4) one D3 lapse nudge. Max 1/day, quiet hours 22:00–08:00, ask permission after first rewarding moment (Android 13+), never on first launch.

## 10. Idle-specific mechanics → Godot tasks
| Mechanic | Sourced pattern | Where in our code | Task |
|---|---|---|---|
| Cost curve | cost = base·c^owned, c∈[1.07,1.15] | economy_service.gd | verify/choose c per tier; unit-test time-to-buy |
| Offline progress | rate × elapsed × efficiency, cap ~24 h, return popup | `advance_to`, `offline_cap_hours:24` | efficiency 50–100% (EST: 100% first 4 h, 50% after); "while away" summary |
| Prestige | sqrt of lifetime earnings, permanent multiplier | `legacy_report`, `retire_now` | add LP currency + multiplier |
| Events | weighted, conditioned, cooldown | `_roll_event` | pity timer, per-event cooldown, flags |
| Ribbons | priority rules at death | achievements.json | add epitaph rule list |
| Failure | extremes (Reigns) | `_evaluate_life_end_conditions` | add one "too-high" fail |

## 11. Priority list (impact / effort)
1. Pity timer + per-event cooldown + once_per_life (small, high). 
2. Epitaph/ribbon on death with LP & rebirth multiplier (medium, highest retention).
3. Guaranteed first event ≤45 s and pre-primed first goal (small).
4. "Live the day now" skip button with ad/energy gating (small).
5. Offline return popup with ×2 rewarded ad (small).
6. Stat-impact dots + risk % on choices (small UI).
7. Local notifications (medium).

## Sources (named; from search summaries, URLs not directly opened)
BitLife Fandom wiki (ribbons, Bitizen); touchtapplay.com (ribbon list); Candywriter.com; Reddit r/bitlife (Bitizen/Boss Mode backlash, restore purchases); Game Developer (Gamasutra) Reigns coverage; Em Short blog (Reigns death/balance); F. Alliot GDC talk "The Casual (but Regal) Swipe: Creating Game Mechanics in Reigns" (GDCVault/YouTube); AdVenture Capitalist Fandom wiki & Steam community guides & Reddit (cost coefficients 1.07–1.15, angel formula 150·√(lifetime/1e15), +2%/angel); gamedeveloper.com & GDCVault incremental design pieces (first prestige 30–60 min heuristic).
