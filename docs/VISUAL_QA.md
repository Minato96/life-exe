# LIFE.EXE — Visual QA Report (Complete UI & Visual Redesign)

## Verification Setup
- **Engine**: Godot 4.7.2 (`GL Compatibility`, real GPU rendering via `tests/capture_scene.tscn`)
- **Viewports verified**: `720×1600` (exact 9:20 modern Android phone ratio matching `1080×2400`) and `720×1280` (compact 9:16 Android ratio).
- **Live game data**: All screenshots rendered from the actual running Godot project reading real `GameState` through `GameService` / `EconomyService` / `SimulationEngine`.
- **Before vs After Archives**:
  - Before redesign: `docs/visual_before/`
  - After redesign: `docs/visual_after/` and `store_listing/screenshots/`

## Major Screens Verified

| Screen | Before | After | Key Visual Transformation |
|---|---|---|---|
| Title | `docs/visual_before/01_title.png` | `docs/visual_after/01_title.png` | Full-bleed twilight city panorama; removed dev metadata/pills/box frame; sculpted floating buttons |
| Life (Home) | `docs/visual_before/02_life.png` | `docs/visual_after/02_life.png` | Adaptive living-world hero; replaced 3-box KPIs & pill tags with hairline pulse strip & vital meters; added inline Work Shift card; replaced `SET` box with gear icon |
| Career | `docs/visual_before/03_career.png` | `docs/visual_after/03_career.png` | Replaced flat green vector laptop with warm developer studio scene; added 3-step visual Career Ladder; clean hairline-separated Craft & Skills |
| Empire (Block) | `docs/visual_before/04_empire.png` | `docs/visual_after/04_empire.png` | Replaced floating Kenney cubes, perspective grid, pasted laptop icon & brass clip-art frame with bespoke hand-painted twilight architectural dioramas, 5-pip stage badge, seamless dissolve & Enter Studio/Store/HQ CTA |
| Empire Scrolled | `docs/visual_before/05_empire_scroll.png` | `docs/visual_after/05_empire_scroll.png` | Retail Store & Software Startup cohesive architectural scenes & team badges |
| Business HQ | `docs/visual_before/06_business_hq.png` | `docs/visual_after/06_business_hq.png` | Clean rounded panoramic architectural header, warm cashflow summary, Next Evolution visual preview thumbnail, hairline team roster |
| Offline Return | `docs/visual_before/07_offline.png` | `docs/visual_after/07_offline.png` | Replaced 6 SaaS KPI boxes with celebratory golden hero payout and clean hairline receipt |
| Wealth / Real Estate | `docs/visual_before/08_wealth.png` | `docs/visual_after/08_wealth.png` | Replaced flat vector rectangles & 4-box property KPI grids with harmonized painted homes and single-line rental economics |
| People | `docs/visual_before/09_people.png` | `docs/visual_after/09_people.png` | Replaced glitchy halo avatar & overlapping `Dating` badge with warm editorial portrait, clean stage badge, fixed coral/blue Affection & Trust bars, narrative moment buttons, horizontal Shared Journey stepper |
| Trophies (Awards) | `docs/visual_before/10_awards.png` | `docs/visual_after/10_awards.png` | Warm obsidian-gold trophy gallery with crisp circular medal framing and quiet Close button |
| Origin Setup | `docs/visual_before/14_origin.png` | `docs/visual_after/14_origin.png` | Harmonized twilight origin scenes, non-overlapping badges, fixed sticky footer displaying full starting cash |
| Life Event | `docs/visual_before/15_event.png` | `docs/visual_after/15_event.png` | Full-bleed atmospheric event scene, removed floating star icon, balanced story & choice cards with zero clipping |
| Compact 720×1280 | `docs/visual_before/11_empire_720.png` | `docs/visual_after/11_empire_720.png` | Full hero card + peek of next venture cleanly framed with floating bottom dock |

## Freelance Agency 5-Stage Architectural Progression Verified
- Level 1 (`Shared Workspace`): `docs/visual_after/agency_l1.png`
- Level 2 (`Client CRM`): `docs/visual_after/agency_l2.png`
- Level 3 (`Retainer Packages`): `docs/visual_after/agency_l3.png`
- Level 4 (`Specialist Team`): `docs/visual_after/agency_l4.png`
- Level 5 (`Agency Brand`): `docs/visual_after/agency_l5.png`

## Visual QA Loop — Issues Caught & Fixed Between Pass 1 and Pass 2
1. **Card corner clipping on `ArtCard` / modals**: Shader uniform `rect_size` lagged initial layout on some banners, leaving sharp top corners. Switched cards and modal art frames to native Godot 4 `CLIP_CHILDREN_AND_DRAW` with anti-aliased `StyleBoxFlat` corners — verified buttery-smooth curves across all 19 screenshots.
2. **Action icon medallion crosshair seam**: `StyleBoxFlat` with `corner_radius == size / 2` and `border_width == 1` drew faint cardinal seams inside daily action medallions. Fixed with borderless soft-tinted `radius = int(size * 0.42)` medallions.
3. **Float XP formatting**: Work Shift displayed `+12.0 XP` due to JSON float parsing. Cast to `int` (`+12 XP`).
4. **City Apartment scene subject**: Pass 1 used a dusk patio eatery in front of a tower. Replaced with warm glowing twilight urban apartment skyline (`property_city_apartment.webp`), upgrading both Wealth and Life Hero screens.
5. **Modal Close focus border**: Forced `grab_focus()` on modal open drew a loud gold keyboard-focus border on touch devices. Removed auto-focus and softened focus outline.
6. **People button orphan wrap**: `Heart-to-Heart` wrapped `(15\nEN)` awkwardly. Moved cost tags cleanly to the right side of each moment button's title row.
7. **Event modal bottom clip**: Pass 2 initial tightening (`680px`) clipped the subtitle of choice 3 (`Decline politely`). Adjusted modal scroll height to `770px` and re-verified zero clipping on Pass 3.

## Known Remaining Visual Notes
- `business_startup_l1`, `business_startup_l2`, and `business_startup_l5`, along with the secondary environmental scenes (properties, careers, origins, events), use open-licensed photography harmonized through our Kuwahara gouache + twilight sky + sepia ink-contour pipeline (`tools/stylize_art.py`), while Agency L1–L5, Retail L1–L5, and Startup L3–L4 are bespoke generated illustrations. While strongly harmonized in palette and brushwork, generating bespoke hand-painted scenes for Startup L1/L2/L5 and the 5 Properties in a future pass when image-generation quota resets would make architectural linework 100% uniform across every tier.
- On `720×1600`, the bottom-most Life tab cards (`Exercise`/`Network`, `People`, `Life Journal`) and `Awards` modal rows 7+ are intentionally below the fold and reachable via vertical scroll.
- Screenshots were captured via Godot's native Linux OpenGL ES3/Compatibility offscreen viewport at Android portrait ratios (`720×1600` and `720×1280`); physical Android device spot-checking is recommended on final store release.
