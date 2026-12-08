# LIFE.EXE — Game UI/UX Specification (Review Draft)

Status: **candidate for UI/UX approval; no implementation until signed.**

## 1. Platform and frame
- Native Godot Control UI, portrait Android, 720x1280 reference.
- Stretch `canvas_items` + `expand`; safe-area margins on mobile.
- Verified screen classes: 720x1280, 720x1600, 1080x2400.
- Touch-first; one thumb; gamepad/keyboard focus supported for accessibility.
- Body type ≥18 virtual px; display serif 34–52; mono only for small metadata.
- Minimum touch target 88 virtual px (~48 dp at 420 dpi).

## 2. Screen stack and hierarchy
```
Empire screen
  Empire crest (identity + 2 primary stats + Collect)
  Section title
  BusinessCard × 3 (scene + plaque)
  "How this works" disclosure
Business HQ modal (pushed)
Event modal (pushed)
```
Only the top screen takes input. Modals use recursive focus/mouse disable on the
screen below (`focus_behavior_recursive`, `mouse_behavior_recursive`).

## 3. BusinessCard component
| Region | Height | Content | Notes |
|---|---:|---|---|
| Scene | 360–380 | 960x640 isometric art, gold frame, no text | full-bleed, cover crop |
| Plaque A | 44 | 38 emblem + name (34 serif) + level medal | no `BUSINESS //` overline |
| Plaque B | 48 | coin + amount (38) + `/day` + staff stack | no `NET PROFIT` label |
| Plaque C | 32 | 5 growth pips + `×3` staff count | optional if space |
| Action bar | 80 | full-width gold `MANAGE →` | ≥88 virtual hit height with margins |
| Padding | 16 | 16 left/right; 8 vertical | |
- Total card ~600–620. One card fits a 720x1600 viewport after the crest;
  vertical scroll is expected for the next card.
- The action bar is a real `Button`; the card shell is not clickable. This lets
  vertical drags reach the ScrollContainer (verified need from actual captures).
- Unowned state: desaturated scene, level medal `AVAILABLE`, amount
  `projected / day`, action `VIEW →`.
- Level state: `◆ LV N`, pips 1–5, staff stack + count. No `OPERATING` string.

## 4. Empire crest
- Title "Your Empire" + status `3 / 3 OPERATING`.
- Primary: passive/day (teal) and vault (gold) + Collect button.
- Secondary: book value / operations as one small line, or move to HQ.
- Remove the large city hero strip if it competes with the first business scene;
  the business scene is the hero.
- Height target 260–300, not 435.

## 5. Typography and tokens
- Display: Instrument Serif 34/40/52.
- Body/UI: Space Grotesk 18/20/22.
- Metadata: IBM Plex Mono 14/16/18.
- Spacing: 4/8/12/16/24; radii 10/16/24; hairline 1.
- Colors: see `ART_DIRECTION_BRIEF.md`.
- Do not use more than three type sizes in a card.

## 6. Interaction and motion
- Card action: gold bar, press scale 0.98, 120 ms; release 180 ms.
- Scene reveal: 220 ms cubic ease-out, 8 px rise; one-shot.
- Collect: amount count-up 250 ms; one particle burst; no screen shake.
- Level-up: scene crossfade 300 ms + medal pop; respect reduced motion.
- All tweens killed/replaced on retrigger; no per-frame polling.

## 7. Accessibility checklist
- Text 4.5:1; gold on navy; no color-only state.
- 48 dp targets; action bar full width.
- Safe area; no clipped critical UI on 720x1280.
- Focus visible; modal focus trap; back closes top screen.
- Reduced motion and sound/haptics toggles.
- Screen reader labels on icon-only buttons (`accessibility_name`).

## 8. Validation plan
1. Headless layout sweep: 720x1280, 720x1600, 1440x2560; no off-screen critical
   controls, no clipped text; ScrollContainer children exempt.
2. Actual Android captures at 1080x2400 for Agency, Retail, Startup, HQ, events.
3. Interaction: scroll on card, tap Manage, back/close, collect, purchase/upgrade.
4. Contrast check of plaque text and gold buttons.
5. QA signs; Art Director signs the screenshots.

## 9. Open decisions for approval
- Whether the Empire crest keeps the city strip or becomes a typographic crest.
- Whether the Manage action bar is full-width or a 2-column footer with a 88x88
  medal button.
- Whether pips remain as a separate row or collapse into the level medal.
