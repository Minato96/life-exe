#!/usr/bin/env python3
"""Master art pipeline for LIFE.EXE redesign.
Produces cohesive warm twilight gouache-and-ink-wash illustrations across
business plots, hero, origins, properties, careers, and events."""
from pathlib import Path
from PIL import Image, ImageDraw
import sys

ROOT = Path("/home/charan/Projects/life.exe")
sys.path.insert(0, str(ROOT / "tools"))
from stylize_art import painterly_twilight

ACQ = ROOT / "assets/acquired"
ILL = ROOT / "assets/illustrations"
PLOTS = ROOT / "assets/business_plots"

# Curated derivative-friendly (CC0 / PDM / CC-BY / CC-BY-SA / Pixabay) sources
# (Business Agency L1-5, Retail L1-5, Startup L3-4 are already bespoke hand-painted illustrations.)
JOBS = [
    # Remaining 3 Software Startup architectural evolution tiers (L1, L2, L5)
    (ACQ / "commons/property_studio.jpg", PLOTS / "business_startup_l1.webp", 960, 640, "scene", 0.50),
    (ACQ / "commons/business_startup_l2.jpg", PLOTS / "business_startup_l2.webp", 960, 640, "scene", 0.48),
    (ACQ / "commons/business_startup_l5.jpg", PLOTS / "business_startup_l5.webp", 960, 640, "scene", 0.45),

    # Hero Title Screen Panorama (tall portrait 900x1600)
    (ACQ / "unsplash_cc0/hero_life_path.jpg", ILL / "hero/hero_life_path.webp", 900, 1600, "hero", 0.45),

    # 5 Properties (distinct residential progression: Studio -> Apartment -> House -> Duplex -> Estate)
    (ACQ / "unsplash_cc0/property_studio.jpg", ILL / "properties/property_studio.webp", 960, 600, "scene", 0.55),
    (ACQ / "commons/event_celebration.jpg", ILL / "properties/property_city_apartment.webp", 960, 600, "scene", 0.52),
    (ACQ / "openverse/event_property.jpg", ILL / "properties/property_family_house.webp", 960, 600, "scene", 0.50),
    (ACQ / "openverse/property_garden_duplex.jpg", ILL / "properties/property_garden_duplex.webp", 960, 600, "scene", 0.48),
    (ACQ / "openverse/property_country_estate.jpg", ILL / "properties/property_country_estate.webp", 960, 600, "scene", 0.45),

    # 6 Career Environment Scenes
    (ACQ / "agency_office_pixabay_8311294.jpg", ILL / "careers/career_technology.webp", 960, 600, "illustrated", 0.52),
    (ACQ / "commons/career_business.jpg", ILL / "careers/career_business.webp", 960, 600, "scene", 0.48),
    (ACQ / "commons/career_finance.jpg", ILL / "careers/career_finance.webp", 960, 600, "scene", 0.48),
    (ACQ / "openverse/career_creative.jpg", ILL / "careers/career_creative.webp", 960, 600, "scene", 0.50),
    (ACQ / "unsplash_cc0/career_service.jpg", ILL / "careers/career_service.webp", 960, 600, "scene", 0.50),
    (ACQ / "openverse/career_entrepreneurship.jpg", ILL / "careers/career_entrepreneurship.webp", 960, 600, "scene", 0.50),

    # 4 Starting Origins
    (ACQ / "commons/origin_ordinary.jpg", ILL / "origins/origin_ordinary.webp", 960, 600, "scene", 0.55),
    (ACQ / "commons/origin_middle_class.jpg", ILL / "origins/origin_struggling.webp", 960, 600, "scene", 0.50),
    (ACQ / "commons/event_celebration.jpg", ILL / "origins/origin_middle_class.webp", 960, 600, "scene", 0.52),
    (ACQ / "openverse/origin_wealthy.jpg", ILL / "origins/origin_wealthy.webp", 960, 600, "scene", 0.48),

    # 9 Life Event Moments
    (ACQ / "openverse2/event_opportunity.jpg", ILL / "events/event_opportunity.webp", 960, 560, "scene", 0.48),
    (ACQ / "unsplash_cc0/business_startup_l5.jpg", ILL / "events/event_celebration.webp", 960, 560, "scene", 0.52),
    (ACQ / "openverse/event_family.jpg", ILL / "events/event_family.webp", 960, 560, "scene", 0.50),
    (ACQ / "commons/event_health.jpg", ILL / "events/event_health.webp", 960, 560, "scene", 0.48),
    (ACQ / "unsplash_cc0/career_finance.jpg", ILL / "events/event_competition.webp", 960, 560, "scene", 0.42),
    (ACQ / "unsplash_cc0/career_business.jpg", ILL / "events/event_employee.webp", 960, 560, "scene", 0.52),
    (ACQ / "openverse/property_garden_duplex.jpg", ILL / "events/event_property.webp", 960, 560, "scene", 0.45),
    (ACQ / "commons/event_setback.jpg", ILL / "events/event_setback.webp", 960, 560, "scene", 0.50),
    (ACQ / "openverse2/event_training.jpg", ILL / "events/event_training.webp", 960, 560, "scene", 0.50),
]


def main():
    outputs = []
    for src, dst, w, h, mode, fy in JOBS:
        if not src.exists():
            print(f"[MISSING SRC] {src}")
            continue
        painterly_twilight(src, dst, target_w=w, target_h=h, mode=mode, focus_y=fy)
        outputs.append((dst.stem, dst))
        print(f"[OK] {dst.relative_to(ROOT)} ({dst.stat().st_size // 1024} KB)")

    # Build a full contact sheet including all 15 business plots + all stylized illustrations
    all_items = []
    for p in sorted(PLOTS.glob("business_*.webp")):
        all_items.append((p.stem, p))
    for name, p in outputs:
        if not name.startswith("business_"):
            all_items.append((name, p))

    cols = 5
    tw, th = 240, 160
    rows = (len(all_items) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * tw, rows * (th + 22)), (15, 14, 21))
    draw = ImageDraw.Draw(sheet)
    for i, (label, p) in enumerate(all_items):
        im = Image.open(p).convert("RGB")
        im.thumbnail((tw - 8, th - 8))
        x = (i % cols) * tw + 4
        y = (i // cols) * (th + 22) + 4
        sheet.paste(im, (x, y))
        draw.text((x, y + th - 2), label[:30], fill=(242, 224, 195))
    sheet.save("/tmp/final_art_sheet.jpg", quality=88)
    print(f"Saved /tmp/final_art_sheet.jpg ({len(all_items)} scenes)")


if __name__ == "__main__":
    main()
