#!/usr/bin/env python3
"""Render 6 warm, cohesive painterly editorial character portraits for LIFE.EXE
using PyCairo + subtle gouache paper texture. Replaces glitchy legacy avatars."""
import math
from pathlib import Path
import cairo
import numpy as np
from PIL import Image, ImageFilter

OUT_DIR = Path("/home/charan/Projects/life.exe/assets/illustrations/avatars")
OUT_DIR.mkdir(parents=True, exist_ok=True)

SIZE = 512

# 6 distinct, warm, memorable South-Asian / cosmopolitan characters matching relationships.json names
PROFILES = [
    {
        "file": "avatar_01.webp",  # Maya — warm wavy shoulder-length hair, mustard scarf, warm smile
        "bg_top": (0.16, 0.14, 0.24),
        "bg_bot": (0.31, 0.21, 0.23),
        "bokeh": (0.96, 0.74, 0.36),
        "skin": (0.85, 0.65, 0.50),
        "skin_sh": (0.69, 0.47, 0.35),
        "hair": (0.13, 0.10, 0.12),
        "hair_hi": (0.28, 0.21, 0.22),
        "shirt": (0.76, 0.44, 0.32),
        "accent": (0.94, 0.73, 0.36),
        "hair_style": "wavy_long",
        "glasses": False,
        "beard": False,
        "earrings": True,
    },
    {
        "file": "avatar_02.webp",  # Arjun — short tousled hair, stubble, olive jacket over cream tee
        "bg_top": (0.13, 0.16, 0.24),
        "bg_bot": (0.22, 0.25, 0.30),
        "bokeh": (0.94, 0.72, 0.38),
        "skin": (0.76, 0.55, 0.40),
        "skin_sh": (0.58, 0.39, 0.28),
        "hair": (0.11, 0.09, 0.11),
        "hair_hi": (0.24, 0.20, 0.23),
        "shirt": (0.24, 0.34, 0.32),
        "accent": (0.92, 0.86, 0.76),
        "hair_style": "short_tousled",
        "glasses": False,
        "beard": True,
        "earrings": False,
    },
    {
        "file": "avatar_03.webp",  # Ishaan / Noor — round gold glasses, neat side-swept hair, warm sweater
        "bg_top": (0.18, 0.14, 0.25),
        "bg_bot": (0.30, 0.20, 0.28),
        "bokeh": (0.95, 0.70, 0.42),
        "skin": (0.88, 0.70, 0.56),
        "skin_sh": (0.72, 0.52, 0.40),
        "hair": (0.17, 0.12, 0.11),
        "hair_hi": (0.34, 0.24, 0.20),
        "shirt": (0.30, 0.26, 0.44),
        "accent": (0.95, 0.76, 0.40),
        "hair_style": "bob_part",
        "glasses": True,
        "beard": False,
        "earrings": True,
    },
    {
        "file": "avatar_04.webp",  # Noor / Rhea — warm curly afro-textured crown, sage blouse, gold studs
        "bg_top": (0.14, 0.18, 0.22),
        "bg_bot": (0.25, 0.27, 0.24),
        "bokeh": (0.96, 0.78, 0.42),
        "skin": (0.64, 0.43, 0.31),
        "skin_sh": (0.48, 0.30, 0.21),
        "hair": (0.10, 0.08, 0.09),
        "hair_hi": (0.24, 0.19, 0.20),
        "shirt": (0.26, 0.46, 0.40),
        "accent": (0.96, 0.76, 0.36),
        "hair_style": "curly_halo",
        "glasses": False,
        "beard": False,
        "earrings": True,
    },
    {
        "file": "avatar_05.webp",  # Rhea — sleek high bun, warm rose-terracotta turtleneck, calm smile
        "bg_top": (0.20, 0.14, 0.22),
        "bg_bot": (0.35, 0.22, 0.22),
        "bokeh": (0.98, 0.74, 0.44),
        "skin": (0.80, 0.59, 0.45),
        "skin_sh": (0.63, 0.43, 0.31),
        "hair": (0.12, 0.09, 0.11),
        "hair_hi": (0.29, 0.22, 0.24),
        "shirt": (0.68, 0.32, 0.35),
        "accent": (0.95, 0.78, 0.45),
        "hair_style": "high_bun",
        "glasses": False,
        "beard": False,
        "earrings": True,
    },
    {
        "file": "avatar_06.webp",  # Kabir — wavy short hair, round glasses, warm camel jacket
        "bg_top": (0.14, 0.14, 0.24),
        "bg_bot": (0.28, 0.21, 0.20),
        "bokeh": (0.95, 0.72, 0.35),
        "skin": (0.83, 0.63, 0.49),
        "skin_sh": (0.66, 0.46, 0.34),
        "hair": (0.15, 0.11, 0.10),
        "hair_hi": (0.31, 0.23, 0.20),
        "shirt": (0.64, 0.47, 0.30),
        "accent": (0.20, 0.24, 0.34),
        "hair_style": "short_wavy",
        "glasses": True,
        "beard": True,
        "earrings": False,
    },
]


