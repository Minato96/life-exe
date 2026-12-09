#!/usr/bin/env python3
"""Compose rich, recognizable isometric business scenes from Kenney CC0 art.

Each business gets five visual tiers. The building sprite grows at L1/L3/L5;
L2 and L4 add real facilities, staff, signage, vehicles and street life. The
scene background, platform, road, signage, desks, lighting and grading are
original compositions built around the acquired assets.
"""
from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
KEN = ROOT / "assets" / "kenney"
OUT = ROOT / "assets" / "business_plots"
OUT.mkdir(parents=True, exist_ok=True)
S = 2
W, H = 960, 640

PALETTES = {
    "agency": {
        "accent": (91, 240, 194), "deep": (8, 45, 48), "warm": (255, 198, 120),
        "building": "agency", "sky_bottom": (62, 45, 56), "sign": (20, 54, 54),
        "road": (31, 38, 43), "ground": (74, 84, 80),
    },
    "retail": {
        "accent": (255, 201, 99), "deep": (57, 33, 25), "warm": (255, 156, 102),
        "building": "retail", "sky_bottom": (82, 48, 43), "sign": (62, 36, 30),
        "road": (42, 37, 36), "ground": (92, 80, 67),
    },
    "startup": {
        "accent": (114, 182, 255), "deep": (18, 36, 64), "warm": (176, 214, 255),
        "building": "startup", "sky_bottom": (50, 50, 76), "sign": (19, 38, 62),
        "road": (33, 39, 53), "ground": (73, 81, 101),
    },
}

BUILDINGS = {
    "agency": ["building_001.png", "building_001.png", "building_017.png", "building_017.png", "building_116.png"],
    "retail": ["building_004.png", "building_004.png", "building_108.png", "building_108.png", "building_115.png"],
    "startup": ["building_009.png", "building_009.png", "building_034.png", "building_034.png", "building_034.png"],
}
WIDTHS = [340, 340, 340, 340, 340]
GROUNDS = {
    "agency": "ground_069.png", "retail": "ground_005.png", "startup": "ground_054.png",
}
CARS = {"agency": "car_silver.png", "retail": "car_blue.png", "startup": "car_blue.png"}


def load(path: Path) -> Image.Image:
    return Image.open(path).convert("RGBA")


def sc(v: float) -> int:
    return int(v * S)


def poly(draw: ImageDraw.ImageDraw, points, fill=None, outline=None, width=1):
    draw.polygon([(sc(x), sc(y)) for x, y in points], fill=fill)
    if outline:
        draw.line([(sc(x), sc(y)) for x, y in points] + [(sc(points[0][0]), sc(points[0][1]))], fill=outline, width=sc(width))


def bar(draw, box, fill, outline=None, width=1):
    draw.rectangle((sc(box[0]), sc(box[1]), sc(box[2]), sc(box[3])), fill=fill, outline=outline, width=sc(width))


def ellipse(draw, box, fill):
    draw.ellipse((sc(box[0]), sc(box[1]), sc(box[2]), sc(box[3])), fill=fill)


