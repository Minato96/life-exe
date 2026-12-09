# LIFE.EXE — Asset Manifest (Design Review)

Full provenance is in `docs/ASSET_REGISTER.csv`; this is the production summary.
Machine-readable: `docs/studio/asset-manifest.json`.

| Family | Count | Format | Source/licence | Status |
|---|---:|---|---|---|
| Freelance Agency illustration | 1 source + 5 card framings | 960x640 WebP | Pixabay Content License, Vilkasss | complete illustration; visual review pending |
| Retail/Startup scenes | 10 prototypes | 960x640 WebP | Kenney CC0 prototypes | pending complete-illustration replacement |
| Employee portraits | 4 | 320x320 WebP | Kenney Toon Characters 1 CC0 crops | pass |
| Ornate card frame | 1 | 192x192 PNG alpha | original | pass |
| Editorial illustrations | 48 | WebP | original generated art | pass |
| Fonts | 5 | TTF | SIL OFL 1.1 | pass |
| Audio | 6 | OGG | original synthesis | pass |
| Player/partner portraits | 6 | 512x512 WebP | original | pass |

## Scene QA
- Opaque scene backgrounds are intentional; they are not cut-out sprites.
- All scenes are 960x640 (display 688x360–380), multiples of 4.
- Five tiers per business; L1/L3/L5 building forms, L2/L4 facility/staff variants.
- Source Kenney files are excluded from runtime packaging; only composites and
  portrait crops ship.
- Visual risks: platform can read flat; signage is small at native scale;
  staff read best at 2× zoom. Art Director to accept/revise.
- Automated raster QA: `asset_report.py` passed all 15 scenes (960x640) and all
  4 portraits (320x320, real alpha). Contact sheet: `review/business_style_sheet.png`.
- Machine-readable copy: `docs/studio/asset-manifest.json`.

## UI art
- Frame is a nine-patch with transparent centre.
- Coin/level/emblem are native Control shapes, not rasterised text.
- No generated text or logos ship; dynamic labels are code-native.

## Provenance
- Source pages and licences: `skills/../assets/kenney/README.md`,
  `docs/ASSET_REGISTER.csv`.
- AI-generated original illustrations are marked "Generated for LIFE.EXE" with
  the tool/pipeline in the register.
