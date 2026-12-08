#!/usr/bin/env python3
"""Original illustration generator for LIFE.EXE.

All scenes are composed from original vector-like primitives, rendered at 2x
and downsampled for a crisp, consistent cinematic look. No third-party
artwork is copied into the scenes. Outputs are WebP cards used by the native
Godot UI. Deterministic: same script => same assets.
"""
from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "illustrations"
S = 2
W, H = 1200, 720

# Palette -------------------------------------------------------------------
INK = (8, 13, 24)
MIDNIGHT = (13, 21, 39)
BLUE = (30, 47, 78)
STEEL = (56, 76, 108)
MIST = (126, 147, 176)
IVORY = (245, 236, 218)
GOLD = (232, 181, 96)
AMBER = (255, 203, 125)
CORAL = (213, 110, 85)
ROSE = (186, 113, 111)
TEAL = (89, 195, 171)
PLUM = (75, 54, 100)
GREEN = (54, 92, 75)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def rgba(color, alpha=255):
    return (color[0], color[1], color[2], alpha)


class Art:
    def __init__(self, w=W, h=H, bg=(10, 16, 30), seed=1):
        self.w, self.h = w, h
        self.W, self.H = w * S, h * S
        self.img = Image.new("RGB", (self.W, self.H), bg)
        self.draw = ImageDraw.Draw(self.img)
        self.rng = random.Random(seed)
        self.glow = Image.new("RGBA", (self.W, self.H), (0, 0, 0, 0))
        self.gd = ImageDraw.Draw(self.glow)

    # primitives ------------------------------------------------------------
    def _box(self, xy):
        x0, y0, x1, y1 = xy
        return (x0 * S, y0 * S, x1 * S, y1 * S)

    def _pts(self, pts):
        return [(x * S, y * S) for x, y in pts]

    def rect(self, xy, fill, radius=0):
        if radius:
            self.draw.rounded_rectangle(self._box(xy), radius=radius * S, fill=rgba(fill) if len(fill) == 3 else fill)
        else:
            self.draw.rectangle(self._box(xy), fill=rgba(fill) if len(fill) == 3 else fill)

    def ellipse(self, xy, fill):
        self.draw.ellipse(self._box(xy), fill=rgba(fill) if len(fill) == 3 else fill)

    def poly(self, pts, fill):
        self.draw.polygon(self._pts(pts), fill=rgba(fill) if len(fill) == 3 else fill)

    def line(self, pts, fill, width=1):
        self.draw.line(self._pts(pts), fill=rgba(fill) if len(fill) == 3 else fill, width=max(1, int(width * S)), joint="curve")

    def arc(self, xy, start, end, fill, width=1):
        self.draw.arc(self._box(xy), start, end, fill=rgba(fill) if len(fill) == 3 else fill, width=max(1, int(width * S)))

    def glow_ellipse(self, xy, color, blur=22, alpha=120):
        x0, y0, x1, y1 = self._box(xy)
        self.gd.ellipse((x0, y0, x1, y1), fill=rgba(color, alpha))
        self._glow_blur = blur

    def glow_rect(self, xy, color, blur=18, alpha=120, radius=0):
        x0, y0, x1, y1 = self._box(xy)
        if radius:
            self.gd.rounded_rectangle((x0, y0, x1, y1), radius=radius * S, fill=rgba(color, alpha))
        else:
            self.gd.rectangle((x0, y0, x1, y1), fill=rgba(color, alpha))
        self._glow_blur = blur

    # backgrounds -----------------------------------------------------------
    def sky(self, stops):
        for y in range(self.H):
            t = y / max(1, self.H - 1)
            seg = min(int(t * (len(stops) - 1)), len(stops) - 2)
            local = t * (len(stops) - 1) - seg
            color = lerp(stops[seg], stops[seg + 1], local)
            self.draw.line([(0, y), (self.W, y)], fill=color)

    def horizon_glow(self, cx, cy, rx, ry, color, alpha=110, blur=40):
        layer = Image.new("RGBA", (self.W, self.H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        d.ellipse((cx * S - rx * S, cy * S - ry * S, cx * S + rx * S, cy * S + ry * S), fill=rgba(color, alpha))
        layer = layer.filter(ImageFilter.GaussianBlur(blur * S))
        self.img = Image.alpha_composite(self.img.convert("RGBA"), layer).convert("RGB")
        self.draw = ImageDraw.Draw(self.img)

    def stars(self, count=70, top=0, bottom=300, color=IVORY):
        for _ in range(count):
            x = self.rng.uniform(0, W)
            y = self.rng.uniform(top, bottom)
            r = self.rng.choice([0.6, 0.8, 1.0, 1.4])
            a = self.rng.randint(60, 210)
            self.draw.ellipse((x * S - r * S, y * S - r * S, x * S + r * S, y * S + r * S), fill=rgba(color, a))

    def mountains(self, base_y, color, roughness=70):
        pts = [(0, base_y)]
        x = 0
        while x < W:
            x += self.rng.randint(90, 220)
            pts.append((min(x, W), base_y - self.rng.randint(10, roughness)))
        pts += [(W, base_y), (W, H), (0, H)]
        self.poly(pts, color)

    def skyline(self, base_y, color, min_h=70, max_h=260, window_color=AMBER, lit=0.35):
        x = -20
        while x < W + 40:
            bw = self.rng.randint(55, 130)
            bh = self.rng.randint(min_h, max_h)
            self.rect((x, base_y - bh, x + bw, base_y), color)
            if self.rng.random() < 0.5:
                self.rect((x + bw * 0.25, base_y - bh - 18, x + bw * 0.65, base_y - bh), color)
            for wy in range(int(base_y - bh + 14), int(base_y - 8), 22):
                for wx in range(int(x + 10), int(x + bw - 8), 18):
                    if self.rng.random() < lit:
                        self.rect((wx, wy, wx + 7, wy + 10), window_color)
            x += bw + self.rng.randint(8, 30)

    def ground(self, y, color, texture=True):
        self.rect((0, y, W, H), color)
        if texture:
            for _ in range(220):
                x = self.rng.uniform(0, W)
                yy = self.rng.uniform(y, H)
                self.line([(x, yy), (x + self.rng.uniform(4, 24), yy)], lerp(color, (255, 255, 255), 0.08), 0.6)

    def rain(self, count=220, alpha=55):
        for _ in range(count):
            x, y = self.rng.uniform(0, W), self.rng.uniform(0, H)
            ln = self.rng.randint(12, 34)
            self.line([(x, y), (x - 4, y + ln)], rgba(MIST, alpha), 0.8)

    def vignette(self, strength=110):
        mask = Image.new("L", (self.W, self.H), 0)
        md = ImageDraw.Draw(mask)
        md.ellipse((-self.W * 0.18, -self.H * 0.25, self.W * 1.18, self.H * 1.2), fill=255)
        mask = mask.filter(ImageFilter.GaussianBlur(90 * S))
        dark = Image.new("RGBA", (self.W, self.H), (2, 4, 10, strength))
        inv = Image.eval(mask, lambda v: 255 - v)
        dark.putalpha(inv)
        self.img = Image.alpha_composite(self.img.convert("RGBA"), dark).convert("RGB")
        self.draw = ImageDraw.Draw(self.img)

    def grain(self, amount=10):
        noise = Image.effect_noise((self.W, self.H), 26).convert("L")
        noise = noise.point(lambda v: int((v - 128) * (amount / 30) + 128))
        grain = Image.merge("RGB", (noise, noise, noise))
        self.img = Image.blend(self.img, grain, 0.025)
        self.draw = ImageDraw.Draw(self.img)

    # scene objects ---------------------------------------------------------
    def window(self, xy, color=AMBER, glow=True, frame=INK, panes=True):
        x0, y0, x1, y1 = xy
        if glow:
            self.glow_rect((x0 - 6, y0 - 6, x1 + 6, y1 + 6), color, blur=16, alpha=115, radius=2)
        self.rect(xy, color, 2)
        self.rect((x0, y0, x1, y0 + 2), frame)
        if panes:
            self.line([(x0, (y0 + y1) / 2), (x1, (y0 + y1) / 2)], frame, 1.2)
            self.line([((x0 + x1) / 2, y0), ((x0 + x1) / 2, y1)], frame, 1.2)
        self.rect((x0, y0, x1, y1), (0, 0, 0, 0), 2)

    def lamp(self, x, y, height=170, color=AMBER, glow=True):
        self.rect((x - 2, y - height, x + 2, y), (24, 30, 40))
        self.rect((x - 26, y - height - 2, x + 26, y - height + 8), (26, 32, 44))
        if glow:
            self.glow_ellipse((x - 70, y - height - 60, x + 70, y - height + 80), color, blur=28, alpha=90)
        self.ellipse((x - 7, y - height + 4, x + 7, y - height + 18), color)
        self.rect((x - 30, y - 6, x + 30, y + 2), (20, 26, 36))

    def tree(self, x, y, scale=1.0, color=(25, 54, 49), trunk=(37, 32, 28)):
        self.rect((x - 7 * scale, y - 110 * scale, x + 7 * scale, y), trunk)
        for dx, dy, r in [(0, -160, 82), (-45, -125, 55), (48, -122, 62), (-12, -205, 56), (28, -195, 48)]:
            self.ellipse((x + dx * scale - r * scale, y + dy * scale - r * scale,
                          x + dx * scale + r * scale, y + dy * scale + r * scale), color)
        for _ in range(30):
            px = x + self.rng.uniform(-100, 100) * scale
            py = y + self.rng.uniform(-250, -100) * scale
            self.ellipse((px - 2, py - 2, px + 2, py + 2), lerp(color, IVORY, 0.2))

    def plant(self, x, y, scale=1.0):
        self.poly([(x - 16 * scale, y - 30 * scale), (x + 16 * scale, y - 30 * scale),
                   (x + 12 * scale, y), (x - 12 * scale, y)], (87, 62, 48))
        for dx, dy in [(-10, -70), (8, -85), (22, -58), (-26, -48), (0, -100)]:
            self.ellipse((x + dx * scale - 15 * scale, y + dy * scale - 10 * scale,
                          x + dx * scale + 15 * scale, y + dy * scale + 10 * scale), GREEN)

    def person(self, x, y, scale=1.0, color=(12, 17, 27), facing=1):
        # Stylized silhouette; deliberately abstract, no facial features.
        h = 90 * scale
        self.ellipse((x - 11 * scale, y - h - 24 * scale, x + 11 * scale, y - h), color)
        self.poly([(x - 18 * scale, y - h), (x + 18 * scale, y - h),
                   (x + 14 * scale, y - 26 * scale), (x - 14 * scale, y - 26 * scale)], color)
        self.line([(x - 8 * scale, y - 26 * scale), (x - 11 * scale * facing, y)], color, 8 * scale)
        self.line([(x + 8 * scale, y - 26 * scale), (x + 11 * scale * facing, y)], color, 8 * scale)

    def house(self, x, y, w, h, wall, roof, window_color=AMBER):
        self.poly([(x, y - h), (x + w, y - h), (x + w, y), (x, y)], wall)
        self.poly([(x - 22, y - h), (x + w * 0.5, y - h - 80), (x + w + 22, y - h)], roof)
        self.rect((x + w * 0.1, y - h * 0.55, x + w * 0.36, y - h * 0.2), window_color)
        self.rect((x + w * 0.64, y - h * 0.55, x + w * 0.9, y - h * 0.2), window_color)
        self.rect((x + w * 0.43, y - h * 0.45, x + w * 0.57, y), (32, 27, 26))
        self.glow_ellipse((x + w * 0.4, y - h * 0.5, x + w * 0.6, y), window_color, blur=25, alpha=60)

    def car(self, x, y, color, scale=1.0):
        self.ellipse((x + 20 * scale, y - 20 * scale, x + 70 * scale, y + 16 * scale), (12, 14, 20))
        self.ellipse((x + 170 * scale, y - 20 * scale, x + 220 * scale, y + 16 * scale), (12, 14, 20))
        self.poly([(x, y - 34 * scale), (x + 30 * scale, y - 62 * scale), (x + 160 * scale, y - 64 * scale),
                   (x + 215 * scale, y - 34 * scale), (x + 225 * scale, y), (x, y)], color)
        self.poly([(x + 42 * scale, y - 36 * scale), (x + 62 * scale, y - 55 * scale),
                   (x + 145 * scale, y - 56 * scale), (x + 165 * scale, y - 36 * scale)], (45, 63, 88))
        self.rect((x + 10 * scale, y - 26 * scale, x + 35 * scale, y - 18 * scale), AMBER)

    def scooter(self, x, y, color=(73, 94, 110)):
        for dx in (10, 80):
            self.ellipse((x + dx - 18, y - 22, x + dx + 18, y + 14), (20, 24, 32))
            self.ellipse((x + dx - 8, y - 12, x + dx + 8, y + 4), (90, 102, 118))
        self.poly([(x + 8, y - 28), (x + 45, y - 58), (x + 82, y - 28), (x + 72, y - 12), (x + 18, y - 12)], color)
        self.line([(x + 48, y - 58), (x + 61, y - 98)], (30, 36, 46), 4)
        self.line([(x + 43, y - 98), (x + 76, y - 98)], (30, 36, 46), 4)

    def bicycle(self, x, y, color=(42, 50, 64)):
        self.ellipse((x, y - 34, x + 58, y + 24), None) if False else None
        self.arc((x, y - 34, x + 58, y + 24), 0, 360, color, 2)
        self.arc((x + 72, y - 34, x + 130, y + 24), 0, 360, color, 2)
        self.line([(x + 29, y - 5), (x + 65, y - 52), (x + 101, y - 5)], color, 2)
        self.line([(x + 65, y - 52), (x + 55, y - 70)], color, 2)
        self.line([(x + 45, y - 70), (x + 68, y - 70)], color, 2)
        self.line([(x + 29, y - 5), (x + 101, y - 5)], color, 2)

    def balcony(self, x, y, w, color=(38, 48, 63)):
        self.rect((x, y, x + w, y + 7), color)
        for bx in range(int(x + 8), int(x + w), 15):
            self.line([(bx, y - 34), (bx, y)], color, 2)
        self.line([(x, y - 34), (x + w, y - 34)], color, 2)
        self.plant(x + w * 0.25, y - 2, 0.8)
        self.plant(x + w * 0.7, y - 2, 0.7)

    # composition helpers ---------------------------------------------------
    def finish(self, path: Path, quality=86):
        blur = getattr(self, "_glow_blur", 18)
        glow = self.glow.filter(ImageFilter.GaussianBlur(blur * S))
        self.img = Image.alpha_composite(self.img.convert("RGBA"), glow).convert("RGB")
        self.draw = ImageDraw.Draw(self.img)
        self.vignette()
        self.grain()
        out = self.img.resize((self.w, self.h), Image.LANCZOS)
        if self.w > 500:
            out = ImageEnhance.Brightness(out).enhance(1.10)
            out = ImageEnhance.Contrast(out).enhance(1.06)
            out = ImageEnhance.Color(out).enhance(1.08)
        path.parent.mkdir(parents=True, exist_ok=True)
        out.save(path, "WEBP", quality=quality, method=6)
        print(path.relative_to(ROOT), out.size)


# Scenes ---------------------------------------------------------------------
def hero_life_path():
    a = Art(seed=2)
    a.sky([(7, 10, 22), (18, 26, 50), (74, 67, 105), (222, 148, 108), (245, 190, 132)])
    a.stars(95, 0, 300)
    a.horizon_glow(810, 470, 300, 120, (255, 187, 120), 150, 40)
    # Moon.
    a.glow_ellipse((925, 92, 1005, 172), (255, 232, 195), 30, 95)
    a.ellipse((935, 102, 995, 162), (255, 234, 202))
    a.ellipse((955, 112, 1010, 165), (213, 168, 142))
    a.mountains(500, (35, 39, 66), 90)
    a.mountains(548, (23, 30, 49), 110)
    a.skyline(600, (16, 23, 39), 50, 185, (240, 182, 105), 0.42)
    a.ground(590, (12, 18, 31))
    # Path / terrace.
    a.poly([(0, 620), (1200, 560), (1200, 720), (0, 720)], (25, 31, 44))
    a.poly([(360, 720), (770, 560), (900, 565), (610, 720)], (55, 52, 64))
    for i in range(9):
        t = i / 8
        x = 600 + (t - 0.5) * 360
        y = 690 - t * 120
        a.ellipse((x - 3, y - 3, x + 3, y + 3), (227, 181, 110))
    a.tree(140, 690, 1.15, (22, 43, 43))
    a.tree(1060, 700, 1.35, (18, 35, 37))
    # Railing.
    a.line([(0, 612), (1200, 548)], (25, 29, 40), 3)
    for x in range(0, 1200, 44):
        a.line([(x, 612 - x * 0.053), (x, 650 - x * 0.053)], (29, 34, 46), 2)
    a.person(730, 665, 1.25, (9, 12, 19))
    a.person(780, 670, 0.72, (9, 12, 19), -1)
    # Birds.
    for bx, by in [(300, 220), (350, 200), (410, 230)]:
        a.line([(bx, by), (bx + 10, by - 6), (bx + 20, by)], (20, 25, 36), 2)
    a.finish(OUT / "hero" / "hero_life_path.webp", 88)


def origin_ordinary():
    a = Art(seed=11)
    a.sky([(22, 33, 58), (67, 71, 101), (158, 111, 121), (226, 157, 117)])
    a.stars(45, 0, 180)
    a.horizon_glow(830, 410, 220, 80, (255, 183, 125), 100, 30)
    a.skyline(390, (28, 35, 54), 40, 120, (233, 178, 110), 0.26)
    a.ground(380, (22, 30, 38))
    a.house(690, 510, 360, 190, (49, 53, 65), (37, 36, 44), (255, 199, 122))
    a.window((730, 380, 795, 440), (255, 199, 122))
    a.window((930, 380, 995, 440), (255, 199, 122))
    a.rect((845, 405, 895, 510), (36, 33, 35))
    a.glow_ellipse((840, 410, 900, 510), (255, 190, 115), 18, 65)
    # Porch lamp and smoke.
    a.ellipse((833, 338, 851, 356), (255, 222, 162))
    for i in range(5):
        a.glow_ellipse((930 + i * 7, 275 - i * 23, 978 + i * 9, 320 - i * 23), (110, 118, 132), 22, 22)
    a.rect((1030, 610, 1200, 720), (14, 22, 29))
    a.tree(145, 600, 1.15, (31, 61, 54))
    a.tree(465, 620, 0.55, (29, 55, 50))
    a.bicycle(250, 650, (55, 58, 66))
    a.lamp(1090, 600, 210)
    a.person(565, 675, 1.05, (12, 17, 25))
    a.person(615, 680, 0.8, (12, 17, 25), -1)
    # Path and hedges.
    a.poly([(0, 650), (1200, 620), (1200, 720), (0, 720)], (33, 38, 42))
    for x in range(0, 1200, 24):
        a.ellipse((x, 692 + a.rng.randint(-6, 10), x + 40, 728), (30, 50, 41))
    a.finish(OUT / "origins" / "origin_ordinary.webp")


def origin_struggling():
    a = Art(seed=17)
    a.sky([(5, 9, 18), (12, 21, 37), (26, 39, 56)])
    a.stars(12, 0, 100)
    a.skyline(380, (13, 20, 32), 60, 190, (172, 184, 170), 0.16)
    # Cramped building.
    a.rect((0, 170, 455, 720), (28, 33, 43))
    a.rect((0, 170, 455, 185), (18, 22, 30))
    for y in range(195, 700, 38):
        a.line([(0, y), (455, y + 18)], (19, 24, 33), 1)
    # Lit window.
    a.window((90, 250, 255, 380), (231, 168, 99), glow=True)
    a.rect((112, 330, 135, 380), (62, 47, 40))
    a.rect((168, 318, 220, 380), (42, 52, 62))
    a.glow_ellipse((70, 235, 280, 405), (222, 156, 88), 28, 70)
    # Other windows, cold.
    for xy in [(300, 220, 390, 300), (300, 335, 390, 415), (120, 445, 210, 525), (290, 470, 380, 550)]:
        a.window(xy, (74, 92, 104), glow=False)
    # Pipes and laundry.
    for x in [35, 420]:
        a.line([(x, 160), (x, 720)], (17, 21, 28), 7)
    a.line([(40, 530), (410, 515)], (74, 77, 82), 2)
    for i, col in enumerate([(119, 130, 138), (145, 112, 105), (94, 121, 123)]):
        x = 70 + i * 88
        a.poly([(x, 515), (x + 38, 513), (x + 46, 560), (x + 2, 562)], col)
    # Rain, puddles, umbrella.
    a.rain(260, 48)
    a.poly([(455, 650), (1200, 635), (1200, 720), (455, 720)], (17, 23, 32))
    for x, y in [(610, 690), (850, 675), (1050, 700)]:
        a.ellipse((x, y, x + 150, y + 18), (32, 45, 58))
        a.line([(x + 30, y + 8), (x + 110, y + 8)], (91, 111, 128), 1)
    a.person(700, 640, 1.35, (8, 11, 17))
    a.arc((635, 470, 780, 610), 180, 360, (31, 38, 50), 7)
    a.line([(705, 540), (705, 640)], (12, 16, 23), 3)
    a.lamp(990, 640, 235, (249, 190, 112))
    # Neon sign.
    a.glow_rect((930, 300, 1080, 350), (205, 105, 91), 18, 95, 3)
    a.rect((938, 307, 1072, 343), (47, 22, 27), 3)
    a.line([(955, 325), (1055, 325)], (255, 154, 125), 3)
    a.finish(OUT / "origins" / "origin_struggling.webp")


def origin_middle_class():
    a = Art(seed=23)
    a.sky([(34, 50, 78), (110, 106, 134), (235, 175, 129), (255, 208, 152)])
    a.stars(20, 0, 100)
    a.horizon_glow(250, 420, 260, 90, (255, 200, 132), 100, 35)
    a.skyline(430, (47, 55, 76), 45, 120, (246, 198, 128), 0.2)
    a.ground(420, (33, 43, 47))
    # Apartment block.
    a.rect((540, 150, 980, 600), (58, 64, 76))
    a.rect((540, 150, 980, 168), (43, 48, 58))
    for row in range(4):
        for col in range(4):
            x = 575 + col * 96
            y = 195 + row * 92
            a.window((x, y, x + 54, y + 52), (255, 208, 144) if (row + col) % 3 else (157, 186, 179))
            if col % 2 == 0:
                a.balcony(x - 12, y + 58, 78)
    a.rect((610, 560, 680, 600), (31, 36, 45))
    # School / civic building.
    a.rect((100, 380, 430, 570), (74, 67, 65))
    a.poly([(80, 380), (265, 320), (450, 380)], (61, 53, 52))
    for x in range(140, 400, 58):
        a.window((x, 415, x + 36, 465), (255, 205, 144), glow=False)
    a.rect((245, 490, 285, 570), (47, 41, 40))
    a.line([(265, 320), (265, 285)], (60, 53, 48), 3)
    # Tree, scooter, parent and child.
    a.tree(1010, 650, 1.2, (36, 70, 56))
    a.tree(80, 650, 0.8, (32, 62, 52))
    a.scooter(330, 650, (62, 91, 104))
    a.person(760, 680, 1.15, (14, 20, 28))
    a.person(810, 682, 0.65, (14, 20, 28), -1)
    # Path, hedges, birds.
    a.poly([(0, 660), (1200, 620), (1200, 720), (0, 720)], (48, 54, 55))
    for x in range(0, 1200, 26):
        a.ellipse((x, 690 + a.rng.randint(-5, 8), x + 42, 726), (45, 71, 54))
    for bx, by in [(600, 100), (650, 80), (705, 105)]:
        a.line([(bx, by), (bx + 10, by - 6), (bx + 20, by)], (46, 48, 58), 2)
    a.finish(OUT / "origins" / "origin_middle_class.webp")


def origin_wealthy():
    a = Art(seed=31)
    a.sky([(11, 17, 34), (42, 48, 77), (139, 102, 113), (236, 171, 112)])
    a.stars(50, 0, 180)
    a.horizon_glow(880, 470, 300, 100, (255, 190, 116), 110, 35)
    a.mountains(490, (33, 37, 56), 70)
    a.ground(500, (22, 31, 31))
    # Estate.
    a.rect((560, 235, 1030, 520), (62, 60, 66))
    a.poly([(520, 235), (795, 140), (1070, 235)], (45, 42, 48))
    for x in (585, 665, 745, 825, 905, 985):
        a.rect((x, 250, x + 18, 510), (75, 71, 73))
    for x in (610, 690, 770, 850, 930):
        a.window((x, 300, x + 36, 360), (255, 201, 129))
    a.rect((760, 400, 830, 520), (30, 28, 31))
    a.glow_ellipse((735, 380, 855, 540), (255, 188, 112), 22, 65)
    # Trees and fountain.
    for x, sc in [(120, 1.4), (300, 1.0), (1110, 1.4)]:
        a.tree(x, 650, sc, (26, 58, 47), (34, 28, 25))
    a.ellipse((450, 610, 690, 690), (53, 62, 66))
    a.ellipse((470, 618, 670, 672), (109, 139, 148))
    a.rect((560, 560, 580, 630), (69, 66, 64))
    a.glow_ellipse((520, 555, 620, 620), (180, 207, 205), 12, 45)
    # Car and gate.
    a.car(60, 655, (39, 43, 53), 0.95)
    a.window((150, 620, 220, 655), (43, 62, 80), glow=False)
    for x in range(0, 330, 30):
        a.line([(x, 520), (x, 620)], (24, 28, 33), 3)
    a.line([(0, 520), (330, 520)], (24, 28, 33), 3)
    a.line([(0, 560), (330, 560)], (24, 28, 33), 2)
    # Path lights.
    for x in range(380, 1150, 80):
        a.ellipse((x - 4, 660, x + 4, 668), (238, 190, 122))
        a.ellipse((x - 22, 638, x + 22, 672), (70, 63, 48))
    a.finish(OUT / "origins" / "origin_wealthy.webp")


def career_technology():
    a = Art(seed=41)
    a.sky([(13, 18, 31), (23, 33, 52)])
    a.rect((0, 0, 1200, 720), (19, 25, 38))
    a.rect((0, 560, 1200, 720), (26, 28, 34))
    # Window city.
    a.rect((60, 90, 620, 470), (12, 18, 31))
    a.skyline(455, (23, 35, 55), 30, 170, (244, 192, 113), 0.4)
    a.line([(60, 280), (620, 280)], (54, 66, 84), 4)
    a.line([(320, 90), (320, 470)], (54, 66, 84), 4)
    # Desk and monitors.
    a.rect((0, 535, 1200, 570), (51, 43, 38))
    a.rect((100, 570, 1100, 720), (30, 28, 30))
    for x, w in [(185, 240), (455, 240)]:
        a.rect((x, 245, x + w, 465), (16, 21, 27), 8)
        a.rect((x + 10, 255, x + w - 10, 455), (13, 34, 39), 4)
        for i in range(7):
            a.line([(x + 24, 280 + i * 22), (x + 30 + (i * 27) % 120, 280 + i * 22)], (76, 192, 160), 2)
        a.glow_rect((x, 245, x + w, 465), (70, 180, 160), 22, 45, 5)
    a.rect((440, 465, 500, 570), (26, 29, 36))
    a.rect((280, 500, 670, 535), (19, 23, 30))
    a.line([(402, 500), (402, 470)], (26, 30, 38), 6)
    a.line([(300, 270), (300, 480)], (29, 34, 44), 3)
    # Chair, lamp, plant, coffee.
    a.ellipse((700, 505, 890, 580), (28, 32, 40))
    a.rect((790, 430, 850, 550), (32, 36, 45), 10)
    a.lamp(945, 535, 130, (255, 198, 126))
    a.plant(1090, 680, 1.4)
    a.ellipse((690, 500, 730, 535), (212, 191, 162))
    a.glow_ellipse((680, 480, 750, 550), (255, 207, 146), 10, 30)
    a.finish(OUT / "careers" / "career_technology.webp")


def career_business():
    a = Art(seed=43)
    a.sky([(12, 18, 30), (25, 35, 53)])
    a.rect((0, 0, 1200, 720), (24, 29, 40))
    a.rect((0, 500, 1200, 720), (39, 35, 36))
    # Panoramic windows.
    for i in range(4):
        x = 40 + i * 285
        a.rect((x, 80, x + 260, 430), (12, 20, 34), 4)
        a.skyline(420, (25, 38, 59), 35, 160, (248, 190, 112), 0.36)
        a.line([(x, 255), (x + 260, 255)], (64, 72, 88), 4)
    # Pendant lights.
    for x in (250, 480, 710, 940):
        a.line([(x, 0), (x, 120)], (35, 36, 43), 2)
        a.ellipse((x - 28, 120, x + 28, 160), (42, 38, 36))
        a.glow_ellipse((x - 60, 150, x + 60, 260), (255, 198, 124), 22, 60)
    # Table and silhouettes.
    a.poly([(120, 520), (1080, 520), (1140, 620), (60, 620)], (54, 48, 45))
    a.rect((60, 620, 1140, 660), (32, 31, 32))
    for x in [280, 620, 920]:
        a.ellipse((x - 40, 470, x + 40, 540), (28, 29, 35))
    a.person(250, 560, 1.2, (20, 22, 28))
    a.person(930, 565, 1.25, (20, 22, 28), -1)
    a.rect((560, 500, 700, 530), (227, 181, 115), 3)
    a.line([(600, 500), (610, 470), (640, 470), (650, 500)], (54, 54, 56), 2)
    a.finish(OUT / "careers" / "career_business.webp")


def career_finance():
    a = Art(seed=47)
    a.sky([(8, 14, 27), (23, 35, 57)])
    a.rect((0, 0, 1200, 720), (16, 22, 34))
    a.rect((0, 510, 1200, 720), (24, 27, 34))
    # Window sunrise.
    a.rect((60, 60, 1140, 420), (17, 26, 44))
    a.horizon_glow(990, 390, 210, 80, (255, 185, 107), 120, 30)
    a.skyline(390, (23, 33, 50), 35, 150, (248, 190, 112), 0.34)
    # Chart on glass.
    pts = [(160, 330), (290, 280), (420, 300), (560, 210), (700, 240), (840, 150), (1040, 195)]
    a.line(pts, (100, 218, 187), 4)
    a.line([(150, 250), (150, 400), (1070, 400)], (73, 90, 108), 2)
    for i, p in enumerate(pts[1:-1]):
        a.ellipse((p[0] - 4, p[1] - 4, p[0] + 4, p[1] + 4), (162, 236, 211))
    # Desk and papers.
    a.rect((0, 540, 1200, 720), (43, 39, 36))
    a.rect((120, 560, 460, 700), (223, 216, 195), 3)
    for y in range(585, 690, 18):
        a.line([(145, y), (430, y)], (116, 112, 104), 1)
    a.rect((760, 570, 1060, 700), (31, 44, 52), 3)
    a.line([(790, 620), (1030, 620)], (90, 184, 159), 2)
    a.line([(790, 650), (960, 650)], (90, 184, 159), 2)
    a.lamp(1090, 540, 120, (255, 197, 124))
    a.finish(OUT / "careers" / "career_finance.webp")


def career_creative():
    a = Art(seed=53)
    a.sky([(19, 20, 36), (32, 31, 47)])
    a.rect((0, 0, 1200, 720), (29, 28, 40))
    a.rect((0, 540, 1200, 720), (48, 39, 40))
    # Studio windows.
    a.rect((60, 70, 480, 460), (18, 24, 38))
    a.skyline(450, (30, 38, 54), 30, 140, (246, 190, 112), 0.28)
    a.line([(270, 70), (270, 460)], (58, 55, 62), 4)
    a.line([(60, 265), (480, 265)], (58, 55, 62), 4)
    # Easel + canvas.
    a.line([(700, 230), (620, 620)], (33, 27, 26), 5)
    a.line([(700, 230), (800, 620)], (33, 27, 26), 5)
    a.line([(680, 520), (730, 460), (780, 520)], (33, 27, 26), 4)
    a.rect((600, 230, 880, 500), (223, 209, 187), 4)
    a.rect((620, 250, 860, 480), (41, 51, 58), 2)
    a.poly([(640, 450), (740, 300), (850, 450)], (215, 140, 93))
    a.ellipse((770, 290, 820, 340), (238, 195, 121))
    a.rect((620, 470, 860, 480), (215, 140, 93))
    # Desk supplies.
    a.rect((80, 550, 500, 600), (59, 46, 43))
    for i, col in enumerate([CORAL, GOLD, TEAL, PLUM, IVORY]):
        a.rect((120 + i * 55, 500, 160 + i * 55, 550), col, 6)
    a.rect((420, 480, 520, 520), (224, 216, 195), 3)
    a.lamp(1040, 560, 150, (255, 194, 119))
    a.plant(1100, 680, 1.2)
    a.finish(OUT / "careers" / "career_creative.webp")


def career_service():
    a = Art(seed=59)
    a.sky([(27, 24, 27), (48, 38, 35)])
    a.rect((0, 0, 1200, 720), (43, 34, 32))
    a.rect((0, 80, 1200, 400), (64, 48, 41))
    # Window street.
    a.rect((80, 100, 520, 380), (23, 31, 42), 3)
    a.person(190, 370, 0.9, (18, 22, 30))
    a.person(300, 370, 0.8, (18, 22, 30))
    a.lamp(450, 380, 130, (255, 195, 120))
    # Pendant lights.
    for x in (650, 820, 990):
        a.line([(x, 0), (x, 95)], (30, 27, 27), 2)
        a.ellipse((x - 34, 95, x + 34, 130), (41, 34, 30))
        a.glow_ellipse((x - 70, 120, x + 70, 230), (255, 191, 110), 20, 70)
    # Counter and espresso machine.
    a.rect((0, 470, 1200, 560), (91, 64, 48))
    a.rect((0, 560, 1200, 720), (54, 41, 36))
    a.rect((700, 380, 960, 500), (38, 38, 40), 10)
    a.rect((720, 400, 940, 430), (26, 29, 31), 3)
    a.rect((750, 435, 790, 500), (142, 137, 128), 3)
    a.rect((830, 430, 930, 500), (29, 31, 33), 6)
    a.ellipse((865, 410, 895, 440), (223, 201, 168))
    a.rect((560, 500, 690, 535), (211, 193, 161), 4)
    a.glow_ellipse((680, 480, 760, 560), (255, 195, 120), 16, 35)
    # Plants / chalkboard.
    a.rect((1040, 150, 1170, 400), (33, 31, 31), 4)
    a.rect((1052, 162, 1158, 388), (28, 44, 39), 2)
    a.line([(1070, 200), (1140, 200)], (226, 218, 195), 2)
    a.line([(1070, 225), (1120, 225)], (226, 218, 195), 2)
    a.plant(1110, 690, 1.4)
    a.plant(80, 680, 1.1)
    a.finish(OUT / "careers" / "career_service.webp")


def career_entrepreneurship():
    a = Art(seed=61)
    a.sky([(8, 12, 23), (20, 25, 43)])
    a.rect((0, 0, 1200, 720), (13, 17, 28))
    # Stage.
    a.glow_ellipse((600, 220, 1080, 660), (241, 187, 110), 45, 80)
    a.poly([(80, 580), (1120, 580), (1200, 720), (0, 720)], (29, 30, 37))
    # Screen.
    a.rect((330, 90, 880, 470), (18, 22, 31), 8)
    a.rect((346, 106, 864, 454), (23, 45, 58), 3)
    a.line([(410, 280), (520, 210), (620, 260), (760, 150)], (92, 213, 177), 5)
    a.ellipse((402, 272, 418, 288), (162, 236, 211))
    a.ellipse((752, 142, 768, 158), (162, 236, 211))
    a.rect((450, 330, 760, 350), (78, 91, 104), 3)
    a.rect((450, 365, 680, 385), (78, 91, 104), 3)
    # Speaker.
    a.person(1020, 620, 1.65, (8, 11, 17), -1)
    a.line([(1050, 520), (1120, 450)], (11, 14, 21), 7)
    # Audience.
    for x in range(130, 1150, 95):
        a.ellipse((x - 28, 580, x + 28, 630), (10, 13, 21))
        a.rect((x - 34, 620, x + 34, 700), (10, 13, 21), 10)
    a.finish(OUT / "careers" / "career_entrepreneurship.webp")


def business_agency():
    a = Art(seed=71)
    a.sky([(13, 20, 34), (25, 36, 54)])
    a.rect((0, 0, 1200, 720), (24, 30, 40))
    a.rect((0, 520, 1200, 720), (46, 40, 38))
    a.rect((40, 70, 1160, 440), (13, 21, 35))
    a.skyline(430, (26, 38, 57), 35, 170, (246, 190, 113), 0.36)
    for x in (250, 560, 870):
        a.rect((x, 500, x + 230, 525), (57, 47, 41))
        a.rect((x + 25, 400, x + 120, 500), (22, 29, 37), 4)
        a.rect((x + 30, 407, x + 115, 493), (17, 39, 43), 2)
        for i in range(4):
            a.line([(x + 43, 425 + i * 15), (x + 80, 425 + i * 15)], (83, 195, 164), 2)
        a.ellipse((x + 145, 445, x + 205, 505), (39, 43, 50))
    for x in (430, 740, 1050):
        a.plant(x, 690, 1.2)
    for x in (300, 620, 940):
        a.line([(x, 0), (x, 100)], (37, 36, 39), 2)
        a.ellipse((x - 30, 100, x + 30, 135), (36, 35, 37))
        a.glow_ellipse((x - 55, 120, x + 55, 220), (255, 193, 120), 20, 50)
    a.finish(OUT / "businesses" / "business_freelance_agency.webp")


def business_retail():
    a = Art(seed=73)
    a.sky([(14, 20, 34), (35, 33, 48), (77, 56, 65)])
    a.stars(30, 0, 150)
    a.rect((0, 420, 1200, 720), (28, 29, 35))
    # Storefront.
    a.rect((150, 170, 1050, 650), (48, 41, 40))
    a.poly([(120, 170), (600, 100), (1080, 170)], (68, 48, 43))
    for i in range(8):
        x = 185 + i * 108
        a.poly([(x, 175), (x + 54, 175), (x + 42, 245), (x + 12, 245)], (213, 143, 91) if i % 2 == 0 else (235, 224, 201))
    # Display windows.
    for x in (210, 610):
        a.rect((x, 270, x + 300, 520), (19, 26, 36), 4)
        a.rect((x + 12, 282, x + 288, 508), (112, 137, 128), 2)
        for shelf in range(3):
            a.line([(x + 30, 350 + shelf * 50), (x + 270, 350 + shelf * 50)], (54, 49, 43), 3)
            for j in range(5):
                col = [CORAL, GOLD, TEAL, IVORY, PLUM][(shelf + j) % 5]
                a.rect((x + 40 + j * 45, 320 + shelf * 50, x + 68 + j * 45, 348 + shelf * 50), col, 3)
        a.glow_rect((x + 12, 282, x + 288, 508), (245, 190, 118), 18, 35, 2)
    a.rect((500, 530, 700, 650), (30, 27, 29))
    a.rect((520, 550, 680, 650), (47, 70, 64), 2)
    # Sign.
    a.glow_rect((430, 125, 760, 195), (246, 196, 126), 20, 65, 5)
    a.rect((438, 133, 752, 187), (38, 29, 27), 4)
    for i in range(5):
        a.rect((465 + i * 52, 151, 495 + i * 52, 169), (238, 218, 180), 2)
    # People, lamp, plants.
    a.person(105, 690, 1.2, (12, 16, 24))
    a.person(1110, 680, 1.1, (12, 16, 24), -1)
    a.lamp(80, 650, 200)
    a.plant(1010, 690, 1.0)
    a.finish(OUT / "businesses" / "business_retail_store.webp")


def business_startup():
    a = Art(seed=79)
    a.sky([(9, 14, 25), (18, 27, 43)])
    a.rect((0, 0, 1200, 720), (22, 27, 37))
    a.rect((0, 540, 1200, 720), (38, 35, 34))
    a.rect((50, 80, 1150, 430), (15, 23, 37))
    a.skyline(420, (26, 38, 57), 40, 170, (244, 190, 114), 0.33)
    # Whiteboard.
    a.rect((70, 120, 520, 430), (221, 219, 207), 4)
    for i in range(4):
        a.line([(100 + i * 15, 180 + i * 50), (260 + i * 35, 150 + i * 50)], (55, 98, 99), 2)
    a.ellipse((340, 200, 440, 300), None) if False else None
    a.arc((360, 200, 450, 290), 0, 360, (207, 139, 93), 3)
    a.line([(400, 160), (400, 330)], (207, 139, 93), 2)
    # Monitors and desk.
    a.rect((650, 480, 1130, 520), (57, 48, 42))
    for x in (720, 900):
        a.rect((x, 330, x + 150, 465), (18, 23, 30), 5)
        a.rect((x + 8, 338, x + 142, 457), (17, 42, 45), 2)
        for i in range(4):
            a.line([(x + 20, 360 + i * 18), (x + 60 + i * 15, 360 + i * 18)], (88, 198, 164), 2)
    # Beanbags and table.
    a.ellipse((160, 590, 390, 710), (58, 46, 70))
    a.ellipse((220, 600, 340, 700), (71, 55, 86))
    a.ellipse((900, 620, 1120, 720), (49, 67, 62))
    a.rect((520, 590, 700, 615), (61, 49, 43))
    a.rect((560, 615, 660, 690), (31, 29, 30))
    # String lights.
    for i in range(6):
        x = 580 + i * 100
        a.ellipse((x - 4, 90 + int(math.sin(i) * 16), x + 4, 100 + int(math.sin(i) * 16)), (255, 205, 137))
        a.glow_ellipse((x - 30, 60, x + 30, 130), (255, 195, 120), 14, 30)
    a.finish(OUT / "businesses" / "business_software_startup.webp")


def property_studio():
    a = Art(seed=91)
    a.sky([(13, 18, 30), (24, 32, 48)])
    a.rect((0, 0, 1200, 720), (30, 30, 38))
    a.rect((0, 520, 1200, 720), (48, 40, 38))
    a.rect((60, 80, 600, 480), (20, 29, 44))
    a.skyline(470, (30, 42, 62), 40, 170, (246, 190, 114), 0.35)
    a.line([(330, 80), (330, 480)], (55, 50, 49), 6)
    # Bed, desk, kitchenette.
    a.rect((70, 430, 430, 580), (63, 53, 55), 10)
    a.rect((90, 400, 220, 460), (211, 200, 183), 12)
    a.rect((250, 400, 380, 460), (57, 79, 85), 12)
    a.rect((430, 390, 640, 430), (57, 47, 42))
    a.rect((450, 430, 480, 580), (37, 33, 33))
    a.rect((590, 430, 620, 580), (37, 33, 33))
    a.rect((470, 340, 550, 390), (19, 25, 32), 3)
    a.rect((780, 300, 1120, 370), (60, 47, 39))
    a.rect((790, 370, 1110, 590), (44, 40, 39))
    a.rect((820, 230, 1000, 300), (72, 55, 42))
    a.rect((1030, 230, 1090, 300), (52, 66, 64))
    a.lamp(1100, 600, 150, (255, 195, 123))
    a.plant(700, 680, 1.0)
    a.finish(OUT / "properties" / "property_studio.webp")


def property_apartment():
    a = Art(seed=97)
    a.sky([(20, 27, 44), (35, 43, 63)])
    a.rect((0, 0, 1200, 720), (41, 42, 50))
    a.rect((0, 540, 1200, 720), (58, 47, 43))
    a.rect((30, 60, 1170, 480), (21, 31, 46))
    a.skyline(470, (32, 44, 64), 40, 200, (246, 194, 120), 0.36)
    a.line([(600, 60), (600, 480)], (66, 56, 52), 7)
    a.line([(30, 280), (1170, 280)], (66, 56, 52), 5)
    # Sofa, table, rug, shelves.
    a.ellipse((80, 590, 660, 710), (55, 44, 46))
    a.rect((140, 500, 610, 620), (44, 63, 67), 20)
    a.rect((120, 540, 180, 650), (36, 54, 59), 12)
    a.rect((570, 540, 630, 650), (36, 54, 59), 12)
    for x in (220, 310, 400, 490):
        a.rect((x, 500, x + 75, 550), (79, 99, 100), 10)
    a.rect((720, 560, 1040, 610), (61, 47, 40), 5)
    a.rect((760, 610, 790, 690), (38, 33, 32))
    a.rect((970, 610, 1000, 690), (38, 33, 32))
    a.rect((1060, 200, 1140, 430), (44, 35, 33))
    for y in range(230, 420, 55):
        a.line([(1060, y), (1140, y)], (31, 28, 28), 3)
    a.plant(x=1130, y=690, scale=1.1)
    a.lamp(760, 560, 100, (255, 197, 125))
    a.finish(OUT / "properties" / "property_city_apartment.webp")


def property_house():
    a = Art(seed=101)
    a.sky([(25, 34, 57), (91, 87, 112), (220, 156, 119)])
    a.horizon_glow(300, 440, 220, 80, (255, 190, 120), 110, 34)
    a.skyline(460, (42, 50, 66), 35, 100, (240, 190, 118), 0.18)
    a.ground(450, (37, 50, 43))
    a.house(480, 570, 480, 210, (74, 67, 64), (51, 43, 42), (255, 206, 137))
    a.window((540, 400, 640, 500), (255, 206, 137))
    a.window((800, 400, 900, 500), (255, 206, 137))
    a.rect((680, 470, 760, 570), (42, 35, 33))
    a.glow_ellipse((660, 450, 780, 580), (255, 190, 115), 20, 45)
    a.tree(160, 660, 1.45, (35, 70, 55))
    a.tree(1060, 650, 1.1, (31, 62, 50))
    # Swing.
    a.line([(560, 470), (560, 620)], (43, 37, 33), 4)
    a.line([(700, 470), (700, 620)], (43, 37, 33), 4)
    a.line([(550, 470), (710, 470)], (43, 37, 33), 4)
    a.line([(600, 470), (600, 570)], (80, 69, 59), 2)
    a.line([(660, 470), (660, 570)], (80, 69, 59), 2)
    a.rect((595, 570, 665, 585), (80, 69, 59), 3)
    for x in range(0, 1200, 22):
        a.ellipse((x, 690, x + 38, 726), (41, 67, 50))
    a.finish(OUT / "properties" / "property_family_house.webp")


def property_duplex():
    a = Art(seed=103)
    a.sky([(17, 26, 44), (52, 61, 89), (200, 150, 118)])
    a.stars(30, 0, 160)
    a.horizon_glow(950, 430, 220, 80, (255, 191, 121), 100, 30)
    a.ground(460, (39, 54, 45))
    # Modern duplex.
    a.rect((420, 240, 980, 560), (63, 66, 70))
    a.rect((460, 180, 940, 300), (50, 54, 60))
    a.rect((500, 310, 900, 560), (70, 73, 77))
    for x in (540, 660, 780, 860):
        a.window((x, 330, x + 80, 430), (255, 207, 139))
    for x in (500, 730):
        a.window((x, 470, x + 130, 560), (255, 205, 137))
    a.rect((680, 500, 750, 560), (35, 31, 30))
    # Pool + patio.
    a.rect((90, 580, 400, 680), (43, 62, 67), 8)
    a.rect((100, 590, 390, 670), (61, 112, 112), 4)
    for i in range(7):
        a.line([(120, 605 + i * 8), (360, 605 + i * 8)], (109, 170, 163), 1)
    a.rect((440, 560, 960, 620), (83, 73, 65))
    a.rect((470, 620, 930, 655), (48, 47, 46))
    a.tree(160, 620, 1.0, (33, 71, 53))
    a.tree(1080, 650, 1.25, (29, 61, 46))
    a.plant(1000, 680, 1.0)
    a.finish(OUT / "properties" / "property_garden_duplex.webp")


def property_estate():
    a = Art(seed=107)
    a.sky([(9, 15, 30), (36, 43, 69), (156, 111, 114), (237, 178, 120)])
    a.stars(60, 0, 170)
    a.horizon_glow(510, 470, 320, 110, (255, 194, 124), 110, 36)
    a.mountains(500, (33, 38, 55), 60)
    a.ground(500, (27, 42, 34))
    # Manor.
    a.rect((350, 250, 900, 560), (70, 67, 68))
    a.poly([(320, 250), (625, 150), (930, 250)], (48, 45, 48))
    for x in (390, 470, 550, 700, 780, 860):
        a.rect((x, 270, x + 18, 550), (79, 75, 74))
    for x in (420, 500, 720, 800):
        a.window((x, 310, x + 50, 390), (255, 206, 136))
    a.rect((590, 430, 670, 560), (33, 30, 31))
    a.glow_ellipse((570, 410, 690, 580), (255, 187, 113), 22, 50)
    # Cypress.
    for x, sc in [(120, 1.1), (230, 0.8), (1050, 1.2), (1130, 0.9)]:
        a.poly([(x, 650), (x - 34 * sc, 650), (x - 18 * sc, 250), (x, 190), (x + 18 * sc, 250), (x + 34 * sc, 650)], (22, 53, 42))
    # Driveway and fountain.
    a.poly([(600, 650), (700, 650), (1000, 720), (300, 720)], (56, 51, 48))
    a.ellipse((980, 650, 1180, 710), (46, 56, 58))
    a.ellipse((995, 657, 1165, 700), (100, 132, 139))
    a.rect((1060, 610, 1080, 665), (73, 68, 64))
    a.glow_ellipse((1020, 590, 1120, 660), (183, 211, 209), 10, 40)
    a.finish(OUT / "properties" / "property_country_estate.webp")


# Event scenes ----------------------------------------------------------------
def event_opportunity():
    a = Art(seed=201)
    a.sky([(12, 18, 33), (43, 50, 81), (158, 111, 113), (237, 174, 118)])
    a.stars(35, 0, 170)
    a.horizon_glow(900, 430, 250, 100, (255, 189, 118), 110, 34)
    a.skyline(470, (28, 36, 54), 40, 160, (247, 191, 114), 0.32)
    a.ground(460, (24, 31, 38))
    # Rooftop cafe.
    a.rect((0, 560, 1200, 720), (43, 37, 36))
    a.line([(0, 560), (1200, 560)], (90, 65, 51), 5)
    a.ellipse((380, 585, 760, 655), (73, 58, 48))
    a.rect((570, 620, 600, 700), (47, 38, 34))
    a.rect((540, 585, 600, 620), (208, 185, 151), 3)
    a.ellipse((640, 570, 700, 610), (211, 188, 152))
    a.glow_ellipse((520, 560, 720, 680), (255, 195, 120), 18, 40)
    a.person(450, 570, 1.25, (15, 18, 25))
    a.person(740, 570, 1.2, (15, 18, 25), -1)
    for x in (140, 980):
        a.line([(x, 0), (x, 80)], (33, 33, 38), 2)
        a.ellipse((x - 26, 80, x + 26, 112), (41, 35, 32))
        a.glow_ellipse((x - 60, 100, x + 60, 200), (255, 190, 115), 16, 50)
    a.finish(OUT / "events" / "event_opportunity.webp")


def event_family():
    a = Art(seed=211)
    a.sky([(27, 22, 24), (54, 40, 36)])
    a.rect((0, 0, 1200, 720), (55, 42, 37))
    a.rect((0, 540, 1200, 720), (67, 49, 40))
    a.window((80, 110, 460, 380), (18, 27, 41))
    a.skyline(370, (32, 42, 58), 30, 120, (245, 193, 121), 0.24)
    # Kitchen.
    a.rect((520, 150, 1150, 450), (80, 59, 47))
    for i in range(4):
        a.rect((560 + i * 140, 180, 680 + i * 140, 260), (60, 44, 37), 4)
        a.line([(570 + i * 140, 270), (670 + i * 140, 270)], (43, 35, 31), 5)
    a.rect((540, 420, 1150, 460), (112, 86, 62))
    # Table and family.
    a.ellipse((180, 560, 1020, 715), (79, 58, 45))
    a.rect((350, 620, 380, 710), (49, 39, 34))
    a.rect((820, 620, 850, 710), (49, 39, 34))
    for x, sc in [(330, 1.1), (590, 0.9), (850, 1.0)]:
        a.person(x, 580, sc, (24, 20, 22), 1)
    for x in (430, 690, 940):
        a.ellipse((x, 555, x + 55, 580), (213, 193, 158))
    a.glow_ellipse((240, 480, 980, 700), (255, 198, 128), 24, 26)
    a.lamp(1070, 450, 200, (255, 195, 122))
    a.finish(OUT / "events" / "event_family.webp")


def event_health():
    a = Art(seed=223)
    a.sky([(7, 12, 23), (18, 28, 45), (57, 69, 87)])
    a.rect((0, 0, 1200, 720), (24, 30, 40))
    a.rect((0, 540, 1200, 720), (40, 38, 40))
    a.rect((180, 80, 820, 500), (17, 26, 40), 4)
    a.rain(240, 70)
    a.skyline(490, (24, 36, 54), 40, 150, (129, 158, 157), 0.16)
    a.person(620, 600, 1.6, (10, 13, 20), -1)
    a.rect((880, 380, 1120, 430), (57, 46, 40))
    a.ellipse((930, 340, 1010, 400), (215, 195, 162))
    a.glow_ellipse((900, 330, 1050, 450), (255, 191, 116), 22, 30)
    a.plant(1050, 690, 1.3)
    # Rain drops on glass.
    for _ in range(45):
        x, y = a.rng.uniform(200, 800), a.rng.uniform(100, 480)
        a.ellipse((x, y, x + 3, y + 10), rgba((160, 180, 194), 60))
    a.finish(OUT / "events" / "event_health.webp")


def event_competition():
    a = Art(seed=227)
    a.sky([(10, 15, 28), (28, 30, 47)])
    a.rect((0, 0, 1200, 720), (32, 31, 38))
    a.rect((0, 470, 1200, 720), (31, 32, 37))
    # Two shops.
    a.rect((60, 180, 540, 600), (48, 42, 41))
    a.rect((660, 140, 1140, 600), (65, 47, 44))
    for x in (120, 310):
        a.rect((x, 270, x + 160, 470), (20, 26, 35), 4)
        a.glow_rect((x, 270, x + 160, 470), (238, 183, 112), 18, 30, 3)
    a.glow_rect((690, 200, 1100, 300), (232, 95, 82), 28, 90, 7)
    a.rect((720, 220, 1070, 280), (54, 24, 27), 5)
    for i in range(5):
        a.rect((750 + i * 58, 240, 785 + i * 58, 258), (255, 169, 135), 2)
    a.person(170, 680, 1.2, (13, 16, 23))
    a.person(1010, 680, 1.15, (13, 16, 23), -1)
    a.lamp(590, 650, 190)
    a.finish(OUT / "events" / "event_competition.webp")


def event_celebration():
    a = Art(seed=229)
    a.sky([(9, 14, 28), (28, 38, 63), (81, 64, 94)])
    a.stars(80, 0, 280)
    a.horizon_glow(590, 420, 430, 160, (255, 190, 118), 80, 40)
    a.skyline(490, (20, 28, 45), 50, 190, (239, 185, 112), 0.48)
    a.rect((0, 560, 1200, 720), (35, 31, 36))
    # String lights.
    for i in range(10):
        x = 60 + i * 120
        y = 80 + int(math.sin(i * 1.2) * 45)
        a.ellipse((x - 4, y - 4, x + 4, y + 4), (255, 212, 145))
        a.glow_ellipse((x - 30, y - 30, x + 30, y + 30), (255, 194, 116), 13, 35)
    # People dancing / celebrating.
    for x, sc, col in [(300, 1.2, (13, 17, 25)), (520, 1.3, (16, 18, 26)), (760, 1.15, (12, 16, 24)), (980, 1.0, (14, 18, 26))]:
        a.person(x, 650, sc, col)
        a.arc((x - 40, 480, x + 40, 570), 200, 340, col, 5)
    a.finish(OUT / "events" / "event_celebration.webp")


def event_setback():
    a = Art(seed=233)
    a.sky([(8, 12, 22), (18, 25, 39)])
    a.rect((0, 0, 1200, 720), (25, 29, 37))
    a.rect((0, 520, 1200, 720), (36, 33, 34))
    a.rect((70, 80, 720, 470), (14, 21, 34), 4)
    a.rain(220, 80)
    a.skyline(460, (22, 33, 49), 40, 160, (113, 137, 139), 0.16)
    # Desk and spilled coffee.
    a.rect((0, 540, 1200, 720), (53, 42, 37))
    a.rect((620, 470, 1100, 520), (61, 48, 41))
    a.ellipse((810, 500, 900, 550), (47, 35, 31))
    a.ellipse((830, 505, 880, 530), (112, 77, 57))
    a.rect((1000, 500, 1060, 550), (224, 215, 193), 2)
    a.person(470, 620, 1.4, (10, 13, 20))
    a.glow_ellipse((980, 480, 1080, 560), (255, 196, 122), 20, 40)
    a.lamp(1120, 520, 150, (255, 193, 120))
    a.finish(OUT / "events" / "event_setback.webp")


def event_training():
    a = Art(seed=239)
    a.sky([(11, 16, 29), (23, 32, 49)])
    a.rect((0, 0, 1200, 720), (28, 30, 40))
    a.rect((0, 530, 1200, 720), (52, 41, 37))
    a.rect((100, 100, 500, 420), (17, 24, 37), 3)
    a.skyline(410, (26, 37, 55), 30, 140, (244, 188, 114), 0.3)
    # Desk / books.
    a.rect((0, 540, 1200, 720), (57, 45, 39))
    a.rect((280, 470, 660, 540), (25, 29, 35), 4)
    a.rect((300, 480, 640, 525), (18, 39, 42), 2)
    for i in range(5):
        a.line([(320, 495 + i * 6), (610, 495 + i * 6)], (82, 190, 160), 2)
    for i, col in enumerate([(181, 82, 69), (56, 94, 91), (217, 172, 102), (83, 74, 110)]):
        a.rect((720 + i * 26, 470 - i * 8, 940 + i * 26, 540 - i * 8), col, 2)
    a.lamp(1030, 540, 130, (255, 196, 122))
    a.plant(1100, 690, 1.1)
    a.finish(OUT / "events" / "event_training.webp")


def event_property():
    a = Art(seed=241)
    a.sky([(13, 17, 29), (34, 33, 44)])
    a.rect((0, 0, 1200, 720), (44, 38, 38))
    a.rect((0, 520, 1200, 720), (62, 48, 40))
    # Blueprint / keys on desk.
    a.rect((100, 160, 1100, 560), (222, 211, 188), 3)
    for x in range(160, 1050, 80):
        a.line([(x, 190), (x, 530)], (109, 137, 137), 1)
    for y in range(200, 540, 70):
        a.line([(130, y), (1070, y)], (109, 137, 137), 1)
    a.rect((300, 280, 800, 460), (206, 194, 171), 2)
    a.line([(300, 280), (800, 280), (800, 460), (300, 460), (300, 280)], (61, 83, 83), 3)
    a.rect((430, 340, 520, 430), (175, 162, 141), 2)
    # Keys.
    a.arc((850, 450, 920, 510), 0, 360, (207, 166, 93), 5)
    a.arc((865, 465, 905, 495), 0, 360, (60, 47, 36), 4)
    a.rect((915, 475, 1030, 488), (207, 166, 93), 2)
    a.rect((990, 475, 1005, 505), (207, 166, 93), 2)
    a.glow_ellipse((820, 430, 1040, 540), (255, 198, 124), 20, 38)
    a.finish(OUT / "events" / "event_property.webp")


def event_employee():
    a = Art(seed=251)
    a.sky([(14, 19, 31), (27, 36, 51)])
    a.rect((0, 0, 1200, 720), (34, 35, 44))
    a.rect((0, 520, 1200, 720), (45, 39, 37))
    a.rect((50, 80, 1150, 440), (18, 27, 42), 3)
    a.skyline(430, (28, 40, 59), 40, 160, (247, 191, 115), 0.33)
    # Meeting table.
    a.ellipse((170, 540, 1040, 700), (73, 58, 47))
    a.rect((570, 610, 610, 710), (44, 36, 33))
    for x in (320, 560, 820):
        a.person(x, 580, 1.0, (20, 21, 27))
    a.rect((520, 500, 760, 540), (218, 206, 182), 3)
    for y in (515, 528):
        a.line([(545, y), (735, y)], (119, 115, 106), 1)
    a.lamp(1040, 540, 120, (255, 197, 124))
    a.finish(OUT / "events" / "event_employee.webp")


# Avatars & badges ------------------------------------------------------------
def avatar(name, skin, hair, shirt, bg, seed):
    a = Art(512, 512, bg, seed)
    # Soft studio background with bokeh.
    a.sky([bg, (max(bg[0]-8, 0), max(bg[1]-8, 0), max(bg[2]-8, 0))])
    for i in range(7):
        x = 50 + i * 72
        y = 90 + int(math.sin(i * 2.1) * 45)
        r = 38 + (i % 3) * 18
        a.ellipse((x - r, y - r, x + r, y + r), (bg[0] + 18, bg[1] + 14, bg[2] + 12))
    a.glow_ellipse((80, 40, 432, 470), (255, 190, 116), 38, 55)
    a.ellipse((64, 40, 448, 470), (20, 24, 33))
    # Shoulders / clothing.
    a.poly([(34, 512), (94, 372), (170, 342), (342, 342), (418, 372), (478, 512)], shirt)
    a.poly([(94, 372), (170, 342), (256, 390), (342, 342), (418, 372), (390, 512), (122, 512)], (shirt[0] + 7, shirt[1] + 7, shirt[2] + 7))
    a.poly([(202, 342), (256, 390), (310, 342), (296, 322), (216, 322)], skin)
    # Neck.
    a.rect((214, 292, 298, 370), skin)
    a.rect((214, 292, 240, 352), (max(skin[0]-24, 0), max(skin[1]-18, 0), max(skin[2]-14, 0)))
    # Head and ears.
    a.ellipse((156, 104, 356, 330), skin)
    a.ellipse((140, 206, 172, 262), skin)
    a.ellipse((340, 206, 372, 262), skin)
    a.poly([(170, 226), (186, 248), (168, 290), (156, 256)], (max(skin[0]-20, 0), max(skin[1]-14, 0), max(skin[2]-10, 0)))
    # Cheek/jaw shading.
    a.ellipse((180, 218, 230, 300), (max(skin[0]-8, 0), max(skin[1]-8, 0), max(skin[2]-4, 0)))
    # Hair.
    if hair == "short":
        a.poly([(148, 210), (150, 150), (180, 112), (250, 92), (320, 110), (362, 154), (366, 220), (344, 198), (330, 156), (286, 132), (220, 132), (180, 158), (158, 214)], (35, 28, 25))
        a.arc((148, 100, 366, 270), 185, 345, (58, 45, 39), 4)
    elif hair == "curly":
        for cx, cy, r in [(170, 144, 45), (208, 112, 50), (260, 94, 52), (312, 112, 48), (350, 150, 43), (154, 190, 34), (360, 194, 34)]:
            a.ellipse((cx - r, cy - r, cx + r, cy + r), (35, 27, 25))
        for cx, cy, r in [(202, 136, 30), (252, 116, 34), (304, 136, 30)]:
            a.ellipse((cx - r, cy - r, cx + r, cy + r), (57, 41, 34))
    elif hair == "long":
        a.ellipse((146, 96, 368, 200), (49, 34, 29))
        a.poly([(146, 168), (128, 380), (184, 430), (212, 300), (202, 196)], (49, 34, 29))
        a.poly([(368, 168), (386, 380), (330, 430), (302, 300), (312, 196)], (49, 34, 29))
        a.ellipse((168, 116, 338, 212), (66, 46, 38))
    elif hair == "bun":
        a.ellipse((152, 98, 362, 198), (42, 31, 27))
        a.ellipse((212, 38, 300, 126), (42, 31, 27))
        a.ellipse((222, 48, 290, 116), (60, 43, 34))
        a.arc((152, 100, 362, 260), 190, 350, (68, 49, 40), 4)
    elif hair == "wavy":
        a.poly([(148, 198), (142, 140), (184, 104), (244, 88), (316, 104), (360, 150), (366, 198), (330, 168), (302, 146), (256, 138), (206, 146), (174, 168)], (44, 31, 27))
        a.poly([(150, 168), (130, 300), (166, 342), (190, 250)], (44, 31, 27))
        a.poly([(362, 168), (382, 300), (346, 342), (322, 250)], (44, 31, 27))
    else:
        a.ellipse((150, 100, 362, 226), (29, 25, 24))
    # Features (minimal, editorial).
    brow = (48, 38, 34)
    a.line([(204, 206), (238, 200)], brow, 2.4)
    a.line([(278, 200), (312, 206)], brow, 2.4)
    a.arc((200, 208, 240, 230), 10, 170, (40, 32, 30), 2)
    a.arc((276, 208, 316, 230), 10, 170, (40, 32, 30), 2)
    a.line([(254, 218), (248, 264), (264, 270)], (max(skin[0]-36, 0), max(skin[1]-24, 0), max(skin[2]-18, 0)), 2)
    a.arc((224, 272, 290, 302), 20, 160, (146, 82, 73), 3)
    a.line([(234, 294), (282, 294)], (168, 96, 84), 1.4)
    # Earrings and rim light.
    a.ellipse((146, 255, 158, 275), (227, 177, 96))
    a.arc((150, 104, 364, 336), 300, 60, (255, 207, 148), 3.5)
    a.arc((156, 104, 356, 330), 130, 210, (255, 227, 186), 1.6)
    a.finish(OUT / "avatars" / f"{name}.webp", 92)


def badge(name, symbol, seed, color=GOLD):
    a = Art(360, 360, (9, 14, 25), seed)
    a.rect((0, 0, 360, 360), (9, 14, 25))
    a.glow_ellipse((50, 50, 310, 310), color, 30, 80)
    a.ellipse((48, 48, 312, 312), (24, 28, 38))
    a.ellipse((64, 64, 296, 296), (10, 15, 24))
    for i in range(3):
        a.arc((54 - i * 8, 54 - i * 8, 306 + i * 8, 306 + i * 8), 15, 150, color, 2)
        a.arc((54 - i * 8, 54 - i * 8, 306 + i * 8, 306 + i * 8), 195, 330, color, 2)
    cx, cy = 180, 180
    if symbol == "briefcase":
        a.rect((120, 150, 240, 235), color, 10)
        a.rect((160, 132, 200, 155), color, 4)
        a.rect((120, 190, 240, 198), (10, 15, 24), 0)
        a.rect((172, 185, 188, 205), (10, 15, 24), 3)
    elif symbol == "book":
        a.poly([(115, 135), (180, 155), (245, 135), (245, 235), (180, 255), (115, 235)], color)
        a.line([(180, 155), (180, 255)], (10, 15, 24), 4)
        for y in (180, 205):
            a.line([(135, y), (165, y + 8)], (10, 15, 24), 2)
            a.line([(195, y + 8), (225, y)], (10, 15, 24), 2)
    elif symbol == "cash":
        a.ellipse((115, 115, 245, 245), color)
        a.ellipse((132, 132, 228, 228), (10, 15, 24))
        a.rect((168, 155, 192, 225), color)
        a.line([(150, 180), (210, 180)], color, 4)
        a.line([(150, 205), (210, 205)], color, 4)
    elif symbol == "spark":
        a.poly([(180, 100), (196, 158), (250, 180), (196, 202), (180, 260), (164, 202), (110, 180), (164, 158)], color)
    elif symbol == "users":
        for x, y in [(140, 155), (220, 155)]:
            a.ellipse((x - 30, y - 30, x + 30, y + 30), color)
            a.arc((x - 50, y + 25, x + 50, y + 120), 180, 360, color, 9)
    elif symbol == "chart":
        a.rect((120, 200, 150, 250), color)
        a.rect((160, 170, 190, 250), color)
        a.rect((200, 130, 230, 250), color)
        a.line([(115, 255), (245, 255)], color, 4)
    elif symbol == "home":
        a.poly([(105, 190), (180, 120), (255, 190)], color)
        a.rect((130, 180, 230, 260), color)
        a.rect((170, 215, 195, 260), (10, 15, 24))
    elif symbol == "heart":
        a.ellipse((110, 120, 185, 195), color)
        a.ellipse((175, 120, 250, 195), color)
        a.poly([(110, 165), (250, 165), (180, 270)], color)
    elif symbol == "rings":
        a.arc((105, 135, 195, 225), 0, 360, color, 8)
        a.arc((165, 135, 255, 225), 0, 360, color, 8)
        a.poly([(180, 95), (192, 118), (168, 118)], color)
    elif symbol == "crown":
        a.poly([(110, 230), (120, 130), (155, 175), (180, 110), (205, 175), (240, 130), (250, 230)], color)
        a.rect((115, 240, 245, 258), color, 3)
    elif symbol == "rocket":
        a.poly([(180, 100), (215, 180), (205, 245), (155, 245), (145, 180)], color)
        a.ellipse((164, 160, 196, 195), (10, 15, 24))
        a.poly([(145, 210), (110, 255), (150, 245)], color)
        a.poly([(215, 210), (250, 255), (210, 245)], color)
    a.finish(OUT / "achievements" / f"{name}.webp", 90)


# Main ------------------------------------------------------------------------
def main():
    OUT.mkdir(parents=True, exist_ok=True)
    hero_life_path()
    origin_ordinary(); origin_struggling(); origin_middle_class(); origin_wealthy()
    career_technology(); career_business(); career_finance()
    career_creative(); career_service(); career_entrepreneurship()
    business_agency(); business_retail(); business_startup()
    property_studio(); property_apartment(); property_house()
    property_duplex(); property_estate()
    event_opportunity(); event_family(); event_health(); event_competition()
    event_celebration(); event_setback(); event_training(); event_property(); event_employee()
    portrait_specs = [
        ("avatar_01", (196, 140, 107), "short", (72, 52, 46), (35, 51, 60), 301),
        ("avatar_02", (151, 96, 68), "curly", (42, 61, 75), (55, 45, 63), 302),
        ("avatar_03", (224, 176, 137), "long", (75, 84, 111), (58, 50, 44), 303),
        ("avatar_04", (107, 70, 50), "bun", (65, 94, 84), (43, 44, 63), 304),
        ("avatar_05", (177, 121, 88), "short", (94, 69, 76), (31, 51, 51), 305),
        ("avatar_06", (132, 85, 61), "long", (70, 76, 97), (56, 42, 45), 306),
    ]
    for name, skin, hair, shirt, bg, seed in portrait_specs:
        avatar(name, skin, hair, shirt, bg, seed)
    badges = [
        ("badge_employed", "briefcase", 401), ("badge_practice", "book", 402),
        ("badge_payday", "cash", 403), ("badge_founder", "rocket", 404),
        ("badge_payroll", "users", 405), ("badge_sleeps", "chart", 406),
        ("badge_property", "home", 407), ("badge_romance", "heart", 408),
        ("badge_partner", "rings", 409), ("badge_six_figures", "crown", 410),
        ("badge_upgrade", "spark", 411), ("badge_life", "heart", 412),
        ("badge_portfolio", "briefcase", 413), ("badge_liquid", "cash", 414),
    ]
    for name, symbol, seed in badges:
        badge(name, symbol, seed)


if __name__ == "__main__":
    main()