def gradient_sky(pal):
    top = (7, 13, 25)
    bottom = pal["sky_bottom"]
    im = Image.new("RGBA", (W * S, H * S))
    d = ImageDraw.Draw(im)
    for y in range(H * S):
        t = min(1.0, y / (H * S * 0.64))
        # ease toward dusk
        t = t * t * (3 - 2 * t)
        c = tuple(int(top[i] * (1 - t) + bottom[i] * t) for i in range(3)) + (255,)
        d.line([(0, y), (W * S, y)], fill=c)
    # Warm horizon band.
    haze = Image.new("RGBA", im.size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(haze)
    hd.ellipse((-200 * S, 300 * S, 1160 * S, 680 * S), fill=(*pal["warm"], 34))
    haze = haze.filter(ImageFilter.GaussianBlur(70 * S))
    im.alpha_composite(haze)
    return im


def skyline(im, pal, rng):
    d = ImageDraw.Draw(im)
    base = 350
    # Distant silhouettes with lit windows.
    for layer, (alpha, ybase, height_scale) in enumerate([(70, 348, 0.55), (120, 356, 0.8)]):
        x = -20
        while x < W + 30:
            bw = rng.randint(34, 84)
            bh = int(rng.randint(50, 160) * height_scale)
            top = ybase - bh
            color = (9, 19, 31, alpha)
            bar(d, (x, top, x + bw, ybase), color)
            # windows
            for wy in range(top + 12, ybase - 10, 18):
                for wx in range(x + 8, x + bw - 8, 16):
                    if rng.random() < 0.5:
                        bar(d, (wx, wy, wx + 4, wy + 6), (255, 198, 120, alpha + 40))
            x += bw + rng.randint(4, 14)
    # Two real Kenney buildings in the deep background, heavily graded back.
    for x, name, width in [(40, "building_101.png", 132), (785, "building_018.png", 140)]:
        b = load(KEN / "isometric_buildings" / name).crop()
        b = b.resize((sc(width), int(b.height * (width / b.width) * S)), Image.LANCZOS)
        b = ImageEnhance.Brightness(b).enhance(0.34)
        b.putalpha(b.getchannel("A").point(lambda a: int(a * 0.65)))
        im.alpha_composite(b, (sc(x), sc(350) - b.height + sc(28)))


def platform(im, pal, business):
    d = ImageDraw.Draw(im)
    # Sidewalk / block.
    top_y = 398
    rx, ry = 424, 154
    points = [(480, top_y - ry), (480 + rx, top_y), (480, top_y + ry), (480 - rx, top_y)]
    # side faces
    poly(d, [(480 - rx, top_y), (480, top_y + ry), (480, top_y + ry + 36), (480 - rx, top_y + 36)], fill=(25, 29, 32, 255))
    poly(d, [(480 + rx, top_y), (480, top_y + ry), (480, top_y + ry + 36), (480 + rx, top_y + 36)], fill=(19, 23, 27, 255))
    poly(d, points, fill=(*pal["ground"], 255))
    d.line([(sc(480 - rx + 4), sc(top_y)), (sc(480), sc(top_y - ry + 5)), (sc(480 + rx - 4), sc(top_y))], fill=(228, 218, 192, 95), width=sc(2))
    d.line([(sc(480 - rx + 4), sc(top_y + 2)), (sc(480), sc(top_y + ry - 3)), (sc(480 + rx - 4), sc(top_y + 2))], fill=(10, 14, 18, 130), width=sc(2))
    paving(im, pal, top_y, rx, ry)
    d = ImageDraw.Draw(im)
    # curb
    d.line([(sc(480 - rx), sc(top_y)), (sc(480), sc(top_y + ry)), (sc(480 + rx), sc(top_y))], fill=(*pal["accent"], 90), width=sc(1.4))
    # plaza around the building
    plaza = [(480, top_y - 98), (480 + 260, top_y + 4), (480, top_y + 106), (480 - 260, top_y + 4)]
    poly(d, plaza, fill=(*[min(255, c + 14) for c in pal["ground"]], 255))
    # radial service lines
    for angle in [-60, -30, 0, 30, 60]:
        dx = math.cos(math.radians(angle)) * 235
        dy = math.sin(math.radians(angle)) * 82
        d.line([(sc(480), sc(top_y + 8)), (sc(480 + dx), sc(top_y + 8 + dy))], fill=(*pal["accent"], 22), width=sc(1))
    # Front terrace and sidewalk. The road is deliberately below the desks.
    walk = [(70, 520), (890, 520), (920, 580), (40, 580)]
    poly(d, walk, fill=(108, 101, 88, 255))
    d.line([(sc(70), sc(520)), (sc(890), sc(520))], fill=(222, 207, 176, 195), width=sc(2))
    for x in range(90, 880, 54):
        d.line([(sc(x), sc(522)), (sc(x - 10), sc(578))], fill=(35, 35, 33, 55), width=sc(1))
    # road along the front
    road = [(40, 580), (920, 580), (960, 640), (0, 640)]
    poly(d, road, fill=(*pal["road"], 255))
    d.line([(sc(40), sc(580)), (sc(920), sc(580))], fill=(194, 183, 156, 190), width=sc(3))
    for x in range(100, 900, 120):
        bar(d, (x, 610, x + 46, 617), (226, 218, 194, 155))
    d.line([(sc(0), sc(630)), (sc(960), sc(630))], fill=(*pal["accent"], 45), width=sc(1))
    for i in range(6):
        x = 792 + i * 15
        d.polygon([(sc(x), sc(588)), (sc(x + 7), sc(588)), (sc(x + 42), sc(638)), (sc(x + 35), sc(638))], fill=(210, 200, 180, 105))


def paving(im, pal, top_y, rx, ry):
    """Subtle isometric paving seams clipped to the block surface."""
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).polygon(
        [(sc(480), sc(top_y - ry)), (sc(480 + rx), sc(top_y)),
         (sc(480), sc(top_y + ry)), (sc(480 - rx), sc(top_y))], fill=255
    )
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for t in range(-12, 13):
        x = 480 + t * 34
        # Lines parallel to the two diamond edges.
        d.line([(sc(x), sc(top_y - ry)), (sc(x + ry * 0.62), sc(top_y + ry * 0.14))],
               fill=(224, 216, 194, 18), width=sc(1))
        d.line([(sc(x), sc(top_y - ry)), (sc(x - ry * 0.62), sc(top_y + ry * 0.14))],
               fill=(224, 216, 194, 12), width=sc(1))
    for t in range(-8, 9):
        y = top_y + t * 18
        d.line([(sc(480 - rx + abs(t) * 18), sc(y)), (sc(480 + rx - abs(t) * 18), sc(y))],
               fill=(10, 14, 18, 16), width=sc(1))
    clipped = Image.new("RGBA", im.size, (0, 0, 0, 0))
    clipped.paste(layer, (0, 0), mask)
    im.alpha_composite(clipped)


