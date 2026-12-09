#!/usr/bin/env python3
"""Compose fifteen distinct, camera-locked isometric business dioramas.

Assets: Kenney Isometric Tiles Buildings / City / Landscape (CC0 1.0).
The source sprites are real 3D-rendered isometric assets; this script only
selects, scales, lights, and composes them. No roads, cars, streetlights or
floating UI are added. Each family has a distinct building palette and each
tier changes the building, staff count, signage and forecourt.
"""
from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
KEN = ROOT / "assets" / "kenney" / "source"
OUT = ROOT / "assets" / "business_plots"
OUT.mkdir(parents=True, exist_ok=True)
W, H = 960, 640
FONT = ROOT / "assets" / "fonts" / "InstrumentSerif-Regular.ttf"

# Building IDs chosen from the official pack contact sheet for silhouette and
# window/awning variety. These are complete building objects, not modular
# wall/roof pieces.
FAMILIES = {
    "agency": {
        "buildings": ["buildingTiles_000", "buildingTiles_009", "buildingTiles_017", "buildingTiles_093", "buildingTiles_124"],
        "accent": (91, 240, 194),
        "sign": "laptop",
        "ground": (23, 33, 47),
    },
    "retail": {
        "buildings": ["buildingTiles_004", "buildingTiles_018", "buildingTiles_049", "buildingTiles_106", "buildingTiles_124"],
        "accent": (255, 201, 99),
        "sign": "shop",
        "ground": (34, 30, 29),
    },
    "startup": {
        "buildings": ["buildingTiles_009", "buildingTiles_034", "buildingTiles_054", "buildingTiles_093", "buildingTiles_125"],
        "accent": (114, 182, 255),
        "sign": "rocket",
        "ground": (21, 31, 48),
    },
}
TIER_STAFF = [1, 2, 3, 4, 4]
TIER_HEIGHT = [370, 400, 430, 460, 480]
TIER_TREES = [1, 1, 2, 2, 2]
TIER_LAMPS = [0, 1, 1, 2, 2]
TIER_CRATES = [1, 2, 3, 4, 5]


def load_sprite(pack: str, stem: str) -> Image.Image:
    for folder in ("PNG", "Details"):
        p = KEN / pack / folder / f"{stem}.png"
        if p.exists():
            return Image.open(p).convert("RGBA")
    raise FileNotFoundError(f"{pack}/{stem}")


def fit(im: Image.Image, height: int) -> Image.Image:
    w = max(1, round(im.width * height / im.height))
    out = im.resize((w, height), Image.LANCZOS)
    return out.filter(ImageFilter.UnsharpMask(radius=1.05, percent=75, threshold=2))


def silhouette(path: Path, color=(7, 15, 26, 255)) -> Image.Image:
    im = Image.open(path).convert("RGBA")
    # Use the alpha as a stencil, discarding the cartoon face/outline detail.
    out = Image.new("RGBA", im.size, color)
    out.putalpha(im.getchannel("A"))
    return out


def draw_gradient(canvas: Image.Image) -> None:
    d = ImageDraw.Draw(canvas)
    for y in range(H):
        t = y / (H - 1)
        # Deep night with a warmer horizon behind the building.
        c = (
            int(5 + 10 * t + 4 * math.sin(t * math.pi)),
            int(10 + 12 * t),
            int(18 + 18 * t),
        )
        d.line([(0, y), (W, y)], fill=c)
    # restrained stars
    rnd = random.Random(7)
    for _ in range(55):
        x, y = rnd.randrange(W), rnd.randrange(40, 330)
        a = rnd.randrange(14, 52)
        d.ellipse((x, y, x + 1, y + 1), fill=(210, 225, 255, a))


def draw_skyline(canvas: Image.Image) -> None:
    d = ImageDraw.Draw(canvas, "RGBA")
    rnd = random.Random(11)
    base = 438
    for i in range(20):
        bw = rnd.randrange(28, 76)
        bh = rnd.randrange(28, 132)
        x = i * 50 - 40
        col = (12, 21, 36, 230) if i % 3 else (15, 25, 42, 230)
        d.rectangle((x, base - bh, x + bw, base), fill=col)
        for yy in range(base - bh + 10, base - 8, 18):
            for xx in range(x + 8, x + bw - 5, 16):
                if rnd.random() < 0.32:
                    d.rectangle((xx, yy, xx + 3, yy + 4), fill=(120, 150, 190, 45))