def draw_portrait(p: dict) -> Image.Image:
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, SIZE, SIZE)
    ctx = cairo.Context(surf)
    ctx.set_antialias(cairo.ANTIALIAS_BEST)

    # 1. Warm twilight atmospheric background gradient
    bg = cairo.LinearGradient(0, 0, 0, SIZE)
    bg.add_color_stop_rgb(0.0, *p["bg_top"])
    bg.add_color_stop_rgb(1.0, *p["bg_bot"])
    ctx.set_source(bg)
    ctx.rectangle(0, 0, SIZE, SIZE)
    ctx.fill()

    # Soft twilight city lights bokeh in background
    bokeh_pts = [(90, 120, 48, 0.14), (420, 105, 62, 0.16), (390, 290, 38, 0.12),
                 (115, 310, 42, 0.10), (260, 180, 155, 0.18)]
    for bx, by, br, ba in bokeh_pts:
        rg = cairo.RadialGradient(bx, by, 2, bx, by, br)
        rg.add_color_stop_rgba(0.0, *p["bokeh"], ba)
        rg.add_color_stop_rgba(1.0, *p["bokeh"], 0.0)
        ctx.set_source(rg)
        ctx.arc(bx, by, br, 0, math.tau)
        ctx.fill()

    cx, cy = 256.0, 232.0

    # 2. Back hair layer
    ctx.set_source_rgb(*p["hair"])
    hs = p["hair_style"]
    if hs == "wavy_long":
        ctx.move_to(cx - 102, cy - 20)
        ctx.curve_to(cx - 124, cy + 75, cx - 120, cy + 165, cx - 88, cy + 215)
        ctx.line_to(cx + 88, cy + 215)
        ctx.curve_to(cx + 120, cy + 165, cx + 124, cy + 75, cx + 102, cy - 20)
        ctx.curve_to(cx + 92, cy - 115, cx - 92, cy - 115, cx - 102, cy - 20)
        ctx.fill()
    elif hs == "bob_part":
        ctx.move_to(cx - 98, cy - 10)
        ctx.curve_to(cx - 115, cy + 60, cx - 106, cy + 128, cx - 72, cy + 145)
        ctx.line_to(cx + 72, cy + 145)
        ctx.curve_to(cx + 106, cy + 128, cx + 115, cy + 60, cx + 98, cy - 10)
        ctx.curve_to(cx + 88, cy - 112, cx - 88, cy - 112, cx - 98, cy - 10)
        ctx.fill()
    elif hs == "curly_halo":
        for ang in np.linspace(0, math.tau, 16, endpoint=False):
            rx = cx + math.cos(ang) * 96
            ry = cy - 18 + math.sin(ang) * 86
            ctx.arc(rx, ry, 42, 0, math.tau)
            ctx.fill()
        ctx.arc(cx, cy - 20, 96, 0, math.tau)
        ctx.fill()
    elif hs == "high_bun":
        ctx.arc(cx, cy - 122, 46, 0, math.tau)
        ctx.fill()
        ctx.arc(cx, cy - 22, 86, 0, math.tau)
        ctx.fill()

    # 3. Shoulders & clothing
    sh_grad = cairo.LinearGradient(cx - 160, 360, cx + 160, 512)
    sh_grad.add_color_stop_rgb(0.0, *p["shirt"])
    sh_grad.add_color_stop_rgb(1.0, p["shirt"][0] * 0.72, p["shirt"][1] * 0.72, p["shirt"][2] * 0.76)
    ctx.set_source(sh_grad)
    ctx.move_to(cx - 188, 520)
    ctx.curve_to(cx - 178, 405, cx - 120, 362, cx - 54, 352)
    ctx.line_to(cx + 54, 352)
    ctx.curve_to(cx + 120, 362, cx + 178, 405, cx + 188, 520)
    ctx.close_path()
    ctx.fill()

    # Subtle collar / scarf / lapel accent
    ctx.set_source_rgb(*p["accent"])
    if hs in ("wavy_long", "high_bun"):
        ctx.move_to(cx - 56, 352)
        ctx.curve_to(cx - 25, 396, cx + 25, 396, cx + 56, 352)
        ctx.curve_to(cx + 38, 372, cx - 38, 372, cx - 56, 352)
        ctx.fill()
    else:
        ctx.move_to(cx - 52, 352)
        ctx.line_to(cx, 412)
        ctx.line_to(cx + 52, 352)
        ctx.close_path()
        ctx.fill()

    # 4. Neck with warm chin shadow
    ctx.set_source_rgb(*p["skin"])
    ctx.rectangle(cx - 30, cy + 72, 60, 82)
    ctx.fill()
    ctx.set_source_rgba(*p["skin_sh"], 0.65)
    ctx.move_to(cx - 30, cy + 78)
    ctx.curve_to(cx - 10, cy + 114, cx + 10, cy + 114, cx + 30, cy + 78)
    ctx.line_to(cx + 30, cy + 72)
    ctx.line_to(cx - 30, cy + 72)
    ctx.close_path()
    ctx.fill()

    # 5. Ears + optional warm gold earrings
    for side in (-1, 1):
        ex = cx + side * 78
        ey = cy + 6
        ctx.set_source_rgb(*p["skin_sh"] if side < 0 else p["skin"])
        ctx.save()
        ctx.translate(ex, ey)
        ctx.scale(0.65, 1.0)
        ctx.arc(0, 0, 22, 0, math.tau)
        ctx.fill()
        ctx.restore()
        if p["earrings"]:
            ctx.set_source_rgb(0.96, 0.78, 0.36)
            ctx.arc(ex + side * 2, ey + 22, 5.5, 0, math.tau)
            ctx.fill()

    # 6. Face shape with warm golden-hour lighting gradient
    face_g = cairo.LinearGradient(cx - 85, cy - 60, cx + 90, cy + 60)
    face_g.add_color_stop_rgb(0.0, *p["skin_sh"])
    face_g.add_color_stop_rgb(0.38, *p["skin"])
    face_g.add_color_stop_rgb(1.0, min(1.0, p["skin"][0] + 0.08), min(1.0, p["skin"][1] + 0.06), min(1.0, p["skin"][2] + 0.03))
    ctx.set_source(face_g)
    ctx.move_to(cx, cy - 92)
    ctx.curve_to(cx + 68, cy - 92, cx + 82, cy - 28, cx + 76, cy + 28)
    ctx.curve_to(cx + 68, cy + 76, cx + 28, cy + 104, cx, cy + 106)
    ctx.curve_to(cx - 28, cy + 104, cx - 68, cy + 76, cx - 76, cy + 28)
    ctx.curve_to(cx - 82, cy - 28, cx - 68, cy - 92, cx, cy - 92)
    ctx.close_path()
    ctx.fill()

    # Soft warm cheek blush
    for side in (-1, 1):
        bg_c = cairo.RadialGradient(cx + side * 42, cy + 26, 2, cx + side * 42, cy + 26, 26)
        bg_c.add_color_stop_rgba(0.0, 0.90, 0.45, 0.42, 0.22)
        bg_c.add_color_stop_rgba(1.0, 0.90, 0.45, 0.42, 0.0)
        ctx.set_source(bg_c)
        ctx.arc(cx + side * 42, cy + 26, 26, 0, math.tau)
        ctx.fill()

    # Optional groomed beard/stubble
    if p["beard"]:
        ctx.set_source_rgba(*p["hair"], 0.42)
        ctx.move_to(cx - 72, cy + 24)
        ctx.curve_to(cx - 66, cy + 82, cx - 26, cy + 106, cx, cy + 108)
        ctx.curve_to(cx + 26, cy + 106, cx + 66, cy + 82, cx + 72, cy + 24)
        ctx.curve_to(cx + 56, cy + 54, cx + 32, cy + 62, cx, cy + 62)
        ctx.curve_to(cx - 32, cy + 62, cx - 56, cy + 54, cx - 72, cy + 24)
        ctx.close_path()
        ctx.fill()

    # 7. Expressive eyes, eyebrows, nose, warm smile
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    for side in (-1, 1):
        ex = cx + side * 31
        ey = cy - 4
        # Eyebrow
        ctx.set_source_rgb(*p["hair"])
        ctx.set_line_width(4.8)
        ctx.move_to(ex - 16, ey - 20)
        ctx.curve_to(ex - 4, ey - 26, ex + 8, ey - 25, ex + 16, ey - 19)
        ctx.stroke()
        # Eye white
        ctx.set_source_rgb(0.97, 0.95, 0.92)
        ctx.save()
        ctx.translate(ex, ey)
        ctx.scale(1.0, 0.68)
        ctx.arc(0, 0, 12.5, 0, math.tau)
        ctx.fill()
        ctx.restore()
        # Iris
        ctx.set_source_rgb(0.18, 0.12, 0.10)
        ctx.arc(ex + 1, ey, 6.8, 0, math.tau)
        ctx.fill()
        # Catchlight
        ctx.set_source_rgba(1.0, 0.96, 0.88, 0.92)
        ctx.arc(ex + 3.2, ey - 2.2, 2.3, 0, math.tau)
        ctx.fill()
        # Upper lash line
        ctx.set_source_rgb(0.12, 0.09, 0.11)
        ctx.set_line_width(3.4)
        ctx.move_to(ex - 13, ey + 1)
        ctx.curve_to(ex - 6, ey - 10, ex + 6, ey - 10, ex + 13, ey + 1)
        ctx.stroke()

    # Subtle painterly nose
    ctx.set_source_rgba(*p["skin_sh"], 0.85)
    ctx.set_line_width(3.0)
    ctx.move_to(cx + 2, cy - 2)
    ctx.curve_to(cx + 5, cy + 16, cx + 8, cy + 25, cx - 2, cy + 29)
    ctx.stroke()

    # Warm confident smile
    ctx.set_source_rgb(0.48, 0.24, 0.24)
    ctx.set_line_width(3.6)
    ctx.move_to(cx - 21, cy + 52)
    ctx.curve_to(cx - 8, cy + 63, cx + 8, cy + 63, cx + 21, cy + 52)
    ctx.stroke()
    ctx.set_source_rgba(0.66, 0.34, 0.34, 0.45)
    ctx.set_line_width(2.2)
    ctx.move_to(cx - 11, cy + 62)
    ctx.curve_to(cx - 3, cy + 66, cx + 3, cy + 66, cx + 11, cy + 62)
    ctx.stroke()

    # Optional warm gold-rim round glasses
    if p["glasses"]:
        ctx.set_source_rgba(0.95, 0.78, 0.42, 0.92)
        ctx.set_line_width(3.2)
        for side in (-1, 1):
            ctx.arc(cx + side * 31, cy - 3, 21, 0, math.tau)
            ctx.stroke()
        ctx.move_to(cx - 10, cy - 4)
        ctx.curve_to(cx - 4, cy - 8, cx + 4, cy - 8, cx + 10, cy - 4)
        ctx.stroke()

    # 8. Front hair layer
    ctx.set_source_rgb(*p["hair"])
    if hs == "wavy_long":
        ctx.move_to(cx - 90, cy - 16)
        ctx.curve_to(cx - 92, cy - 122, cx + 92, cy - 124, cx + 92, cy - 16)
        ctx.curve_to(cx + 62, cy - 58, cx + 16, cy - 68, cx - 22, cy - 56)
        ctx.curve_to(cx - 56, cy - 46, cx - 76, cy - 18, cx - 90, cy - 16)
        ctx.fill()
    elif hs == "bob_part":
        ctx.move_to(cx - 90, cy - 10)
        ctx.curve_to(cx - 92, cy - 122, cx + 92, cy - 122, cx + 90, cy - 10)
        ctx.curve_to(cx + 68, cy - 54, cx + 32, cy - 64, cx + 12, cy - 64)
        ctx.curve_to(cx - 24, cy - 52, cx - 64, cy - 32, cx - 90, cy - 10)
        ctx.fill()
    elif hs in ("short_tousled", "short_wavy"):
        ctx.move_to(cx - 86, cy - 14)
        ctx.curve_to(cx - 94, cy - 104, cx - 34, cy - 130, cx + 12, cy - 124)
        ctx.curve_to(cx + 68, cy - 122, cx + 94, cy - 82, cx + 86, cy - 14)
        ctx.curve_to(cx + 66, cy - 52, cx + 28, cy - 66, cx - 8, cy - 62)
        ctx.curve_to(cx - 44, cy - 58, cx - 68, cy - 44, cx - 86, cy - 14)
        ctx.fill()
    elif hs == "high_bun":
        ctx.move_to(cx - 86, cy - 14)
        ctx.curve_to(cx - 88, cy - 122, cx + 88, cy - 122, cx + 86, cy - 14)
        ctx.curve_to(cx + 58, cy - 64, cx - 58, cy - 64, cx - 86, cy - 14)
        ctx.fill()
    elif hs == "curly_halo":
        for bx in np.linspace(cx - 62, cx + 62, 6):
            ctx.arc(bx, cy - 74 + abs(bx - cx) * 0.22, 24, 0, math.tau)
            ctx.fill()

    # Subtle warm highlight stroke on hair (right golden-hour side)
    ctx.set_source_rgba(*p["hair_hi"], 0.55)
    ctx.set_line_width(6.0)
    ctx.move_to(cx + 12, cy - 86)
    ctx.curve_to(cx + 46, cy - 80, cx + 68, cy - 56, cx + 74, cy - 30)
    ctx.stroke()

    # Convert Cairo BGRA -> PIL RGB + add subtle warm gouache grain
    buf = np.frombuffer(surf.get_data(), dtype=np.uint8).reshape((SIZE, SIZE, 4))
    rgb = buf[..., [2, 1, 0]].astype(np.float32) / 255.0
    rng = np.random.default_rng(abs(hash(p["file"])) % (2**32))
    rgb = np.clip(rgb + rng.normal(0.0, 0.012, size=(SIZE, SIZE, 1)), 0.0, 1.0)
    return Image.fromarray((rgb * 255.0).astype(np.uint8))


def main():
    sheet = Image.new("RGB", (3 * 256, 2 * 256), (18, 16, 26))
    for i, prof in enumerate(PROFILES):
        img = draw_portrait(prof)
        dst = OUT_DIR / prof["file"]
        img.save(dst, "WEBP", quality=92, method=6)
        thumb = img.resize((256, 256), Image.Resampling.LANCZOS)
        sheet.paste(thumb, ((i % 3) * 256, (i // 3) * 256))
        print(f"Saved {dst.name} ({dst.stat().st_size // 1024} KB)")
    sheet.save("/tmp/portraits_preview.png")
    print("Saved /tmp/portraits_preview.png")


if __name__ == "__main__":
    main()
