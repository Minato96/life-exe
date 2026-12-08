# LIFE.EXE — Art Direction Brief

## Game frame
- **Player fantasy:** a private nocturnal city block that grows under your hand.
  Each business is a miniature stage you own; the interface is a brass/ivory
  layer over that world, not a spreadsheet.
- **Core verbs:** choose an origin, work, learn, acquire, staff, upgrade, return.
- **Engine/renderer:** Godot 4.7.2.stable, GL Compatibility, native Control UI.
- **Target:** Android portrait, 720x1280 reference, expand to 720x1600/1080x2400.
- **Camera:** fixed 2:1 isometric dioramas; 960x640 scene; no perspective drift.
- **Typical asset size on screen:** business scene ~688x380 virtual; portraits
  28–52 virtual; UI icons 18–24.

## Visual system
- **Shape language:** chunky Kenney isometric masses with clean 45°/30° planes;
  rounded UI plaques (10–24 px) and small diamond/coin medallions.
- **Silhouette priorities:** building mass, awning/sign, and a staffed forecourt
  must read at card scale; the business must be identifiable before its name.
- **Value structure:** three bands — deep night sky (5–12%), mid platform/road
  (25–35%), lit building/sign (55–75%); gold is the brightest UI accent.
- **Palette roles:**
  - Night `#07111F`; navy `#0C1526`; panel `#111D2C`.
  - Gold `#FFC963` = money/CTA/level; ivory `#F5ECD9` = display type.
  - Teal `#5BF0C2` = Agency/positive; amber `#E8B44F` = Retail/wealth;
    blue `#72B6FF` = Startup/finance; coral `#FF7A6B` = cost/warning.
  - Muted `#92A2C2` = secondary copy.
- **Materials:** painted concrete/beige stone, red/blue trim, brass signage,
  asphalt, foliage, glass with warm interior spill.
- **Edge treatment:** hard clean sprite/bevel edges in the scene; one-pixel brass
  hairlines in UI; no soft generic gradients as the main surface.
- **Lighting:** cool moon top-right, warm window/street-lamp spill, one light
  direction; soft vignette; no per-card random lighting.
- **Detail density:** detail concentrated in the facade, sign, desks and staff;
  skyline low-contrast behind; UI carries no texture over text.
- **Motion character:** restrained, tactile: 120–180 ms button press, 220 ms
  panel reveal, 250 ms coin/count tick; no management-screen shake.
- **Explicit exclusions:** no HTML/CSS/WebView; no text over artwork; no generic
  dark rectangles with three numbers; no mixed art styles; no copied reference
  assets; no stock-photo or generated text.

## Technical contract
- Business scenes: **960x640**, opaque, WebP q≈89, multiples of 4.
- Staff portraits: 320x320 WebP medallions; displayed 28–52.
- Nine-patch frame: 192x192 transparent PNG, 26 px patch margins.
- UI reference: 720x1280, `canvas_items` + `expand`; safe-area inset applied.
- Touch target: **≥88 virtual px** (~48 dp on the verified 420 dpi device).
- Portraits/icons: no oversized sources shipped; source Kenney files excluded.

## Visual target
- Approved seed: **current five-tier business scene + split plaque is the seed,
  not final approval.**
- Do: scene owns the top 60–65%; text on a separate plaque; one gold primary
  action; staff visible in scene and as a stack.
- Don't: overlay labels on the scene; put "BUSINESS //" and "NET PROFIT / DAY"
  over the artwork; shrink the primary action below a touch target; use a
  dashboard table in the card.
- Native-scale captures: `docs/studio/review/empire_agency.png`,
  `empire_retail.png`, `empire_startup.png`, `hq_startup.png`.
- Approval owner/date: **pending Art Director + UI/UX approval**.
