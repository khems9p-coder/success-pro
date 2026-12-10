from pathlib import Path
from PIL import Image, ImageDraw

NAVY = (23, 43, 77, 255)
AMBER = (233, 182, 90, 255)
S = 1024
SCALE = 4  # draw big, shrink for smooth edges


def logo(draw, size, inset):
    """Amber rounded square with a navy trend-up arrow."""
    box = size - 2 * inset
    draw.rounded_rectangle([inset, inset, size - inset, size - inset], radius=box * 0.28, fill=AMBER)
    def p(x, y):
        return (inset + box * x, inset + box * y)
    width = int(box * 0.095)
    raw = [(0.20, 0.70), (0.42, 0.48), (0.56, 0.62), (0.80, 0.34)]
    draw.line([p(x, y) for x, y in raw], fill=NAVY, width=width, joint='curve')
    for x, y in raw:
        r = width / 2
        cx, cy = p(x, y)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=NAVY)
    draw.line([p(0.62, 0.32), p(0.82, 0.32), p(0.82, 0.52)], fill=NAVY, width=width, joint='curve')
    for x, y in [(0.62, 0.32), (0.82, 0.32), (0.82, 0.52)]:
        r = width / 2
        cx, cy = p(x, y)
        draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=NAVY)


def render(background, inset_ratio):
    big = S * SCALE
    img = Image.new('RGBA', (big, big), NAVY if background else (0, 0, 0, 0))
    logo(ImageDraw.Draw(img), big, int(big * inset_ratio))
    return img.resize((S, S), Image.LANCZOS)


out = Path('assets/icon')
out.mkdir(parents=True, exist_ok=True)
render(True, 0.16).save(out / 'icon.png')
render(False, 0.27).save(out / 'icon_foreground.png')
print('Icons saved in assets/icon')
