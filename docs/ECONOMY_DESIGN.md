# LIFE.EXE — Economy Design

## Invariants
- **No floats for money.** Every amount is `int` paise (₹1 = 100 paise).
- **One writer:** only `EconomyService` mutates cash, savings, pending income,
  purchases, wages, interest and the ledger.
- **No negative player cash.** `spend_cash()` validates before writing.
- **The ledger is bounded** to the latest 100 entries.
- **No passive payout is paid twice.** Accrual uses persisted timestamps and a
  pending bucket; the clock advances before save/display.

## Simulation time
- 60 real seconds = 1 simulated day (configurable).
- Passive rates are paise per simulated day.
- `DAY_SECONDS = 86400` game seconds.
- Elapsed real seconds → game seconds = `elapsed_real × 86400 / seconds_per_game_day`.
- Offline cap = 24 real hours = 1440 simulated days.

## Passive income
For each owned business:
```
gross_revenue = (base_revenue + upgrade_revenue + employee_revenue) × (100 + reputation) / 100
operating     = base_operating + upgrade_operating
wages         = Σ employee daily wage
net_per_day   = gross_revenue - operating - wages
```
Property net = rent − maintenance. Savings interest is credited on simulated-day
boundaries:
```
annual_bps = 800  # 8.00%
daily_paise = savings_paise × annual_bps / (10000 × 365)
```
Interest remainders are persisted so rounding is deterministic.

Accrual into pending uses an integer remainder:
```
numerator = net_per_day × game_seconds + remainder
credit    = numerator / 86400
remainder = numerator % 86400
```
Offline is capped before accrual. The cap is a rule, not a penalty.

## Net worth
```
cash + savings + pending_income + Σ business book value + Σ property purchase value
− liabilities
```
MVP liabilities are zero; the field is carried for future loans.

## Purchases & upgrades
- Business costs and upgrade costs are data-driven.
- Business book value = acquisition cost + upgrade costs.
- Upgrade escalating data is explicit in `data/businesses.json`.
- Employee hiring fees are an expense; wages accrue daily.
- Duplicate business purchases, duplicate employees and fully upgraded businesses
  are rejected.

## Goals and achievements
- Goal and achievement rewards are credited exactly once through the economy service.
- Daily goals reset at UTC midnight; weekly goals reset Monday (UTC).
- Claimed ids persist in state, preventing duplicate rewards.

## Offline duplicate prevention
1. Load `clock.last_tick_unix`.
2. Compute `elapsed = clamp(now − last_tick, 0, 24h)`.
3. Accrue income/energy over the interval.
4. Set `last_tick_unix = now`.
5. Save atomically before showing the summary.
6. Pending cash is collected only by an explicit player action.

Settling the same timestamp twice produces zero. A crash before the immediate save
replays from the last persisted timestamp; it cannot pay the same saved interval twice.
