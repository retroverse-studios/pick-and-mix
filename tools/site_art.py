"""Draws the web page's pictures, dot by dot, in the shapes a 2600 can make:
sprites 8 dots wide in one colour to a line, and steps and letters in blocks.

    python3 tools/site_art.py        needs Pillow
"""
import os
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "site", "assets")

PLAYERS = {
"lolly": ("#e8455c", """
..XXXX..
.XXXXXX.
XX.XX.XX
XX.XX.XX
XXXXXXXX
X.XXXX.X
XX....XX
.XXXXXX.
..XXXX..
...XX...
XX.XX.XX
.XXXXXX.
...XX...
..X..X..
..X..X..
.XX..XX."""),
"toffee": ("#4f94f5", """
........
X......X
XX....XX
XXXXXXXX
.X.XX.X.
.X.XX.X.
.XXXXXX.
.X.XX.X.
.XX..XX.
XXXXXXXX
XX....XX
X......X
..X..X..
..X..X..
..X..X..
.XX..XX."""),
"baby": ("#3fb870", """
..XXXX..
.XXXXXX.
.X.XX.X.
.XXXXXX.
.X.XX.X.
.XX..XX.
..XXXX..
.XXXXXX.
XXXXXXXX
X.XXXX.X
X.XXXX.X
..XXXX..
..XXXX..
..X..X..
..X..X..
.XX..XX."""),
"allsort": ("#f5c02c", """
........
XXXXXXXX
XXXXXXXX
X.XXXX.X
X.XXXX.X
XXXXXXXX
X.XXXX.X
XX....XX
XXXXXXXX
........
XXXXXXXX
XXXXXXXX
..X..X..
..X..X..
..X..X..
.XX..XX."""),
}

GAMES = {
"hold": """
...XX...
..XXXX..
...XX...
..XXXX..
.XXXXXX.
.XX.XXX.
XXX.XXXX
XXX.XXXX
XXX.XXXX
XXX...XX
XXXXXXXX
XXXXXXXX
.XXXXXX.
.XXXXXX.
..XXXX..
........""",
"many": """
...XX...
...XX...
XXXXXXXX
.XXXXXX.
..XXXX..
.XX..XX.
.X....X.
........
.XX.....
XXXX.XXX
XXXX.XXX
XXXX.XXX
XXXX.XXX
XXXX.XXX
.XX..XXX
........""",
"potato": """
.....X.X
......X.
.....X.X
....X...
..XXXX..
.XXXXXX.
.X.XXXXX
XXXXXXXX
XXXXX.XX
XXXXXXXX
XX.XXXXX
XXXXXXX.
XXXXX.X.
.XXXXXX.
..XXXX..
........""",
"shoot": """
........
........
.......X
X.....XX
XXXXXXXX
XXXXXXXX
XXXXXXXX
...XXXXX
...X.XXX
...XXXXX
.....XXX
.....XXX
....XXXX
....XXXX
....XXX.
........""",
"duck": """
........
..XXX...
.XX.XX..
.XXXXX..
XXXXXX..
XXXXXX..
..XXX...
..XXX..X
.XXXXXXX
.XXXXXXX
.XX..XXX
.XXXXXXX
..XXXXX.
...X.X..
..XX.XX.
........""",
"sack": """
...XX...
..XXXX..
..X.XX..
..XX.X..
..XXXX..
...XX...
........
X.X..X.X
........
XXX.....
XXX.....
XXXX....
XXXXXXX.
XXXXXXXX
XXXXXXXX
........""",
"catch": """
...XX...
..XXXX..
..XXXX..
...XX...
........
...XX...
...XX...
........
X......X
XX....XX
XXXXXXXX
X.X.X.XX
XX.X.X.X
XXXXXXXX
.XXXXXX.
........""",
"stack": """
.XXXXX..
.XXXXX..
.XXXXX..
........
..XXXXX.
..XXXXX.
..XXXXX.
........
.XXXXXX.
.XXXXXX.
.XXXXXX.
........
XXXXXXXX
XXXXXXXX
XXXXXXXX
........""",
"copy": """
..XXXXXX
..XXXXXX
..X....X
..X....X
..X....X
..X....X
..X....X
..X....X
..X....X
XXX..XXX
XXX..XXX
XXX..XXX
.X....X.
........
........
........""",
"doors": """
XXXXXXXX
X......X
X.XXXX.X
X.XXXX.X
X.XXXX.X
X.XXXX.X
X.XXXX.X
X.XXX..X
X.XXX..X
X.XXXX.X
X.XXXX.X
X.XXXX.X
X.XXXX.X
X.XXXX.X
XXXXXXXX
........""",
"together": """
........
...XXXX.
...XXXX.
..X....X
..X....X
.X.X..X.
.X....X.
.X.X.X..
X.XX.X..
X.X.XX..
X.XXXX..
XXXXX...
.XXXX...
........
XXXXXXXX
........""",
"outbid": """
.XXXXXX.
.XXXXXX.
X......X
X......X
X..XX..X
X.X..X.X
X....X.X
X...X..X
X..X...X
X..X...X
X......X
X..X...X
X..X...X
X......X
.XXXXXX.
........""",
}