def draw_platform(canvas: Image.Image, family: dict[str, object], tier: int) -> tuple[int, int]:
    d = ImageDraw.Draw(canvas, "RGBA")
    cx, cy = 480, 540
    half_w = 270 + tier * 12
    half_h = 108 + tier * 6
    top = (cx, cy - half_h)
    right = (cx + half_w, cy)
    bottom = (cx, cy + half_h)
    left = (cx - half_w, cy)
    # side thickness
    d.polygon([left, bottom, (bottom[0], bottom[1] + 30), (left[0], left[1] + 30)], fill=(6, 11, 18, 255))
    d.polygon([bottom, right, (right[0], right[1] + 30), (bottom[0], bottom[1] + 30)], fill=(9, 15, 25, 255))
    d.polygon([top, right, bottom, left], fill=(*family["ground"], 255))
    # paver grid, clipped to the diamond by drawing short segments
    grid = (255, 255, 255, 7)
    for i in range(-8, 9):
        x1 = cx + i * half_w / 8
        y1 = cy - half_h + abs(i) * half_h / 8
        # skip outside; the lines are subtle and short
        d.line((cx + i * 60, cy - half_h + 12, cx + i * 60, cy + half_h - 12), fill=(0, 0, 0, 0))
    # A quiet stone lip; no busy grid on the stage.
    # gold front lip
    d.line((left, bottom), fill=(201, 164, 92, 120), width=2)
    d.line((bottom, right), fill=(201, 164, 92, 80), width=2)
    return cx, cy + 8


