#!/usr/bin/env python3
"""Render a 20-second 1920x1080@30fps promotional trailer for LIFE.EXE
using real redesigned screenshots, 5-stage building evolutions, and
assets/audio/ambient_loop.ogg via GStreamer (openh264enc + avenc_aac + mp4mux)."""
import shutil
import subprocess
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path("/home/charan/Projects/life.exe")
SHOTS = ROOT / "docs/visual_after"
PLOTS = ROOT / "assets/business_plots"
AUDIO = ROOT / "assets/audio/ambient_loop.ogg"
OUT_MP4 = ROOT / "store_listing/promo_video.mp4"
FRAMES_DIR = Path("/tmp/life_exe_promo_frames")

W, H = 1920, 1080
FPS = 30
TOTAL_FRAMES = 600  # 20 seconds

SERIF = str(ROOT / "assets/fonts/InstrumentSerif-Regular.ttf")
SANS = str(ROOT / "assets/fonts/SpaceGrotesk-Variable.ttf")
MONO = str(ROOT / "assets/fonts/IBM-Plex-Mono-Medium.ttf")


def ease(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


def make_bg() -> Image.Image:
    yy = np.linspace(0.0, 1.0, H, dtype=np.float32)[:, None]
    xx = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]
    top_c = np.array([28.0, 23.0, 42.0], dtype=np.float32)
    bot_c = np.array([12.0, 11.0, 18.0], dtype=np.float32)
    arr = top_c * (1.0 - yy[..., None]) + bot_c * yy[..., None]
    dist = np.sqrt(((xx - 0.65) * 1.1) ** 2 + ((yy - 0.5) * 1.0) ** 2)
    glow = np.clip(1.0 - dist / 0.75, 0.0, 1.0)[..., None] ** 2.0
    arr = np.clip(arr + glow * np.array([48.0, 31.0, 18.0], dtype=np.float32), 0, 255).astype(np.uint8)
    return Image.fromarray(arr).convert("RGBA")


