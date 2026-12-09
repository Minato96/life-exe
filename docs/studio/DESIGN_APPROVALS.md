# LIFE.EXE — Design Approval Record

Implementation is frozen until the two design signatures below are recorded.
Approval is for the direction, not for unverified code.

| Gate | Owner | Status | Date | Notes |
|---|---|---|---|---|
| Reference analysis | Art Director + UI/UX | draft complete | 2026-12-08 | two supplied references translated, not copied |
| Art direction | Game Art Director | **pending** | — | review `ART_DIRECTION_BRIEF.md` |
| Screen composition | Game UI/UX Designer | **pending** | — | review `UI_UX_SPEC.md` |
| Asset readiness | Asset Specialist | pending | — | 15 scenes, 4 portraits, 5-tier register |
| Design approval | Art Director + UI/UX | **pending** | — | both must sign before code |
| Implementation | Godot Developer | blocked | — | waits on design approval |
| Screenshot QA | QA Agent | not started | — | actual Android build required |
| Visual quality | Game Art Director | not started | — | final screenshots |

## Candidate decisions needing explicit signature
1. Scene + separate plaque, no text over art.
2. Full-width gold Manage action bar ≥80 virtual px (48 dp target).
3. Remove `BUSINESS //` and `NET PROFIT / DAY` labels from the card.
4. Compact Empire crest; business scene is the primary hero.
5. Five visual tiers per business (L1–L5).
6. Apply the Scene + Plaque grammar to Life/Career/Wealth/People/Events only
   after the Empire benchmark passes screenshot QA.

## Signatures
- Game Art Director: ______________________  date: __________
- Game UI/UX Designer: ____________________  date: __________
- QA Agent (post-implementation): __________  date: __________

## Review round 1 — 2026-12-08
Both roles retain the midnight isometric / serif+mono / gold+teal identity and
approve the scene+plaque direction, but withhold final sign-off pending concrete
corrections. **Conditional authorization:** implementation may proceed only on
the enumerated corrections below; no palette/identity replacement and no
whole-game redesign.

### Game Art Director — REVISE (conditional)
- Keep: scene above / plaque below, 960x640 2:1, three businesses × five tiers,
  one primary gold action, ivory serif, no text/logos in art.
- Fix: frame registration; attached category signage; additive tier growth with
  a fixed camera/plot; plinth bevel and contact shadows; warm window/lamp light;
  plaster staff/counters; remove green Retail awning and full-red Startup L5;
  one gold family; name in ivory.
- Final approval only from a running 1080x2400 build with 1× and 4× crops.

### Game UI/UX Designer — REVISE (conditional)
- Approve: scene ~60–65%, separate navy plaque, brass hairline, name serif 34,
  coin + amount + `/day`, one explicit action, non-clickable shell, five tabs.
- Fix: full-width 88 vpx action bar; plaque 229 / card 669; remove pips; staff
  stack on money row; crest 176; pinned strip 104; body 26/meta 22/overline 20;
  DIM→MUTED; tick-stable scroll; safe area; modal focus trap; real HQ capture.
- Final approval after the validation plan and actual Android captures.

### Implementation authorization
Godot Developer may implement **only** the two correction lists above. Any new
visual direction requires a new review. The next screenshot set must include a
real HQ modal; the earlier `hq_startup.png` was a duplicate and is rejected as
HQ evidence.


## Asset pivot — 2026-12-09
The Agency card no longer assembles a city environment. It uses a **single
complete licensed isometric home-office illustration** (Pixabay Content License,
Vilkasss; source in `assets/acquired/`). The card frames it on a dark field and
keeps all text and actions on the separate plaque. Retail/Startup remain
prototypes and are not being propagated until the Agency card is accepted.


## Review round 2 — 2026-12-09
- **Game Art Director: APPROVE (scoped)** — Agency L1 card and single-illustration
  “isometric place” grammar approved. Conditions: five distinct tier
  illustrations, Retail/Startup complete-illustration replacement, HQ banner
  crop/next-evolution art, unified non-cartoon staff badge, matte seam. L2–L5
  and the mixed 1080 screen remain unapproved.
- **Game UI/UX Designer: APPROVE** — 88 vpx full-width Manage, compact
  strip/crest, safe area and focus trap signed at 720×1280 and 1080×2400. Ship
  with non-blocking polish: 720 scroll cue, 6 vpx right-rail alignment, `×1`
  staff count, HQ money/wrap/overline polish, 720 HQ capture.
- Implemented after approval: compact header (removed double Card padding),
  `×1` staff count, whole-rupee HQ display, safe-area modal inset, zero-byte
  save rejection, VIBRATE permission for haptics, 720 HQ capture.
- Still open: five distinct tier illustrations; Retail/Startup replacement; HQ
  banner crop; staff badge artwork; 6 vpx rail alignment; final 1080 capture.
