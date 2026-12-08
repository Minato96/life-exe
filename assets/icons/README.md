# Icons

All SVGs in this directory are **original artwork created for LIFE.EXE** — no
icon packs, no third-party glyph sets, no traced or downloaded assets. They were
drawn as plain SVG markup by `generator/make_icons.py` (deterministic; re-running
it reproduces the same files byte-for-byte). Licensing: original work,
released with the project under **CC0 1.0** (see `../ASSETS.md`).

## App icon

| File | Size | Purpose |
|---|---|---|
| `app_icon.svg` | 1024×1024 | Android launcher / store icon. Dark navy rounded square, terminal window, lime prompt chevron + cursor + small spark. Intentionally text-free. |
| `../icon.svg` | 1024×1024 | Byte-identical copy for Godot project `config/icon`. Valid standalone SVG (XML parses; renders in rsvg/ImageMagick). |
| `glyphs_preview.png` | 620×248 | Raster contact sheet of the 10 UI glyphs on the dark theme for quick visual review. |

Design notes: the 216 px corner radius on the 1024 canvas means the icon sits
happily in the Android adaptive-icon safe zone — the prompt glyph (chevron,
cursor, spark) is the only content that must survive masking, and it lives in
the central 70% of the canvas. A 10%-white inner hairline keeps the icon
legible on both light and dark launchers.

## UI glyphs (10)

Monochrome, 24×24 viewBox, stroke-only (no fills), consistent style:

| File | Concept |
|---|---|
| `briefcase.svg` | Careers / jobs |
| `book.svg` | Education / courses |
| `dumbbell.svg` | Health / fitness |
| `users.svg` | Relationships / employees |
| `coffee.svg` | Energy / rest |
| `laptop.svg` | Work / business |
| `home.svg` | Property / housing |
| `chart.svg` | Finances / investments |
| `heart.svg` | Happiness / wellbeing |
| `spark.svg` | Events / spark / special |

Shared drawing rules:

- `viewBox="0 0 24 24"`, `width="24" height="24"`.
- `fill="none"`, `stroke="#e6edf7"`, `stroke-width="1.75"`,
  `stroke-linecap="round"`, `stroke-linejoin="round"`.
- 2 px safe margin; shapes aligned to whole or half pixels.
- Simple primitives (path/rect/circle) only — no filters, masks, gradients,
  text, or external references. Godot's SVG importer (thorvg) renders them
  without warnings.
- To recolor in Godot, since SVGs here are baked monochrome, use a
  `TextureRect` with `modulate` / `self_modulate`, or create a `Font`-free
  nine-patch tint. (If the lead prefers runtime-tintable glyphs, swapping the
  `stroke` to `currentColor` also works in most rasterizers but thorvg support
  is less predictable — baked `#e6edf7` is the safe default.)

## Palette used by the app icon

| Role | Hex |
|---|---|
| Deep navy base | `#070b18` / `#0c1226` / `#131c38` |
| Terminal lime (primary) | `#9dff5e` |
| Lime deep | `#5fbf3a` |
| Cyan accent | `#67e8f9` |
| Ink (glyph stroke) | `#e6edf7` |
| Window edge | `#2c3f6d` |

## Regenerating / previewing

```sh
python3 assets/icons/generator/make_icons.py          # rewrites all SVGs

# optional raster previews (if ImageMagick or librsvg is installed)
magick -background none assets/icons/app_icon.svg -resize 512x512 /tmp/app_icon.png
for f in assets/icons/*.svg; do magick -background none -density 300 "$f" -resize 96x96 "/tmp/$(basename "$f" .svg).png"; done
```

## Validation performed

- All 13 SVG files parsed with Python `xml.etree.ElementTree` (well-formed XML,
  correct root `<svg>`).
- Rasterized with ImageMagick 7 (librsvg delegate) at 96–512 px for visual QA;
  glyph set reviewed as a contact sheet for consistent weight/optical size.
- No external `href`s, fonts, or scripts in any SVG.
- Imported into Godot 4.7.2: every SVG compiled to a `GST2` texture at its
  declared size (24×24 for glyphs, 1024×1024 for the app icon).
