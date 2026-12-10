# LIFE.EXE — Data Mining & Economy Benchmark Report

> **Scope:** Quantitative comparison of public datamines, wikis, GDC talks, community spreadsheets, and mobile retention/FTUE benchmarks across **BitLife**, **Egg, Inc.**, **AdVenture Capitalist**, **Idle Miner Tycoon**, **Cookie Clicker**, and **Reigns** against LIFE.EXE's exact codebase (`data/*.json`, `scripts/core/simulation_engine.gd`, `scripts/core/economy_service.gd`).
> **Note on data integrity:** Exact mined values from code/wikis are cited directly; ranges derived from community playtesting or cross-genre telemetry are explicitly labeled as **estimates**.

---

## 1. Industry Datamine Benchmarks

### 1.1 Cost-Growth Multipliers & Generator Curves
* **AdVenture Capitalist** (Hyper Hippo / Wiki & Anthony Pecorella GDC *"The Math of Idle Games"*, Kongregate):
  * Formula: $\text{Cost}_n = \text{Base Cost} \times r^n$.
  * Multipliers range from **$1.07\times$** (Lemonade Stand, Oil Company) to **$1.15\times$** (Newspaper Delivery) per unit owned.
  * Hundreds to thousands of incremental purchases per generator create continuous micro-rewards, while exponential cost eventually overtakes linear/polynomial income to create intentional progression walls.
* **Cookie Clicker** (Orteil / Wiki):
  * Universal building multiplier: **$1.15\times$** per building owned ($\text{Base} \times 1.15^{\text{Owned}}$).
  * Base costs scale across orders of magnitude (Cursor `15`, Grandma `100`, Farm `1,100`, etc.).
* **Idle Miner Tycoon** (Kolibri Games / Community Spreadsheets & Wiki):
  * Shaft/Elevator/Warehouse upgrade cost multiplier: **$1.15\times$–$1.17\times$** per level up to Level **800**, countered by research and Super Managers providing up to **88.5%–90%** cost reduction.

### 1.2 Offline Earning Caps & Efficiency
* **Egg, Inc.** (Auxbrain / Wiki):
  * Base Grain Silo = **1 hour** offline storage. Upgraded via Epic Research (+6 min/level × 20 = 3h/silo).
  * **Free (Standard Permit):** 2 silos = **6 hours max** at **50%** online earning efficiency.
  * **Paid (Pro Permit):** 10 silos = **30 hours max** at **100%** efficiency.
* **Idle Miner Tycoon** (Wiki / Community guides):
  * Offline ("Idle Cash") generates at **10% (1/10th)** of active foreground rate, incentivizing active bursts and rewarded-ad multipliers.
* **Mobile Idle Standard (Estimate):** **2–8 hours** free cap at **25%–50%** efficiency, upgradeable to 12–24 hours via progression or IAP.

### 1.3 Prestige Formulas & Thresholds
* **AdVenture Capitalist** (Wiki / Steam Community):
  * $\text{Total Angels} = 150 \times \sqrt{\text{Lifetime Earnings} / 10^{15}} - \text{Spent Angels}$.
  * Each Angel grants **+2%** all-profits (base).
  * **Time to first prestige:** **6–24 hours** of active/semi-active play; recommended first reset at **50–200 Angels** (~100 sweet spot), subsequent resets at **2×–10×** current Angels.
* **Cookie Clicker** (Wiki):
  * Cubic/cube-root curve: $\text{Prestige} \approx \sqrt[3]{\text{Cookies Baked} / 10^{12}}$.
  * 1st Prestige Level = **$10^{12}$ (1 trillion)** cookies; each level grants **+1% CpS** permanently plus spendable Heavenly Chips.
* **Egg, Inc.** (Wiki):
  * Power-law diminishing curve (~$x^{0.15}$ to $x^{0.175}$ on prestige earnings); each Soul Egg grants **+10%** base earnings bonus.
* **Idle Miner Tycoon** (Wiki):
  * **6 Prestige levels** per continent mine, permanently multiplying mine output (**3×, 6×, 10×, 14×+**).

