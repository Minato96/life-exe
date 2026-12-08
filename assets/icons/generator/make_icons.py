#!/usr/bin/env python3
"""Generate original LIFE.EXE SVG icons (app icon + 10 UI glyphs + optional background).

Original artwork for LIFE.EXE. Monochrome, stroked, 24x24 grid for UI glyphs.
Only plain SVG 1.1 features are used so Godot's SVG importer and
rsvg/ImageMagick can rasterize them.
"""
import os
import pathlib

OUT = pathlib.Path(__file__).resolve().parents[2]
ICONS = OUT / "icons"
ICONS.mkdir(parents=True, exist_ok=True)

# ---------------------------------------------------------------------------
# Palette (shared with the future Godot theme; dark navy + terminal lime)
# ---------------------------------------------------------------------------
NAVY_DEEP = "#070b18"
NAVY = "#0c1226"
NAVY_SOFT = "#131c38"
NAVY_EDGE = "#1e2a4d"
LIME = "#9dff5e"
LIME_DIM = "#5fbf3a"
CYAN = "#67e8f9"
INK = "#e6edf7"

STROKE = 1.75
CAP = 'stroke-linecap="round" stroke-linejoin="round"'

GLYPH_BODY = {
    # name: inner SVG markup (drawn on a 24x24 canvas)
    "briefcase": (
        '<path d="M8.6 7.4V6.2c0-.9.7-1.6 1.6-1.6h3.6c.9 0 1.6.7 1.6 1.6v1.2"/>'
        '<rect x="3" y="7.4" width="18" height="12.4" rx="2.4"/>'
        '<path d="M3 12.2h18"/>'
        '<path d="M10.4 12.2h3.2v2.4h-3.2z"/>'
    ),
    "book": (
        '<path d="M12 6.4c-1.7-1.1-3.9-1.5-6.2-1.4-.7 0-1.2.6-1.2 1.3v11.4c0 .7.6 1.3 1.3 1.3 2.3-.1 4.4.3 6.1 1.4"/>'
        '<path d="M12 6.4c1.7-1.1 3.9-1.5 6.2-1.4.7 0 1.2.6 1.2 1.3v11.4c0 .7-.6 1.3-1.3 1.3-2.3-.1-4.4.3-6.1 1.4"/>'
        '<path d="M12 6.4v14"/>'
    ),
    "dumbbell": (
        '<rect x="4.6" y="8.6" width="2.8" height="6.8" rx="1"/>'
        '<rect x="16.6" y="8.6" width="2.8" height="6.8" rx="1"/>'
        '<rect x="2.2" y="10.2" width="1.9" height="3.6" rx=".9"/>'
        '<rect x="19.9" y="10.2" width="1.9" height="3.6" rx=".9"/>'
        '<path d="M7.4 12h9.2"/>'
    ),
    "users": (
        '<circle cx="9.1" cy="8.3" r="3"/>'
        '<path d="M3.3 19.3c.3-3.1 2.7-5.3 5.8-5.3s5.5 2.2 5.8 5.3"/>'
        '<path d="M15.3 5.7a3 3 0 0 1 0 5.6"/>'
        '<path d="M17.4 14.2c2.1.4 3.6 2.4 3.8 5.1"/>'
    ),
    "coffee": (
        '<path d="M4.6 8.2h11.8v6.1c0 2.6-2.1 4.7-4.7 4.7h-2.4c-2.6 0-4.7-2.1-4.7-4.7V8.2z"/>'
        '<path d="M16.4 9.6h1.5a2.6 2.6 0 0 1 0 5.2h-1.5"/>'
        '<path d="M7.2 5.1c4 .7 6.6-1 6.6-2.6"/>'
        '<path d="M5 21.6h15"/>'
    ),
    "laptop": (
        '<rect x="4.4" y="5" width="15.2" height="10.2" rx="1.8"/>'
        '<path d="M2.4 18.6h19.2"/>'
        '<path d="M6.9 15.2 5.9 18.6M17.1 15.2l1 3.4"/>'
    ),
    "home": (
        '<path d="M3.6 10.4 12 3.6l8.4 6.8"/>'
        '<path d="M5.6 9.2v10.6c0 .7.6 1.2 1.3 1.2H17c.7 0 1.3-.5 1.3-1.2V9.2"/>'
        '<path d="M10.2 21v-5.6h3.6V21"/>'
    ),
    "chart": (
        '<path d="M3.4 20.6h17.2"/>'
        '<rect x="4.2" y="12.4" width="3.6" height="5.6" rx="1"/>'
        '<rect x="10.2" y="8.4" width="3.6" height="9.6" rx="1"/>'
        '<rect x="16.2" y="4.3" width="3.6" height="13.7" rx="1"/>'
    ),
    "heart": (
        '<path d="M12 20.6s-7.4-4.4-8.7-9c-.9-3.1 1-6.2 4-6.9 2-.5 3.9.5 4.7 2.2.8-1.7 2.7-2.7 4.7-2.2 3 .7 4.9 3.8 4 6.9-1.3 4.6-8.7 9-8.7 9z"/>'
    ),
    "spark": (
        '<path d="M12 2.6 13.9 9 20.4 11 13.9 13 12 19.4 10.1 13 3.6 11 10.1 9z"/>'
        '<path d="M18.4 17.2l.7 2 2 .7-2 .7-.7 2-.7-2-2-.7 2-.7z"/>'
    ),
}


