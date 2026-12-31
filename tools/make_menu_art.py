"""Draw the LCARS art for the Open-Shell skin and the taskbar Start label (original art; Pillow + the repo's Antonio).

    python tools/make_menu_art.py             # writes openshell/skin/*.png and windhawk/assets/start-01-access-v1.png
    python tools/make_menu_art.py --selftest  # checks sizes, slices and key pixels; writes nothing
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SKIN = ROOT / "openshell" / "skin"
LABEL = ROOT / "windhawk" / "assets" / "start-01-access-v1.png"
FONT = ROOT / "rainmeter" / "LCARS" / "@Resources" / "Fonts" / "Antonio-VariableFont_wght.ttf"

# Palette: rainmeter/LCARS/@Resources/Variables.inc. Geometry: the frame's elbow radii (R = 2 * RI).
CARROT, GOLD, PEACH, LILAC, BELL, ROSE = "#FF9933", "#FFCC66", "#FF9966", "#CC99CC", "#9999CC", "#CC6666"
TEXT, BLACK, HOVER = "#FF9900", "#000000", "#FFFFFF"  # launcher states: color, hover white, pressed TEXT
CLEAR = (0, 0, 0, 0)
BAND, BAR, R, RI, GAP = 150, 28, 40, 20, 4
TOP = 84                                    # top slice: bar, inner elbow and the elbow's code
BLOCK = 60                                  # height of each numbered block above the taskbar
BLOCKS = [(GOLD, "05-1984"), (LILAC, "06-2251"), (PEACH, "07-0313")]
BOTTOM = len(BLOCKS) * (BLOCK + GAP) + GAP  # bottom slice
CAP = 24                                    # rounded end of the top bar
LEFT = BAND + RI + GAP                      # first x slice: band + inner elbow
SLICES = {                                  # (x slices, y slices), as written in openshell/skin/skin.txt
    "main": ([LEFT, 1, 4, 4, 1, CAP], [TOP, 1, BOTTOM]),
    "main3": ([LEFT, 1, CAP], [TOP, 1, BOTTOM]),
}
PILL = 12                                   # pill corner radius = its corner slice
SS = 4                                      # supersampling factor for smooth curves


def font(px):
    f = ImageFont.truetype(str(FONT), px)
    f.set_variation_by_name("SemiBold")
    return f


def box(x0, y0, x1, y1):
    """Supersampled box for [x0, x1) x [y0, y1) (Pillow boxes are inclusive)."""
    return [x0 * SS, y0 * SS, x1 * SS - 1, y1 * SS - 1]


def canvas(w, h, fill=CLEAR):
    img = Image.new("RGBA", (w * SS, h * SS), fill)
    return img, ImageDraw.Draw(img)


def finish(img):
    # BOX averages each SS x SS block only: edges on pixel boundaries (the 1 px stretched rows) stay clean.
    return img.resize((img.width // SS, img.height // SS), Image.BOX)


def label(img, text, right, bottom, px, color=BLACK):
    """Right- and bottom-aligned text at final scale, like the codes on the launcher column."""
    d = ImageDraw.Draw(img)
    f = font(px)
    _, _, r, b = d.textbbox((0, 0), text, font=f)
    d.text((right - r, bottom - b), text, font=f, fill=color)


def main_bitmap(name):
    """Menu background: elbow (band + top bar) at the top-left, numbered blocks above the taskbar, rounded bar end."""
    xs, ys = SLICES[name]
    w, h = sum(xs), sum(ys)
    elbow_bottom = h - BOTTOM
    img, d = canvas(w, h, BLACK)
    d.rectangle(box(0, 0, R, R), fill=CLEAR)                                        # outside the outer curve
    d.pieslice(box(0, 0, 2 * R, 2 * R), 180, 270, fill=CARROT)                      # outer curve
    d.rectangle(box(0, R, BAND, elbow_bottom), fill=CARROT)                         # band
    d.rectangle(box(R, 0, BAND, R), fill=CARROT)                                    # band, beside the curve
    d.rectangle(box(R, 0, w - CAP, BAR), fill=CARROT)                               # bar
    d.rectangle(box(BAND, BAR, BAND + RI, BAR + RI), fill=CARROT)                   # inner corner...
    d.pieslice(box(BAND, BAR, BAND + 2 * RI, BAR + 2 * RI), 180, 270, fill=BLACK)   # ...made concave
    d.rectangle(box(w - CAP, 0, w, BAR), fill=CLEAR)
    d.rounded_rectangle(box(w - CAP - BAR, 0, w, BAR), radius=BAR // 2 * SS, fill=CARROT)  # bar end
    y = elbow_bottom + GAP
    for color, _ in BLOCKS:
        d.rectangle(box(0, y, BAND, y + BLOCK), fill=color)
        y += BLOCK + GAP
    img = finish(img)
    label(img, "04-1047", BAND - 6, TOP - 6, 20)
    y = elbow_bottom + GAP
    for _, text in BLOCKS:
        label(img, text, BAND - 6, y + BLOCK - 4, 20)
        y += BLOCK + GAP
    return img


def pill(color):
    n = 2 * PILL + 1
    img, d = canvas(n, n)
    d.rounded_rectangle(box(0, 0, n, n), radius=PILL * SS, fill=color)
    return finish(img)


def split_pill(color):
    """Action part and arrow part, 4 px apart (slices PILL,1,4,4,1,PILL)."""
    w, h = 2 * PILL + 10, 2 * PILL + 1
    img, d = canvas(w, h)
    d.rounded_rectangle(box(0, 0, PILL + 3, h), radius=PILL * SS, fill=color, corners=(True, False, False, True))
    d.rounded_rectangle(box(PILL + 7, 0, w, h), radius=PILL * SS, fill=color, corners=(False, True, True, False))
    return finish(img)


def states(*imgs):
    """Stack state images top to bottom: Open-Shell reads a split selection's state N at y = N * height
    (MenuPaint.cpp, 'draw selection background'). Split items: 0 = the other half is hot (left clear), 1 = hot.
    Shutdown button: 0 = normal, 1 = hot, 2 = pressed. A missing state reads past the image and draws nothing."""
    w, h = imgs[0].size
    out = Image.new("RGBA", (w, h * len(imgs)), CLEAR)
    for i, im in enumerate(imgs):
        out.paste(im, (0, i * h))
    return out


def separator():
    img, d = canvas(9, 8)
    d.rectangle(box(0, 2, 9, 6), fill=BELL)
    return finish(img)


def title(text="LIBRARY COMPUTER", px=26, pad=8):
    """Title in a gap of the top bar: orange text on black, as tall as the bar."""
    f = font(px)
    l, t, r, b = ImageDraw.Draw(Image.new("RGBA", (1, 1))).textbbox((0, 0), text, font=f)
    img = Image.new("RGBA", (r - l + 2 * pad, BAR), BLACK)
    ImageDraw.Draw(img).text((pad - l, (BAR - (b - t)) // 2 - t), text, font=f, fill=TEXT)
    return img


def start_label():
    """'01 ACCESS' for the taskbar Start button: black on transparent, over the orange block (150 x 56)."""
    img = Image.new("RGBA", (BAND, 56), CLEAR)
    label(img, "01 ACCESS", BAND - 6, 56 - 6, 22)
    return img


IMAGES = {
    "main": lambda: main_bitmap("main"),
    "main3": lambda: main_bitmap("main3"),
    "sel1": lambda: pill(GOLD),
    "split1": lambda: states(split_pill(CLEAR), split_pill(GOLD)),
    "sel2": lambda: pill(LILAC),
    "split2": lambda: states(split_pill(CLEAR), split_pill(LILAC)),
    "sep": separator,
    "shutdown": lambda: states(split_pill(ROSE), split_pill(HOVER), split_pill(TEXT)),
    "title": title,
}


def selftest():
    imgs = {name: make() for name, make in IMAGES.items()}
    carrot = (0xFF, 0x99, 0x33)
    for name, (xs, ys) in SLICES.items():
        im = imgs[name]
        assert im.size == (sum(xs), sum(ys)), (name, im.size)
        assert im.getpixel((0, 0))[3] == 0, (name, "outer elbow corner must be transparent")
        assert im.getpixel((sum(xs) - 1, 0))[3] == 0, (name, "bar end corner must be transparent")
        assert im.getpixel((BAND // 2, TOP))[:3] == carrot, (name, "band on the stretched row")
        assert im.getpixel((LEFT, TOP)) == (0, 0, 0, 255), (name, "menu body must be opaque black")
        assert im.getpixel((BAND + 2, BAR + 2))[:3] == carrot, (name, "inner elbow corner")
    for name in ("sel1", "sel2"):
        im = imgs[name]
        assert im.size == (2 * PILL + 1, 2 * PILL + 1) and im.getpixel((0, 0))[3] == 0, name
        assert im.getpixel((PILL, PILL))[3] == 255, name
    h = 2 * PILL + 1
    for name, n in (("split1", 2), ("split2", 2), ("shutdown", 3)):
        im = imgs[name]
        assert im.size == (2 * PILL + 10, n * h), (name, im.size)
        for s in range(n):
            assert im.getpixel((PILL + 5, s * h + PILL))[3] == 0, (name, s, "gap between the halves")
            assert im.getpixel((PILL, s * h + PILL))[3] == (0 if name != "shutdown" and s == 0 else 255), (name, s)
    assert imgs["shutdown"].getpixel((PILL, h + PILL))[:3] == (255, 255, 255), "shutdown hover is white"
    assert imgs["title"].height == BAR
    assert start_label().size == (BAND, 56)
    print("selftest ok")


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        selftest()
    else:
        SKIN.mkdir(parents=True, exist_ok=True)
        LABEL.parent.mkdir(parents=True, exist_ok=True)
        for name, make in IMAGES.items():
            make().save(SKIN / f"{name}.png")
        start_label().save(LABEL)
        print(f"wrote {len(IMAGES)} skin images to {SKIN} and {LABEL.name}")