### 1.4 Life-Sim Events, Stat Magnitudes & Random Intervals
* **BitLife** (Candywriter / Wiki):
  * **Event frequency:** Variable (**0 to multiple** pop-ups per Age-Up year; estimated average **~0.8–1.5 events/year** depending on age/career/risk), drawn from a pool of hundreds of context-weighted events.
  * **Stat action magnitudes (0–100 scale):** Gym **~+8 Health** (+Looks); Meditate **~+4 Health, +4 Happiness** (+Karma); Library increments Smarts. **Capped at 1 effective boost per activity per year** to prevent spam.
  * **Natural drift:** Minor annual fluctuations (±2–5 pts/yr), accelerating health/looks decline past age **65+**.
  * **Salary curve:** Standard corporate/medical jobs scale via annual raises + promotions; special careers (Actor/Musician) use **step-function "Breakthrough"** spikes.
* **Reigns** (Nerial / François Alliot GDC & Wiki):
  * **Four pillars (0–100 scale, start at 50):** Instant Game Over at **0** *or* **100**.
  * **Stat change magnitudes per card swipe:** Minor **±5 to ±10**, Moderate **±15 to ±20**, Major **±25 to ±30+**. High volatility ensures every choice visibly shifts meters and creates immediate tension.
* **Cookie Clicker (Active Bonus Events / Golden Cookies)** (Wiki):
  * Unmodified spawn interval: **5–15 minutes** (**~7.5 min** average), **13s** click window.

### 1.5 FTUE, Tutorial Length, Daily Rewards & Mobile Retention
* **Mobile Idle FTUE Benchmarks** (Galaxy4Games, AppAgent, GameAnalytics aggregates — **estimates/industry targets**):
  * **Tutorial duration:** **<90 seconds** (3 min max).
  * **Tutorial taps:** **15–25** mandatory taps max.
  * **Time-to-First-Reward (TTFR):** **<30 seconds**.
  * **FTUE completion target:** **>80%** (healthy: **85%+**; red flag: **<65%**).
* **Retention Benchmarks (Mobile Idle/Sim, cross-genre aggregates):**
  * **D1:** Median **25%–30%** | Top-tier **35%–45%+**
  * **D7:** Median **5%–8%** | Top-tier **12%–18%+**
  * **D30:** Median **1.5%–3%** | Top-tier **5%–9%+**
* **Daily Login / Calendar Rewards:**
  * **Idle Miner Tycoon:** 30-day rolling calendar (Day 1: `20 Super Cash`; Day 7: `5 Green Skillpoints`; Day 28: `1 Rare Chest`; Day 30: `1 Legendary Chest`; 2× via rewarded ad).
  * **Egg, Inc.:** 28-day escalating calendar (Day 1: starter Golden Eggs / % farm-value cash; Day 7: Soul Eggs / Epic Research; Day 28: **Egg of Prophecy**, a permanent compounding multiplier).

---

## 2. LIFE.EXE Exact Economy Audit

All currency is stored as integer `paise` (`100 paise = ₹1`). Data extracted directly from `data/*.json` (14 achievements, 5 actions, 4 backgrounds, 3 businesses, 18 careers, 10 employees, 20 events, 6 goals, 5 properties, 4 relationship actions, 8 skills) and `scripts/core/simulation_engine.gd` + `economy_service.gd`.

### 2.1 Time, Energy & Active Loop
* **Time scale:** `seconds_per_game_day = 60` (**1 real minute = 1 game day**; 1 game year = 6.08 real hours; Age 18→75 retirement = 20,805 game days = **346.75 real hours** active).
* **Offline cap:** `offline_cap_hours = 24` real hours = **1,440 game days (3.95 game years)** at **100% passive efficiency**.
  * *Critical bug/exploit:* `advance_to()` grants up to 1,440 game days of business/property/savings income **without** deducting `₹150/day` living costs, **without** applying daily health/mood decay, and **without** checking `age_years() >= 75`.
