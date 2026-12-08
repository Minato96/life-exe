#!/usr/bin/env python3
"""Compose asset-led isometric business plots from Kenney CC0 packs.

Acquired assets:
  Kenney Isometric Buildings (CC0)
  Kenney Isometric City (CC0)
  Kenney Isometric Vehicles (CC0)
  Kenney Toon Characters 1 (CC0)

The island platform, grading, glow and atmosphere are original support art.
Outputs are transparent WebP dioramas used as full-bleed business tiles.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

ROOT = Path(__file__).resolve().parent.parent
KEN = ROOT / "assets" / "kenney"
OUT = ROOT / "assets" / "business_plots"
OUT.mkdir(parents=True, exist_ok=True)
S = 2
W, H = 960, 640

PALETTES = {
    "agency": {"halo": (65, 225, 190), "accent": (91, 240, 194), "top": (56, 69, 80), "road": (61, 69, 78)},
    "retail": {"halo": (255, 183, 96), "accent": (255, 201, 99), "top": (72, 62, 56), "road": (70, 64, 60)},
    "startup": {"halo": (98, 154, 255), "accent": (114, 182, 255), "top": (50, 61, 86), "road": (57, 65, 83)},
}


def load(path):
    return Image.open(path).convert("RGBA")


def resize(im, factor):
    return im.resize((int(im.width * factor), int(im.height * factor)), Image.LANCZOS)


def diamond(cx, cy, rx, ry):
    return [(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)]


def paste_center(base, sprite, cx, bottom_y, width):
    ratio = width / sprite.width
    s = sprite.resize((int(width), max(1, int(sprite.height * ratio))), Image.LANCZOS)
    base.alpha_composite(s, (int(cx - s.width / 2), int(bottom_y - s.height)))
    return s


def compose(name, business, tier, buildings, ground, car, props=0):
    pal = PALETTES[business]
    big = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))

    # Atmospheric halo behind the diorama.
    halo = Image.new("RGBA", big.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hd.ellipse((100 * S, 60 * S, 860 * S, 600 * S), fill=(*pal["halo"], 42))
    halo = halo.filter(ImageFilter.GaussianBlur(80 * S))
    big.alpha_composite(halo)

    # Real Kenney city tile forms the island.
    g = load(ground)
    g = g.resize((int(g.width * 4.9), int(g.height * 4.9)), Image.LANCZOS)
    gx = int(480 * S - g.width / 2)
    gy = int(168 * S)
    big.alpha_composite(g, (gx, gy))

    # Soft contact shadow.
    shadow = Image.new("RGBA", big.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse((190 * S, 520 * S, 770 * S, 630 * S), fill=(0, 0, 0, 150))
    shadow = shadow.filter(ImageFilter.GaussianBlur(26 * S))
    big.alpha_composite(shadow)

    # Acquired building sprite, cropped to its real content and centred.
    b = load(buildings)
    b = b.crop(b.getbbox())
    width = {1: 430, 3: 480, 5: 530}[tier]
    b = b.resize((width * S, int(b.height * (width / b.width)) * S), Image.LANCZOS)
    bx = int(480 * S - b.width / 2)
    by = int(540 * S - b.height)
    # Warm interior light bloom.
    glow = Image.new("RGBA", big.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((270 * S, 250 * S, 700 * S, 540 * S), fill=(255, 190, 115, 38))
    glow = glow.filter(ImageFilter.GaussianBlur(42 * S))
    big.alpha_composite(glow)
    big.alpha_composite(b, (bx, by))

    # A second Kenney city tile as a pocket park / planter.
    prop = load(ground)
    prop = prop.resize((int(prop.width * 1.55), int(prop.height * 1.55)), Image.LANCZOS)
    big.alpha_composite(prop, (655 * S, 300 * S))

    # Acquired isometric vehicle. Scale matches the building's world scale.
    car_img = load(car)
    car_scale = 6.0 * S
    car_img = car_img.resize((int(car_img.width * car_scale), int(car_img.height * car_scale)), Image.LANCZOS)
    big.alpha_composite(car_img, (575 * S, 470 * S))
    if tier >= 3:
        car2 = load(car)
        car2 = car2.resize((int(car2.width * 4.8 * S), int(car2.height * 4.8 * S)), Image.LANCZOS)
        big.alpha_composite(car2, (190 * S, 500 * S))

    # Original growth props: lit planters and bollards.
    d = ImageDraw.Draw(big)
    for i in range(props):
        x = 290 + i * 58
        yy = 430 - i * 4
        d.ellipse((x * S, yy * S, (x + 24) * S, (yy + 9) * S), fill=(21, 34, 28, 190))
        d.ellipse(((x + 2) * S, (yy - 22) * S, (x + 22) * S, (yy + 8) * S), fill=(78, 126, 93, 245))
        d.rectangle(((x + 10) * S, (yy - 2) * S, (x + 13) * S, (yy + 10) * S), fill=(49, 40, 32, 255))
    # Gold inlay line around the forecourt.
    d.line([(300 * S, 600 * S), (480 * S, 648 * S), (690 * S, 585 * S)], fill=(*pal["accent"], 115), width=2 * S)
    for i in range(5):
        x = 200 + i * 140
        yy = 565 - i * 25
        d.ellipse(((x - 3) * S, (yy - 3) * S, (x + 3) * S, (yy + 3) * S), fill=(*pal["accent"], 210))

    # Fine atmospheric dust.
    import random
    rng = random.Random(sum(ord(c) for c in name))
    for _ in range(44):
        x = rng.uniform(80, 880)
        y = rng.uniform(70, 560)
        r = rng.uniform(0.6, 2.2)
        a = rng.randint(25, 105)
        d.ellipse(((x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S), fill=(*pal["accent"], a))

    out = big.resize((W, H), Image.LANCZOS)
    out = ImageEnhance.Brightness(out).enhance(1.04)
    out = ImageEnhance.Color(out).enhance(1.06)
    out.save(OUT / f"{name}.webp", "WEBP", quality=90, method=6)
    print(OUT / f"{name}.webp")


def main():
    grounds = {"agency": KEN / "isometric_city" / "ground_069.png",
               "retail": KEN / "isometric_city" / "ground_005.png",
               "startup": KEN / "isometric_city" / "ground_054.png"}
    cars = {"agency": KEN / "isometric_vehicles" / "car_silver.png",
            "retail": KEN / "isometric_vehicles" / "car_blue.png",
            "startup": KEN / "isometric_vehicles" / "car_blue.png"}
    tiers = {
        "agency": [("building_001.png", 1, 1), ("building_017.png", 3, 2), ("building_116.png", 5, 3)],
        "retail": [("building_004.png", 1, 1), ("building_108.png", 3, 2), ("building_115.png", 5, 3)],
        "startup": [("building_009.png", 1, 1), ("building_034.png", 3, 2), ("building_049.png", 5, 3)],
    }
    for business, defs in tiers.items():
        for building, tier, props in defs:
            compose(f"business_{business}_l{tier}", business, tier, KEN / "isometric_buildings" / building, grounds[business], cars[business], props)


if __name__ == "__main__":
    main()
