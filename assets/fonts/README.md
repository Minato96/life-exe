# Fonts

Two SIL Open Font License 1.1 families, downloaded unmodified from the
official [google/fonts](https://github.com/google/fonts) repository
(raw.githubusercontent.com, `main` branch). No paid or system fonts are used.

| File | Family | Style / axis | Size | SHA-256 |
|---|---|---|---|---|
| `SpaceGrotesk-Variable.ttf` | Space Grotesk | variable `wght` 300–700 (default 300) | 133.5 KiB | `acad6de1fc93436f5c0f1f4137751ef04f1aea3063e7036535970ffcfbd79f72` |
| `IBM-Plex-Mono-Regular.ttf` | IBM Plex Mono | Regular (400) | 132.4 KiB | `6a3412f058c7d8dfd9170c41e85ade48e5156ecb89356110ca57a0a27734af46` |
| `IBM-Plex-Mono-Medium.ttf` | IBM Plex Mono | Medium (500) | 133.5 KiB | `a9b4c49bb299e05b5f6c481e7fb5e78943d2793249a0c8874ab574a2d1ea6755` |
| `SpaceGrotesk-OFL.txt` | — | OFL 1.1 license text | 4.4 KiB | `564ce565c371c5e5bbf286006565a7c9aa55a9f56e7ca58d56e05d649dd61a72` |
| `IBM-Plex-Mono-OFL.txt` | — | OFL 1.1 license text | 4.3 KiB | `7e6b2818edbd8f6a01ae80641cc8f16a51080d08fb4e532be3a0b6f74adb07da` |

## Source URLs

- `https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf`
- `https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/OFL.txt`
- `https://raw.githubusercontent.com/google/fonts/main/ofl/ibmplexmono/IBMPlexMono-Regular.ttf`
- `https://raw.githubusercontent.com/google/fonts/main/ofl/ibmplexmono/IBMPlexMono-Medium.ttf`
- `https://raw.githubusercontent.com/google/fonts/main/ofl/ibmplexmono/OFL.txt`

## Licensing

- **Space Grotesk** — Copyright 2020 The Space Grotesk Project Authors
  (https://github.com/floriankarsten/space-grotesk). Licensed under the SIL
  Open Font License 1.1 (`SpaceGrotesk-OFL.txt`). Reserved Font Name applies.
- **IBM Plex Mono** — Copyright © 2017 IBM Corp., Reserved Font Name "Plex".
  Licensed under the SIL Open Font License 1.1 (`IBM-Plex-Mono-OFL.txt`).
- OFL permits bundling with the game, including a commercial/commercial-adjacent
  release, provided the license text ships with the font files and the fonts are
  not sold on their own. Keep both `*-OFL.txt` files next to the `.ttf` files in
  any distribution.

## Usage in Godot 4

Headings use Space Grotesk at weight 600 (semibold) or 700 (bold). The TTF is a
variable font whose *default* instance is Light (300), so selecting a weight
must be explicit — either with a variation dict on the imported `FontFile` or a
`FontVariation` resource:

```gdscript
# Load once; cache in a resource, not per-frame.
var heading_font: FontFile = load("res://assets/fonts/SpaceGrotesk-Variable.ttf")
heading_font.variation_opentype = { "wght": 600 }  # semibold; 700 = bold

# Non-destructive alternative that also works for a shared font:
var semibold := FontVariation.new()
semibold.base_font = load("res://assets/fonts/SpaceGrotesk-Variable.ttf")
semibold.variation_opentype = { "wght": 600 }

number_font = load("res://assets/fonts/IBM-Plex-Mono-Medium.ttf")
label_font = load("res://assets/fonts/IBM-Plex-Mono-Regular.ttf")
```

Godot's `.import` files are generated automatically; none are hand-authored here.
The three TTFs were validated by opening the project in Godot 4.7.2 — each
imported cleanly as a `FontFile` (`font_data_dynamic`) with no warnings.

## If you need separate static files instead

The upstream repo only ships the variable TTF. To bake static 600/700
instances, run `fonttools varLib.instancer` (not required for Godot 4, and no
extra package was installed on this machine):

```sh
fonttools varLib.instancer SpaceGrotesk-Variable.ttf wght=600 -o SpaceGrotesk-SemiBold.ttf
fonttools varLib.instancer SpaceGrotesk-Variable.ttf wght=700 -o SpaceGrotesk-Bold.ttf
```
