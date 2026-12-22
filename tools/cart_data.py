"""Makes cart/data.inc: the letters, words, sweets and title of the cartridge.

    python3 tools/cart_data.py
"""
import os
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
"N": "XX. X.X X.X X.X X.X", "O": ".X. X.X X.X X.X .X.", "P": "XX. X.X XX. X.. X..", "R": "XX. X.X XX. X.X X.X",
"S": ".XX X.. .X. ..X XX.", "T": "XXX .X. .X. .X. .X.", "U": "X.X X.X X.X X.X XXX", "V": "X.X X.X X.X X.X .X.",
"W": "X.X X.X XXX XXX X.X", "X": "X.X X.X .X. X.X X.X", "Y": "X.X X.X .X. .X. .X.", ".": "... ... ... ... .X.",
"!": ".X. .X. .X. ... .X.", "?": "XX. ..X .X. ... .X.", "*": "..XX .XXX .XXX .XXX ..XX", "+": "XX.. XXX. XXX. XXX. XX..",   # the two halves of a medal
}
CODE = {c: i * 5 for i, c in enumerate(FONT)}

MSGS = [("Blank", ""), ("Press", " PRESS FIRE"), ("Fire", " HOLD FIRE"), ("Hidden", "HIDDEN ROUND"), ("Over", "DONT GO OVER"),
        ("Holding", "KEEP HOLDING"), ("Seconds", "    SECONDS"), ("Lolly", "LOLLY"), ("Toffee", "TOFFEE"), ("LWins", " LOLLY WINS"),
        ("TWins", "TOFFEE WINS"), ("Tie", "   A TIE"), ("Nobody", "   NOBODY"), ("Champ", "  CHAMPION"), ("Under", "  .   UNDER"),
        ("OverBy", "  .   OVER"), ("Exact", "  EXACTLY!"), ("Decide", "  DECIDER"), ("Outside", "  .   OUT!")]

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
    db = lambda v: "  .byte " + ",".join("$%02X" % x for x in v)
    page = lambda: o.append("  ALIGN 256")
    page(); o.append("Font")
    for c, g in FONT.items():
        rows = [int(r.replace("X", "1").replace(".", "0").ljust(4, "0"), 2) for r in g.split()]
        o.append(db([r * 17 for r in rows]) + " ; " + c)
    o += [f"C_{n} = {CODE[c]}" for n, c in (("SPACE", " "), ("0", "0"), ("MEDAL", "*"))]
    page(); o.append("Msgs")
    for n, (name, text) in enumerate(MSGS):
        assert len(text) <= 12, text
        o.append(f"M_{name} = {n * 12}"); o.append(db([CODE[c] for c in text.ljust(12)]) + " ; " + text)
    assert len(MSGS) * 12 <= 256
    page()
    for name in ("lolly", "toffee"):
        rows = PLAYERS[name][1].split()
        assert len(rows) == 16
        o.append(name.capitalize() + "G ; feet first"); o.append(db([int(r.replace("X", "1").replace(".", "0"), 2) for r in reversed(rows)]))
    logo = [pf(r) for r in word("PICK") + ["." * 40] + word("& MIX")]
    for i in range(6):
        o.append(f"Logo{i} ; last row first"); o.append(db([r[i] for r in reversed(logo)]))
    o.append(f"LOGOROWS = {len(logo)}")
    o.append("Hund ; sixtieths of a second to hundredths, as two digits")
    o.append(db([int(str(round(i * 100 / 60)), 16) for i in range(60)]))
    open(OUT, "w").write("\n".join(o) + "\n")


main()