def office_front(im, pal, business, x1=316, x2=644, y1=402, y2=512):
    """A cutaway glass workplace drawn in the same 2:1 plane as the building."""
    d = ImageDraw.Draw(im)
    # Terrace floor under the desks.
    poly(d, [(x1 - 18, y2 - 4), (x2 + 18, y2 - 4), (x2 + 34, y2 + 26), (x1 - 34, y2 + 26)], fill=(124, 114, 97, 255))
    # Glass curtain wall / warm office interior.
    bar(d, (x1, y1, x2, y2), (12, 30, 34, 245), (201, 164, 92, 170), 1)
    bar(d, (x1 + 6, y1 + 6, x2 - 6, y2 - 6), (20, 54, 55, 245))
    for i in range(5):
        gx = x1 + 14 + i * ((x2 - x1 - 28) / 4)
        d.line([(sc(gx), sc(y1 + 6)), (sc(gx), sc(y2 - 6))], fill=(*pal["accent"], 42), width=sc(1))
    # Warm interior panels and a central glass door.
    for i in range(3):
        bx = x1 + 28 + i * 76
        bar(d, (bx, y1 + 34, bx + 48, y1 + 74), (255, 174, 82, 45), (*pal["accent"], 45), 1)
    bar(d, (470, y1 + 18, 526, y2), (9, 23, 28, 255), (*pal["accent"], 120), 1)
    d.line([(sc(498), sc(y1 + 18)), (sc(498), sc(y2))], fill=(*pal["accent"], 100), width=sc(1))
    # Low brass rail in front of the cutaway.
    d.line([(sc(x1 - 12), sc(y2 + 16)), (sc(x2 + 12), sc(y2 + 16))], fill=(201, 164, 92, 190), width=sc(2))
    for i in range(5):
        px = x1 - 6 + i * ((x2 - x1 + 12) / 4)
        d.line([(sc(px), sc(y2 + 16)), (sc(px), sc(y2 + 24))], fill=(201, 164, 92, 170), width=sc(1))


def shadow(im, box, blur=18, alpha=150):
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(sh)
    d.ellipse(tuple(sc(v) for v in box), fill=(0, 0, 0, alpha))
    sh = sh.filter(ImageFilter.GaussianBlur(sc(blur)))
    im.alpha_composite(sh)


def building(im, pal, business, name, width, bottom=500):
    b = load(KEN / "isometric_buildings" / name)
    b = b.crop(b.getbbox())
    if business == "retail" and name == "building_108.png":
        # The source awning is green; keep the retail category accent red.
        px = b.load()
        for yy in range(b.height):
            for xx in range(b.width):
                r, g, bl, a = px[xx, yy]
                if a > 20 and g > r * 1.12 and g > bl * 1.18 and g > 45:
                    px[xx, yy] = (min(255, int(r * 1.2 + 48)), int(g * 0.42), int(bl * 0.48), a)
    b = b.resize((sc(width), int(b.height * (width / b.width) * S)), Image.LANCZOS)
    # warm interior bloom behind facade
    glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(glow)
    d.ellipse((sc(275), sc(270), sc(700), sc(520)), fill=(*pal["warm"], 40))
    glow = glow.filter(ImageFilter.GaussianBlur(sc(38)))
    im.alpha_composite(glow)
    x = sc(480 - b.width / (2 * S))
    y = sc(bottom) - b.height
    im.alpha_composite(b, (int(x), int(y)))
    return (int(x), int(y), b.width, b.height)


