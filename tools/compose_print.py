#!/usr/bin/env python3
"""Make the things to print: the box's front and back, the cartridge's
labels, and PDFs of them to print at 100%.

    python3 tools/compose_print.py OUT_DIR

Writes, in OUT_DIR:
  box-front.png, box-back.png     the box, 1500 by 2000 each
  pick-and-mix-box.pdf           the front and back, 5 by 6 2/3 inches a page
  label-front.png                 the cartridge's front label, 2 3/4 by 3 3/8 inches
  label-end.png                   its end label, 2 3/4 by 9/16 inches
  pick-and-mix-labels-letter.pdf, pick-and-mix-labels-a4.pdf
                                  both labels with crop marks, on US Letter or A4
  pick-and-mix-poster-games.pdf, pick-and-mix-poster-board.pdf
                                  a poster for each way to play, A3 upright
  box-front-small.jpg, box-back-small.jpg, label-front-small.jpg,
  poster-games-small.jpg, poster-board-small.jpg
                                  small ones for the web page
All at 300 dots an inch. The labels have 1/8 inch of bleed round them, as
cartridge makers ask for; the crop marks show the trim.

The layout is the studio's, adapted from Lot & Block's and Wake Diver's tools: bands of ink,
the title, three rules and the painting in a window. The painting comes
from an image model that cannot spell, so it has no lettering and all the
type is set here. The three rules are the page's toffee blue, allsort yellow and
lolly red. Uses macOS's HelveticaNeue.ttc through Pillow.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "art", "box.png")
SHOTS = os.path.join(ROOT, "site", "assets")
DPI = 300
W, H = 1500, 2000
INK, PAPER, DIM = (59, 10, 42), (255, 245, 248), (205, 158, 182)
TOFFEE, ALLSORT, LOLLY = (79, 148, 245), (245, 192, 44), (232, 69, 92)
TTC = "/System/Library/Fonts/HelveticaNeue.ttc"
TITLE = "PICK & MIX"
KIND = "A PARTY GAME  ·  ONE TO FOUR PLAYERS  ·  EARLY BUILD"
TAG = "A bag of small games, and a podium after every one."
FOCUS = 0.34        # how far down the painting each window is centred
_faces = {}


def face(*want):
    if want not in _faces:
        _faces[want] = 0
        for i in range(24):
            try:
                f = ImageFont.truetype(TTC, 40, index=i)
            except OSError:
                break
            if all(w.lower() in f.getname()[1].lower() for w in want):
                _faces[want] = i
                break
    return _faces[want]


def font(size, *want):
    return ImageFont.truetype(TTC, size, index=face(*want))


def fit(d, text, start, width, *want):
    size = start
    while d.textlength(text, font=font(size, *want)) > width:
        size -= 2
    return font(size, *want)


def window(w, h, focus=FOCUS, art=ART):
    """The painting cut to w by h."""
    art = Image.open(art).convert("RGB")
    s = max(w / art.width, h / art.height)
    art = art.resize((round(art.width * s), round(art.height * s)), Image.LANCZOS)
    cx = art.width // 2
    cy = min(art.height - h // 2, max(h // 2, int(art.height * focus)))
    return art.crop((cx - w // 2, cy - h // 2, cx - w // 2 + w, cy - h // 2 + h))


def rules(d, x0, x1, y, thick, gap):
    for i, c in enumerate((TOFFEE, ALLSORT, LOLLY)):
        d.rectangle([x0, y + i * gap, x1, y + i * gap + thick], fill=c)


def wrap(d, text, f, width):
    lines, cur = [], ""
    for word in text.split():
        if cur and d.textlength(cur + " " + word, font=f) > width:
            lines.append(cur)
            cur = word
        else:
            cur = (cur + " " + word).strip()
    return lines + [cur]


def foot(d, lines):
    f = font(33, "Medium")
    for k, (line, col) in enumerate(lines):
        d.text(((W - d.textlength(line, font=f)) / 2, H - 150 + 50 * k), line, font=f, fill=col)


def box_front():
    img = Image.new("RGB", (W, H), INK)
    d = ImageDraw.Draw(img)
    pad, y = 70, 60
    d.text((pad, y), "RETROVERSE STUDIOS", font=font(34, "Medium"), fill=PAPER)
    d.text((pad, y + 46), KIND, font=font(34, "Medium"), fill=DIM)
    tf = fit(d, TITLE, 300, W - 2 * pad, "Condensed", "Bold")
    tb = d.textbbox((0, 0), TITLE, font=tf)
    ty = 190
    d.text((pad, ty - tb[1]), TITLE, font=tf, fill=PAPER)
    ry = ty + (tb[3] - tb[1]) + 40
    d.text((pad, ry), TAG.upper(), font=font(38, "Medium"), fill=ALLSORT)
    ry += 78
    rules(d, pad, W - pad, ry, 14, 26)
    top, bottom = ry + 80, H - 180
    img.paste(window(W - 2 * pad, bottom - top), (pad, top))
    d.rectangle([pad, top, W - pad, bottom], outline=PAPER, width=4)
    foot(d, (("VIDEO GAME CARTRIDGE  ·  64K", PAPER),
             ("FOR THE ATARI 2600  ·  NOT MADE OR ENDORSED BY ATARI", DIM)))
    return img


BLURB = ("Hold your nerve for nineteen seconds. Count the falling stars. Get rid of the potato. Every game "
         "is over in a minute or so, up to four can play, and there is a podium after each. Nobody has to be "
         "good at video games. You do have to be good at waiting.")
POINTS = ["Twelve small games, most with one button",
          "One to four players, on two joysticks or a Quadtari",
          "Easy, Normal or Hard for the whole party",
          "Gold, silver, bronze and a medal table after every game",
          "Hidden rounds, false bells and a fuse nobody can see",
          "Four bags of games, or fill your own"]
VIEWS = [("shot-many.png", "How many? Watch, then guess"), ("shot-potato.png", "Hot potato"),
         ("shot-shoot.png", "Shoot-out: wait for the bell"), ("shot-podium4.png", "And a podium every time")]


def box_back():
    img = Image.new("RGB", (W, H), INK)
    d = ImageDraw.Draw(img)
    pad, y = 70, 60
    tf = font(120, "Condensed", "Bold")
    d.text((pad, y), TITLE, font=tf, fill=PAPER)
    y += 150
    rules(d, pad, W - pad, y, 10, 20)
    y += 90
    f = font(40, "Medium")
    for line in wrap(d, BLURB, f, W - 2 * pad):
        d.text((pad, y), line, font=f, fill=PAPER)
        y += 54
    y += 26
    f = font(36, "Medium")
    for p in POINTS:
        d.rectangle([pad, y + 12, pad + 18, y + 30], fill=LOLLY)
        d.text((pad + 40, y), p, font=f, fill=PAPER)
        y += 52
    y += 30
    gap = 40
    vw = (W - 2 * pad - gap) // 2
    vh = min(round(vw * 0.66), (H - 230 - y - gap - 2 * 50) // 2)
    cf = font(30, "Medium")
    for k, (name, cap) in enumerate(VIEWS):
        shot = Image.open(os.path.join(SHOTS, name)).convert("RGB")
        s = min(vw / shot.width, vh / shot.height)
        shot = shot.resize((round(shot.width * s), round(shot.height * s)), Image.NEAREST)
        x0 = pad + (k % 2) * (vw + gap)
        y0 = y + (k // 2) * (vh + 50 + gap)
        d.rectangle([x0, y0, x0 + vw, y0 + vh], fill=(0, 0, 0), outline=DIM, width=3)
        img.paste(shot, (x0 + (vw - shot.width) // 2, y0 + (vh - shot.height) // 2))
        d.rectangle([x0, y0, x0 + vw, y0 + vh], outline=DIM, width=3)
        d.text((x0, y0 + vh + 8), cap, font=cf, fill=DIM)
    f = font(30, "Medium")
    for k, (line, col) in enumerate((
            ("One or two joysticks, or four on a Quadtari. Made with the help of generative AI models:", DIM),
            ("the full account is at pick-and-mix.retroverse.studio", DIM),
            ("FOR THE ATARI 2600  ·  NOT MADE OR ENDORSED BY ATARI", PAPER))):
        d.text(((W - d.textlength(line, font=f)) / 2, H - 185 + 46 * k), line, font=f, fill=col)
    return img


def poster(art, shout, call, says, focus=0.5):
    """A3 upright at 300 dots an inch. The painting is made at 896 by 1152
    and is enlarged about three and a half times here, so it is soft close to."""
    w, h, pad = 3508, 4961, 190
    img = Image.new("RGB", (w, h), INK)
    d = ImageDraw.Draw(img)
    d.text((pad, 120), "RETROVERSE STUDIOS", font=font(66, "Medium"), fill=PAPER)
    d.text((w - pad, 120), "FOR THE ATARI 2600", font=font(66, "Medium"), fill=DIM, anchor="ra")
    y = 240
    for text, col, size in ((TITLE, PAPER, 350), (shout, ALLSORT, 290)):
        f = fit(d, text, size, w - 2 * pad, "Condensed", "Bold")
        b = d.textbbox((0, 0), text, font=f)
        d.text((pad, y - b[1]), text, font=f, fill=col)
        y += b[3] - b[1] + 60
    rules(d, pad, w - pad, y, 20, 38)
    top, bottom = y + 140, h - 640
    img.paste(window(w - 2 * pad, bottom - top, focus, art), (pad, top))
    d.rectangle([pad, top, w - pad, bottom], outline=PAPER, width=8)
    f = fit(d, call, 150, w - 2 * pad, "Condensed", "Bold")
    d.text((w / 2, h - 535), call, font=f, fill=PAPER, anchor="mm")
    f = font(76, "Medium")
    for k, line in enumerate(wrap(d, says, f, w - 2 * pad - 200)):
        d.text((w / 2, h - 400 + 100 * k), line, font=f, fill=PAPER, anchor="mm")
    d.text((w / 2, h - 150), "ONE TO FOUR PLAYERS  ·  pick-and-mix.retroverse.studio", font=font(62, "Medium"), fill=DIM, anchor="mm")
    return img


# Two posters: one for each way to play
POSTERS = {
    "games": (os.path.join(ROOT, "art", "party.png"), "TWELVE GAMES. ONE BAG.", "THROW IT. CATCH IT. STACK IT. DUCK!",
              "Lob the hot potato before it goes bang. Hold your nerve, and your button. Then climb the podium and let everybody know about it.", 0.55),
    "board": (os.path.join(ROOT, "art", "board.png"), "ROLL. DUEL. WIN.", "STOP THE DIE. NAME YOUR RIVAL.",
              "Land on red and call somebody out. Land on yellow and it is everyone at once. Four sweets, ten squares and one champion.", 0.48),
}


def label_front():
    """2 3/4 by 3 3/8 inches, with 1/8 inch of bleed all round."""
    bleed = DPI // 8
    w, h = round(2.75 * DPI) + 2 * bleed, round(3.375 * DPI) + 2 * bleed
    img = Image.new("RGB", (w, h), INK)
    d = ImageDraw.Draw(img)
    safe = bleed + DPI // 8                     # keep the type an 1/8 inch inside the trim
    d.text((safe, safe), "RETROVERSE STUDIOS", font=font(26, "Medium"), fill=DIM)
    tf = fit(d, TITLE, 160, w - 2 * safe, "Condensed", "Bold")
    tb = d.textbbox((0, 0), TITLE, font=tf)
    ty = safe + 44
    d.text((safe, ty - tb[1]), TITLE, font=tf, fill=PAPER)
    ry = ty + tb[3] - tb[1] + 22
    rules(d, safe, w - safe, ry, 7, 14)
    top, bottom = ry + 60, h - safe - 70
    img.paste(window(w - 2 * safe, bottom - top), (safe, top))
    d.rectangle([safe, top, w - safe, bottom], outline=PAPER, width=3)
    line = "FOR THE ATARI 2600"
    f = font(28, "Medium")
    d.text(((w - d.textlength(line, font=f)) / 2, h - safe - 44), line, font=f, fill=PAPER)
    return img


def label_end():
    """2 3/4 by 9/16 inches, with 1/8 inch of bleed all round: the title as
    it shows on a shelf."""
    bleed = DPI // 8
    w, h = round(2.75 * DPI) + 2 * bleed, round(0.5625 * DPI) + 2 * bleed
    img = Image.new("RGB", (w, h), INK)
    d = ImageDraw.Draw(img)
    rules(d, 0, w, h - bleed - 26, 4, 9)
    tf = fit(d, TITLE, 96, w - 2 * bleed - 140, "Condensed", "Bold")
    tb = d.textbbox((0, 0), TITLE, font=tf)
    d.text((bleed + 40, (h - 30 - (tb[3] - tb[1])) / 2 - tb[1]), TITLE, font=tf, fill=PAPER)
    d.text((w - bleed - 40, h / 2 - 22), "2600", font=font(22, "Medium"), fill=ALLSORT, anchor="rm")
    return img


def crops(d, x, y, w, h, bleed):
    """Crop marks at the trim of a label pasted at x, y with its bleed."""
    length, gap = 60, 12
    for cx, cy in ((x + bleed, y + bleed), (x + w - bleed, y + bleed), (x + bleed, y + h - bleed),
                   (x + w - bleed, y + h - bleed)):
        sx = -1 if cx < x + w / 2 else 1
        sy = -1 if cy < y + h / 2 else 1
        d.line([(cx + sx * (bleed + gap), cy), (cx + sx * (bleed + gap + length), cy)], fill=(0, 0, 0), width=2)
        d.line([(cx, cy + sy * (bleed + gap)), (cx, cy + sy * (bleed + gap + length))], fill=(0, 0, 0), width=2)


def sheet(size, front, end):
    """The labels on a page, twice over, with crop marks and a note."""
    page = Image.new("RGB", size, (255, 255, 255))
    d = ImageDraw.Draw(page)
    d.text((150, 150), "PICK & MIX: CARTRIDGE LABELS", font=font(44, "Condensed", "Bold"), fill=(0, 0, 0))
    d.text((150, 215), "Print at 100% (actual size). Cut on the crop marks. Front 2 3/4 x 3 3/8 in, "
           "end 2 3/4 x 9/16 in.", font=font(34, "Medium"), fill=(60, 60, 60))
    bleed = DPI // 8
    for k in range(2):
        x, y = 150 + k * (front.width + 200), 420
        page.paste(front, (x, y))
        crops(d, x, y, front.width, front.height, bleed)
        y2 = y + front.height + 200
        page.paste(end, (x, y2))
        crops(d, x, y2, end.width, end.height, bleed)
    return page


def main(out):
    os.makedirs(out, exist_ok=True)
    front, back = box_front(), box_back()
    front.save(os.path.join(out, "box-front.png"))
    back.save(os.path.join(out, "box-back.png"))
    front.save(os.path.join(out, "pick-and-mix-box.pdf"), resolution=DPI, save_all=True, append_images=[back])
    lf, le = label_front(), label_end()
    lf.save(os.path.join(out, "label-front.png"), dpi=(DPI, DPI))
    le.save(os.path.join(out, "label-end.png"), dpi=(DPI, DPI))
    for name, size in (("letter", (2550, 3300)), ("a4", (2480, 3508))):
        sheet(size, lf, le).save(os.path.join(out, f"pick-and-mix-labels-{name}.pdf"), resolution=DPI)
    for name, im in (("box-front", front), ("box-back", back), ("label-front", lf)):
        im.resize((600, round(600 * im.height / im.width)), Image.LANCZOS).save(
            os.path.join(out, f"{name}-small.jpg"), quality=85)
    for name, words in POSTERS.items():
        po = poster(*words)
        po.save(os.path.join(out, f"pick-and-mix-poster-{name}.pdf"), resolution=DPI)
        po.resize((900, round(900 * po.height / po.width)), Image.LANCZOS).save(os.path.join(out, f"poster-{name}-small.jpg"), quality=85)
    print(f"box, labels and their PDFs in {os.path.relpath(out, ROOT)}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
