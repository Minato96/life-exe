# LIFE.EXE — Asset Manifest

Everything shipped under `assets/` is original work or openly licensed. The
authoritative per-file provenance table is
[`ASSET_REGISTER.csv`](../docs/ASSET_REGISTER.csv). No paid assets, stock-photo packs,
competitor artwork or downloaded proprietary UI are included.

## Runtime asset families
- `fonts/` — Instrument Serif, Space Grotesk, IBM Plex Mono. SIL OFL 1.1, license
  texts included. Chosen for an editorial + machine-precision contrast.
- `icons/` — original 1024×1024 app icon, 10 monochrome UI glyphs, Android
  launcher raster derivatives. CC0.
- `illustrations/` — 48 original scene and medallion illustrations rendered by
  `tools/make_illustrations.py` at 2× and downsampled to WebP:
  - `hero/` 1 cinematic city/life-path piece;
  - `origins/` 4 background scenes (ordinary, struggling, middle-class, wealthy);
  - `careers/` 6 career environments;
  - `businesses/` 3 business environments;
  - `properties/` 5 property scenes;
  - `events/` 9 event scenes;
  - `avatars/` 6 editorial relationship portraits;
  - `achievements/` 14 medallions.
- `audio/` — 5 original CC0 sound effects and one 24s ambient loop, converted to
  OGG Vorbis for Android.
- `textures/paper_grain.webp` — CC0 ambientCG Paper001, grayscale-processed and
  used at 5.5% opacity.

## External/open assets
| Asset | Source | License | Attribution |
|---|---|---|---|
| Instrument Serif | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/instrumentserif) | SIL OFL 1.1 | OFL text included |
| Space Grotesk | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/spacegrotesk) | SIL OFL 1.1 | OFL text included |
| IBM Plex Mono | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/ibmplexmono) | SIL OFL 1.1 | OFL text included |
| Paper texture | [ambientCG Paper001](https://ambientcg.com/view?id=Paper001) | CC0 1.0 | None required |

All original assets are released CC0 1.0 for this project. Generated art is
deterministic and can be regenerated from the committed generator script.

## Isometric game-art acquisition (new)
- `kenney/isometric_buildings/` — selected Kenney Isometric Buildings CC0 sprites
  used to build recognisable business objects.
- `kenney/isometric_city/` — ground/road/planter tiles used as the island base.
- `kenney/isometric_vehicles/` — car sprites; scale and placement signal growth.
- `kenney/toon_characters/` — source sprites for employee portrait medallions.
- `kenney/portraits/` — 4 employee portraits derived from the toon-character set.
- `business_plots/` — the **Freelance Agency** card now uses one complete,
  licensed isometric home-office illustration (Pixabay Content License, Vilkasss;
  source in `assets/acquired/`). No environment is assembled from separate
  objects. Retail/Startup still use earlier Kenney compositions and are pending
  replacement with the same complete-illustration treatment.
- `ui/frame_ornate.png` — original nine-patch gold frame used on business tiles.

Source pages: [Isometric Buildings](https://kenney.nl/assets/isometric-buildings),
[Isometric City](https://kenney.nl/assets/isometric-city),
[Isometric Vehicles](https://kenney.nl/assets/isometric-vehicles),
[Toon Characters 1](https://kenney.nl/assets/toon-characters-1). All CC0 1.0.
License texts are in `assets/kenney/licenses/`.
