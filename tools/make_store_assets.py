#!/usr/bin/env python3
"""Generate LIFE.EXE Google Play Store creative assets:
1. store_listing/feature_graphic_1024x500.png (1024x500 24-bit RGB PNG)
2. store_listing/screenshots_edited/01..08.png (1080x1920 framed + captioned PNGs)
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path("/home/charan/Projects/life.exe")
STORE = ROOT / "store_listing"
SHOTS = ROOT / "docs/visual_after"
EDITED = STORE / "screenshots_edited"
EDITED.mkdir(parents=True, exist_ok=True)
(EDITED / ".gdignore").write_text("")

SERIF = str(ROOT / "assets/fonts/InstrumentSerif-Regular.ttf")
SANS = str(ROOT / "assets/fonts/SpaceGrotesk-Variable.ttf")
MONO = str(ROOT / "assets/fonts/IBM-Plex-Mono-Medium.ttf")


def make_feature_graphic() -> None:
    W, H = 1024, 500
    canvas = Image.new("RGB", (W, H), (15, 14, 21))

    # Right-side showcase: Agency L5 + Retail L5 twilight dioramas
    ag = Image.open(ROOT / "assets/business_plots/business_agency_l5.webp").convert("RGB")
    # Scale to height 520 and place on right
    scale = 520 / ag.height
    ag = ag.resize((int(ag.width * scale), 520), Image.Resampling.LANCZOS)
    canvas.paste(ag, (W - ag.width + 60, -10))

    # Smooth horizontal twilight gradient from left (#14111E) to transparent on right
    arr = np.asarray(canvas, dtype=np.float32)
    xx = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :, None]
    left_alpha = np.clip(1.0 - (xx - 0.28) / 0.42, 0.0, 1.0) ** 1.35
    bg_col = np.array([18.0, 15.0, 26.0], dtype=np.float32)
    arr = arr * (1.0 - left_alpha) + bg_col * left_alpha

    # Subtle bottom-top warm dusk vignette
    yy = np.linspace(0.0, 1.0, H, dtype=np.float32)[:, None, None]
    v_alpha = np.clip((yy - 0.72) / 0.28, 0.0, 1.0) * 0.45
    arr = arr * (1.0 - v_alpha) + bg_col * v_alpha
    canvas = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8))

    draw = ImageDraw.Draw(canvas)
    f_over = ImageFont.truetype(MONO, 18)
    f_title = ImageFont.truetype(SERIF, 108)
    f_tag = ImageFont.truetype(SERIF, 36)
    f_sub = ImageFont.truetype(SANS, 22)

    x0 = 56
    draw.text((x0, 92), "OFFLINE LIFE & EMPIRE SIMULATOR", font=f_over, fill=(242, 184, 87))
    draw.text((x0, 122), "LIFE.EXE", font=f_title, fill=(250, 244, 232))
    draw.text((x0, 244), "Build a life worth coming back to.", font=f_tag, fill=(255, 210, 126))
    draw.text((x0, 314), "Career  ·  Business Empire  ·  Real Estate  ·  People", font=f_sub, fill=(198, 190, 216))

    # Subtle gold pill at bottom-left
    pill_x, pill_y, pill_w, pill_h = x0, 372, 268, 44
    draw.rounded_rectangle([pill_x, pill_y, pill_x + pill_w, pill_y + pill_h], radius=22, fill=(38, 32, 42), outline=(242, 184, 87), width=1)
    f_pill = ImageFont.truetype(MONO, 16)
    draw.text((pill_x + 22, pill_y + 12), "NO ADS  ·  NO ACCOUNTS", font=f_pill, fill=(244, 231, 209))

    out = STORE / "feature_graphic_1024x500.png"
    canvas.save(out, "PNG", optimize=True)
    print(f"Saved {out} ({canvas.size}, {canvas.mode}, {out.stat().st_size // 1024} KB)")


def round_corners(im: Image.Image, radius: int) -> Image.Image:
    mask = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, im.width, im.height], radius=radius, fill=255)
    out = im.convert("RGBA")
    out.putalpha(mask)
    return out


def make_edited_screenshots() -> None:
    W, H = 1080, 1920
    SLIDES = [
        ("01_empire.png", "04_empire.png", "OWN THE BLOCK", "Grow ventures from corner studio to landmark HQ"),
        ("02_life.png", "02_life.png", "SHAPE YOUR LIFE", "Balance energy, vitals, work & daily chapters"),
        ("03_hq.png", "06_business_hq.png", "EVOLVE & HIRE", "Upgrade buildings & recruit your team"),
        ("04_career.png", "03_career.png", "CLIMB THE LADDER", "18 roles across 6 industries & 8 master skills"),
        ("05_wealth.png", "08_wealth.png", "BUILD REAL ESTATE", "Acquire studios, apartments & country estates"),
        ("06_people.png", "09_people.png", "MEANINGFUL BONDS", "Meet someone, build trust & share a life"),
        ("07_events.png", "15_event.png", "LIFE-DEFINING CHOICES", "20 story events with lasting consequences"),
        ("08_offline.png", "07_offline.png", "THRIVES OFFLINE", "Your empire keeps earning while you're away"),
    ]

    f_over = ImageFont.truetype(MONO, 26)
    f_head = ImageFont.truetype(SERIF, 82)
    f_sub = ImageFont.truetype(SANS, 31)

    # Precompute warm twilight gradient background
    yy = np.linspace(0.0, 1.0, H, dtype=np.float32)[:, None]
    xx = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    top_c = np.array([30.0, 25.0, 44.0], dtype=np.float32)
    bot_c = np.array([13.0, 12.0, 19.0], dtype=np.float32)
    bg_arr = top_c * (1.0 - yy[..., None]) + bot_c * yy[..., None]
    # Soft warm amber glow behind phone
    dist = np.sqrt(((xx - 0.5) * 1.1) ** 2 + ((yy - 0.58) * 1.0) ** 2)
    glow = np.clip(1.0 - dist / 0.65, 0.0, 1.0)[..., None] ** 2.0
    bg_arr = np.clip(bg_arr + glow * np.array([46.0, 30.0, 18.0], dtype=np.float32), 0, 255).astype(np.uint8)
    base_bg = Image.fromarray(bg_arr).convert("RGBA")

    for out_name, src_name, title, subtitle in SLIDES:
        canvas = base_bg.copy()
        draw = ImageDraw.Draw(canvas)

        # Centered editorial header
        tw_o = draw.textlength("LIFE.EXE", font=f_over)
        draw.text(((W - tw_o) / 2, 74), "LIFE.EXE", font=f_over, fill=(242, 184, 87))

        tw_h = draw.textlength(title, font=f_head)
        draw.text(((W - tw_h) / 2, 114), title, font=f_head, fill=(250, 244, 232))

        tw_s = draw.textlength(subtitle, font=f_sub)
        draw.text(((W - tw_s) / 2, 222), subtitle, font=f_sub, fill=(182, 174, 202))

        # Phone bezel + drop shadow
        shot = Image.open(SHOTS / src_name).convert("RGB")
        # Target phone screen width 720, height 1520 (or proportional)
        scr_w = 700
        scr_h = int(shot.height * (scr_w / shot.width))
        if scr_h > 1510:
            scr_h = 1510
            scr_w = int(shot.width * (scr_h / shot.height))
        shot = shot.resize((scr_w, scr_h), Image.Resampling.LANCZOS)
        shot_r = round_corners(shot, 42)

        px = (W - scr_w) // 2
        py = 310

        # Soft shadow
        sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sh)
        sd.rounded_rectangle([px - 14, py - 8, px + scr_w + 14, py + scr_h + 26], radius=56, fill=(0, 0, 0, 150))
        sh = sh.filter(ImageFilter.GaussianBlur(24))
        canvas = Image.alpha_composite(canvas, sh)

        # Sleek metallic obsidian phone frame
        draw = ImageDraw.Draw(canvas)
        draw.rounded_rectangle([px - 14, py - 14, px + scr_w + 14, py + scr_h + 14], radius=54, fill=(22, 20, 30), outline=(92, 82, 108), width=3)
        draw.rounded_rectangle([px - 10, py - 10, px + scr_w + 10, py + scr_h + 10], radius=50, outline=(242, 184, 87, 70), width=1)
        canvas.paste(shot_r, (px, py), shot_r)

        out = EDITED / out_name
        canvas.convert("RGB").save(out, "PNG", optimize=True)
        print(f"Saved {out.name} ({out.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    make_feature_graphic()
    make_edited_screenshots()
