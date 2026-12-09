#!/usr/bin/env python3
"""Unified Twilight Gouache & Ink-Wash painterly stylizer for LIFE.EXE.
Harmonizes open-licensed photography with the game's hand-painted twilight
architectural dioramas via Kuwahara brush simplification, twilight sky
re-lighting, warm golden window glow, and subtle sepia ink contours."""
from pathlib import Path
import subprocess
import tempfile
import numpy as np
from PIL import Image, ImageEnhance, ImageFilter


def crop_resize(img: Image.Image, target_w: int, target_h: int, focus_y: float = 0.5) -> Image.Image:
    w, h = img.size
    tr = target_w / float(target_h)
    r = w / float(h)
    if r > tr:
        nw = int(h * tr)
        left = (w - nw) // 2
        img = img.crop((left, 0, left + nw, h))
    else:
        nh = int(w / tr)
        top = int((h - nh) * focus_y)
        top = max(0, min(h - nh, top))
        img = img.crop((0, top, w, top + nh))
    return img.resize((target_w, target_h), Image.Resampling.LANCZOS)


def painterly_twilight(
    src_path: Path,
    dst_path: Path,
    target_w: int = 960,
    target_h: int = 640,
    mode: str = "scene",  # "scene" | "hero" | "illustrated"
    focus_y: float = 0.45,
) -> None:
    raw = Image.open(src_path).convert("RGB")
    img = crop_resize(raw, target_w, target_h, focus_y=focus_y)

    if mode == "illustrated":
        # Already an illustration (e.g. Pixabay isometric studio) — just match warm twilight palette
        arr = np.asarray(img, dtype=np.float32) / 255.0
        lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
        shadow_w = np.clip(1.0 - lum * 1.6, 0.0, 1.0)[..., None]
        arr = arr * (1.0 - shadow_w * 0.22) + np.array([0.13, 0.12, 0.22], dtype=np.float32) * (shadow_w * 0.22)
        out = Image.fromarray(np.clip(arr * 255.0, 0, 255).astype(np.uint8))
        dst_path.parent.mkdir(parents=True, exist_ok=True)
        out.save(dst_path, "WEBP", quality=91, method=6)
        return

    # Step 1: Painterly brush simplification (Kuwahara gouache pass)
    with tempfile.TemporaryDirectory() as td:
        tmp_in = Path(td) / "in.png"
        tmp_out = Path(td) / "out.png"
        img.save(tmp_in)
        cmd = [
            "magick", str(tmp_in),
            "-kuwahara", "3.5",
            "-modulate", "95,118,100",
            str(tmp_out),
        ]
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        painted = Image.open(tmp_out).convert("RGB")

    base_arr = np.asarray(img, dtype=np.float32) / 255.0
    p_arr = np.asarray(painted, dtype=np.float32) / 255.0
    arr = p_arr * 0.86 + base_arr * 0.14

    # Step 2: Smart Twilight Sky Re-lighting (converts harsh white/overcast/daylight upper skies
    # into our cohesive Ghibli twilight indigo -> mauve -> amber horizon sky!)
    yy = np.linspace(0.0, 1.0, target_h, dtype=np.float32)[:, None]
    lum0 = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
    sat0 = np.max(arr, axis=-1) - np.min(arr, axis=-1)
    # Sky pixels are bright, upper half, low-to-medium saturation or bluish
    is_bright_sky = np.clip((lum0 - 0.58) * 3.0, 0.0, 1.0) * np.clip(1.0 - yy / 0.58, 0.0, 1.0)
    is_blue_sky = np.clip((arr[..., 2] - arr[..., 0]) * 3.5, 0.0, 1.0) * np.clip(1.0 - yy / 0.62, 0.0, 1.0)
    sky_sel = np.clip(np.maximum(is_bright_sky * (1.0 - np.clip(sat0 - 0.35, 0.0, 1.0)), is_blue_sky * 0.85), 0.0, 1.0)
    # Blur sky selection mask for seamless tree/roof transitions
    sky_mask_img = Image.fromarray((sky_sel * 255.0).astype(np.uint8)).filter(ImageFilter.GaussianBlur(radius=6))
    sky_w = (np.asarray(sky_mask_img, dtype=np.float32) / 255.0)[..., None]

    # LIFE.EXE Twilight Sky Gradient: deep indigo top -> soft plum -> warm amber dusk horizon
    t_sky = np.clip(yy / 0.55, 0.0, 1.0)[..., None]
    sky_top = np.array([0.16, 0.15, 0.28], dtype=np.float32)
    sky_mid = np.array([0.34, 0.25, 0.39], dtype=np.float32)
    sky_hor = np.array([0.82, 0.55, 0.36], dtype=np.float32)
    twilight_sky = np.where(
        t_sky < 0.55,
        sky_top * (1.0 - t_sky / 0.55) + sky_mid * (t_sky / 0.55),
        sky_mid * (1.0 - (t_sky - 0.55) / 0.45) + sky_hor * ((t_sky - 0.55) / 0.45),
    )
    arr = arr * (1.0 - sky_w * 0.78) + twilight_sky * (sky_w * 0.78)

    # Step 3: Warm Twilight Split-Toning across architecture & interiors
    lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
    arr = np.clip((arr - 0.48) * 1.14 + 0.46, 0.0, 1.0)

    shadow_w = np.clip(1.0 - lum * 1.6, 0.0, 1.0)[..., None]
    mid_w = np.clip(1.0 - np.abs(lum - 0.46) * 2.1, 0.0, 1.0)[..., None]
    high_w = np.clip((lum - 0.48) * 1.9, 0.0, 1.0)[..., None]

    shadow_tint = np.array([0.13, 0.12, 0.22], dtype=np.float32)
    mid_tint = np.array([0.55, 0.43, 0.42], dtype=np.float32)
    high_tint = np.array([1.00, 0.80, 0.48], dtype=np.float32)

    arr = arr * (1.0 - shadow_w * 0.48) + shadow_tint * (shadow_w * 0.48)
    arr = arr * (1.0 - mid_w * 0.16) + mid_tint * (mid_w * 0.16)
    arr = arr * (1.0 - high_w * 0.32) + high_tint * (high_w * 0.32)

    # Soft evening atmospheric depth over top
    top_wash = (np.clip(1.0 - yy / 0.42, 0.0, 1.0) ** 1.8)[..., None]
    arr = arr * (1.0 - top_wash * (0.38 if mode == "hero" else 0.22)) + sky_top * (top_wash * (0.38 if mode == "hero" else 0.22))

    # Step 4: Golden lantern bloom on warm highlights
    bright_mask = np.clip((lum - 0.66) * 3.0, 0.0, 1.0) * (1.0 - sky_w[..., 0] * 0.8)
    bright_img = Image.fromarray(np.clip(arr * bright_mask[..., None] * 255.0, 0, 255).astype(np.uint8))
    bloom = np.asarray(bright_img.filter(ImageFilter.GaussianBlur(radius=11)), dtype=np.float32) / 255.0
    arr = np.clip(arr + bloom * np.array([1.10, 0.86, 0.50], dtype=np.float32) * 0.45, 0.0, 1.0)

    # Step 5: Architectural sepia ink contour linework (matching hand-inked Agency/Retail style!)
    gray = 0.299 * p_arr[..., 0] + 0.587 * p_arr[..., 1] + 0.114 * p_arr[..., 2]
    gx = (
        -gray[:-2, :-2] + gray[:-2, 2:]
        - 2.0 * gray[1:-1, :-2] + 2.0 * gray[1:-1, 2:]
        - gray[2:, :-2] + gray[2:, 2:]
    )
    gy = (
        -gray[:-2, :-2] - 2.0 * gray[:-2, 1:-1] - gray[:-2, 2:]
        + gray[2:, :-2] + 2.0 * gray[2:, 1:-1] + gray[2:, 2:]
    )
    mag = np.sqrt(gx * gx + gy * gy)
    edges = np.zeros_like(gray)
    edges[1:-1, 1:-1] = np.clip((mag - 0.12) * 2.1, 0.0, 1.0)
    ink_alpha = 0.48 * edges[..., None]
    ink_color = np.array([0.11, 0.09, 0.14], dtype=np.float32)
    arr = arr * (1.0 - ink_alpha) + ink_color * ink_alpha

    # Step 6: Fine gouache paper texture & warm dusk vignette
    rng = np.random.default_rng(abs(hash(dst_path.name)) % (2**32))
    grain = rng.normal(0.0, 0.015, size=(target_h, target_w, 1)).astype(np.float32)
    arr = np.clip(arr + grain, 0.0, 1.0)

    xx = np.linspace(-1.0, 1.0, target_w, dtype=np.float32)[None, :]
    yy_v = np.linspace(-1.0, 1.0, target_h, dtype=np.float32)[:, None]
    rad = np.sqrt(xx * xx * 0.68 + yy_v * yy_v * 0.85)
    vig = np.clip(1.0 - np.clip(rad - 0.58, 0.0, 1.0) * 0.44, 0.56, 1.0)[..., None]
    arr = arr * vig

    out = Image.fromarray(np.clip(arr * 255.0, 0, 255).astype(np.uint8))
    out = ImageEnhance.Sharpness(out).enhance(1.14)
    dst_path.parent.mkdir(parents=True, exist_ok=True)
    out.save(dst_path, "WEBP", quality=90, method=6)