def draw_icon(d, cx, cy, size, business, color):
    # Small pictograms read better than tiny words on a sign.
    rgb = tuple(color[:3])
    if business == "agency":
        # monitor + creative spark
        bar(d, (cx - size * 0.45, cy - size * 0.28, cx + size * 0.38, cy + size * 0.2), (14, 30, 34, 255), color, 1.6)
        bar(d, (cx - size * 0.33, cy - size * 0.18, cx + size * 0.25, cy + size * 0.12), (35, 85, 82, 255))
        d.line([(sc(cx - size * 0.12), sc(cy + size * 0.22)), (sc(cx + size * 0.05), sc(cy + size * 0.33))], fill=color, width=sc(1.6))
        d.line([(sc(cx + size * 0.05), sc(cy + size * 0.33)), (sc(cx + size * 0.2), sc(cy + size * 0.22))], fill=color, width=sc(1.5))
        d.line([(sc(cx - size * 0.32), sc(cy + size * 0.0)), (sc(cx + size * 0.12), sc(cy - size * 0.16))], fill=(*rgb, 190), width=sc(1.2))
    elif business == "retail":
        # shopping bag
        bar(d, (cx - size * 0.3, cy - size * 0.22, cx + size * 0.3, cy + size * 0.34), (41, 28, 24, 255), color, 1.6)
        d.arc((sc(cx - size * 0.19), sc(cy - size * 0.38), sc(cx + size * 0.19), sc(cy - size * 0.08)), 180, 360, fill=color, width=sc(1.8))
        bar(d, (cx - size * 0.18, cy - size * 0.04, cx + size * 0.18, cy + size * 0.05), (*rgb, 200))
    else:
        # code chevrons + rising bars
        d.line([(sc(cx - size * 0.34), sc(cy - size * 0.24)), (sc(cx - size * 0.14), sc(cy)), (sc(cx - size * 0.34), sc(cy + size * 0.24))], fill=color, width=sc(1.8), joint="curve")
        d.line([(sc(cx + size * 0.34), sc(cy - size * 0.24)), (sc(cx + size * 0.14), sc(cy)), (sc(cx + size * 0.34), sc(cy + size * 0.24))], fill=color, width=sc(1.8), joint="curve")
        for i, h in enumerate([8, 14, 20]):
            bar(d, (cx - 8 + i * 9, cy + size * 0.34 - h, cx - 4 + i * 9, cy + size * 0.34), (*rgb, 210))


def sign(im, pal, business, x, y, size=1.0, hanging=True):
    d = ImageDraw.Draw(im)
    w, h = 92 * size, 74 * size
    # Attached bracket, not a floating plate.
    if hanging:
        d.line([(sc(x - 52), sc(y + h * 0.62)), (sc(x + 4), sc(y + h * 0.62))], fill=(54, 48, 41, 255), width=sc(3))
        d.line([(sc(x - 46), sc(y + h * 0.62)), (sc(x - 30), sc(y + h + 8))], fill=(39, 35, 31, 255), width=sc(2))
        d.line([(sc(x), sc(y + h)), (sc(x), sc(y + h + 74))], fill=(54, 48, 41, 255), width=sc(3))
    # glow and panel
    glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((sc(x - 34), sc(y - 22), sc(x + w + 34), sc(y + h + 22)), fill=(*pal["accent"], 34))
    glow = glow.filter(ImageFilter.GaussianBlur(sc(20)))
    im.alpha_composite(glow)
    d = ImageDraw.Draw(im)
    bar(d, (x, y, x + w, y + h), (*pal["sign"], 245), (*pal["accent"], 230), 2.0)
    bar(d, (x + 5, y + 5, x + w - 5, y + h - 5), (10, 19, 23, 170), (*pal["accent"], 70), 1)
    draw_icon(d, x + w / 2, y + h / 2, 42 * size, business, (*pal["accent"], 245))
    # tiny corner rivets
    for cx, cy in [(x + 8, y + 8), (x + w - 8, y + 8), (x + 8, y + h - 8), (x + w - 8, y + h - 8)]:
        ellipse(d, (cx - 1.6, cy - 1.6, cx + 1.6, cy + 1.6), (*pal["accent"], 180))


def desk(im, x, y, w, h, accent, screens=1, business="agency", flip=False):
    d = ImageDraw.Draw(im)
    top = [(x, y), (x + w, y - h * 0.25), (x + w, y + h * 0.65), (x, y + h * 0.9)]
    poly(d, top, fill=(91, 76, 60, 255), outline=(40, 33, 27, 255), width=1)
    poly(d, [(x, y + h * 0.9), (x + w, y + h * 0.65), (x + w, y + h * 0.65 + 22), (x, y + h * 0.9 + 22)], fill=(48, 39, 31, 255))
    # monitor / laptop
    for i in range(screens):
        mx = x + 8 + i * (w - 42)
        bar(d, (mx, y - 20, mx + 34, y + 4), (12, 22, 28, 255), (*accent, 180), 1)
        bar(d, (mx + 3, y - 17, mx + 31, y + 1), (24, 66, 66, 255))
        if business == "startup":
            d.line([(sc(mx + 7), sc(y - 12)), (sc(mx + 14), sc(y - 7))], fill=(*accent, 210), width=sc(1))
            d.line([(sc(mx + 14), sc(y - 7)), (sc(mx + 28), sc(y - 12))], fill=(*accent, 210), width=sc(1))
        else:
            for k in range(3):
                d.line([(sc(mx + 6), sc(y - 13 + k * 4)), (sc(mx + 28), sc(y - 13 + k * 4))], fill=(*accent, 100), width=sc(1))
    # cup
    ellipse(d, (x + w - 24, y + 8, x + w - 14, y + 16), (205, 190, 160, 255))
    # no tall chair back: it obscures the staff face at card scale


