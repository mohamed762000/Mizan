"""Generates the MIZAN app icon for Android and iOS from the logo geometry.

Same shapes as lib/design/mizan_logo.dart. Run from the repository root:
    python3 tools/generate_icons.py
Requires Pillow.
"""
from pathlib import Path

from PIL import Image, ImageDraw

NAVY = (0x17, 0x2C, 0x46)
WHITE = (0xFF, 0xFF, 0xFF)
BLUE = (0x25, 0x63, 0xEB)
APP = Path(__file__).resolve().parent.parent / "apps" / "mobile"


def draw_icon(size: int, rounded: bool) -> Image.Image:
    scale = 4  # supersample for smooth edges
    w = size * scale
    img = Image.new("RGBA" if rounded else "RGB", (w, w), (0, 0, 0, 0) if rounded else NAVY)
    d = ImageDraw.Draw(img)
    if rounded:
        d.rounded_rectangle([0, 0, w - 1, w - 1], radius=int(w * 0.24), fill=NAVY)

    def pt(x, y):
        return (w * x, w * y)

    stroke = int(w * 0.085)
    m = [pt(0.22, 0.74), pt(0.22, 0.30), pt(0.42, 0.56), pt(0.60, 0.40), pt(0.78, 0.22)]
    arrow = [pt(0.62, 0.22), pt(0.78, 0.22), pt(0.78, 0.38)]
    for line, color in ((m, WHITE), (arrow, BLUE)):
        d.line(line, fill=color, width=stroke, joint="curve")
        r = stroke / 2
        for x, y in (line[0], line[-1]):
            d.ellipse([x - r, y - r, x + r, y + r], fill=color)
    base = int(w * 0.04)
    d.line([pt(0.22, 0.82), pt(0.78, 0.82)], fill=BLUE, width=base)
    for x, y in (pt(0.22, 0.82), pt(0.78, 0.82)):
        d.ellipse([x - base / 2, y - base / 2, x + base / 2, y + base / 2], fill=BLUE)
    return img.resize((size, size), Image.LANCZOS)


def main() -> None:
    android = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    for density, px in android.items():
        out = APP / "android/app/src/main/res" / f"mipmap-{density}" / "ic_launcher.png"
        draw_icon(px, rounded=True).save(out)

    ios = APP / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for png in ios.glob("Icon-App-*.png"):
        points, factor = png.stem.removeprefix("Icon-App-").split("@")
        px = round(float(points.split("x")[0]) * int(factor.removesuffix("x")))
        # iOS icons must be opaque squares; the system applies the corner mask.
        draw_icon(px, rounded=False).save(png)

    (APP / "assets/brand").mkdir(parents=True, exist_ok=True)
    draw_icon(1024, rounded=True).save(APP / "assets/brand/mizan_icon.png")


if __name__ == "__main__":
    main()
