# LIFE.EXE — Asset Overview & Provenance

All runtime art assets in LIFE.EXE are documented with exact sources, licenses, dimensions, and byte sizes in [ASSET_REGISTER.csv](../docs/ASSET_REGISTER.csv).

## Art Direction & Families (Redesign Edition)
- **Business Architectural Evolutions (`assets/business_plots/business_*_l1..l5.webp`, 960×640 WebP)**:
  - Freelance Agency L1–L5, Retail Store L1–L5, and Software Startup L3–L4: bespoke original twilight gouache-and-ink-wash architectural illustrations (CC0 1.0).
  - Software Startup L1, L2, L5: curated CC0 / CC-BY-SA Wikimedia Commons architectural photography harmonized via `tools/stylize_art.py` into the identical twilight gouache ink-wash palette.
- **World, Property, Career, Origin & Event Scenes (`assets/illustrations/{hero,properties,careers,origins,events}/*.webp`)**:
  - Curated CC0 / PDM / CC-BY / CC-BY-SA / Pixabay imagery harmonized through `tools/stylize_art.py` (Kuwahara gouache brushwork, twilight indigo-to-amber sky relighting, warm lantern bloom, and sepia architectural contours). Raw acquisition sources reside under `assets/acquired/` with `.gdignore` so they are never bundled into the APK.
- **Character Portraits (`assets/illustrations/avatars/avatar_01..06.webp`, 512×512 WebP)**:
  - Original editorial twilight portraits rendered via `tools/make_portraits.py` (PyCairo, CC0 1.0).
- **Achievement Medallions (`assets/illustrations/achievements/badge_*.webp`, 360×360 WebP)**:
  - Retained warm gold circular medallions (CC0 1.0).
- **UI & Backdrop (`assets/ui/background.svg`, `assets/icons/*.svg`)**:
  - Original warm twilight plum-obsidian gradient backdrop and 24×24 stroke UI icons including the new `settings.svg` gear glyph (CC0 1.0).
- **Typography (`assets/fonts/`)**:
  - `Instrument Serif`, `Space Grotesk`, and `IBM Plex Mono` under SIL Open Font License 1.1.
- **Audio (`assets/audio/`)**:
  - Original CC0 OGG ambient loop and UI/gameplay SFX.
