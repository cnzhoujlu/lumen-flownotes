from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "LumenNotes" / "Resources" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon-1024.png"

SIZE = 2048
FINAL = 1024


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def radial_glow(size, center, radius, color, opacity):
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pixels = layer.load()
    cx, cy = center
    for y in range(size):
        dy = y - cy
        for x in range(size):
            dx = x - cx
            distance = (dx * dx + dy * dy) ** 0.5
            if distance >= radius:
                continue
            falloff = max(0.0, 1.0 - distance / radius) ** 2
            alpha = round(255 * opacity * falloff)
            if alpha:
                pixels[x, y] = (*color, alpha)
    return layer


image = Image.new("RGB", (SIZE, SIZE), "#0A111B")
draw = ImageDraw.Draw(image)

# Deep mineral background.
for y in range(SIZE):
    t = y / SIZE
    color = mix((11, 18, 28), (20, 33, 45), t)
    draw.line((0, y, SIZE, y), fill=color)

image = Image.alpha_composite(
    image.convert("RGBA"),
    radial_glow(SIZE, (1450, 430), 1250, (63, 95, 216), 0.42),
).convert("RGB")

image = Image.alpha_composite(
    image.convert("RGBA"),
    radial_glow(SIZE, (500, 1700), 900, (197, 138, 94), 0.16),
).convert("RGB")

# Soft shadow behind the paper.
shadow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
shadow_draw = ImageDraw.Draw(shadow)
shadow_draw.rounded_rectangle(
    (440, 330, 1608, 1740),
    radius=300,
    fill=(0, 0, 0, 150),
)
shadow = shadow.filter(ImageFilter.GaussianBlur(80))
image = Image.alpha_composite(image.convert("RGBA"), shadow).convert("RGB")
draw = ImageDraw.Draw(image)

# Warm paper.
draw.rounded_rectangle(
    (430, 300, 1596, 1712),
    radius=292,
    fill="#F4EFE5",
)
draw.rounded_rectangle(
    (430, 300, 1596, 1712),
    radius=292,
    outline="#FFFFFF",
    width=6,
)

# Paper inner edge.
draw.rounded_rectangle(
    (470, 340, 1556, 1672),
    radius=252,
    outline="#DED4C4",
    width=3,
)

# Ink "L".
draw.rounded_rectangle(
    (690, 590, 872, 1320),
    radius=76,
    fill="#16202E",
)
draw.rounded_rectangle(
    (690, 1140, 1288, 1322),
    radius=76,
    fill="#16202E",
)

# Luminous accent tab.
draw.rounded_rectangle(
    (1298, 300, 1424, 790),
    radius=63,
    fill="#3F5FD8",
)
draw.rounded_rectangle(
    (1322, 326, 1400, 742),
    radius=39,
    fill="#6B85E8",
)

# A quiet note rule and a warm dot.
draw.rounded_rectangle((742, 1472, 1190, 1492), radius=10, fill="#C7BDAC")
draw.ellipse((1240, 1450, 1312, 1522), fill="#C58A5E")

# Specular highlight on paper.
highlight = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
highlight_draw = ImageDraw.Draw(highlight)
highlight_draw.arc(
    (520, 390, 1510, 1380),
    start=205,
    end=285,
    fill=(255, 255, 255, 100),
    width=14,
)
highlight = highlight.filter(ImageFilter.GaussianBlur(3))
image = Image.alpha_composite(image.convert("RGBA"), highlight).convert("RGB")

image = image.resize((FINAL, FINAL), Image.Resampling.LANCZOS)
OUTPUT.parent.mkdir(parents=True, exist_ok=True)
image.save(OUTPUT, format="PNG", optimize=True)
print(f"Wrote {OUTPUT} ({image.size[0]}x{image.size[1]})")