FONT = {
"P": "XXXX. X...X X...X XXXX. X.... X.... X....",
"I": "XXXXX ..X.. ..X.. ..X.. ..X.. ..X.. XXXXX",
"C": ".XXXX X.... X.... X.... X.... X.... .XXXX",
"K": "X...X X..X. X.X.. XX... X.X.. X..X. X...X",
"M": "X...X XX.XX X.X.X X...X X...X X...X X...X",
"X": "X...X X...X .X.X. ..X.. .X.X. X...X X...X",
"&": ".XX.. X..X. X.X.. .X... X.X.X X..X. .XX.X",
"1": ".X. XX. .X. .X. XXX", "2": "XX. ..X .X. X.. XXX", "3": "XX. ..X .X. ..X XX.",
}


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def rows(text):
    r = text.split()
    assert len(r) == 16 and all(len(x) == 8 for x in r), text
    return r


def sprite_png(name, text, colour, sx, sy):
    im = Image.new("RGBA", (8, 16))
    for y, row in enumerate(rows(text)):
        for x, c in enumerate(row):
            if c == "X":
                im.putpixel((x, y), rgb(colour) + (255,))
    im.resize((8 * sx, 16 * sy), Image.NEAREST).save(os.path.join(OUT, name + ".png"), optimize=True)


W, H = 160, 118
SKY = "#3b0a2a"


def scene():
    im = Image.new("RGB", (W, H), rgb(SKY))

    def box(x, y, w, h, c):
        for j in range(max(0, y), min(H, y + h)):
            for i in range(max(0, x), min(W, x + w)):
                im.putpixel((i, j), rgb(c))

    def put(name, x, floor):
        colour, text = PLAYERS[name]
        for y, row in enumerate(rows(text)):
            for i, c in enumerate(row):
                if c == "X":
                    box(x + i * 2, floor - 32 + y * 2, 2, 2, colour)

    # the name, in blocks, with a colour to each pair of lines
    bars = ["#ffd9e4", "#ffc2d3", "#ffabc2", "#ff94b1", "#ff7da0", "#ff6890", "#ff5480",
            "#ff6890", "#ff7da0", "#ff94b1", "#ffabc2", "#ffc2d3", "#ffd9e4", "#ffe9ef"]
    x = 28
    for ch in "PICK & MIX":
        if ch == " ":
            x += 6
            continue
        for r, row in enumerate(FONT[ch].split()):
            for i, c in enumerate(row):
                if c == "X":
                    box(x + i * 2, 8 + r * 4, 2, 2, bars[r * 2])
                    box(x + i * 2, 10 + r * 4, 2, 2, bars[r * 2 + 1])
        x += 12
    # the steps and the floor
    floor = 106
    steps = [(48, 20, "#c9ccd6", "2"), (72, 30, "#f5c02c", "1"), (96, 12, "#c97b3d", "3")]
    for sx, h, c, n in steps:
        box(sx, floor - h, 24, h, c)
        g = FONT[n].split()
        for r, row in enumerate(g):
            for i, d in enumerate(row):
                if d == "X":
                    box(sx + 9 + i * 2, floor - h + 2 + r * 2 - (1 if h == 12 else 0), 2, 2, SKY)
    box(0, floor, W, H - floor, "#8f1d4e")
    for i in range(0, W, 16):
        box(i, floor, 8, H - floor, "#ffd9e4")
    put("toffee", 52, floor - 20)
    put("lolly", 76, floor - 30)
    put("baby", 100, floor - 12)
    put("allsort", 128, floor)
    return im


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for n, (c, t) in PLAYERS.items():
        sprite_png(n, t, c, 8, 5)
    for n, t in GAMES.items():
        sprite_png("game-" + n, t, "#2b0a1e", 8, 5)
    s = scene()
    s.resize((W * 8, H * 5), Image.NEAREST).save(os.path.join(OUT, "podium.png"), optimize=True)
    # the card shown when the page is shared, 1200 by 630
    card = Image.new("RGB", (1200, 630), rgb(SKY))
    card.paste(s.resize((1200, 590), Image.NEAREST), (0, 0))
    card.paste(card.crop((0, 570, 1200, 590)).resize((1200, 60), Image.NEAREST), (0, 570))
    card.save(os.path.join(OUT, "card.png"), optimize=True)