* **Energy (`energy_milli`):** Max `100 EN` at 100 Health (`base * (700 + health * 3) / 1000`, range 70–100 EN).
  * `+DAY` rest restores `max(50 EN, 65% max)` (**61–65 EN**).
  * Passive regen: `8 + 0.04 * health` EN per game day = **11–12 EN per real minute** (full recharge in ~8.5 min).
  * Burnout penalty (`-2 Health, -2 Mood` extra) only triggers if `+DAY` is pressed with `<10 EN`.
* **Work shifts:** Capped at **3 shifts/day** (`shifts_today >= 3`), costing **16–22 EN** each.
  * Streak bonus: `+5%/day` active streak up to **+25%** (5+ days), plus every 5 game days `min(₹2,500, ₹500 × streak/5)`.
  * Lucky Break: `14% + min(10%, streak*2%)` (14%–24%) chance for **2×** Side Hustle pay or **1.5×** Work Shift pay.

### 2.2 Income & ROI Comparison (The Core Broken Ratio)

| Asset / Income Source | Upfront Cost | Daily Net Cashflow (Game Day = 1 Real Min) | Payback Period (ROI) | Daily Yield % |
| :--- | ---: | ---: | ---: | ---: |
| **Barista** (Tier 1, 3 shifts, 48 EN) | ₹0 | ₹2,100/day active | Instant | — |
| **CFO** (Max Job, 3 shifts, 66 EN) | 190 XP + Skills | ₹16,500/day active | — | — |
| **Freelance Agency** (Base, Rep 10) | ₹12,500 | **₹2,700/day** passive | **4.63 days (4.6 min)** | **21.6%/day** |
| **Retail Store** (Base, Rep 12) | ₹50,000 | **₹9,440/day** passive | **5.30 days (5.3 min)** | **18.9%/day** |
| **Software Startup** (Base, Rep 15) | ₹2,00,000 | **₹37,500/day** passive | **5.33 days (5.3 min)** | **18.8%/day** |
| **Employees** (e.g. Jr. Freelancer / Sr. Eng) | ₹5k – ₹50k | +₹850 – +₹8,400/day | **5.9 – 6.0 days** | **16.8%/day** |
| **Business Upgrades** (L1 → L5) | ₹2.5k – ₹15L | +₹460 – +₹45.5k/day | **5.4 → 33.0 days** | **18.4% → 3.0%** |
| **Properties** (City Studio → Estate) | ₹1L – ₹2Cr | ₹400 – ₹58,000/day | **250 – 345 days** | **0.29% – 0.40%** |
| **Savings Account** (8% annual) | Any | 0.0219%/day | **4,562 days** | **0.022%/day** |

* **Endgame Collapse Math:** With just a base **Freelance Agency** (bought in **2–4 minutes** on Day 2–3), **1 real hour offline** (60 game days) yields **₹1,62,000** (13× its cost). Closing the app for **24 hours** with a base **Software Startup** yields **₹5.40 Crore** (`5,400,000,000 paise`), blowing past the **Living Legend** rank (`₹50 Lakh`) by **10.8× in a single offline session**.

### 2.3 Events, Stats & Goals
* **Events:** `chance_bps = 3000` (**30%**/action), boosted to **45%** on `+DAY`, `cooldown_actions = 2`.
  * **Fatal Pool Exhaustion:** `events.json` has **20 events**, while `MAX_EVENT_HISTORY = 40` blocks repeats. On Day 1 only **6 events** match triggers. Players exhaust early events in **~5 minutes** and all 20 events in **~30–60 minutes**, leaving **0 events** for the rest of the 57-year life.
* **Stats:** Daily decay `-1 Health, -2 Mood` on `+DAY`. Living cost flat **₹150/day** (7% of Day 1 Barista income; 0.4% of Software Startup income). Action gains are **+1 to +3** per tap (micro-granular on a 0–100 bar).
* **Goals:** Daily goals pay **₹300–₹500** (total ₹1,300/day); Weekly goals pay **₹1,000–₹1,500** (total ₹3,500/week). Completely unscaled — worth **<10 seconds** of mid-game passive income.

---

## 3. Master Benchmark Comparison Table

