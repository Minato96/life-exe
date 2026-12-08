# LIFE.EXE — Concrete Visual Direction (Review Draft)

Status: **candidate for design approval. Implementation frozen.**
This is the team's proposed direction after reading the five installed skills
and inspecting actual Android captures. It refines the current scene+plaque WIP;
it does not authorize another broad redesign.

## 1. Visual thesis
**"A city block you own, presented like a collector's tabletop."**
The world is a nocturnal isometric diorama. Each business is a miniature stage
with staff, signage and street life. UI is a brass/ivory layer that names and
controls the object. Information is arranged around the scene, never over it.

## 2. Reference translation (not copying)
From the tycoon reference: isometric ownership, visible growth, environmental
depth, recognisable premises.
From the illustrated-card reference: large central object, portrait/character
presence, layered card surface, clear reward hierarchy, tactile CTA.
Not copied: palette, characters, layouts, logos, exact assets, or compositions.

## 3. Principles
1. **Object before information.** The building is the hero; the nameplate supports it.
2. **No text on art.** Scene and text live in separate zones.
3. **One primary action.** A large gold Manage button; no competing gold row.
4. **Three text levels maximum** in a card: name, resource, status/team.
5. **Growth is visible.** Five tiers; L2/L4 add real facilities/staff/vehicles.
6. **Distinct identities.** Agency = teal monitor/studio; Retail = red awning,
   produce, counter, bag sign; Startup = red/blue lab, code sign, servers, antenna.
7. **Restraint.** No screen shake in management; no decorative random motion;
   motion only on state change/reward.

## 4. Business card composition (approved candidate)
- Scene: full-bleed, 380 virtual px tall, 960x640, no scrim text.
- Plaque: dark navy, brass top hairline, 16 px side padding.
  - **Row A:** 38 px emblem, name (Instrument Serif 34), level medal `◆ LV 4`
    (do not use "OPERATING · LV 4" as an overline).
  - **Row B:** gold coin glyph + amount 38 + `/ day`; staff stack on the right
    with `×3`; growth pips under the name if space allows.
  - **Row C:** full-width **gold `MANAGE →` action bar, ≥80 px tall**, with a
    pressed state and 48 dp touch target. This replaces the cramped 40 px chip.
- No "BUSINESS // …" overline and no "NET PROFIT / DAY" label on the card;
  those are dashboard labels. The coin and `/ day` carry the meaning.
- Secondary P&L, upgrades and team detail live in Business HQ.

## 5. Empire screen
- Compact **empire crest** at top: "Your Empire", `3 / 3 OPERATING`, passive/day,
  vault, collect. Book value/operations move to a small tertiary line or HQ.
- Section title: "YOUR BLOCK" with one short instruction.
- Vertical stack of business cards; scroll anywhere on the scene/plaque.
- Each card is a separate PanelContainer; only the explicit Manage button
  captures input, so drags scroll.

## 6. Other screens (same Scene + Plaque grammar)
- **Life:** home/origin scene + character medallion + compact status plaque;
  directives as illustrated reward strips, not a KPI grid.
- **Career:** workplace scene + role/level plaque + Clock In; skills as
  illustrated progress rows.
- **Wealth:** property scene + deed/rent plaque; portfolio ledger secondary.
- **People:** relationship portrait scene + affection/trust plaque; actions
  as cards, not a stats table.
- **Events:** full-bleed scene + choice plaque; consequences visible; no art text.
- **Achievements:** badge as hero + condition/reward plaque; no generic list rows.

## 7. Motion and game feel
- Button press: scale 0.97 + gold brighten, 120 ms; release 180 ms.
- Panel/card reveal: 220 ms cubic ease-out, slight rise, reduced-motion off.
- Collect: coin count-up 250 ms, one small gold particle burst; no screen shake.
- Level-up: scene crossfade 300 ms + level medal pop; one channel of glow.
- All tweens killed/replaced on retrigger; respect `reduced_motion`.

## 8. Accessibility and QA
- 4.5:1 text contrast on plaques; gold on navy checked.
- 48 dp touch targets; full-width Manage.
- Safe area on Android; no critical UI under notch.
- Focus-visible states; modals trap focus recursively.
- Size sweep: 720x1280, 720x1600, 1080x2400, 1440x3200; inspect actual captures.
- No color-only state: level medal includes text/diamond; staff includes count.

## 9. What is explicitly not approved
- The current compact 40 px Manage chip (too small).
- The current summary header as final (still too close to a dashboard).
- Applying the new card to every screen before the Empire benchmark signs off.
- Any further code changes until `DESIGN_APPROVALS.md` is signed.

## 10. Approval gate
Art Director: pending. UI/UX Designer: pending. QA: after implementation.
Godot Developer: implementation only after both design signatures.
