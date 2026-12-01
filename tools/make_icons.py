#!/usr/bin/env python3
"""Generate the clone's launcher icons from scratch (PIL).

Fresh drawing, faithful to the original icon's composition (sampled from
its own PNG, not copied): green circle, white rounded-square video camera
with a triangular lens, green double-headed arrow inside. Geometry matches
lib/src/util/app_icon_painter.dart (fractions of the glyph box).

Outputs (all under android/app/src/main/res/):
  mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png (48/72/96/144/192)
  same dirs: ic_launcher_round.png (identical, already circular)
  mipmap-xxxhdpi/ic_launcher_foreground.png (432, transparent)
  mipmap-xxxhdpi/ic_launcher_background.png (432, solid green)
  mipmap-xxxhdpi/ic_launcher_monochrome.png (432, white glyph)
  mipmap-anydpi-v26/ic_launcher.xml, ic_launcher_round.xml
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")

GREEN = (76, 175, 80, 255)      # #4CAF50
WHITE = (255, 255, 255, 255)
SS = 4  # supersample factor


def draw_glyph(draw, s, cam=WHITE, arrow=GREEN):
    """Draw the camera glyph inside a square of side s (top-left at 0,0)."""
    u = s  # unit = glyph box side
    # Camera body: rounded square.
    draw.rounded_rectangle(
        [u * 0.06, u * 0.22, u * 0.72, u * 0.78],
        radius=u * 0.09, fill=cam)
    # Lens: triangle on the right side.
    draw.polygon(
        [(u * 0.72, u * 0.36), (u * 0.94, u * 0.50), (u * 0.72, u * 0.64)],
        fill=cam)
    cy = u * 0.50
    # Arrow bar.
    draw.rectangle(
        [u * 0.24, cy - u * 0.0425, u * 0.54, cy + u * 0.0425], fill=arrow)
    # Left arrowhead.
    draw.polygon(
        [(u * 0.24, cy - u * 0.115), (u * 0.24, cy + u * 0.115),
         (u * 0.115, cy)], fill=arrow)
    # Right arrowhead.
    draw.polygon(
        [(u * 0.54, cy - u * 0.115), (u * 0.54, cy + u * 0.115),
         (u * 0.665, cy)], fill=arrow)


def render(size, kind):
    """kind: 'legacy' (green circle + glyph), 'foreground' (glyph only),
    'background' (solid green), 'monochrome' (white glyph, arrow cut out)."""
    S = size * SS
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if kind in ("legacy", "background"):
        inset = S * 0.02 if kind == "legacy" else 0.0
        d.ellipse([inset, inset, S - inset, S - inset], fill=GREEN)
    if kind in ("legacy", "foreground"):
        frac = 0.72 if kind == "legacy" else 0.66
        box = int(S * frac)
        off = (S - box) // 2
        glyph = Image.new("RGBA", (box, box), (0, 0, 0, 0))
        draw_glyph(ImageDraw.Draw(glyph), box)
        img.paste(glyph, (off, off), glyph)
    if kind == "monochrome":
        box = int(S * 0.66)
        off = (S - box) // 2
        glyph = Image.new("RGBA", (box, box), (0, 0, 0, 0))
        draw_glyph(ImageDraw.Draw(glyph), box, cam=WHITE, arrow=WHITE)
        # Cut the arrow out of the alpha channel (single-colour glyph).
        u = box
        cy = u * 0.50
        mask = Image.new("L", (box, box), 0)
        md = ImageDraw.Draw(mask)
        md.rectangle([u * 0.24, cy - u * 0.0425,
                      u * 0.54, cy + u * 0.0425], fill=255)
        md.polygon([(u * 0.24, cy - u * 0.115), (u * 0.24, cy + u * 0.115),
                    (u * 0.115, cy)], fill=255)
        md.polygon([(u * 0.54, cy - u * 0.115), (u * 0.54, cy + u * 0.115),
                    (u * 0.665, cy)], fill=255)
        alpha = glyph.split()[3]
        # Image.composite uses image1 where the mask is 255.
        glyph.putalpha(Image.composite(
            Image.new("L", (box, box), 0), alpha, mask))
        img.paste(glyph, (off, off), glyph)
    return img.resize((size, size), Image.LANCZOS)


def write(path, img):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    print("wrote", os.path.relpath(path, ROOT))


def main():
    densities = {
        "mipmap-mdpi": 48, "mipmap-hdpi": 72, "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144, "mipmap-xxxhdpi": 192,
    }
    for d, size in densities.items():
        icon = render(size, "legacy")
        write(os.path.join(RES, d, "ic_launcher.png"), icon)
        write(os.path.join(RES, d, "ic_launcher_round.png"), icon)
    write(os.path.join(RES, "mipmap-xxxhdpi", "ic_launcher_foreground.png"),
          render(432, "foreground"))
    write(os.path.join(RES, "mipmap-xxxhdpi", "ic_launcher_background.png"),
          render(432, "background"))
    write(os.path.join(RES, "mipmap-xxxhdpi", "ic_launcher_monochrome.png"),
          render(432, "monochrome"))
    anydpi = os.path.join(RES, "mipmap-anydpi-v26")
    os.makedirs(anydpi, exist_ok=True)
    xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
"""
    with open(os.path.join(anydpi, "ic_launcher.xml"), "w") as f:
        f.write(xml)
    with open(os.path.join(anydpi, "ic_launcher_round.xml"), "w") as f:
        f.write(xml)
    print("wrote mipmap-anydpi-v26 ic_launcher.xml / ic_launcher_round.xml")


if __name__ == "__main__":
    main()
