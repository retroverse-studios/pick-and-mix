"""Makes cart/data.inc (letters, words, sweets, shapes and title) and cart/rules.inc (tables the rules need).

    python3 tools/cart_data.py
"""
import os
import random
from site_art import PLAYERS

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "cart", "data.inc")

# letters are 3 dots wide and 5 tall, two to a byte
FONT = {
" ": "... ... ... ... ...", "0": "XXX X.X X.X X.X XXX", "1": ".X. XX. .X. .X. XXX", "2": "XXX ..X XXX X.. XXX",
"3": "XXX ..X .XX ..X XXX", "4": "X.X X.X XXX ..X ..X", "5": "XXX X.. XXX ..X XXX", "6": "XXX X.. XXX X.X XXX",
"7": "XXX ..X ..X .X. .X.", "8": "XXX X.X XXX X.X XXX", "9": "XXX X.X XXX ..X XXX", "A": ".X. X.X XXX X.X X.X",
"B": "XX. X.X XX. X.X XX.", "C": ".XX X.. X.. X.. .XX", "D": "XX. X.X X.X X.X XX.", "E": "XXX X.. XX. X.. XXX",
"F": "XXX X.. XX. X.. X..", "G": ".XX X.. X.X X.X .XX", "H": "X.X X.X XXX X.X X.X", "I": "XXX .X. .X. .X. XXX",
"J": "..X ..X ..X X.X .X.", "K": "X.X X.X XX. X.X X.X", "L": "X.. X.. X.. X.. XXX", "M": "X.X XXX XXX X.X X.X",
"N": "XX. X.X X.X X.X X.X", "O": ".X. X.X X.X X.X .X.", "P": "XX. X.X XX. X.. X..", "Q": ".X. X.X X.X XXX .XX", "R": "XX. X.X XX. X.X X.X",
"S": ".XX X.. .X. ..X XX.", "T": "XXX .X. .X. .X. .X.", "U": "X.X X.X X.X X.X XXX", "V": "X.X X.X X.X X.X .X.",
"W": "X.X X.X XXX XXX X.X", "X": "X.X X.X .X. X.X X.X", "Y": "X.X X.X .X. .X. .X.", ".": "... ... ... ... .X.",
"!": ".X. .X. .X. ... .X.", "?": "XX. ..X .X. ... .X.", "*": "..XX .XXX .XXX .XXX ..XX", "+": "XX.. XXX. XXX. XXX. XX..",   # the two halves of a medal
}
CODE = {c: i * 5 for i, c in enumerate(FONT)}

