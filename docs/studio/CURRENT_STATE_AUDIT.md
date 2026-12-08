# Current State Audit — Mid-run Visual Directive

Date: 2026-12-08. Implementation freeze remains until design approval.

## Active work
- `art-director` and `ui-ux-designer` agents are reviewing the candidate
  direction. No coding is allowed while that review is open.
- `build-engineer` and `asset-artist` are inactive; no need to spawn more.
- WIP source: 15 five-tier scenes, split scene+plaque business card, real
  Manage Button, compact three-business demo save.
- No full AAB has been regenerated with the current WIP; the last verified debug
  APK predates the latest visual iteration.

## Screen audit
| Screen | Current state | Weakness | Priority |
|---|---|---|---|
| Empire / business card | Scene + separate plaque; no text over art; five tiers; distinct businesses | 40 virtual-px Manage target is below touch minimum; level/team row can still read as metadata; scene platform is flat | **P0** |
| Empire crest | City strip + passive/vault/book value/operations | Still dashboard-like; competes with first business scene | **P0** |
| Business HQ | Large scene, P&L, reputation, upgrade preview, portraits | Dense but appropriate for secondary management; keep | P1 |
| Life | Hero city + stat tiles + directives + action cards | Dashboard-like; no character portrait/home object; identity is generic | P1 |
| Career | Workplace art, job plaque, clock-in, skill rows | Strong art but list-heavy; skill rows can become illustrated tracks | P2 |
| Wealth | Property illustrations + financial controls | Likely same card/list pattern; verify actual capture | P2 |
| People | Relationship portrait + actions | Portrait-led; needs the same plaque grammar | P2 |
| Events | Illustrated decision sheet | Works; needs hierarchy audit | P2 |
| Achievements | Badge grid | Art already central; audit spacing | P3 |
| Creation | Full-bleed origin protocol | Strong; preserve | Preserve |

## Existing visual system to preserve
- Midnight navy, deep panels, gold money/CTA, teal/emerald positives.
- Serif display (Instrument Serif), Space Grotesk UI, IBM Plex Mono numbers.
- Isometric midnight city scenes with warm windows, moon, street lights.
- Kenney CC0 + original compositing; no stock-photo mix.
- Scene-first card with a separate nameplate; no text over art.

## Asset status
- 15 business scenes (960x640), 4 employee portraits (320x320), ornate frame.
- 48 editorial illustrations, 6 portraits, 5 fonts, 6 OGG sounds.
- `asset_report.py` passes all 15 scenes and 4 portraits; contact sheet exists.
- No new acquisition needed for the Empire benchmark. Reuse before adding.
- Runtime assets remain display-sized; source Kenney files excluded from builds.

## Weakest component
The **Empire crest + card action hierarchy**:
1. The crest has too many financial labels and a city strip that competes with the
   business scene.
2. The card action is a small chip rather than a confident game action.
3. The plaque has level and staff metadata but no single strong hierarchy.

## Next approved-step plan (not executed)
1. Art Director/UI/UX approve a refined card action (full-width ≥80 virtual px
   gold bar or equivalent 48 dp target) and a compact Empire crest.
2. Implement only those Empire changes; reuse scene assets and state APIs.
3. Capture at 720x1600 offscreen and 1080x2400 Android; compare with the current
   screenshots; refine once.
4. After Empire passes, extend the Scene + Plaque grammar to Life, then Career,
   Wealth, People and Events incrementally.
5. One controlled debug build at the Empire checkpoint; one AAB at final QA.

## Resource state
- No emulator, Gradle or Godot build process is running during design review.
- Build peak observations: import 823.7 MB, debug APK 831–981 MB.
- Serial build scripts and 3.5 GB headroom guard are in place.