| Metric | Industry Range (Sources) | Ours (LIFE.EXE) | Diagnosis | Recommended Change |
| :--- | :--- | :--- | :--- | :--- |
| **Tutorial Length (Taps)** | 15–25 taps max; <90s (Galaxy4Games) | **3–5 taps** (~20–40s playable dilemma) | **Optimal** | Keep as-is; add 1 subtle pointer to Empire tab when ₹12.5k is reached. |
| **Time-to-First-Reward** | <30 seconds (Mobile Idle benchmark) | **~15–25 seconds** (Intro choice + ₹500 ach.) | **Optimal** | Keep as-is. |
| **Time-to-First-Unlock (1st Biz)** | 1–5 min (AdCap/Cookie Clicker 1st automation) | **~2–4 minutes** (Day 2–3, ₹12,500 Agency) | **Slightly Fast** | Acceptable for D1 hook, or raise Agency to ₹20,000 (~5–7 min). |
| **Time-to-Endgame (Living Legend)** | Days to Weeks (AdCap/IMT/Egg Inc) | **1–8 real hours** (1 overnight offline sleep!) | **WAY TOO FAST** | Rebalance passive ROI (5d→45–90d) + cap offline earnings (see below). |
| **Business Cost-Growth Multiplier** | **1.07×–1.17×** per level, 50–800 levels (AdCap/CC/IMT) | **2.14×–2.50×** per upgrade, only **5** upgrades/biz; **4.0×** across 3 businesses | **TOO FLAT / SHALLOW** | Shift to **20–25 levels/business** with **1.15×–1.18×** cost growth + milestone 2× jumps at L5/10/15/20; add 3–5 more businesses. |
| **Passive Business Payback (ROI)** | Minutes early → Hours/Days late (Idle curve) | **4.6–5.3 game days (4.6–5.3 real min!)** across ALL 3 tiers | **WAY TOO FAST** | Scale payback from **15 game days** (Agency) → **40 days** (Retail) → **90 days** (Startup), or slow `seconds_per_game_day` to **180–300s**. |
| **Property vs. Business ROI** | Balanced asset classes (1.5×–3× variance) | **250–345 days** (Properties) vs **5 days** (Biz) = **50× gap** | **TOO FLAT (Properties)** | Boost property net yield to **1.5%–2.5%/day** (40–65d payback) + add passive **Happiness/Reputation** & living-cost elimination. |
| **Savings Interest Rate** | Meaningful safe sink or compounding mechanic | **8%/year (0.022%/day)** = **900× worse** than businesses | **TOO FLAT** | Raise to **0.2%–0.5%/game-day** (or tie to liquid-reserve event protection / loan collateral). |
| **Offline Earning Cap & Rate** | **2–6h free @ 10%–50%** (Egg Inc / IMT); up to 24–30h paid/upgraded | **24h free @ 100% efficiency** (= 1,440 game days!) | **WAY TOO FAST** | Cap free offline at **4–6 hours** at **25%–35% efficiency** (upgradeable via Ops Lead/Tech to 12h @ 50%); deduct living costs or freeze sim-age past cap. |
| **Career vs. Business Income** | Active play stays competitive w/ idle bursts | Max job **CFO ₹16.5k/day** (66 EN) vs base **Startup ₹37.5k/day** (0 EN) | **TOO FLAT (Careers)** | Add career-to-business **synergy multipliers** (e.g., Eng Lead gives +35% Software Startup revenue) + raise Tier 3 salaries 2×–3×. |
| **Daily Living Cost** | Scales w/ lifestyle/wealth (BitLife) | Flat **₹150/day** (7% of Day 1 pay, 0.4% late) | **TOO FLAT** | Scale living cost by Life Rank / Net Worth (`₹150` Rank 1 → `₹500` R2 → `₹2,000` R3 → `₹8,000` R4 → `₹25,000` R5+) unless owning a home. |
| **Event Probability & Cooldown** | ~0.8–1.5/yr (BitLife); 1/swipe (Reigns); 5–15m (CC) | **30%**/action, **45%**/+DAY, 2-action cooldown | **Good rate, BROKEN pool** | Lower `MAX_EVENT_HISTORY` from `40` to **`8–10`** so events can recycle, and expand `events.json` from 20 to **60–80+** events. |
| **Stat Change Magnitudes (0–100)** | **±4 to ±8** (BitLife); **±5 to ±30** (Reigns) | **+1 to +3** per life action; **-1 HP / -2 Mood** daily decay | **TOO FLAT (Actions)** | Increase action gains to **+4 to +6** (adjusting energy to 18–20 EN) so every tap visibly moves the bar; add a free **Creativity** action. |
| **Daily / Weekly Goal Rewards** | Escalating 28–30d calendar + % income / meta-currency (Egg Inc / IMT) | Flat **₹300–₹1,500** (unscaled) | **TOO FLAT** | Scale goal cash to **`max(base, 2–5× current daily income)`** AND add a **7-day / 28-day login calendar** granting Legacy Points / boosts. |
| **Prestige / Legacy Carryover** | +1%–10% perm multiplier per prestige currency; first reset 6–24h (CC/AdCap/Egg) | **0% mechanical carryover** (scorecard only) | **MISSING (D7/D30 killer)** | Convert `legacy_report()` score & `sqrt(peak_net_worth)` into **Legacy Points** (+5% starting cash/income/XP per point, unlockable traits/backgrounds). |