SHELF = []      # which dots of the shelf each game has: for the paddles' bank
MSGS = [("Blank", ""), ("Press", " PRESS FIRE"), ("Fire", " HOLD FIRE"), ("Hidden", "HIDDEN ROUND"), ("Over", "DONT GO OVER"),
        ("Holding", "KEEP HOLDING"), ("Seconds", "    SECONDS"), ("Lolly", "LOLLY"), ("Toffee", "TOFFEE"), ("LWins", " LOLLY WINS"),
        ("TWins", "TOFFEE WINS"), ("Jelly", "JELLY"), ("Allsort", "ALLSORT"), ("JWins", " JELLY WINS"), ("AWins", "ALLSORT WINS"), ("Share", "UP TO SHARE"), ("OwnJoy", "OWN JOYSTICK"), ("OneJoy", "ONE JOYSTICK"), ("Party", "    PARTY"), ("Board", "    BOARD"), ("Alone", "   ALONE"), ("Duel", "    DUEL"), ("Every", "  EVERYONE"), ("Rival", "PICK A RIVAL"), ("Pts3", "  3 POINTS"), ("Pts0", " NO POINTS"), ("Pts1", "A POINT EACH"), ("Next", " NEXT PAIR"), ("Bangs4", "   BANGS"), ("Draw4", "   POINTS"), ("Tie", "   A TIE"), ("Nobody", "   NOBODY"), ("Champ", "  CHAMPION"), ("Right", " PUSH RIGHT"), ("Under", "  .   UNDER"),
        ("OverBy", "  .   OVER"), ("Exact", "  EXACTLY!"), ("Decide", "  DECIDER"), ("Outside", "  .   OUT!"),
        ("All", "  ASSORTED"), ("OneB", " ONE BUTTON"), ("Heads", "   HEADS"), ("Hands", "   HANDS"), ("Games", "     GAMES"), ("Turns", "     TURNS"), ("Mix", "  YOUR MIX"), ("Fill", "YOUR MIX"), ("Done", "    DONE"), ("HoldIt", "  HOLD IT"), ("HowQ", " HOW MANY?"), ("How", "  HOW MANY"), ("Watch", " WATCH THEM"),
        ("Tap", "  TAP FIRE"), ("AskStar", "   STARS?"), ("AskBall", "   BALLS?"), ("AskSquare", "  SQUARES?"),
        ("Easy", "    EASY"), ("Normal", "   NORMAL"), ("Hard", "    HARD"),
        ("Hot", " HOT POTATO"), ("Pass", "FIRE TO PASS"), ("Bang", "   BANG!"),
        ("CStar", "   STARS"), ("CBall", "   BALLS"), ("CSquare", "   SQUARES"),
        ("Shoot", " SHOOT OUT"), ("Wait", "WAIT FOR IT"), ("Now", "   FIRE!"), ("Early", " TOO EARLY"), ("Duck", " DUCK SHOOT"), ("Colour", "YOUR COLOUR"),
        ("Sack", " HACKY SACK"), ("Kick", "FIRE TO KICK"),
        ("Catch", "   CATCH"), ("Dodge", "DODGE BRICKS"), ("Sweets", "   SWEETS"),
        ("Stack", "   STACK"), ("Drop", "FIRE TO DROP"), ("Blocks", "   BLOCKS"),
        ("Copy", "  COPY ME"), ("Push", "PUSH TO COPY"), ("Tunes", "    TUNES"),
        ("Doors", "SECRET DOORS"), ("Pick", " TAP TO PICK"), ("Points", "   POINTS"), ("Jars", "ALL TOGETHER"), ("Pour", "HOLD TO POUR"),
        ("Outbid", "   OUTBID"), ("Tip", " IT TIPPED!"), ("Swt4", "    SWEETS"), ("ToWin", "    TO WIN"), ("Sticks", " STICKS ONLY"), ("GLolly", "   LOLLY"), ("GToffee", "   TOFFEE"), ("GJelly", "   JELLY"), ("GAllsort", "  ALLSORT"), ("Bids", "     ?      "),
        ("Ducks", "    DUCKS"), ("Kicks", "    KICKS"),
        ("Bangs", "0  BANGS  0"), ("Wins", "0   WINS  0")]     # these two last: numbers go in them

# the falling shapes: 8 dots wide, drawn double width, 18 lines tall
SHAPES = {
"star": "...X.... ...X.... ...X.... ..XXX... ..XXX... XXXXXXX. XXXXXXX. .XXXXX.. .XXXXX.. ..XXX... ..XXX... .XXXXX.. .XXXXX.. .XX.XX.. XX...XX. XX...XX. X.....X. X.....X.",
"ball": "..XX.... ..XX.... .XXXX... .XXXX... XXXXXX.. XX.XXX.. X.XXXX.. X.XXXX.. XXXXXX.. XXXXXX.. XXXXXX.. XXXXXX.. XXXXXX.. XXXXXX.. .XXXX... .XXXX... ..XX.... ..XX....",
"square": "XXXXXXX. " * 3 + "XX...XX. " * 12 + "XXXXXXX. " * 3,
}


DUCK = "....XXX. ....X.XX ....XXX. X...XX.. XX.XXXX. XXXXXXX. XXX..XX. XXXXXXX. .XXXXX.. ..XXX..."


def mix():
    """256 falling shapes in a fixed order: bits 0-1 shape (0 is a gap), 2-4 across, 5-6 down, 6-7 colour."""
    r = random.Random(2600)
    kinds = [0] * 40 + [1] * 72 + [2] * 72 + [3] * 72
    r.shuffle(kinds)
    return [k | r.randrange(64) << 2 for k in kinds]

JAR = {     # 14 rows, drawn four dots to each
"JarUp": "..XXXX.. .XXXXXX. ..X..X.. .X....X. X......X X......X X......X X......X X......X X......X X......X X......X X......X .XXXXXX.",
"JarIn": "........ ........ ........ ..XXXX.. .X.XX.X. .XXXXXX. .XX.XXX. .XXXXXX. .X.XX.X. .XXXXXX. .XXX.XX. .XXXXXX. .XXXXXX. ........",
"JarOver": "........ ........ ........ ........ ........ ........ ........ .......X XXXXXXXX X.....XX X......X X.....XX XXXXXXXX .......X",
"JarSpilt": "........ ........ ........ ........ ........ ........ ........ ........ ........ ..X..... .X.XX... XXXX.X.. ........ ........",
}


