# LIFE.EXE — Art Bible

## Director's statement
LIFE.EXE should feel like **a quiet, expensive simulation you keep on your phone**:
midnight-blue atmosphere, warm gold for money and milestones, editorial serif
headlines, and illustrated vignettes that make a career, a business or a family
origin feel like a place. It is an operating system for a life, but it should
never look like an admin dashboard.

## Reference policy
External reference images supplied by the owner were used only as qualitative
direction. No copyrighted reference artwork, UI, logo, screenshot or text is
included in the project. Every runtime visual is original or openly licensed,
and every one is recorded in `docs/ASSET_REGISTER.csv`.

## Palette
| Role | Hex | Use |
|---|---|---|
| Void | `#080D18` | app background |
| Midnight | `#141D33` | cards |
| Deep panel | `#0C1526` | fields / sunken surfaces |
| Border | `#2A3859` | hairlines |
| Ivory | `#F5ECD9` | display headings, warm text |
| Text | `#F3F7FF` | readable body |
| Muted | `#92A2C2` | secondary copy |
| Gold | `#FFC963` | money, CTA, milestones |
| Mint | `#5BF0C2` | cash balance / growth |
| Coral | `#FF7A7A` | costs, danger, affection |
| Blue | `#72B6FF` | trust, savings |
| Violet | `#B79CFF` | mood |

Warm gold is the primary action color. Mint is reserved for cash and progress
so the two signals remain distinguishable.

## Typography
- **Instrument Serif** — cinematic display serif for `LIFE.EXE`, origin names,
  business names, relationship names and financial hero figures. It carries the
  editorial, human, "life story" weight.
- **Space Grotesk** — geometric sans for body, section headings and buttons.
  Weights 500/600/700 through variable font axes.
- **IBM Plex Mono** — system labels, currencies, dates, tiny status text and the
  terminal motif. Use it for anything that should feel like machine truth.

Rules:
- Headline hierarchy: serif display > sans section > mono label.
- Body copy never below 20 px in the 720 px reference viewport.
- Primary value figures use mono for financial precision, except large editorial
  headlines where serif carries emotion.
- All-caps overlines are short and letter-spaced by the mono face.

## Illustration language
**A life told in isometric places.** The ownership surfaces are a collection of
small, camera-locked dioramas built from real low-poly isometric sprites, not
flat cards with a number:

- **Business dioramas** — 960×640, one fixed 2:1 isometric camera, one complete
  Kenney building object per tier, a dark stone stage, a restrained city
  silhouette, staff/customer silhouettes, signs and warm/cool light. No roads,
  cars, streetlights or floating UI are part of a business card. L1→L5 changes
  the building object, stage size, signage, staff count and forecourt props.
- **Career key art** — a curated family of solid game-icons.net (Delapouite)
  symbols on a midnight city field. Six paths share one ring, light and type
  treatment; icons are never emoji.
- **Property, event, origin and hero vignettes** — the original editorial vector
  scenes remain the supporting family for now. They are deliberately quieter
  than the business dioramas; do not mix a business diorama inside a property or
  event card.
- **Relationship portraits** — 512×512 stylised busts with rim light and a
  circular crop. **Employee crew badges** are initials-based medallions; the old
  Kenney cartoon portrait crops are no longer shipped.

Common grammar:
- low-poly/flat architecture with layered depth and warm window light;
- atmospheric night gradients, sparse stars, mist and volumetric glow;
- human figures as faceless silhouettes so scale and place read at phone size;
- a dark matte with one gold frame; no text baked into scene art;
- limited palette: midnight, blue, warm gold, muted teal, dusty rose.

## Typography and iconography
- Type roles and sizes are unchanged: Instrument Serif display, Space Grotesk
  body/navigation, IBM Plex Mono financial/status labels.
- Signage and career keys use one curated **Delapouite / game-icons.net** family,
  recoloured per business/path. Attribution is in `assets/icons/sign/` and
  `assets/icons/career/`, and in the in-game About & Credits sheet.
- UI glyphs remain the original thin-line CC0 family; do not replace a single
  glyph with a solid icon from another family.

## Layout & components
- Portrait-first, 720×1280 reference; expands vertically on tall Android phones.
- 16 px side margin for the game shell; 28 px for onboarding where the art
  needs breathing room.
- 24–26 px corner radii for cards; 18 px for inner surfaces.
- Cards are either **art cards** (image header + content) or **data cards**
  (no image, for short metrics).
- Touch targets: at least 88 px high in the reference viewport.
- Image cards use a rounded-corner shader so art sits inside the card geometry.
- Primary CTA: gold fill, dark text. Secondary: midnight fill, hairline border.
  Ghost: transparent with a quiet border. Danger: coral.
- No developer-table grids in the first viewport. Dense details live in
  expandable dossier panels/modals.

## Motion
- Tab changes: 180 ms fade + 18 px slide.
- Toasts: 200 ms fade/slide, 2.6 s hold.
- Achievement: gold card, success chime, 3.2 s.
- Respect `reduced_motion`; never animate essential state.
- No looping decorative animation that competes with reading.

## Audio
Original CC0 synthesis: soft click, cash chime, success, event alert, error,
and a low ambient Am7–Fmaj7–Cmaj7–G6 loop. Ambient volume is deliberately low.

## Asset production
- Business dioramas: `python3 tools/make_business_scenes.py` (Pillow, deterministic;
  selected Kenney CC0 source sprites).
- Career keys: `python3 tools/make_career_scenes.py` (Delapouite CC BY icons).
- Supporting illustrations: `python3 tools/make_illustrations.py`.
- UI glyphs: `assets/icons/generator/make_icons.py`.
- Audio: `tools/audio/make_*.py` then `tools/convert_audio.py` (OGG).
- Texture: CC0 ambientCG Paper001, reduced to grayscale 720×720.
- No paid assets, no scraping, no competitor art. Every shipped file is in
  `docs/ASSET_REGISTER.csv`.

## Asset-first isometric overhaul (Empire screen)
- The 15 business cards are generated by `tools/make_business_scenes.py` from
  **Kenney Isometric Tiles Buildings / City / Landscape** (CC0 1.0), using
  complete building sprites, a fixed camera and a shared dark stage. The source
  packs live in `assets/kenney/source/` and are excluded from the Android export.
- Three families have distinct building palettes and signage:
  Freelance Agency (teal laptop), Retail Store (gold shop), Software Startup
  (blue rocket/antenna). Each family has five different building objects,
  stage sizes, staff counts and props; the 15 runtime files have unique hashes.
- The card is **scene + brass-dark plaque**: the scene carries no text; the
  plaque carries the serif name, level medal, daily profit, crew badges and one
  88 vpx full-width Manage action. No pips and no floating metric rows.
- Business HQ uses a full-width scene banner with **no overlaid text**, a status
  row below the art, the same crew badges, and a next-evolution thumbnail that
  is the actual next tier image.
- Source licenses, authors, URLs and modifications are in
  `docs/ASSET_REGISTER.csv`. Never ship an unregistered visual.

This is the reference direction: **illustrated places first, numbers second.**
