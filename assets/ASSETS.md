# LIFE.EXE — Asset Manifest

Everything shipped under `assets/` is original work or openly licensed. The
authoritative per-file provenance table is
[`ASSET_REGISTER.csv`](../docs/ASSET_REGISTER.csv).

## Runtime asset families
- `fonts/` — Instrument Serif, Space Grotesk, IBM Plex Mono. SIL OFL 1.1; license
  texts included.
- `business_plots/` — **15 unique isometric business dioramas**, three families ×
  five tiers. Composed from Kenney Isometric Tiles (CC0 1.0) by
  `tools/make_business_scenes.py`; 960×640 WebP. No roads, cars or unrelated
  street clutter on the cards.
- `icons/career/` — source SVGs for six career keys by Delapouite /
  game-icons.net (CC BY 3.0). Baked into `illustrations/careers/` at build time;
  source is excluded from the Android export.
- `icons/sign/` — source SVGs for laptop/shop/rocket signage by Delapouite /
  game-icons.net (CC BY 3.0). Baked into the business dioramas; excluded from
  export.
- `illustrations/` — supporting editorial scenes and medallions:
  - `hero/` + `origins/` — life/origin vignettes;
  - `careers/` — six icon-led career keys;
  - `properties/` — five property vignettes (legacy flat scene family);
  - `events/` — nine atmospheric event vignettes;
  - `avatars/` — six relationship portraits;
  - `achievements/` — fourteen gold medallions.
- `icons/` — original 1024×1024 app icon, thin-line CC0 UI glyphs, Android
  launcher derivatives.
- `audio/` — five original CC0 effects and one ambient loop (OGG).
- `textures/paper_grain.webp` — CC0 ambientCG Paper001, grayscale-processed.
- `ui/` — original brass frame and background SVG.

## External/open assets
| Asset | Source | License | Attribution |
|---|---|---|---|
| Kenney Isometric Tiles Buildings / City / Landscape | [kenney.nl](https://kenney.nl/assets/isometric-tiles-buildings) | CC0 1.0 | Not required |
| Signage icons (laptop, shop, rocket) | [game-icons.net](https://game-icons.net/) / Delapouite | CC BY 3.0 | Delapouite |
| Career icons (laptop, briefcase, chart, palette, coffee, rocket) | game-icons.net / Delapouite | CC BY 3.0 | Delapouite |
| Instrument Serif | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/instrumentserif) | SIL OFL 1.1 | OFL text included |
| Space Grotesk | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/spacegrotesk) | SIL OFL 1.1 | OFL text included |
| IBM Plex Mono | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/ibmplexmono) | SIL OFL 1.1 | OFL text included |
| Paper texture | [ambientCG Paper001](https://ambientcg.com/view?id=Paper001) | CC0 1.0 | Not required |

## Source archives
`assets/kenney/source/` contains the selected official Kenney source sprites and
license files. It is excluded from the Android export and covered by `.gdignore`.
The Kenney UI Pack was inspected as a construction reference but not integrated:
its bright 9-slice palette and chunky proportions conflict with the existing
navy/ivory/gold custom theme.

## Attribution
In-game About & Credits names Kenney and Delapouite. Per-icon attribution also
lives in `assets/icons/sign/ATTRIBUTION.md` and
`assets/icons/career/ATTRIBUTION.md`.

All original LIFE.EXE assets are released CC0 1.0 for this project and can be
regenerated from the committed generator scripts.