---

## 4. Top 6 Structural Flags & Prioritized Fixes

1. **[CRITICAL — TOO FAST] Overnight Endgame Collapse:** `seconds_per_game_day = 60` + `offline_cap_hours = 24` @ `100%` + `5-day` business payback means a player who buys Freelance Agency in minute 3 wakes up the next morning having beaten the entire game.
   * **Fix:** Drop offline cap to **4 hours** at **30% efficiency** (upgradeable to 8–12h), and stretch business payback from 5 game days to **15 / 35 / 75 game days** (or increase `seconds_per_game_day` to `180`).
2. **[CRITICAL — BROKEN] Event Pool Exhaustion (`20` events vs `MAX_EVENT_HISTORY = 40`):** After ~30–60 minutes, `eligible` becomes permanently empty and the narrative heartbeat dies completely.
   * **Fix:** Immediately reduce `MAX_EVENT_HISTORY` to **8** (allowing cooldown-gated repeats) and author **40+ repeatable/branching events** across career, business, and late-game tiers.
3. **[CRITICAL — MISSING] Zero Prestige / Legacy Carryover:** Retirement at 75 or voluntary `retire_now()` produces a Grade (`F`–`S`) with zero mechanical benefit for Run 2, guaranteeing D7/D30 churn.
   * **Fix:** Grant **Legacy Points** on run end (`floor(sqrt(peak_net_worth_rupees / 10000)) + score/10`), redeemable for permanent +5% income/XP multipliers and starting perks.
4. **[HIGH — TOO FLAT] Dead Asset Classes (Careers, Properties, Savings):** Businesses yield **18.8%–21.6%/day**, while Properties yield **0.29%–0.40%/day** and Savings **0.022%/day**. Careers cap at ₹16.5k/day active.
   * **Fix:** Give each career path a **+20%–50% synergy bonus** to matching businesses; give Properties **living-cost waiver + Happiness/Rep aura + 1.5%/day rent**; scale living cost with Rank.
5. **[MEDIUM — SHALLOW] 5-Upgrade Ceiling & Steep 2.5× Jumps:** Only 15 total business upgrades exist across the whole game, and their ROI gets worse than buying the next tier.
   * **Fix:** Replace fixed 5-step arrays with formulaic **Level 1–25** scaling (`Base × 1.16^L`) with named milestone unlocks at L5/10/15/20/25 (2× multiplier each).
6. **[MEDIUM — TOO FLAT] Micro-Granular Stats & Flat Goals:** `+1/+2` stat taps feel invisible on a 0–100 bar, and flat ₹500 daily goals become rounding errors after minute 10.
   * **Fix:** Double action stat magnitudes (`+4`–`+6`) with slightly higher energy cost, and dynamically scale goal rewards to `max(flat_min, 1.5 × daily_passive_or_salary)`.