def glyph_svg(body: str, name: str, color: str = INK) -> str:
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" '
        'viewBox="0 0 24 24" fill="none" stroke="' + color + '" '
        'stroke-width="' + str(STROKE) + '" ' + CAP + '>\n'
        '  <title>LIFE.EXE UI glyph: ' + name + '</title>\n'
        '  ' + body + '\n'
        '</svg>\n'
    )


for name, body in GLYPH_BODY.items():
    (ICONS / (name + ".svg")).write_text(glyph_svg(body, name), encoding="utf-8")


# ---------------------------------------------------------------------------
# App icon: 1024x1024, dark navy rounded square, terminal window with
# a lime prompt spark and cursor.  Deliberately text-free.
# ---------------------------------------------------------------------------
APP_ICON = """<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
  <title>LIFE.EXE app icon</title>
  <desc>Dark navy rounded square containing an original terminal prompt glyph (greater-than, underscore, cursor) with a soft lime glow.</desc>
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0" stop-color="#111a33"/>
      <stop offset="0.55" stop-color="#0b1124"/>
      <stop offset="1" stop-color="#060a15"/>
    </linearGradient>
    <radialGradient id="halo" cx="0.5" cy="0.46" r="0.58">
      <stop offset="0" stop-color="#9dff5e" stop-opacity="0.16"/>
      <stop offset="0.55" stop-color="#46d39a" stop-opacity="0.05"/>
      <stop offset="1" stop-color="#46d39a" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="win" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#1a2647" stop-opacity="0.95"/>
      <stop offset="1" stop-color="#0c1428" stop-opacity="0.98"/>
    </linearGradient>
    <linearGradient id="spark" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="#d9ffb0"/>
      <stop offset="0.5" stop-color="#9dff5e"/>
      <stop offset="1" stop-color="#55f2c8"/>
    </linearGradient>
    <filter id="glow" x="-40%" y="-40%" width="180%" height="180%">
      <feGaussianBlur stdDeviation="14" result="blur"/>
      <feMerge>
        <feMergeNode in="blur"/>
        <feMergeNode in="blur"/>
        <feMergeNode in="SourceGraphic"/>
      </feMerge>
    </filter>
    <pattern id="grid" width="64" height="64" patternUnits="userSpaceOnUse">
      <path d="M64 0H0V64" fill="none" stroke="#7aa2ff" stroke-opacity="0.06" stroke-width="2"/>
    </pattern>
    <clipPath id="round">
      <rect x="32" y="32" width="960" height="960" rx="216" ry="216"/>
    </clipPath>
  </defs>

  <g clip-path="url(#round)">
    <rect x="32" y="32" width="960" height="960" fill="url(#bg)"/>
    <rect x="32" y="32" width="960" height="960" fill="url(#grid)"/>
    <rect x="32" y="32" width="960" height="960" fill="url(#halo)"/>

    <!-- terminal window -->
    <rect x="196" y="246" width="632" height="532" rx="46" fill="url(#win)"
          stroke="#2c3f6d" stroke-width="6"/>
    <rect x="196" y="246" width="632" height="92" rx="46" fill="#0f1930"/>
    <rect x="196" y="300" width="632" height="38" fill="#0f1930"/>
    <path d="M196 338h632" stroke="#24355c" stroke-width="4"/>
    <circle cx="262" cy="292" r="13" fill="#ff6b6b" fill-opacity="0.9"/>
    <circle cx="308" cy="292" r="13" fill="#ffd166" fill-opacity="0.9"/>
    <circle cx="354" cy="292" r="13" fill="#9dff5e" fill-opacity="0.9"/>

    <!-- prompt: chevron + cursor block, the "life spark" -->
    <g transform="translate(408 438)">
      <g filter="url(#glow)" fill="none" stroke="url(#spark)" stroke-width="58"
         stroke-linecap="round" stroke-linejoin="round">
        <path d="M0 0 108 96 0 192"/>
        <path d="M152 196h158"/>
        <rect x="214" y="-28" width="66" height="150" rx="22"
              fill="url(#spark)" stroke="none"/>
      </g>
    </g>

    <!-- tiny life spark above the cursor -->
    <path d="M756 372l15 35 35 15-35 15-15 35-15-35-35-15 35-15z" fill="#eaffd6" fill-opacity="0.7"/>
    <circle cx="808" cy="470" r="7" fill="#67e8f9" fill-opacity="0.8"/>
  </g>

  <!-- inner hairline to seat the icon on dark launchers -->
  <rect x="34" y="34" width="956" height="956" rx="214" fill="none"
        stroke="#ffffff" stroke-opacity="0.10" stroke-width="4"/>
</svg>
"""

