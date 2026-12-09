# Kenney Isometric Source Set

Acquired for LIFE.EXE from Kenney under **CC0 1.0**. Original source pages:

- https://kenney.nl/assets/isometric-tiles-buildings
- https://kenney.nl/assets/isometric-tiles-city
- https://kenney.nl/assets/isometric-tiles-landscape
- https://kenney.nl/assets/isometric-tiles-vehicles (reviewed; not selected)

Source files were downloaded via the community mirror
`https://github.com/ETdoFresh/kenney.nl` because the main site blocks automated
requests. The original license texts are retained in
`assets/kenney/source/*/License.txt`. The mirror was used only as a transport;
the assets are the official Kenney CC0 packs.

## Runtime use
`tools/make_business_scenes.py` selects complete building sprites and city/
landscape props from `assets/kenney/source/`, then composes the fifteen
camera-locked 960×640 business dioramas. Only the resulting WebP files are
shipped. `assets/kenney/source/` is excluded from the Android export and is
covered by `.gdignore`.

No roads, cars, streetlights or unrelated vehicles are placed on business cards.
Employee portraits are now initials-based crew badges, so the Toon Characters
and portrait crops are no longer shipped.

License: CC0 1.0 — commercial use allowed, attribution not required (credited
here and in the asset register). https://creativecommons.org/publicdomain/zero/1.0/