def framed_phone(img_path: Path, target_h: int = 860) -> Image.Image:
    shot = Image.open(img_path).convert("RGB")
    sw = int(shot.width * (target_h / shot.height))
    shot = shot.resize((sw, target_h), Image.Resampling.LANCZOS)
    mask = Image.new("L", (sw, target_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, target_h], radius=34, fill=255)
    shot_rgba = shot.convert("RGBA")
    shot_rgba.putalpha(mask)

    pad = 16
    card = Image.new("RGBA", (sw + pad * 2, target_h + pad * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(card)
    d.rounded_rectangle([0, 0, sw + pad * 2 - 1, target_h + pad * 2 - 1], radius=44, fill=(22, 20, 30, 255), outline=(242, 184, 87, 130), width=3)
    card.paste(shot_rgba, (pad, pad), shot_rgba)
    return card


def main() -> None:
    if FRAMES_DIR.exists():
        shutil.rmtree(FRAMES_DIR)
    FRAMES_DIR.mkdir(parents=True, exist_ok=True)

    bg = make_bg()
    f_over = ImageFont.truetype(MONO, 26)
    f_h1 = ImageFont.truetype(SERIF, 132)
    f_h2 = ImageFont.truetype(SERIF, 96)
    f_sub = ImageFont.truetype(SANS, 34)
    f_pill = ImageFont.truetype(MONO, 22)

    # Preload phones & scenes
    p_title = framed_phone(SHOTS / "01_title.png", 860)
    p_life = framed_phone(SHOTS / "02_life.png", 860)
    p_career = framed_phone(SHOTS / "03_career.png", 860)
    p_wealth = framed_phone(SHOTS / "08_wealth.png", 820)
    p_people = framed_phone(SHOTS / "09_people.png", 820)
    p_event = framed_phone(SHOTS / "15_event.png", 820)

    agency_scenes = [
        Image.open(PLOTS / f"business_agency_l{i}.webp").convert("RGB").resize((1260, 840), Image.Resampling.LANCZOS)
        for i in range(1, 6)
    ]
    tier_names = [
        "LV 1  ·  Shared Workspace",
        "LV 2  ·  Client CRM",
        "LV 3  ·  Retainer Packages",
        "LV 4  ·  Specialist Team",
        "LV 5  ·  Landmark Headquarters",
    ]
    hero_panorama = Image.open(ROOT / "assets/business_plots/business_retail_l5.webp").convert("RGB").resize((1920, 1280), Image.Resampling.LANCZOS)

    for idx in range(TOTAL_FRAMES):
        frame = bg.copy()
        draw = ImageDraw.Draw(frame)

        if idx < 120:
            # Scene 1: Atmospheric Opening (0s - 4s)
            t = ease(idx / 40.0)
            pan_y = int(-60 - (idx / 120.0) * 60)
            pano = hero_panorama.crop((0, max(0, -pan_y), 1920, max(0, -pan_y) + 1080)).convert("RGBA")
            pano.putalpha(int(90 * t))
            frame = Image.alpha_composite(frame, pano)
            draw = ImageDraw.Draw(frame)
            draw.text((130, 270), "OFFLINE LIFE & EMPIRE SIMULATOR", font=f_over, fill=(242, 184, 87))
            draw.text((130, 315), "LIFE.EXE", font=f_h1, fill=(250, 244, 232))
            draw.text((130, 475), "Build a life worth coming back to.", font=ImageFont.truetype(SERIF, 54), fill=(255, 210, 126))
            draw.text((130, 565), "Start at eighteen. Grow a career, own the block,\nand shape the person you become.", font=f_sub, fill=(200, 192, 218))
            px = int(1240 + (1.0 - t) * 140)
            frame.paste(p_title, (px, 110), p_title)

        elif idx < 240:
            # Scene 2: Life & Career (4s - 8s)
            local = idx - 120
            t = ease(local / 30.0)
            draw.text((120, 290), "EVERYDAY RHYTHM", font=f_over, fill=(242, 184, 87))
            draw.text((120, 335), "Shape Your\nLife & Career", font=f_h2, fill=(250, 244, 232))
            draw.text((120, 575), "Balance energy, daily chapters, skills,\nand 18 roles across 6 industries.", font=f_sub, fill=(195, 188, 214))
            y_off = int(105 + (1.0 - t) * 70 - (local / 120.0) * 18)
            frame.paste(p_life, (860, y_off), p_life)
            frame.paste(p_career, (1330, y_off + 24), p_career)

        elif idx < 420:
            # Scene 3: 5-Stage Architectural Evolution (8s - 14s)
            local = idx - 240
            stage_f = min(4.999, (local / 180.0) * 5.0)
            s_idx = int(stage_f)
            frac = stage_f - s_idx
            next_idx = min(4, s_idx + 1)

            scene_a = agency_scenes[s_idx]
            if frac > 0.72 and next_idx != s_idx:
                blend = ease((frac - 0.72) / 0.28)
                scene = Image.blend(scene_a, agency_scenes[next_idx], blend)
            else:
                scene = scene_a

            # Frame the architectural diorama on the right
            mask = Image.new("L", (1140, 760), 0)
            ImageDraw.Draw(mask).rounded_rectangle([0, 0, 1140, 760], radius=34, fill=255)
            sc_resized = scene.resize((1140, 760), Image.Resampling.LANCZOS).convert("RGBA")
            sc_resized.putalpha(mask)
            frame.paste(sc_resized, (690, 160), sc_resized)
            draw = ImageDraw.Draw(frame)
            draw.rounded_rectangle([688, 158, 1832, 922], radius=36, outline=(242, 184, 87, 150), width=3)

            draw.text((100, 270), "YOUR EMPIRE EVOLVES", font=f_over, fill=(242, 184, 87))
            draw.text((100, 315), "Own the\nBlock", font=f_h2, fill=(250, 244, 232))
            draw.text((100, 545), "Watch every venture transform\nfrom a modest studio into\na landmark headquarters.", font=f_sub, fill=(195, 188, 214))

            # Tier indicator pill
            draw.rounded_rectangle([100, 725, 560, 785], radius=30, fill=(36, 30, 44), outline=(242, 184, 87), width=2)
            draw.text((130, 741), tier_names[s_idx], font=f_pill, fill=(255, 210, 126))

        elif idx < 530:
            # Scene 4: Wealth, People & Choices (14s - 17.6s)
            local = idx - 420
            t = ease(local / 25.0)
            draw.text((100, 72), "REAL ESTATE  ·  PEOPLE  ·  MOMENTS", font=f_over, fill=(242, 184, 87))
            draw.text((100, 110), "A World Worth Coming Back To", font=ImageFont.truetype(SERIF, 74), fill=(250, 244, 232))
            y_base = int(220 + (1.0 - t) * 60)
            frame.paste(p_wealth, (210, y_base), p_wealth)
            frame.paste(p_people, (750, y_base - 18), p_people)
            frame.paste(p_event, (1290, y_base), p_event)

        else:
            # Scene 5: Closing CTA (17.6s - 20s)
            local = idx - 530
            t = ease(local / 25.0)
            pano = Image.open(PLOTS / "business_agency_l5.webp").convert("RGB").resize((1920, 1280), Image.Resampling.LANCZOS).crop((0, 100, 1920, 1180)).convert("RGBA")
            pano.putalpha(int(105 * t))
            frame = Image.alpha_composite(frame, pano)
            draw = ImageDraw.Draw(frame)

            title = "LIFE.EXE"
            tw = draw.textlength(title, font=f_h1)
            draw.text(((W - tw) / 2, 330), title, font=f_h1, fill=(250, 244, 232))

            tag = "Build a life worth coming back to."
            f_t = ImageFont.truetype(SERIF, 54)
            tw2 = draw.textlength(tag, font=f_t)
            draw.text(((W - tw2) / 2, 485), tag, font=f_t, fill=(255, 210, 126))

            sub = "Offline-First  ·  No Ads  ·  No Accounts  ·  24h Idle Progression"
            tw3 = draw.textlength(sub, font=f_sub)
            draw.text(((W - tw3) / 2, 585), sub, font=f_sub, fill=(220, 214, 234))

        frame.convert("RGB").save(FRAMES_DIR / f"frame_{idx:04d}.png", compress_level=1)

    print(f"Rendered {TOTAL_FRAMES} frames. Encoding MP4 with GStreamer...")
    pipeline = [
        "gst-launch-1.0", "-q",
        "mp4mux", "name=mux", "!", "filesink", f"location={OUT_MP4}",
        "multifilesrc", f"location={FRAMES_DIR}/frame_%04d.png", "index=0",
        "caps=image/png,framerate=30/1",
        "!", "pngdec", "!", "videoconvert", "!", "video/x-raw,format=I420",
        "!", "openh264enc", "bitrate=6000000", "!", "h264parse", "!", "mux.",
        "filesrc", f"location={AUDIO}", "!", "oggdemux", "!", "vorbisdec",
        "!", "audioconvert", "!", "audioresample", "!", "avenc_aac", "bitrate=192000",
        "!", "aacparse", "!", "mux.",
    ]
    subprocess.run(pipeline, check=True)
    shutil.rmtree(FRAMES_DIR, ignore_errors=True)
    print(f"Saved {OUT_MP4} ({OUT_MP4.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
