#!/usr/bin/env python3
"""Convert generated WAV masters in /tmp or assets to runtime OGG."""
from pathlib import Path
import soundfile as sf

ROOT = Path(__file__).resolve().parent.parent
for wav in sorted((ROOT / "assets" / "audio").glob("*.wav")):
    data, rate = sf.read(wav)
    out = wav.with_suffix(".ogg")
    sf.write(out, data, rate, format="OGG", subtype="VORBIS")
    print(f"{wav.name} -> {out.name}")
