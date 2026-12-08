# Audio Assets

All audio is original synthesis generated for LIFE.EXE. It is released CC0 1.0
for this project. No sampled or third-party recordings are used.

Runtime files (OGG Vorbis, 44.1 kHz mono):

| File | Use | Length |
|---|---|---|
| `click.ogg` | UI press | 0.075s |
| `success.ogg` | positive outcome | 0.42s |
| `cash.ogg` | money reward | 0.36s |
| `event.ogg` | life event / offline return | 0.40s |
| `error.ogg` | rejected action | 0.34s |
| `ambient_loop.ogg` | ambient loop | 23.96s |

Generation source: `tools/audio/make_sfx.py` and `tools/audio/make_ambient.py`.
Use `tools/convert_audio.py` after generating WAV masters to rebuild the
committed runtime OGG files.
