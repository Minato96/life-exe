#!/usr/bin/env python3
"""Prepare one complete Pixabay office illustration for the business card.

Source: https://pixabay.com/illustrations/ai-generated-office-work-business-8311294/
Author: Vilkasss. Pixabay Content License (free commercial use; no attribution
required). The only edit is deterministic letterboxing/feathering onto a dark
card background; no second artwork or assembled objects are introduced.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets" / "acquired" / "agency_office_pixabay_8311294.jpg"
OUT = ROOT / "assets" / "business_plots"
OUT.mkdir(parents=True, exist_ok=True)

W, H = 960, 640
ROOM = 640


def main():
    src = Image.open(SRC).convert("RGB")
    # Crop the dark matte to the actual room bounds, then letterbox at native
    # aspect on a dark card background. No stretching, no content cropping.
    bbox = src.getbbox()
    if bbox:
        src = src.crop(bbox)
    src = src.resize((ROOM, ROOM), Image.LANCZOS)
    canvas = Image.new("RGB", (W, H), (8, 13, 21))
    d = ImageDraw.Draw(canvas)
    for y in range(H):
        t = y / (H - 1)
        c = (int(8 + 8 * t), int(13 + 9 * t), int(21 + 10 * t))
        d.line([(0, y), (W, y)], fill=c)
    # Soft warm pool behind the room, not an object.
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse((110, 80, 850, 680), fill=(255, 170, 90, 26))
    glow = glow.filter(ImageFilter.GaussianBlur(48))
    canvas = Image.alpha_composite(canvas.convert("RGBA"), glow)
    # Feather the square's dark edge into the card; the source already has a
    # dark matte, so the transition is invisible and no new scene is built.
    room = src.convert("RGBA")
    mask = Image.new("L", (ROOM, ROOM), 255)
    md = ImageDraw.Draw(mask)
    feather = 46
    for i in range(feather):
        a = int(255 * (i / feather))
        md.rectangle((i, i, ROOM - 1 - i, ROOM - 1 - i), outline=a, width=1)
    room.putalpha(mask)
    canvas.alpha_composite(room, ((W - ROOM) // 2, 0))
    out = canvas.convert("RGB")
    for tier in [1, 2, 3, 4, 5]:
        out.save(OUT / f"business_agency_l{tier}.webp", "WEBP", quality=92, method=6)
    print("agency card asset ready")


if __name__ == "__main__":
    main()