def bust(im, name, cx, bottom, height=96, flip=False):
    im2 = load(KEN / "toon_characters" / f"{name}.png")
    im2 = im2.crop((12, 2, 84, 100))
    im2 = im2.resize((int(im2.width * height / im2.height), sc(height)), Image.LANCZOS)
    if flip:
        im2 = im2.transpose(Image.FLIP_LEFT_RIGHT)
    im.alpha_composite(im2, (int(sc(cx) - im2.width / 2), int(sc(bottom) - im2.height)))
    return im2


def counter(im, x, y, w, h, accent, business):
    d = ImageDraw.Draw(im)
    top = [(x, y), (x + w, y - h * 0.22), (x + w, y + h * 0.4), (x, y + h * 0.65)]
    poly(d, top, fill=(126, 86, 57, 255), outline=(52, 37, 25, 255), width=1)
    poly(d, [(x, y + h * 0.65), (x + w, y + h * 0.4), (x + w, y + h * 0.4 + 46), (x, y + h * 0.65 + 46)], fill=(78, 51, 35, 255))
    # crates and produce for retail
    for i in range(3):
        bx = x + 14 + i * 34
        by = y - 4 - i * 2
        bar(d, (bx, by, bx + 27, by + 22), (92, 64, 39, 255), (42, 31, 20, 255), 1)
        for k in range(3):
            ellipse(d, (bx + 4 + k * 7, by + 4, bx + 12 + k * 7, by + 12), [(195, 84, 45, 255), (97, 134, 63, 255), (224, 180, 73, 255)][k])
    # small register screen
    bar(d, (x + w - 34, y - 12, x + w - 10, y + 6), (15, 24, 28, 255), (*accent, 150), 1)


def planter(im, x, y, scale=1.0):
    d = ImageDraw.Draw(im)
    ellipse(d, (x - 18 * scale, y - 8 * scale, x + 18 * scale, y + 8 * scale), (32, 47, 35, 220))
    bar(d, (x - 12 * scale, y - 26 * scale, x + 12 * scale, y - 4 * scale), (67, 83, 61, 255), (40, 51, 39, 255), 1)
    for dx, dy, r in [(-8, -40, 15), (3, -48, 18), (12, -34, 14), (0, -28, 17)]:
        ellipse(d, (x + dx * scale - r * scale, y + dy * scale - r * scale, x + dx * scale + r * scale, y + dy * scale + r * scale), (59, 105, 72, 245))


def lamp(im, x, y, accent):
    d = ImageDraw.Draw(im)
    d.line([(sc(x), sc(y)), (sc(x), sc(y - 92))], fill=(46, 45, 43, 255), width=sc(3))
    d.line([(sc(x), sc(y - 92)), (sc(x + 24), sc(y - 92))], fill=(46, 45, 43, 255), width=sc(2))
    ellipse(d, (x + 18, y - 100, x + 34, y - 86), (*accent, 240))
    glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((sc(x + 2), sc(y - 118), sc(x + 50), sc(y - 64)), fill=(*accent, 44))
    gd.ellipse((sc(x - 30), sc(y - 10), sc(x + 58), sc(y + 22)), fill=(*accent, 22))
    gd.ellipse((sc(x - 36), sc(y - 6), sc(x + 58), sc(y + 22)), fill=(255, 186, 98, 42))
    glow = glow.filter(ImageFilter.GaussianBlur(sc(18)))
    im.alpha_composite(glow)


def car(im, name, x, y, width=86):
    c = load(KEN / "isometric_vehicles" / name)
    c = c.resize((sc(width), int(c.height * (width / c.width) * S)), Image.LANCZOS)
    im.alpha_composite(c, (sc(x), sc(y)))
    return c


