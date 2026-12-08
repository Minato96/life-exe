# Installed Skill Integration

The five requested skills are installed under `skills/` at the pinned commit
`38c4a0267b7fc7e454a53186992ba30d209f04ac` (Apache-2.0; `skills/LICENSE`,
`skills/NOTICE`). Full `SKILL.md` files and the relevant references were read.

| Skill | Key rules adopted |
|---|---|
| `game-ui-ux` | anchors/containers, safe area, one scaling policy, screen stack, focus trap, event-driven UI, 4.5:1 contrast, 44–48 dp touch targets, size sweep |
| `create-game-assets` | technical frame, named visual system, approved seed, small families, deterministic normalisation, provenance, native-scale QA |
| `godot-ui-control` | `canvas_items` + `expand`, containers over manual positions, theme/StyleBox, `mouse_filter`, focus, layout checks |
| `game-feel` | discrete event hooks, 2–3 channels, eased tweens, accessibility toggles, no random per-frame motion |
| `godot-animation` | one owner per property, `create_tween()` for short UI moves, kill/restart tweens, headless checks |

## Compatibility
- Engine detected: **Godot 4.7.2.stable.official.ed1daf0bf**.
- `godot-ui-control` targets 4.7.2-stable; `godot-animation` targets 4.7.2.
- The engine-neutral skills are compatible; no add-ons or paid services.
- The project uses `window/stretch/mode="canvas_items"` and
  `aspect="expand"`, matching the skills' recommendation.

## Design implications already identified
- The WIP card's `MANAGE` target is ~40 virtual px; this is below the mobile
  touch-target rule. The approved direction must use a larger action target.
- Current modals do not trap focus recursively; the implementation checklist
  must add `focus_behavior_recursive`/`mouse_behavior_recursive` for overlays.
- A size sweep at 720x1280, 720x1600, 1080x2400 and 1440x3200 is required; the
  current evidence covers 720x1280/720x1600 captures and 1080x2400 Android.
