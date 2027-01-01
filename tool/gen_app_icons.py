"""Draws the favicon, home screen icons and Android/iPhone app icons from the ÀRÀ wax seal.

The shape and colours match `SealMark` in lib/ui/art/art.dart. Small sizes drop the brass
rings and use a sturdier, larger À, because the fine lines disappear below about 64 px.

    pip install pillow
    python tool/gen_app_icons.py
"""
import json, math, pathlib
from PIL import Image, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
FONT = str(ROOT / 'assets/fonts/BodoniModa-Variable.ttf')
INK, LATERITE, BRASS, IVORY = '#141B30', '#A4482B', '#D4B47A', '#F4EEE4'
WEB, RES = ROOT / 'web', ROOT / 'android/app/src/main/res'
IOS = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'


def icon(size, seal=1.0, background=None, small=None):
    """A `size` px icon; `seal` is the seal's width as a share of the icon."""
    small = size * seal < 64 if small is None else small
    scale = max(4, math.ceil(512 / size))
    px = size * scale
    im = Image.new('RGBA', (px, px), background or (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c, r = px / 2, px * seal / 2
    bumps, depth = (12, 0.055) if small else (16, 0.045)
    outline = []
    for i in range(1440):
        t = 2 * math.pi * i / 1440
        k = r * (1 - depth + depth * math.cos(bumps * t))
        outline.append((c + k * math.sin(t), c - k * math.cos(t)))
    d.polygon(outline, fill=LATERITE)
    if not small:
        ring, w = r * 0.76, max(1, round(r * 0.032))
        d.ellipse((c - ring, c - ring, c + ring, c + ring), outline=BRASS, width=w)
    # Axes: weight, optical size (low values keep thin strokes visible). The outline thickens the letter's thin strokes, most at small sizes.
    font = ImageFont.truetype(FONT, round(r * (1.3 if small else 1.02)))
    font.set_variation_by_axes([650, 6] if small else [500, 11])
    bold = round(r * (0.03 if small else 0.004))
    box = d.textbbox((0, 0), 'À', font=font, stroke_width=bold)
    at = (c - (box[0] + box[2]) / 2, c - (box[1] + box[3]) / 2 - r * 0.03)
    d.text(at, 'À', font=font, fill=IVORY, stroke_width=bold, stroke_fill=IVORY)
    return im.resize((size, size), Image.LANCZOS)


def save(im, path, flat=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    (im.convert('RGB') if flat else im).save(path, optimize=True)


# Browser tab
save(icon(96, small=True), WEB / 'favicon.png')
tabs = [icon(n) for n in (48, 32, 16)]
tabs[0].save(WEB / 'favicon.ico', sizes=[(48, 48), (32, 32), (16, 16)], append_images=tabs[1:])

# Home screen, when the web app is installed. Maskable icons keep the seal in the safe middle.
for n in (192, 512):
    save(icon(n, 0.84, INK), WEB / f'icons/Icon-{n}.png', flat=True)
    save(icon(n, 0.68, INK), WEB / f'icons/Icon-maskable-{n}.png', flat=True)
save(icon(180, 0.8, INK), WEB / 'icons/apple-touch-icon.png', flat=True)

# Android: a plain icon for old phones, and a separate seal layer for Android 8 and later.
for name, n in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save(icon(n), RES / f'mipmap-{name}/ic_launcher.png')
    save(icon(n * 108 // 48, 0.56), RES / f'mipmap-{name}/ic_launcher_foreground.png')

# iPhone: square with no transparency; iOS rounds the corners.
for e in json.loads((IOS / 'Contents.json').read_text())['images']:
    n = round(float(e['size'].split('x')[0]) * int(e['scale'][0]))
    save(icon(n, 0.8, INK), IOS / e['filename'], flat=True)