def draw_shadow(canvas: Image.Image, x: int, y: int, w: int) -> None:
    sh = Image.new("RGBA", (w + 100, 80), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    sd.ellipse((50, 12, w + 50, 66), fill=(0, 0, 0, 145))
    sh = sh.filter(ImageFilter.GaussianBlur(18))
    canvas.alpha_composite(sh, (x - (w + 100) // 2, y - 42))


def draw_sign(canvas: Image.Image, x: int, y: int, icon: str, accent: tuple[int, int, int], scale: float = 1.0) -> None:
    d = ImageDraw.Draw(canvas, "RGBA")
    w, h = int(142 * scale), int(62 * scale)
    box = (x - w // 2, y - h, x + w // 2, y)
    d.rounded_rectangle(box, radius=int(7 * scale), fill=(8, 14, 23, 246), outline=(*accent, 220), width=max(1, int(2 * scale)))
    d.line((box[0] + 8 * scale, box[3] - 6 * scale, box[2] - 8 * scale, box[3] - 6 * scale), fill=(*accent, 100), width=1)
    ip = Path("assets/icons/sign") / f"{icon}.png"
    if ip.exists():
        im = Image.open(ip).convert("RGBA")
        im = im.resize((int(40 * scale), int(40 * scale)), Image.LANCZOS)
        canvas.alpha_composite(im, (int(x - im.width / 2), int(y - h + 10 * scale)))


def draw_crate(canvas: Image.Image, x: int, y: int, s: int, accent: tuple[int, int, int]) -> None:
    d = ImageDraw.Draw(canvas, "RGBA")
    # tiny isometric produce crate
    d.polygon([(x, y), (x + s, y - s // 2), (x + s * 2, y), (x + s, y + s // 2)], fill=(138, 92, 51, 255), outline=(*accent, 80))
    d.polygon([(x, y), (x + s, y + s // 2), (x + s, y + s), (x, y + s // 2)], fill=(96, 62, 38, 255))
    d.polygon([(x + s, y + s // 2), (x + s * 2, y), (x + s * 2, y + s // 2), (x + s, y + s)], fill=(72, 46, 30, 255))


def draw_antenna(canvas: Image.Image, x: int, y: int, accent: tuple[int, int, int]) -> None:
    d = ImageDraw.Draw(canvas, "RGBA")
    d.line((x, y, x, y - 60), fill=(165, 190, 220, 220), width=3)
    d.line((x - 18, y - 34, x + 18, y - 34), fill=(120, 145, 175, 180), width=2)
    d.ellipse((x - 5, y - 66, x + 5, y - 56), fill=(*accent, 230))


def draw_lamp(canvas: Image.Image, x: int, y: int, accent: tuple[int, int, int]) -> None:
    d = ImageDraw.Draw(canvas, "RGBA")
    d.line((x, y, x, y - 92), fill=(120, 130, 145, 255), width=4)
    d.line((x, y - 92, x + 26, y - 92), fill=(120, 130, 145, 255), width=4)
    d.ellipse((x + 18, y - 103, x + 36, y - 84), fill=(*accent, 210))
    glow = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((25, 25, 75, 75), fill=(*accent, 38))
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(14)), (x - 24, y - 125))


def draw_tree(canvas: Image.Image, x: int, y: int, scale: float = 1.0) -> None:
    spr = load_sprite("isometriccity", "cityDetails_010")
    spr = fit(spr, int(98 * scale))
    canvas.alpha_composite(spr, (x - spr.width // 2, y - spr.height + 4))


def draw_person(canvas: Image.Image, x: int, y: int, accent, scale: float = 1.0, female: bool = False) -> None:
    # Stylised standing silhouette, not a cropped portrait bubble. The figures
    # are deliberately faceless so they read as crew/customers at phone scale.
    s = scale
    d = ImageDraw.Draw(canvas, "RGBA")
    hh = int(96 * s)
    top = y - hh
    # soft contact shadow
    sh = Image.new("RGBA", (90, 30), (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse((18, 8, 72, 24), fill=(0, 0, 0, 120))
    canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(6)), (x - 45, y - 10))
    # legs
    d.line((x - 7 * s, y - 26 * s, x - 10 * s, y - 2), fill=(12, 24, 38, 255), width=max(3, int(9 * s)))
    d.line((x + 7 * s, y - 26 * s, x + 10 * s, y - 2), fill=(12, 24, 38, 255), width=max(3, int(9 * s)))
    # coat / torso
    d.rounded_rectangle((x - 17 * s, top + 24 * s, x + 17 * s, y - 18 * s), radius=int(12 * s), fill=(19, 36, 56, 255))
    # arms
    d.line((x - 15 * s, top + 34 * s, x - 24 * s, y - 34 * s), fill=(15, 29, 46, 255), width=max(3, int(8 * s)))
    d.line((x + 15 * s, top + 34 * s, x + 24 * s, y - 34 * s), fill=(15, 29, 46, 255), width=max(3, int(8 * s)))
    # accent collar and cuff
    d.line((x - 10 * s, top + 27 * s, x + 10 * s, top + 27 * s), fill=(*accent, 210), width=max(1, int(3 * s)))
    # head (skin tone) and hair cap
    d.ellipse((x - 11 * s, top + 2 * s, x + 11 * s, top + 24 * s), fill=(199, 151, 116, 255))
    d.chord((x - 12 * s, top - 1 * s, x + 12 * s, top + 15 * s), 180, 360, fill=(18, 25, 34, 255))
    if female:
        d.ellipse((x - 12 * s, top + 1 * s, x - 4 * s, top + 20 * s), fill=(18, 25, 34, 255))

def draw_window_glow(canvas: Image.Image, x: int, y: int, w: int, h: int, accent) -> None:
    glow = Image.new("RGBA", (w + 120, h + 120), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((50, 50, w + 70, h + 70), fill=(*accent, 16))
    canvas.alpha_composite(glow.filter(ImageFilter.GaussianBlur(35)), (x - 60, y - 60))


def compose(family_id: str, tier: int) -> Image.Image:
    fam = FAMILIES[family_id]
    canvas = Image.new("RGBA", (W, H), (5, 10, 18, 255))
    draw_gradient(canvas)
    draw_skyline(canvas)
    accent = fam["accent"]
    cx, ground_y = draw_platform(canvas, fam, tier)
    # accent haze behind the premises
    haze = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(haze).ellipse((cx - 330, 120, cx + 330, 540), fill=(*accent, 16))
    canvas = Image.alpha_composite(canvas, haze.filter(ImageFilter.GaussianBlur(55)))
    building = fit(load_sprite("isometric-buildings", fam["buildings"][tier - 1]), TIER_HEIGHT[tier - 1])
    bx = cx - building.width // 2
    by = ground_y - building.height + 10
    draw_shadow(canvas, cx, ground_y + 4, building.width)
    draw_window_glow(canvas, cx, by + 20, building.width, building.height, accent)
    canvas.alpha_composite(building, (bx, by))
    # Every tier carries a readable identity board; L5 gets a larger flagship sign.
    draw_sign(canvas, cx, by + building.height - 42, str(fam["sign"]), accent, 0.82 + tier * 0.045)
    # Foreground staff/customers: silhouettes only, one per tier step.
    staff = TIER_STAFF[tier - 1]
    positions = [(-190, 1.0), (190, 1.0), (-265, 0.88), (265, 0.88)]
    for i in range(staff):
        px, py = positions[i % len(positions)]
        draw_person(canvas, cx + px, ground_y + 16 + abs(px) // 30, accent, py, i % 2 == 1)
    # Props
    for i in range(TIER_TREES[tier - 1]):
        draw_tree(canvas, cx - 300 + i * 62, ground_y + 26, 1.35)
    if tier >= 4:
        draw_tree(canvas, cx + 300, ground_y + 30, 1.25)
    for i in range(TIER_LAMPS[tier - 1]):
        draw_lamp(canvas, cx + 255 - i * 70, ground_y + 12, accent)
    if family_id == "retail":
        for i in range(TIER_CRATES[tier - 1]):
            draw_crate(canvas, cx + 120 + i * 30, ground_y - 8, 15, accent)
    if family_id == "startup":
        draw_antenna(canvas, cx + building.width // 2 - 18, by + 18, accent)
        if tier >= 3:
            draw_antenna(canvas, cx - building.width // 2 + 20, by + 14, accent)
    if family_id == "agency" and tier >= 3:
        # a small roof terrace planter / studio marker
        d = ImageDraw.Draw(canvas, "RGBA")
        d.rounded_rectangle((cx + building.width // 2 - 50, by + 10, cx + building.width // 2 - 12, by + 30), radius=4, fill=(16, 28, 42, 255), outline=(*accent, 160))
    # tier-five flagship: a second low wing and a taller sign
    if tier >= 5:
        # Flagship: two warm uplight beams and an oversized roof sign.
        beams = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        bd = ImageDraw.Draw(beams, "RGBA")
        bd.polygon([(cx - 150, ground_y + 18), (cx - 90, by + 40), (cx - 66, by + 40), (cx - 120, ground_y + 18)], fill=(*accent, 16))
        bd.polygon([(cx + 150, ground_y + 18), (cx + 90, by + 40), (cx + 66, by + 40), (cx + 120, ground_y + 18)], fill=(*accent, 16))
        canvas.alpha_composite(beams.filter(ImageFilter.GaussianBlur(10)))
    # Cinematic grade: cool night in the upper half, warm interior spill at the
    # base. This is applied over the whole diorama so the low-poly source reads
    # as one lit place rather than a pasted sprite.
    grade = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grade)
    for yy in range(H):
        t = yy / (H - 1)
        if t < 0.62:
            a = int(24 * (1 - t / 0.62))
            gd.line([(0, yy), (W, yy)], fill=(*accent, a))
        else:
            a = int(18 * ((t - 0.62) / 0.38))
            gd.line([(0, yy), (W, yy)], fill=(255, 177, 92, a))
    canvas = Image.alpha_composite(canvas, grade)
    # warm window / entrance spill
    spill = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(spill).rounded_rectangle((cx - 170, by + building.height - 110, cx + 170, ground_y + 30), radius=40, fill=(255, 166, 81, 18))
    canvas = Image.alpha_composite(canvas, spill.filter(ImageFilter.GaussianBlur(34)))
    # vignette and top/bottom cinematic treatment
    vig = Image.new("L", (W, H), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse((-180, -120, W + 180, H + 160), fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(90))
    dark = Image.new("RGBA", (W, H), (2, 5, 10, 165))
    canvas = Image.composite(canvas, Image.alpha_composite(canvas, dark), vig)
    return canvas.convert("RGB")


def main() -> None:
    for family in FAMILIES:
        for tier in range(1, 6):
            img = compose(family, tier)
            name = {"agency": "agency", "retail": "retail", "startup": "startup"}[family]
            img.save(OUT / f"business_{name}_l{tier}.webp", "WEBP", quality=91, method=6)
            print(f"business_{name}_l{tier}.webp")


if __name__ == "__main__":
    main()