(OUT / "icon.svg").write_text(APP_ICON, encoding="utf-8")
(ICONS / "app_icon.svg").write_text(APP_ICON, encoding="utf-8")

# ---------------------------------------------------------------------------
# Optional screen background: 1080x1920 dark gradient + faint dot grid.
# ---------------------------------------------------------------------------
BG = """<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="1920" viewBox="0 0 1080 1920">
  <title>LIFE.EXE screen background</title>
  <desc>Original subtle portrait background: deep navy vertical gradient with a faint dot grid and a soft lime/cyan halo.</desc>
  <defs>
    <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#0b1226"/>
      <stop offset="0.6" stop-color="#070c1a"/>
      <stop offset="1" stop-color="#04070f"/>
    </linearGradient>
    <radialGradient id="h1" cx="0.28" cy="0.12" r="0.55">
      <stop offset="0" stop-color="#46d39a" stop-opacity="0.14"/>
      <stop offset="1" stop-color="#46d39a" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="h2" cx="0.82" cy="0.72" r="0.6">
      <stop offset="0" stop-color="#4f7cff" stop-opacity="0.12"/>
      <stop offset="1" stop-color="#4f7cff" stop-opacity="0"/>
    </radialGradient>
    <pattern id="dots" width="48" height="48" patternUnits="userSpaceOnUse">
      <circle cx="2" cy="2" r="1.6" fill="#8fb4ff" fill-opacity="0.10"/>
    </pattern>
  </defs>
  <rect width="1080" height="1920" fill="url(#sky)"/>
  <rect width="1080" height="1920" fill="url(#dots)"/>
  <rect width="1080" height="1920" fill="url(#h1)"/>
  <rect width="1080" height="1920" fill="url(#h2)"/>
</svg>
"""
(OUT / "ui").mkdir(parents=True, exist_ok=True)
(OUT / "ui" / "background.svg").write_text(BG, encoding="utf-8")

print("wrote", len(GLYPH_BODY) + 4, "svg files")
