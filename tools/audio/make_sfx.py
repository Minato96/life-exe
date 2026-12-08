#!/usr/bin/env python3
"""Generate original LIFE.EXE UI sound effects, 44.1 kHz mono 16-bit WAV.

Standard library only.  Every sound is synthesized from scratch (sine/noise
oscillators + envelopes); nothing is sampled from existing recordings.

Peaks are normalized to ~-3 dBFS with a final soft-clip guard so nothing
clips.  All effects are < 0.5 s.
"""
import math
import random
import struct
import wave
from pathlib import Path

SR = 44100
OUT = Path(__file__).resolve().parent
OUT.mkdir(parents=True, exist_ok=True)
TAU = 2.0 * math.pi


# ---------------------------------------------------------------------------
# primitives
# ---------------------------------------------------------------------------
def n_samples(seconds: float) -> int:
    return max(1, int(round(seconds * SR)))


def sine(freq, n, phase=0.0):
    """Sine oscillator; freq may be a scalar or a per-sample list."""
    out = [0.0] * n
    ph = phase
    if isinstance(freq, (int, float)):
        step = TAU * freq / SR
        for i in range(n):
            out[i] = math.sin(ph)
            ph += step
    else:
        two_pi_over_sr = TAU / SR
        for i in range(n):
            out[i] = math.sin(ph)
            ph += freq[i] * two_pi_over_sr
    return out


def env_decay(n, attack=0.004, tau=0.08):
    """Fast linear attack then exponential decay."""
    a = max(1, int(attack * SR))
    out = [0.0] * n
    for i in range(n):
        if i < a:
            out[i] = i / a
        else:
            out[i] = math.exp(-(i - a) / (tau * SR))
    return out


def env_adsr(n, attack=0.005, decay=0.08, sustain=0.25, release=0.12):
    """Linear A, exponential-ish decay to sustain, release to zero."""
    a = max(1, int(attack * SR))
    d = max(1, int(decay * SR))
    r = max(1, int(release * SR))
    hold_end = max(a + d, n - r)
    out = [0.0] * n
    for i in range(n):
        if i < a:
            v = i / a
        elif i < a + d:
            t = (i - a) / d
            v = 1.0 - (1.0 - sustain) * t
        elif i < hold_end:
            v = sustain
        else:
            t = (i - hold_end) / r
            v = sustain * max(0.0, 1.0 - t)
        out[i] = v
    return out


def additive(n, partials, attack=0.004, tau=0.1, detune=0.0):
    """Sum of decaying sine partials: [(freq_hz, amp, tau_mult), ...]."""
    out = [0.0] * n
    for freq, amp, tmul in partials:
        e = env_decay(n, attack=attack, tau=tau * tmul)
        s = sine(freq + detune, n, phase=detune * 0.37)
        for i in range(n):
            out[i] += amp * s[i] * e[i]
    return out


def lowpass(x, cutoff_hz, sr=SR):
    """One-pole low-pass; cutoff may be scalar or per-sample list."""
    out = [0.0] * len(x)
    y = 0.0
    if isinstance(cutoff_hz, (int, float)):
        a = 1.0 - math.exp(-TAU * cutoff_hz / sr)
        for i, v in enumerate(x):
            y += a * (v - y)
            out[i] = y
    else:
        coef = [1.0 - math.exp(-TAU * c / sr) for c in cutoff_hz]
        for i, v in enumerate(x):
            y += coef[i] * (v - y)
            out[i] = y
    return out


def highpass(x, cutoff_hz, sr=SR):
    return [x[i] - lowpass(x, cutoff_hz, sr)[i] for i in range(len(x))]


def noise(n, rng):
    return [rng.uniform(-1.0, 1.0) for _ in range(n)]


def mix(*tracks):
    """Mix equal-length or shorter tracks into the longest one."""
    n = max(len(t) for t in tracks)
    out = [0.0] * n
    for t in tracks:
        for i, v in enumerate(t):
            out[i] += v
    return out


def gain(x, g):
    return [v * g for v in x]


def fade_edges(x, fade_in=0.002, fade_out=0.01):
    n = len(x)
    fi = max(1, int(fade_in * SR))
    fo = max(1, int(fade_out * SR))
    out = list(x)
    for i in range(min(fi, n)):
        out[i] *= i / fi
    for i in range(min(fo, n)):
        out[n - 1 - i] *= i / fo
    return out


def normalize(x, peak_db=-3.0, headroom=0.999):
    peak = max(abs(v) for v in x) or 1.0
    target = (10.0 ** (peak_db / 20.0)) * headroom
    g = target / peak
    out = [v * g for v in x]
    # soft clip guard (tanh knee only above 0.8 of full scale)
    for i, v in enumerate(out):
        if abs(v) > 0.8:
            sign = 1.0 if v > 0 else -1.0
            out[i] = sign * (0.8 + 0.2 * math.tanh((abs(v) - 0.8) / 0.2))
    return out


def write_wav(name, samples):
    path = OUT / name
    data = bytearray()
    for v in samples:
        iv = int(round(max(-1.0, min(1.0, v)) * 32767.0))
        data += struct.pack("<h", iv)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(bytes(data))
    peak = max(abs(v) for v in samples)
    rms = math.sqrt(sum(v * v for v in samples) / len(samples))
    print(f"{name:16s} {len(samples)/SR:6.3f}s  {path.stat().st_size/1024:7.1f} KiB  "
          f"peak {20*math.log10(peak or 1e-9):6.1f} dBFS  "
          f"rms {20*math.log10(rms or 1e-9):6.1f} dBFS")