def van(im, name, x, y, width=104):
    c = car(im, name, x, y, width)
    d = ImageDraw.Draw(im)
    # cargo box behind the cabin, original overlay
    bar(d, (x + 16, y - 28, x + width * 0.78, y - 2), (52, 58, 64, 255), (25, 27, 30, 255), 1)
    bar(d, (x + 24, y - 24, x + width * 0.68, y - 8), (72, 78, 84, 255))
    d.line([(sc(x + 24), sc(y - 16)), (sc(x + width * 0.66), sc(y - 16))], fill=(*PALETTES["agency"]["accent"], 90), width=sc(1))


def awning(im, pal, x, y, w):
    d = ImageDraw.Draw(im)
    for i in range(8):
        col = (198, 73, 61, 255) if i % 2 == 0 else (236, 211, 173, 255)
        d.polygon([
            (sc(x + i * w / 8), sc(y)),
            (sc(x + (i + 1) * w / 8), sc(y - 16)),
            (sc(x + (i + 1) * w / 8), sc(y + 22)),
            (sc(x + i * w / 8), sc(y + 38)),
        ], fill=col)
    d.line([(sc(x), sc(y)), (sc(x + w), sc(y - 16))], fill=(71, 45, 36, 255), width=sc(2))
    d.line([(sc(x), sc(y + 38)), (sc(x + w), sc(y + 22))], fill=(71, 45, 36, 255), width=sc(2))
    d.line([(sc(x + 4), sc(y + 38)), (sc(x + 4), sc(y + 92))], fill=(61, 48, 38, 255), width=sc(2))
    d.line([(sc(x + w - 4), sc(y + 22)), (sc(x + w - 4), sc(y + 80))], fill=(61, 48, 38, 255), width=sc(2))


def window_glow(im, pal, building_box):
    x, y, w, h = building_box
    glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.rectangle((x + w * 0.15, y + h * 0.35, x + w * 0.85, y + h * 0.8), fill=(*pal["warm"], 26))
    glow = glow.filter(ImageFilter.GaussianBlur(sc(20)))
    im.alpha_composite(glow)


