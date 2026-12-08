#!/usr/bin/env python3
"""Generate the original LIFE.EXE ambient loop, 44.1 kHz mono 16-bit WAV.

Standard library only.  A slow, quiet 24 s loop:
  * four-chord pad progression (Am7 - Fmaj7 - Cmaj7 - G6), 6 s each;
  * a soft sine arpeggio (0.75 s per note, 4/4 at 80 BPM);
  * a sub pulse every 3 s and a very quiet filtered-noise air layer;
  * a short equal-power crossfade at the loop seam so playback wraps cleanly.

Peak normalized to about -13 dBFS; deliberately quiet background music.
Composition and synthesis are original to this project (CC0).
"""
import math
import random
import struct
import sys
import wave
from array import array
from pathlib import Path

SR = 44100
OUT = Path(__file__).resolve().parent
TAU = 2.0 * math.pi
LOOP_S = 24.0
BEAT = 0.75            # 80 BPM
CHORD_LEN = 6.0        # 4 chords * 6 s = 24 s
XFADE = 0.040          # loop-seam crossfade, seconds


def midi_hz(m):
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


CHORDS = [
    [57, 60, 64, 67],  # Am7   A3 C4 E4 G4
    [53, 57, 60, 64],  # Fmaj7 F3 A3 C4 E4
    [48, 55, 59, 62],  # Cmaj7 C3 G3 B3 D4
    [55, 59, 62, 64],  # G6    G3 B3 D4 E4
]
ARP_NOTES = [69, 72, 76, 79]  # A4 C5 E5 G5


def circ_env(pos, attack, release):
    """Pad envelope on a circular timeline; pos = seconds since note start."""
    if pos < attack:
        return pos / attack
    return math.exp(-pos / release)


def synth(n_total):
    rng = random.Random(2024)
    n = n_total
    loop_s = n / SR
    out = [0.0] * n

    # ---- pad: per-chord segments, circular envelopes --------------------
    pad_attack, pad_release = 0.9, 1.6
    seg = int(round(CHORD_LEN * SR))
    for ci, notes in enumerate(CHORDS):
        start = ci * CHORD_LEN
        base = int(round(start * SR))
        local = [0.0] * seg
        for note in notes:
            freq = midi_hz(note)
            for det, amp in [(-0.0006, 0.5), (0.0006, 0.5)]:
                f = freq * (1.0 + det)
                ph = rng.random() * TAU
                step = TAU * f / SR
                vib_rate = 0.11 + 0.03 * (note % 5)
                for i in range(seg):
                    t = i / SR
                    g = circ_env(t, pad_attack, pad_release)
                    v = 1.0 + 0.0015 * math.sin(TAU * vib_rate * t)
                    local[i] += amp * g * v * math.sin(ph)
                    ph += step
                    if ph > TAU:
                        ph -= TAU
        for i in range(seg):
            out[(base + i) % n] += local[i]

    # ---- sub pulse every 3 s -------------------------------------------
    for k in range(int(loop_s / 3.0)):
        start = k * 3.0
        root = CHORDS[int(start // CHORD_LEN) % 4][0]
        freq = midi_hz(root - 12)
        step = TAU * freq / SR
        ph = 0.0
        dur = int(1.4 * SR)
        off = int(start * SR)
        for j in range(dur):
            t = j / SR
            g = math.exp(-t / 0.9) * (1.0 - math.exp(-t / 0.02))
            out[(off + j) % n] += 0.22 * g * math.sin(ph)
            ph += step

    # ---- soft sine arpeggio, one note per 0.75 s -----------------------
    for k in range(int(loop_s / BEAT)):
        start = k * BEAT
        freq = midi_hz(ARP_NOTES[(k * 2) % len(ARP_NOTES)])
        step = TAU * freq / SR
        ph = 0.0
        dur = int(1.5 * SR)
        off = int(start * SR)
        for j in range(dur):
            t = j / SR
            g = math.exp(-t / 0.45) * (1.0 - math.exp(-t / 0.012))
            out[(off + j) % n] += 0.10 * g * math.sin(ph)
            ph += step
            if ph > TAU:
                ph -= TAU

    # ---- air: filtered noise -------------------------------------------
    lp = 0.0
    a = 1.0 - math.exp(-TAU * 1800.0 / SR)
    for i in range(n):
        lp += a * (rng.uniform(-1.0, 1.0) - lp)
        out[i] += 0.010 * lp

    return out


def smooth_loop(x, fade=XFADE):
    """Equal-power crossfade joining the loop end into its beginning."""
    n = len(x)
    f = min(int(fade * SR), n // 3)
    y = x[:-f]                       # keep n-f samples
    for i in range(f):
        w = i / f
        a = math.sin(0.5 * math.pi * w)      # head fades in
        b = math.cos(0.5 * math.pi * w)      # tail fades out
        y[i] = x[i] * a + x[n - f + i] * b
    return y


def normalize_soft(x, peak_db=-13.0):
    peak = max(abs(v) for v in x) or 1.0
    g = (10.0 ** (peak_db / 20.0)) / peak
    out = [v * g for v in x]
    for i, v in enumerate(out):
        if abs(v) > 0.8:
            sign = 1.0 if v > 0 else -1.0
            out[i] = sign * (0.8 + 0.2 * math.tanh((abs(v) - 0.8) / 0.2))
    return out


def write_wav(name, samples):
    path = OUT / name
    pcm = array("h", (int(round(max(-1.0, min(1.0, v)) * 32767.0)) for v in samples))
    if sys.byteorder != "little":
        pcm.byteswap()
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    peak = max(abs(v) for v in samples)
    rms = math.sqrt(sum(v * v for v in samples) / len(samples))
    print(f"{name}  {len(samples)/SR:.3f}s  {path.stat().st_size/1024:.0f} KiB  "
          f"peak {20*math.log10(peak or 1e-9):.1f} dBFS  "
          f"rms {20*math.log10(rms or 1e-9):.1f} dBFS  "
          f"seam d={samples[0]-samples[-1]:+.5f}")


if __name__ == "__main__":
    if sys.byteorder != "little":
        raise SystemExit("this generator assumes a little-endian host")
    test_s = float(sys.argv[1]) if len(sys.argv) > 1 else LOOP_S
    data = normalize_soft(smooth_loop(synth(int(test_s * SR))), -13.0)
    write_wav("ambient_loop.wav", data)
