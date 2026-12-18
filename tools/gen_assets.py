#!/usr/bin/env python3
"""Deterministic 1024 icon for Hidden Ones: The Silver Reel."""
import math
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
FONT_BOLD = os.path.join(ASSETS, "fonts", "DejaVuSerif-Bold.ttf")
FONT_SERIF = os.path.join(ASSETS, "fonts", "DejaVuSerif.ttf")
os.makedirs(ASSETS, exist_ok=True)


def make_icon():
    S = 1024
    yy, xx = np.mgrid[0:S, 0:S]
    t = yy / float(S)
    arr = np.zeros((S, S, 3), dtype=np.float32)
    arr[:, :, 0] = 8 + 34 * t
    arr[:, :, 1] = 16 + 20 * t
    arr[:, :, 2] = 22 + 24 * t

    def glow(cx, cy, radius, color, strength):
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
        a = np.clip(1.0 - d / radius, 0, 1) ** 2 * strength
        for i in range(3):
            arr[:, :, i] += (color[i] - arr[:, :, i]) * a

    glow(512, 410, 640, (112, 82, 44), 0.50)
    glow(250, 220, 420, (96, 32, 36), 0.35)
    glow(790, 650, 420, (48, 78, 96), 0.30)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(img, "RGBA")

    # Art-deco rays behind the reel.
    for k in range(18):
        ang = -math.pi * 0.5 + (k - 8.5) * 0.17
        x1, y1 = 512 + math.cos(ang) * 210, 410 + math.sin(ang) * 210
        x2, y2 = 512 + math.cos(ang) * 560, 410 + math.sin(ang) * 560
        d.line([(x1, y1), (x2, y2)], fill=(240, 198, 122, 28), width=8)

    # Curtain swags at the sides.
    for side in (0, 1):
        for k in range(5):
            x = -40 + k * 54 if side == 0 else S - 14 - k * 54
            d.rectangle([x, 0, x + 40, 760], fill=(72 - k * 8, 20, 28, 135))

    # Soft golden halo.
    halo = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo, "RGBA")
    for rr, aa in [(330, 28), (250, 44), (170, 66)]:
        hd.ellipse([512 - rr, 410 - rr, 512 + rr, 410 + rr], fill=(246, 194, 108, aa))
    halo = halo.filter(ImageFilter.GaussianBlur(42))
    img.alpha_composite(halo)
    d = ImageDraw.Draw(img, "RGBA")

    # Silver film strip curling out from behind the reel.
    strip_pts = []
    for i in range(70):
        u = i / 69.0
        sx = 300 - u * 260 + math.sin(u * 5.2) * 30
        sy = 560 + u * 150 - math.sin(u * math.pi) * 80
        strip_pts.append((sx, sy))
    d.line(strip_pts, fill=(214, 224, 238, 235), width=34, joint="curve")
    d.line(strip_pts, fill=(122, 142, 162, 235), width=6, joint="curve")
    for i in range(4, 66, 6):
        px, py = strip_pts[i]
        d.rectangle([px - 8, py - 8, px + 8, py + 8], fill=(16, 24, 32, 235))
    # A few exposed frames along the strip.
    for i in (13, 31, 49):
        px, py = strip_pts[i]
        d.rectangle([px - 14, py - 10, px + 14, py + 10], fill=(44, 62, 78, 240), outline=(238, 216, 160, 220), width=2)

    # Reel shadow.
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow, "RGBA")
    sd.ellipse([240, 196, 784, 740], fill=(0, 0, 0, 150))
    shadow = shadow.filter(ImageFilter.GaussianBlur(26))
    img.alpha_composite(shadow)
    d = ImageDraw.Draw(img, "RGBA")

    cx, cy, R = 512, 410, 262
    # Outer brass ring, inner rim and dark body.
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(62, 48, 28, 255), outline=(244, 206, 130, 255), width=14)
    d.ellipse([cx - R + 28, cy - R + 28, cx + R - 28, cy + R - 28], fill=(24, 30, 38, 255), outline=(182, 192, 204, 210), width=6)
    # Cut-out windows between spokes.
    for k in range(6):
        ang = k * math.tau / 6.0
        wx = cx + math.cos(ang + 0.52) * 152
        wy = cy + math.sin(ang + 0.52) * 152
        d.ellipse([wx - 58, wy - 58, wx + 58, wy + 58], fill=(46, 58, 74, 245), outline=(204, 216, 230, 200), width=5)
        # Six brass spokes.
        x1, y1 = cx + math.cos(ang) * 48, cy + math.sin(ang) * 48
        x2, y2 = cx + math.cos(ang) * 224, cy + math.sin(ang) * 224
        d.line([(x1, y1), (x2, y2)], fill=(244, 204, 122, 245), width=22)
        d.line([(x1, y1), (x2, y2)], fill=(255, 232, 172, 180), width=6)
        # Rim bolt.
        bx, by = cx + math.cos(ang) * 246, cy + math.sin(ang) * 246
        d.ellipse([bx - 9, by - 9, bx + 9, by + 9], fill=(252, 222, 150, 255))
    # Central hub.
    d.ellipse([cx - 62, cy - 62, cx + 62, cy + 62], fill=(244, 206, 130, 255), outline=(110, 78, 38, 255), width=8)
    d.ellipse([cx - 26, cy - 26, cx + 26, cy + 26], fill=(20, 22, 26, 255))
    d.ellipse([cx - 12, cy - 12, cx + 12, cy + 12], fill=(246, 220, 158, 255))

    # Projector beam glints.
    d.polygon([(40, 120), (120, 100), (500, 300), (430, 360)], fill=(255, 236, 184, 26))
    for sx, sy, sr in [(760, 220, 26), (180, 640, 20), (820, 560, 16), (250, 290, 14)]:
        d.line([(sx - sr, sy), (sx + sr, sy)], fill=(255, 226, 154, 230), width=7)
        d.line([(sx, sy - sr), (sx, sy + sr)], fill=(255, 226, 154, 230), width=7)
        d.ellipse([sx - 7, sy - 7, sx + 7, sy + 7], fill=(255, 244, 204, 255))

    # Wordmark.
    try:
        font_small = ImageFont.truetype(FONT_SERIF, 42)
        txt_small = "HIDDEN ONES"
        bb = d.textbbox((0, 0), txt_small, font=font_small)
        d.text((512 - (bb[2] - bb[0]) / 2, 758), txt_small, font=font_small, fill=(226, 196, 138, 225))
        font = ImageFont.truetype(FONT_BOLD, 74)
        txt = "THE SILVER REEL"
        bb2 = d.textbbox((0, 0), txt, font=font)
        d.text((512 - (bb2[2] - bb2[0]) / 2, 818), txt, font=font, fill=(250, 236, 202, 245))
        # Rule lines.
        d.line([(180, 922), (844, 922)], fill=(196, 158, 92, 180), width=4)
    except Exception:
        pass

    # Vignette and crisp finish.
    vig = Image.new("L", (S, S), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-260, -260, S + 260, S + 260], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(120))
    black = Image.new("RGBA", (S, S), (4, 8, 12, 255))
    img = Image.composite(img, black, vig)
    img = img.filter(ImageFilter.UnsharpMask(radius=2, percent=80, threshold=3))
    img.convert("RGB").save(os.path.join(ASSETS, "icon.png"))
    img.convert("RGB").resize((512, 512), Image.LANCZOS).save(os.path.join(ASSETS, "icon_512.png"))
    print("icon written")


if __name__ == "__main__":
    make_icon()