def scene(business: str, level: int) -> Image.Image:
    pal = PALETTES[business]
    name = f"business_{business}_l{level}"
    rng = random.Random(sum(ord(c) for c in name) + level * 7919)
    im = gradient_sky(pal)
    d = ImageDraw.Draw(im)
    # Moon/sun
    mx, my, mr = (800, 148, 18) if business != "retail" else (800, 148, 21)
    moon_glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
    mg = ImageDraw.Draw(moon_glow)
    mg.ellipse((sc(mx - mr - 34), sc(my - mr - 34), sc(mx + mr + 34), sc(my + mr + 34)), fill=(*pal["accent"], 60))
    moon_glow = moon_glow.filter(ImageFilter.GaussianBlur(sc(22)))
    im.alpha_composite(moon_glow)
    ellipse(d, (mx - mr, my - mr, mx + mr, my + mr), (250, 232, 197, 255))
    # stars
    for _ in range(95):
        sx, sy = rng.uniform(20, 940), rng.uniform(20, 330)
        r = rng.uniform(0.4, 1.5)
        d.ellipse((sc(sx - r), sc(sy - r), sc(sx + r), sc(sy + r)), fill=(*pal["warm"], rng.randint(35, 115)))
    skyline(im, pal, rng)
    platform(im, pal, business)

    # Main building shadow then structure.
    shadow(im, (220, 500, 740, 558), 24, 120)
    bname = BUILDINGS[business][level - 1]
    width = WIDTHS[level - 1]
    box = building(im, pal, business, bname, width, bottom=512)
    window_glow(im, pal, box)
    if business in ["agency", "startup"]:
        office_front(im, pal, business)
    # Three warm windows on the facade, plus a soft interior spill.
    wx, wy, ww, wh = box
    warm = Image.new("RGBA", im.size, (0, 0, 0, 0))
    wd = ImageDraw.Draw(warm)
    for i in range(3):
        wxx = wx + ww * (0.24 + i * 0.2)
        wyy = wy + wh * 0.47
        wd.rectangle((wxx, wyy, wxx + ww * 0.1, wyy + wh * 0.11), fill=(255, 185, 96, 150))
    wd.ellipse((wx + ww * 0.18, wy + wh * 0.56, wx + ww * 0.82, wy + wh * 0.88), fill=(255, 168, 80, 26))
    warm = warm.filter(ImageFilter.GaussianBlur(sc(7)))
    im.alpha_composite(warm)
    # Functional roof occupation instead of an empty slab.
    if level >= 3:
        d = ImageDraw.Draw(im)
        bx = wx + ww * 0.54
        by = wy + wh * 0.16
        for i in range(2):
            poly(d, [(bx + i*34, by), (bx + i*34 + 26, by - 9), (bx + i*34 + 26, by + 8), (bx + i*34, by + 17)], fill=(74, 82, 82, 255), outline=(28, 33, 34, 255), width=1)
            d.line([(sc(bx + i*34 + 5), sc(by + 4)), (sc(bx + i*34 + 21), sc(by - 2))], fill=(*pal["accent"], 100), width=sc(1))

    # Signage / identity layers.
    if business == "agency":
        # Roof billboard: abstract creative mark, plus hanging studio sign.
        if level >= 2:
            d = ImageDraw.Draw(im)
            bx, by = 602, 300
            poly(d, [(bx, by), (bx + 122, by - 18), (bx + 122, by + 54), (bx, by + 72)], fill=(16, 35, 38, 240), outline=(*pal["accent"], 180), width=1)
            bar(d, (bx + 12, by + 12, bx + 110, by + 56), (11, 28, 33, 230), (*pal["accent"], 70), 1)
            draw_icon(d, bx + 61, by + 34, 38, "agency", (*pal["accent"], 245))
            d.line([(sc(bx + 12), sc(by + 62)), (sc(bx + 108), sc(by + 47))], fill=(*pal["warm"], 200), width=sc(2))
            d.line([(sc(bx + 86), sc(by + 8)), (sc(bx + 86), sc(by + 64))], fill=(*pal["accent"], 100), width=sc(1))
            # Physical support legs into the roof.
            d.line([(sc(bx + 18), sc(by + 62)), (sc(bx + 18), sc(by + 108))], fill=(45, 43, 37, 255), width=sc(2))
            d.line([(sc(bx + 104), sc(by + 48)), (sc(bx + 104), sc(by + 96))], fill=(45, 43, 37, 255), width=sc(2))
        # Wall-mounted brass studio plaque, attached to the glass front.
        d = ImageDraw.Draw(im)
        bar(d, (548, 404, 628, 468), (14, 36, 36, 245), (201, 164, 92, 210), 1)
        draw_icon(d, 588, 436, 34, "agency", (*pal["accent"], 240))
        d.line([(sc(628), sc(420)), (sc(644), sc(420))], fill=(201, 164, 92, 200), width=sc(2))
        # forecourt planters and a coffee cart
        planter(im, 246, 534, 0.9 if level < 3 else 1.05)
        planter(im, 736, 536, 0.8)
        if level >= 3:
            # coffee cart / service counter
            bar(d, (220, 512, 270, 538), (59, 45, 35, 255), (98, 77, 55, 255), 1)
            ellipse(d, (230, 504, 240, 514), (221, 204, 169, 255))
    elif business == "retail":
        sign(im, pal, business, 690, 390, 0.95 if level < 3 else 1.1)
        # produce / market crates and bags
        for i, (cx, cy) in enumerate([(268, 522), (304, 528), (704, 526)]):
            d = ImageDraw.Draw(im)
            bar(d, (cx, cy - 22, cx + 36, cy), (98, 68, 42, 255), (43, 32, 21, 255), 1)
            for k in range(4):
                ellipse(d, (cx + 5 + (k % 2) * 13, cy - 18 + (k // 2) * 9, cx + 13 + (k % 2) * 13, cy - 10 + (k // 2) * 9), [(198, 87, 45, 255), (111, 142, 67, 255), (226, 184, 74, 255), (198, 87, 45, 255)][k])
        if level >= 3:
            # shopper with bag (bust behind a bag)
            bust(im, "adventurer_f", 744, 496, 104)
            d = ImageDraw.Draw(im)
            bar(d, (752, 470, 774, 494), (190, 143, 79, 255), (92, 68, 37, 255), 1)
            d.arc((sc(754), sc(464), sc(772), sc(480)), 180, 360, fill=(92, 68, 37, 255), width=sc(1.5))
        if level >= 4:
            van(im, CARS[business], 600, 596, 104)
    else:
        # Startup: rooftop antenna and server stack.
        sign(im, pal, business, 688, 376, 0.95 if level < 3 else 1.1)
        if level >= 2:
            d = ImageDraw.Draw(im)
            # roof antenna
            d.line([(sc(646), sc(338)), (sc(646), sc(254))], fill=(63, 72, 84, 255), width=sc(3))
            d.line([(sc(646), sc(282)), (sc(682), sc(270))], fill=(102, 122, 148, 255), width=sc(3))
            ellipse(d, (638, 246, 654, 262), (*pal["accent"], 240))
            # small server rack
            bar(d, (604, 432, 638, 500), (24, 34, 49, 255), (*pal["accent"], 90), 1)
            for k in range(4):
                bar(d, (609, 440 + k * 10, 618, 444 + k * 10), (91, 240, 194, 210) if k % 2 == 0 else (255, 201, 99, 210))
        if level >= 3:
            planter(im, 310, 510, 0.85)
        if level >= 4:
            car(im, CARS[business], 622, 548, 102)

    # Street furniture.
    lamp(im, 128, 570, pal["accent"])
    lamp(im, 834, 574, pal["accent"])
    if level >= 2:
        planter(im, 196, 560, 0.75)

    if level >= 3:
        d = ImageDraw.Draw(im)
        d.line([(sc(306), sc(438)), (sc(480), sc(454)), (sc(660), sc(432))], fill=(*pal["accent"], 70), width=sc(1))
        for i in range(6):
            lx = 318 + i * 62
            ly = 438 + (0 if i < 3 else (i - 3) * 4)
            ellipse(d, (lx - 2, ly - 2, lx + 2, ly + 2), (*pal["warm"], 210))
    # Contact shadows keep staff and vehicles on the ground.
    shadow(im, (300, 486, 430, 516), 10, 95)
    shadow(im, (540, 488, 680, 518), 10, 95)
    shadow(im, (110, 606, 230, 628), 8, 90)
    shadow(im, (720, 606, 890, 630), 8, 90)
    # Employees at real workstations, in front of the facade.
    if business == "agency":
        bust(im, "female" if level % 2 else "male", 338, 500, 126)
        desk(im, 292, 470, 116, 48, pal["accent"], 1 if level < 2 else 2, "agency")
        if level >= 3:
            bust(im, "male", 610, 502, 124, True)
            desk(im, 548, 472, 112, 44, pal["accent"], 2, "agency")
    elif business == "retail":
        bust(im, "female", 438, 500, 128)
        counter(im, 354, 468, 190, 52, pal["accent"], "retail")
        if level >= 2:
            bust(im, "male", 626, 500, 118, True)
            counter(im, 580, 472, 110, 44, pal["accent"], "retail")
    else:
        bust(im, "male", 342, 500, 128)
        desk(im, 296, 470, 120, 46, pal["accent"], 2, "startup")
        if level >= 3:
            bust(im, "female", 606, 502, 124, True)
            desk(im, 546, 472, 114, 44, pal["accent"], 2, "startup")

    # Vehicles.
    if level >= 1:
        car(im, CARS[business], 750, 598, 86)
    if level >= 3:
        car(im, CARS[business], 102, 596, 78)
    if level >= 5:
        car(im, CARS[business], 850, 578, 68)

    # Accent inlay on the plaza and warm pooling light.
    d = ImageDraw.Draw(im)
    d.line([(sc(260), sc(538)), (sc(480), sc(556)), (sc(724), sc(534))], fill=(*pal["accent"], 120), width=sc(1.6))
    for i in range(7):
        x = 260 + i * 72
        y = 520 - abs(480 - x) * 0.07
        ellipse(d, (x - 2, y - 2, x + 2, y + 2), (*pal["accent"], 190))

    # Foreground atmosphere.
    dust = Image.new("RGBA", im.size, (0, 0, 0, 0))
    dd = ImageDraw.Draw(dust)
    for _ in range(38):
        x, y = rng.uniform(40, 920), rng.uniform(380, 610)
        r = rng.uniform(0.5, 2.1)
        dd.ellipse((sc(x - r), sc(y - r), sc(x + r), sc(y + r)), fill=(*pal["accent"], rng.randint(25, 90)))
    im.alpha_composite(dust)

    # Gentle vignette and grade.
    vig = Image.new("RGBA", im.size, (0, 0, 0, 0))
    vd = ImageDraw.Draw(vig)
    vd.rectangle((0, 0, W * S, H * S), outline=(0, 0, 0, 0), width=0)
    # gradient-like corner darkening using a blurred border
    for i in range(34):
        a = int(2 + i * 0.9)
        vd.rectangle((i * S, i * S, W * S - i * S, H * S - i * S), outline=(2, 5, 9, a), width=S)
    vig = vig.filter(ImageFilter.GaussianBlur(sc(7)))
    im.alpha_composite(vig)

    out = im.resize((W, H), Image.LANCZOS)
    out = ImageEnhance.Brightness(out).enhance(1.02)
    out = ImageEnhance.Color(out).enhance(1.05)
    out = ImageEnhance.Contrast(out).enhance(1.03)
    out.save(OUT / f"{name}.webp", "WEBP", quality=89, method=6)
    print(f"{name}.webp")
    return out


def main():
    for business in ["agency", "retail", "startup"]:
        for level in range(1, 6):
            scene(business, level)


if __name__ == "__main__":
    main()