def lots():
    """Rows of dots for Outbid: 80 bytes, never two dots side by side, every other row moved along by one."""
    r = random.Random(1977)
    return [sum(1 << (b * 2 + (i & 1)) for b in r.sample(range(4), r.choice((1, 2, 2, 3, 3, 3, 4)))) for i in range(80)]


BIG = {
"P": "XXXX XX.X XX.X XXXX XX.. XX.. XX..", "I": "XX XX XX XX XX XX XX", "C": ".XXX XX.. XX.. XX.. XX.. XX.. .XXX",
"K": "XX..X XX.X. XXX.. XX... XXX.. XX.X. XX..X", "&": ".XX.. X..X. X.X.. .X... X.X.X X..X. .XX.X",
"M": "XX...XX XXX.XXX XXXXXXX XX.X.XX XX...XX XX...XX XX...XX", "X": "XX.XX XX.XX .XXX. ..X.. .XXX. XX.XX XX.XX",
}


def word(text):
    rows = [".".join(BIG[c].split()[r] if c != " " else "." for c in text) for r in range(7)]
    pad = (40 - len(rows[0])) // 2
    assert pad >= 0, text
    return [("." * pad + r).ljust(40, ".") for r in rows]


def pf(row):
    """40 dots to the six playfield bytes, in the order the beam meets them."""
    out = []
    for half in (row[:20], row[20:]):
        b = [c == "X" for c in half]
        out += [sum(b[i] << (4 + i) for i in range(4)), sum(b[4 + i] << (7 - i) for i in range(8)), sum(b[12 + i] << i for i in range(8))]
    return out


