#!/usr/bin/env python3
"""Compose App Store screenshots for Echoes: Silent Lens.
Usage: python3 tools/make_store_shots.py <shots-tall> <shots-ipad> <out_dir>
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONTS = os.path.join(ROOT, "assets", "fonts")
SANS_BOLD = os.path.join(FONTS, "Lato-Bold.ttf")
SANS_SEMI = os.path.join(FONTS, "Lato-Semibold.ttf")
SANS = os.path.join(FONTS, "Lato-Regular.ttf")

CREAM = (245, 239, 228)
CREAM_2 = (236, 225, 206)
INK = (35, 35, 41)
COBALT = (46, 94, 170)
OCHRE = (217, 164, 65)
BRICK = (200, 85, 61)
MUTED = (111, 103, 94)
FOOTER = "No camera access  ·  No ads  ·  No in-app purchases  ·  No network  ·  English only"
SMALL_CAPS = "E C H O E S   :   S I L E N T   L E N S"

SHOTS = [
    ("01_title.png", "Not every picture\ntells the truth.", BRICK),
    ("05_brief1_framed.png", "Drag the viewfinder.\nLet the room confess.", COBALT),
    ("09_brief8_cafe_framed.png", "35, 50 or 85.\nChoose what to keep.", OCHRE),
    ("14_brief19_market_framed.png", "Wait for the gesture.\nPress the shutter.", (31, 111, 120)),
    ("15_brief27_bridge_framed.png", "No sound. No timer.\nJust what you notice.", COBALT),
    ("21_ending_master_gallery.png", "Thirty-six briefs.\nOne city looks back.", BRICK),
]


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.load_default()


def background(size):
    w, h = size
    img = Image.new("RGB", size, CREAM)
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        c = tuple(int(CREAM[i] + (CREAM_2[i] - CREAM[i]) * t) for i in range(3))
        d.line([(0, y), (w, y)], fill=c)
    # Soft cobalt sun shape top right, subtle enough for dark headline text over it.
    glow = Image.new("L", size, 0)
    gd = ImageDraw.Draw(glow)
    gd.ellipse([int(w * 0.58), -int(h * 0.04), int(w * 1.18), int(h * 0.27)], fill=32)
    glow = glow.filter(ImageFilter.GaussianBlur(0))
    img = Image.composite(Image.new("RGB", size, (224, 229, 238)), img, glow)
    # Warm wash behind the phone.
    warm = Image.new("L", size, 0)
    wd = ImageDraw.Draw(warm)
    wd.ellipse([-int(w * 0.35), int(h * 0.55), int(w * 1.25), int(h * 1.18)], fill=26)
    warm = warm.filter(ImageFilter.GaussianBlur(0))
    img = Image.composite(Image.new("RGB", size, (236, 221, 195)), img, warm)
    # Left brick spine and thin grid lines.
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 14, h], fill=BRICK)
    for frac in (0.135, 0.47, 0.73, 0.915):
        y = int(h * frac)
        d.line([(int(w * 0.055), y), (int(w * 0.955), y)], fill=(221, 211, 195), width=2)
    return img


def rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def draw_centered(draw, text, y, fnt, fill, width, line_gap=14):
    bbox = draw.multiline_textbbox((0, 0), text, font=fnt, align="center", spacing=line_gap)
    draw.multiline_text(((width - (bbox[2] - bbox[0])) // 2 - bbox[0], y),
                        text, font=fnt, fill=fill, align="center", spacing=line_gap)
    return y + (bbox[3] - bbox[1])


def fit_head(draw, text, size, max_w, gap):
    while size > 36:
        fnt = font(SANS_BOLD, size)
        widest = max(draw.textlength(line, font=fnt) for line in text.split("\n"))
        bbox = draw.multiline_textbbox((0, 0), text, font=fnt, align="center", spacing=gap)
        if widest <= max_w and (bbox[3] - bbox[1]) <= max_w * 0.55:
            return fnt, size
        size -= 2
    return font(SANS_BOLD, size), size


def bracket(draw, x, y, dx, dy, length, color, width):
    draw.line([(x, y), (x + dx * length, y)], fill=color, width=width)
    draw.line([(x, y), (x, y + dy * length)], fill=color, width=width)


def compose(shot_path, caption, accent, canvas_size, layout):
    w, h = canvas_size
    img = background((w, h))
    draw = ImageDraw.Draw(img)
    title_size = layout["title"]
    title_font = font(SANS_BOLD, title_size)
    tw = draw.textlength(SMALL_CAPS, font=title_font)
    while tw > w - 120 and title_size > 16:
        title_size -= 1
        title_font = font(SANS_BOLD, title_size)
        tw = draw.textlength(SMALL_CAPS, font=title_font)
    tx = (w - tw) / 2
    draw.text((tx, layout["title_y"]), SMALL_CAPS, font=title_font, fill=COBALT)
    rule_y = layout["title_y"] + title_size * 0.66
    draw.line([(tx - layout["rule"], rule_y), (tx - 28, rule_y)], fill=accent, width=4)
    draw.line([(tx + tw + 28, rule_y), (tx + tw + layout["rule"], rule_y)], fill=accent, width=4)

    head_font, _ = fit_head(draw, caption, layout["head"], w - 130, layout["head_gap"])
    draw_centered(draw, caption, layout["head_y"], head_font, INK, w, line_gap=layout["head_gap"])

    shot = Image.open(shot_path).convert("RGB")
    sh = layout["shot_h"]
    sw = round(shot.width * sh / shot.height)
    if sw > layout["shot_max_w"]:
        sw = layout["shot_max_w"]
        sh = round(shot.height * sw / shot.width)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    sx = (w - sw) // 2
    sy = layout["shot_y"]
    radius = layout["radius"]

    # Soft paper shadow.
    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle([sx - 8, sy + 18, sx + sw + 8, sy + sh + 30], radius=radius + 10, fill=(55, 44, 34, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(32))
    img = Image.alpha_composite(img.convert("RGBA"), shadow).convert("RGB")
    img.paste(shot, (sx, sy), rounded_mask((sw, sh), radius))
    draw = ImageDraw.Draw(img)
    draw.rounded_rectangle([sx - 4, sy - 4, sx + sw + 3, sy + sh + 3], radius=radius + 4, outline=COBALT, width=6)

    # Photographic viewfinder brackets framing the device.
    bl = layout["bracket"]
    bw = layout["bracket_w"]
    bx0, by0, bx1, by1 = sx - 34, sy - 34, sx + sw + 34, sy + sh + 34
    bracket(draw, bx0, by0, 1, 1, bl, accent, bw)
    bracket(draw, bx1, by0, -1, 1, bl, accent, bw)
    bracket(draw, bx0, by1, 1, -1, bl, accent, bw)
    bracket(draw, bx1, by1, -1, -1, bl, accent, bw)

    foot_font = font(SANS_SEMI, layout["foot"])
    fw = draw.textlength(FOOTER, font=foot_font)
    draw.text(((w - fw) / 2, layout["foot_y"]), FOOTER, font=foot_font, fill=MUTED)
    return img


def main():
    if len(sys.argv) < 4:
        print("usage: make_store_shots.py <shots-tall> <shots-ipad> <out>")
        sys.exit(2)
    src, src_ipad, out = sys.argv[1], sys.argv[2], sys.argv[3]
    os.makedirs(out, exist_ok=True)
    iphone_layout = dict(title=24, title_y=46, rule=64, head=88, head_y=104, head_gap=14,
                         shot_y=392, shot_h=2300, shot_max_w=1130, radius=46,
                         bracket=82, bracket_w=7, foot=26, foot_y=2758)
    ipad_layout = dict(title=33, title_y=54, rule=88, head=114, head_y=136, head_gap=20,
                       shot_y=460, shot_h=2010, shot_max_w=1560, radius=52,
                       bracket=100, bracket_w=9, foot=33, foot_y=2652)
    for i, (name, caption, accent) in enumerate(SHOTS, 1):
        ip = compose(os.path.join(src, name), caption, accent, (1320, 2868), iphone_layout)
        ip.save(os.path.join(out, "iphone-%02d.png" % i), optimize=True)
        pd = compose(os.path.join(src_ipad, name), caption, accent, (2064, 2752), ipad_layout)
        pd.save(os.path.join(out, "ipad-%02d.png" % i), optimize=True)
        print("wrote", i, name, ip.size, pd.size)


if __name__ == "__main__":
    main()