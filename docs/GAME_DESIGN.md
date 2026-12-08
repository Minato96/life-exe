# LIFE.EXE — MVP Game Design

## Product framing
LIFE.EXE is a portrait, offline-capable "life operating system" where one run follows a person from age 18 through a working life while the player builds passive businesses. The tone is dry, optimistic near-future bureaucracy: every life choice is a system operation.

## Core loop
1. Spend Energy on monthly life actions (work, study, gym, socialise, rest, freelance).
2. Actions improve stats and career XP, earn money, and advance one month of life.
3. Money buys businesses that produce passive income in real time, including offline.
4. Better stats and XP unlock better jobs and bigger businesses.
5. At age 21 or later, Reboot the run. Run net worth and progress convert into Legacy Points.
6. Spend Legacy Points on permanent upgrades and start the next life stronger.

## Run state
- Starts at age 18 with $200, 100 Energy, and 50 in Health, Mood, Smarts, and Charm.
- Each life action advances one month. Age is shown as year + month.
- Energy regenerates at 0.5/second (30/minute) and is spent by actions.
- Cash is earned from actions and passive businesses.
- Career XP unlocks jobs. Taking a job raises the salary of the Work action.
- Businesses produce cash every second; production is capped at 8 hours while offline.
- Reboot is unlocked at age 21. It resets run progress, keeps Legacy meta progress.

## Content
- 6 actions: Work, Study, Gym, Socialise, Rest, Freelance.
- 6 jobs, from Barista to Studio Founder.
- 6 business types, each with up to 10 levels and escalating costs.
- 10 deterministic life events with two choices each.
- 4 permanent Legacy upgrades.
- 6 achievements.
- Data files live in `data/` and are validated at startup.

## Economy rules
- Every money mutation passes through `EconomyService`.
- Passive income accrues into a pending bucket, not directly into the wallet.
- Collecting sweeps pending income into the wallet and forces a save.
- The accrual clock is persisted before and after offline settlement, so the same
  interval can never be paid twice.
- Offline cap: 8 hours of production. Energy restoration also caps at max energy.
- Purchases and upgrades are transactional: validate funds, then apply, then save.

## UX
- Portrait 720x1280 reference viewport, safe-area aware, stretch mode `canvas_items`.
- One-screen shell with four tabs: Life, Career, Empire, Legacy.
- Large touch targets, no hover-only interactions, no network requirements.
- First-run name entry, tutorial card, offline summary, life-event choice modal,
  achievement toasts, reboot confirmation.
- Sound effects are generated local assets; all can be muted.

## Deliberate MVP exclusions
- No payments, ads, accounts, cloud sync, leaderboards, multiplayer, or backend.
- No LLM in the simulation loop.
- No sprite animation pipeline; the visual language is UI/OS-inspired and drawn
  with Godot controls, a custom icon, and typography.
- No family/relationship simulation in this MVP; social life is represented by
  Mood/Charm and events.