# ---------------------------------------------------------------------------
# effects
# ---------------------------------------------------------------------------
def make_click():
    rng = random.Random(11)
    n = n_samples(0.075)
    # short pitched blip sweeping down
    freqs = [1150.0 - 480.0 * (i / n) for i in range(n)]
    body = sine(freqs, n)
    e_body = env_decay(n, attack=0.0015, tau=0.022)
    body = [body[i] * e_body[i] for i in range(n)]
    # filtered noise transient for the "tap" texture
    nz = lowpass(noise(n, rng), 3800.0)
    e_nz = env_decay(n, attack=0.001, tau=0.008)
    nz = [nz[i] * e_nz[i] for i in range(n)]
    # soft low thump for weight
    thump = sine([190.0 - 60.0 * (i / n) for i in range(n)], n)
    e_thump = env_decay(n, attack=0.002, tau=0.014)
    thump = [thump[i] * e_thump[i] for i in range(n)]
    out = mix(gain(body, 0.55), gain(nz, 0.28), gain(thump, 0.30))
    return normalize(fade_edges(out, 0.001, 0.012), -3.5)


def make_success():
    # bright rising chime: E5 -> G#5 -> B5, then a shimmering tail
    notes = [(659.25, 0.00), (830.61, 0.055), (987.77, 0.110)]
    n = n_samples(0.42)
    tracks = []
    for freq, start in notes:
        off = int(start * SR)
        m = n - off
        partials = [(freq, 1.0, 1.0), (freq * 2.0, 0.28, 0.55), (freq * 3.01, 0.10, 0.35)]
        seg = additive(m, partials, attack=0.003, tau=0.11)
        tracks.append([0.0] * off + seg)
    # airy tail
    rng = random.Random(23)
    tail = noise(n, rng)
    tail = lowpass(tail, [4200.0 - 2600.0 * (i / n) for i in range(n)])
    tail = [tail[i] * env_decay(n, attack=0.02, tau=0.13)[i] for i in range(n)]
    out = mix(*tracks, gain(tail, 0.05))
    return normalize(fade_edges(out, 0.002, 0.03), -4.0)


def make_cash():
    # coin-like two-note: A5 ping, then a brighter E6 ping with metallic partials
    n = n_samples(0.36)
    out = [0.0] * n
    for freq, start, amp, tau in [(880.0, 0.0, 0.75, 0.075), (1318.51, 0.075, 0.7, 0.10)]:
        off = int(start * SR)
        m = n - off
        partials = [
            (freq, 1.0, 1.0),
            (freq * 2.76, 0.35, 0.55),   # inharmonic, metallic
            (freq * 5.40, 0.16, 0.30),
            (freq * 8.93, 0.06, 0.20),
        ]
        seg = additive(m, partials, attack=0.0015, tau=tau)
        for i in range(m):
            out[off + i] += amp * seg[i]
    return normalize(fade_edges(out, 0.001, 0.025), -3.5)


def make_event():
    # soft two-tone alert bell: A5 then C#6, muted highs
    n = n_samples(0.40)
    out = [0.0] * n
    for start, (f1, f2) in [(0.0, (880.0, 1760.0)), (0.065, (1108.73, 2217.46))]:
        off = int(start * SR)
        m = n - off
        partials = [(f1, 1.0, 1.0), (f2, 0.22, 0.6), (f1 * 3.0, 0.05, 0.3)]
        seg = additive(m, partials, attack=0.006, tau=0.12)
        for i in range(m):
            out[off + i] += 0.7 * seg[i]
    out = lowpass(out, 3600.0)
    return normalize(fade_edges(out, 0.003, 0.03), -5.0)


def make_error():
    # low muted buzz: detuned saw pair + sub octave, gentle wobble
    n = n_samples(0.34)
    rng = random.Random(31)
    out = [0.0] * n
    for freq, amp in [(104.0, 0.6), (155.6, 0.35)]:
        ph = 0.0
        step = freq / SR
        for i in range(n):
            ph = (ph + step) % 1.0
            saw = 2.0 * ph - 1.0
            # wobble
            wob = 1.0 + 0.10 * math.sin(TAU * 7.5 * i / SR)
            out[i] += amp * saw * wob
    sub = sine([92.0] * n, n)
    for i in range(n):
        out[i] += 0.25 * sub[i]
    out = lowpass(out, 900.0)
    e = env_adsr(n, attack=0.012, decay=0.05, sustain=0.55, release=0.14)
    out = [out[i] * e[i] for i in range(n)]
    # a touch of grit
    grit = lowpass(noise(n, rng), 1200.0)
    out = [v + 0.03 * grit[i] for i, v in enumerate(out)]
    return normalize(fade_edges(out, 0.004, 0.035), -6.0)


if __name__ == "__main__":
    write_wav("click.wav", make_click())
    write_wav("success.wav", make_success())
    write_wav("cash.wav", make_cash())
    write_wav("event.wav", make_event())
    write_wav("error.wav", make_error())