def main():
    o = ["; made by tools/cart_data.py; change it there"]
    # dasm cannot read lines over 1,000 letters or so
    db = lambda v: "\n".join("  .byte " + ",".join("$%02X" % x for x in v[i:i + 32]) for i in range(0, len(v), 32))
    page = lambda: o.append("  ALIGN 256")
    page(); o.append("Font")
    for c, g in FONT.items():
        rows = [int(r.replace("X", "1").replace(".", "0").ljust(4, "0"), 2) for r in g.split()]
        o.append(db([r * 17 for r in rows]) + " ; " + c)
    o += [f"C_{n} = {CODE[c]}" for n, c in (("SPACE", " "), ("0", "0"), ("MEDAL", "*"))]
    page()
    o += ["  .byte 0", "Shapes ; last line first, with gaps between so a shape can sit higher or lower in its row"]
    bits = lambda g: [int(r.replace("X", "1").replace(".", "0"), 2) for r in reversed(g.split())]
    for g in SHAPES.values():
        assert len(g.split()) == 18
        o.append(db([0] * 6 + bits(g)))
    o.append(db([0] * 30))
    o.append("ShapeLo ; a gap, star, ball, square"); o.append("  .byte " + ",".join(f"<[Shapes-1+{n}]" for n in (72, 0, 24, 48)))
    one = lambda *dots: pf("".join("X" if i in dots else "." for i in range(40)))
    slots = [one(3 * i + 2, 3 * i + 3) for i in range(12)]              # the twelve places on the shelf of YOUR MIX
    first = [next(k for k in range(6) if v[k]) for v in slots]
    SHELF[:] = ["ShelfAt", db(first), "ShelfA", db([v[k] for v, k in zip(slots, first)]), "ShelfB", db([v[k + 1] if k < 5 else 0 for v, k in zip(slots, first)])]
    o += ["Shelf", db([sum(v[k] for v in slots) for k in range(6)])]
    logo = [pf(r) for r in word("PICK") + ["." * 40] + word("& MIX")]
    for i in range(6):
        o.append(f"Logo{i} ; last row first"); o.append(db([r[i] for r in reversed(logo)]))
    o.append(f"LOGOROWS = {len(logo)}")
    o.append("MixP"); o.append(db(mix()))
    open(OUT, "w").write("\n".join(o) + "\n")
    o = ["; made by tools/cart_data.py; change it there"]
    o.append("Msgs")
    for n, (name, text) in enumerate(MSGS):
        assert len(text) <= 12, text
        o.append(f"M_{name} = {n}"); o.append(db([CODE[c] for c in text.ljust(12)]) + " ; " + text)
    for name, sign in (("Lo", "<"), ("Hi", ">")):
        o.append("Msg" + name)
        o += [f"  .byte {sign}[Msgs+{n * 12}]" for n in range(len(MSGS))]
    open(os.path.join(os.path.dirname(OUT), "words.inc"), "w").write("\n".join(o) + "\n")
    o = ["; made by tools/cart_data.py; change it there", "Hund ; sixtieths of a second to hundredths, as two digits"]
    o.append(db([int(str(round(i * 100 / 60)), 16) for i in range(60)]))
    o += ["MixR ; the same as MixP"] + [db(mix())]
    open(os.path.join(os.path.dirname(OUT), "rules.inc"), "w").write("\n".join(o) + "\n")
    bits = lambda g: [int(r.replace("X", "1").replace(".", "0"), 2) for r in reversed(g.split())]
    o = ["; made by tools/cart_data.py; change it there", "  ALIGN 256", "  .byte 0"]
    o += ["DuckG ; last line first; gaps so that it can bob", db([0] * 6 + bits(DUCK) + [0] * 7), "NoDuck", db([0] * 17)]
    o += [f"{n.capitalize()}B\n" + db(bits(PLAYERS[n][1])) for n in ("lolly", "toffee", "baby", "allsort")]
    o += ["NoneB", db([0] * 16)]
    o.append("  ALIGN 256")
    for n, l in (("lolly", "L"), ("toffee", "T"), ("baby", "J"), ("allsort", "A")):     # for the strips of Hacky sack: a sweet one line to a row, and sky above
        o += [f"Strip{l}0", db([0] * 2), f"Strip{l}", db(bits(PLAYERS[n][1]) + [0] * 44)]
    # the flight of a sack, in steps of two lines: up from the foot, over the top at 30 and down to the ground at 62
    o += ["SackArc", db([max(0, round(23 - 19 * ((p - 30) / 30) ** 2)) for p in range(64)])]
    o.append("  ALIGN 128")                             # for Stack: a half of the screen filled as far as each of its 20 blocks
    edge = [pf("X" * n + "." * (40 - n)) for n in range(21)]
    for i in range(3):
        o += [f"Edge{i}", db([e[i] for e in edge])]
    o.append("  ALIGN 256")
    o += [f"{n}\n" + db(bits(g)) for n, g in JAR.items()]
    o += ["Dots", db(lots())]
    digit = lambda c: [int(r.replace("X", "11").replace(".", "00"), 2) << 1 for r in reversed(FONT[c].split())]
    for c in "123":                                 # each row of a door's number is three lines; the last one two
        o += [f"Door{c}", db([v for v in digit(c) for _ in range(3)][:14])]
    open(os.path.join(os.path.dirname(OUT), "lots.inc"), "w").write("; made by tools/cart_data.py; change it there\nPops ; dots in each byte of Dots\n" + db([bin(v).count("1") for v in lots()]) + "\n")
    open(os.path.join(os.path.dirname(OUT), "sky.inc"), "w").write("\n".join(o) + "\n")
    # four players. The two pairs: what the cartridge's extra memory holds while each pair plays
    o = ["; made by tools/cart_data.py; change it there"]
    look = {"lolly": "RED,<StripL,RED,RED+4,M_Lolly,$42,$4A", "toffee": "BLUE,<StripT,BLUE,BLUE+4,M_Toffee,$82,$8C", "baby": "GREEN,<StripJ,GREEN,GREEN+4,M_Jelly,$C2,$CA", "allsort": "YELLOW,<StripA,YELLOW,YELLOW+4,M_Allsort,$14,$1E"}
    for i, n in enumerate(look):
        o += [f"Play{i} ; feet first, then the colours, the sweet in a strip and the name", db(bits(PLAYERS[n][1])), "  .byte " + look[n]]
    o += ["Play4 ; nobody", db([0] * 16), "  .byte SKY,<StripL+16,SKY,SKY,M_Blank,SKY,SKY"]
    open(os.path.join(os.path.dirname(OUT), "players.inc"), "w").write("\n".join(o) + "\n")
    # the board: ten squares, 0 everyone, 1 alone, 2 a duel, in three rows of six lines; every number in a line of its own; the four sweets
    squares = [0, 1, 2, 1, 0, 2, 1, 2, 0, 1]
    o = ["; made by tools/cart_data.py; change it there", "Squares", db(squares), "BAt ; where a sweet stands on each", db([17 + 12 * i for i in range(10)])]
    goals = [[4, 5, 6], [5, 10, 18], [18, 22, 28], [8, 12, 16], [1, 2, 3]]
    o += ["Goals ; what it takes alone: ducks, kicks, sweets, blocks, tunes, on each level", db(sum(goals, []))]
    o += ["  ALIGN 256"]
    rowsof = []
    for kind in (0, 2, 1):
        on = [0] * 40
        for i, k in enumerate(squares):
            if k == kind: on[2 + 3 * i] = on[3 + 3 * i] = 1
        six = []
        for h in (on[:20], on[20:]):
            six += [sum(h[b] << (4 + b) for b in range(4)), sum(h[4 + b] << (7 - b) for b in range(8)), sum(h[12 + b] << b for b in range(8))]
        rowsof += [[0] * 6, six]
    rowsof = rowsof[::-1]
    for n in range(6): o += [f"Sq{n}", db([r[n] for r in rowsof])]
    o += ["SqCol", "  .byte " + ",".join(["BLUE"] * 2 + ["RED"] * 2 + ["GOLD"] * 2), "SqLen", db([9, 1] * 3)]
    o += ["NumLo", db([(n & 15) * 16 for n in range(100)])]
    o += ["  ALIGN 256", "NumHi"] + ["  .byte " + ",".join(f">Num0+{n >> 4}" for n in range(k, k + 20)) for k in range(0, 100, 20)]
    o += ["  ALIGN 64", "BSweet0 ; feet first"] + [db(bits(PLAYERS[n][1])) for n in ("lolly", "toffee", "baby", "allsort")]
    o += ["  ALIGN 256", "Num0"]
    cell = lambda ch, k: int(FONT[ch].split()[4 - k].replace("X", "1").replace(".", "0"), 2)
    for n in range(100):
        rows = [(cell(str(n // 10), k) << 5 if n > 9 else 0) | cell(str(n % 10), k) << 1 for k in range(5)]
        o += [db([0] * 3 + [v for v in rows for _ in (0, 1)] + [0] * 3)]
    open(os.path.join(os.path.dirname(OUT), "board.inc"), "w").write("\n".join(o) + "\n")
    # and all four small, side by side: 24 lines each. Each has a page to itself, with room to stand 72 lines high;
    # what is under the feet is nothing, or, on the podium, the step
    o = ["; made by tools/cart_data.py; change it there"]
    # After each comes sixteen numbers, five lines each: 0 to 99, then blanks.
    row = lambda c, k: int(FONT[c].split()[4 - k].replace("X", "1").replace(".", "0"), 2)
    number = lambda n: [0] * 5 if n > 99 else [row(str(n), k) << 3 for k in range(5)] if n < 10 else [row(str(n // 10), k) << 5 | row(str(n % 10), k) << 1 for k in range(5)]
    page = 0
    for label, under in (("Small", 0), ("Step", 255)):
        for i, n in enumerate(("lolly", "toffee", "baby", "allsort")):
            g = bits(PLAYERS[n][1])
            o += ["  ALIGN 256", f"{label}{i}", db([under] * 72 + [g[k * 16 // 24] for k in range(24)] + [0] * 72)]
            o += [db([v for m in range(page * 16, page * 16 + 16) for v in number(m)])]
            page += 1
    o += ["  ALIGN 256", "Ball4 ; the potato, the same way: six lines", db([0] * 72 + [2] * 6 + [0] * 90)]
    o += ["Line4 ; the sky with a line across it, thirty lines up", "  ds 30,SKY", "  .byte WHITE,WHITE", "  ds 40,SKY"]
    edge = [pf("." * (20 - n) + "X" * n + "." * 20) for n in range(21)]      # a bar that shrinks to the middle
    for i in range(3):
        o += [f"Mid{i}", db([e[i] for e in edge])]
    open(os.path.join(os.path.dirname(OUT), "small.inc"), "w").write("\n".join(o) + "\n")
    # the games with something over the four sweets: Secret doors, All together, Outbid. Two pages, which have to come first in their bank
    o = ["; made by tools/cart_data.py; change it there", "ZSweets ; each on twelve lines of step, with fourteen of sky above"]
    for n in ("lolly", "toffee", "baby", "allsort"):
        g = bits(PLAYERS[n][1])
        o.append(db([255] * 12 + [g[k * 16 // 24] for k in range(24)] + [0] * 14))
    o += ["ZDig", db([row(str(n), k) * 2 * 17 for n in range(10) for k in range(5)] + [0] * 5), "  ALIGN 256"]
    for i in range(3):
        o += [f"ZMid{i}", db([e[i] for e in edge])]
    o += [f"Z{n}\n" + db(bits(g)) for n, g in JAR.items()]
    o += ["DoorDig", db([v for c in "12345" for v in digit(c) for _ in range(2)]), "  ALIGN 256"]
    open(os.path.join(os.path.dirname(OUT), "dots.inc"), "w").write("\n".join(["; Made by tools/cart_data.py. Do not edit.", "MDots", db(lots())] + SHELF) + "\n")
    open(os.path.join(os.path.dirname(OUT), "scene.inc"), "w").write("\n".join(o) + "\n")


main()
