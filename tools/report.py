"""The report of a party: what its link holds after the #.

    python3 tools/report.py LINK         read one back
    python3 tools/report.py tables       write cart/endwords.inc and cart/code.inc: the words of the last page, and what the code is made from

The report page (site/pick-and-mix in the reports repo) reads the same letters.

The first letter is the game: M. Then a string of bits, high bit first, five to a letter, 175 in
all. The letters are 0 to 9 and A to V, for 0 to 31. The seats go lolly, toffee, jelly baby, allsort.

  4 x 5    golds, 31 at most
  4 x 5    silvers
  4 x 5    bronzes
  4 x 7    points, 99 at most
  4 x 2    who sat there: 0 nobody, 1 a person, 2 the computer
  1        0 a party, 1 the board
  5        the bag: 0 to 3 the ready-made ones, 4 YOUR MIX, 5 to 16 a game on its own
  2        how many games, or turns on the board: 0 to 3
  2        the level: easy, normal, hard
  1        one joystick was passed round
  12       YOUR MIX, a bit for each game, the first game the highest bit
  6        the games that everybody played, 63 at most. A level score at the end adds some
  4        the last game to be played. On the board it can be a duel, so the page does not show it there
  6        what was plugged in, two bits each, the left port first: two sticks of their own in a port,
           a Quadtari, paddles
  16       a number picked by chance when the party ended, so that two parties are never taken for one
  2        the edition of the rules (EDITION)
  22       nothing yet: 0
  5        a check, a letter of its own: from 0, for every letter, five times what it was and the
           letter, the low 5 bits. One wrong letter always shows

Who won is not in it. The most points win, then the most golds, and the cartridge plays on until
that settles it, so the page can work it out.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import qr                                   # noqa: E402

EDITION = 1
GAME = 'M'
SITE = 'HTTPS://REPORTS.RETROVERSE.STUDIO/'      # every cartridge has this in it, so it must not change
LETTERS = '0123456789ABCDEFGHIJKLMNOPQRSTUV'
KIND = '3L'
NAMES = ['golds', 'silvers', 'bronzes', 'points', 'seats']      # these have four each
ONES = ['board', 'bag', 'many', 'level', 'passed', 'mix', 'games', 'last', 'plugged', 'chance', 'edition', 'spare']
FIELDS = [5] * 12 + [7] * 4 + [2] * 4 + [1, 5, 2, 2, 1, 12, 6, 4, 6, 16, 2, 22]
assert sum(FIELDS) == 175 and len(FIELDS) == 20 + len(ONES)


def check(v):
    c = 0
    for x in v:
        c = 5 * c + x & 31
    return c


def link(r):
    r = dict(r, edition=EDITION, spare=0)
    values = [x for n in NAMES for x in r[n]] + [r[n] for n in ONES]
    assert all(0 <= v < 1 << n for v, n in zip(values, FIELDS, strict=True)), r
    bits = ''.join(f'{v:0{n}b}' for v, n in zip(values, FIELDS))
    v = [int(bits[i:i + 5], 2) for i in range(0, 175, 5)]
    return GAME + ''.join(LETTERS[x] for x in v + [check(v)])


def read(text):
    assert text[0] == GAME and len(text) == 37
    v = [LETTERS.index(x) for x in text[1:]]
    assert check(v[:-1]) == v[-1], 'a wrong letter'
    bits, out = ''.join(f'{x:05b}' for x in v[:-1]), []
    for n in FIELDS:
        out.append(int(bits[:n], 2))
        bits = bits[n:]
    return {n: out[4 * i:4 * i + 4] for i, n in enumerate(NAMES)} | dict(zip(ONES, out[20:]))


def code(text):
    return qr.code(KIND, qr.alnum(SITE) + qr.octets('#') + qr.alnum(text))


# ------------------------------------------------------------------ the cartridge's tables
# The fields as the cartridge keeps them, none over eight bits: YOUR MIX is 4 and 8, the number picked by chance 8 and 8,
# and the last three are the nothing at the end.
KEPT = [5] * 12 + [7] * 4 + [2] * 4 + [1, 5, 2, 2, 1, 4, 8, 6, 4, 6, 8, 8, 2, 8, 8, 6]
TEXTS = [('Games', '     GAMES  '), ('Turns', '     TURNS  '), ('Lolly', 'LOLLY'), ('Toffee', 'TOFFEE'), ('Jelly', 'JELLY'), ('Allsort', 'ALLSORT'),
         ('Medals', ' G   S   B  '), ('Two', ' G   S      '), ('None', ''), ('Right', ' RIGHT: CODE'), ('Title', ' FIRE: TITLE'), ('Code', ' FIRE: CODE ')]


def strip_of(column):
    """Where the console keeps a column of the squares, and its bit there. The first column is the fifth of the
    playfield's forty; the last one shares a byte with the four in the middle, so that four strips of 29 will do."""
    x = column + 4
    k, bit = (0, 0x80 >> (x - 4)) if x < 12 else (1, 1 << (x - 12)) if x < 20 else (3, 0x10 << (x - 20)) if x < 24 else (2, 0x80 >> (x - 24)) if x < 32 else (3, 1)
    return (0, 29, 58, 99)[k], bit


def tables(out):
    from cart_data import FONT
    assert sum(KEPT) == 175
    table = lambda name, v: name + '\n' + '\n'.join('  .byte ' + ','.join(f'${x:02X}' for x in v[i:i + 32]) for i in range(0, len(v), 32)) + '\n'
    n, _, (size,), ec = qr.SIZES[KIND]
    head = qr.alnum(SITE) + qr.octets('#') + '0010' + qr.number(37, 9)
    fixed, first = len(head) // 8, head[len(head) // 8 * 8:]
    assert len(head) + 18 * 11 + 6 + 3 == size * 8 and len(first) == 1
    start, path = [int(head[i * 8:i * 8 + 8], 2) for i in range(fixed)], qr.path(KIND)
    g = qr.empty(KIND)                          # the code of a message with nothing in it but its beginning
    for byte, spots in zip(start, path):
        for i, at in enumerate(spots):
            g[at] ^= bool(byte >> (7 - i) & 1)
    base = [0] * 128
    for r in range(n):
        for c in range(n):
            if g[r, c]:
                at, bit = strip_of(c)
                base[at + n - 1 - r] |= bit
    where = []
    for spots in path[fixed:]:
        for r, c in spots:
            at, bit = strip_of(c)
            where += [at + n - 1 - r, bit]
    top = '; made by tools/report.py; change it there\n'
    fixed_bytes = f'QR_N = {n}\nQR_EC = {ec}\nQR_HEAD = {2 + int(first)}\nQR_GAME = {qr.ALNUM.index(GAME)}\nEDITION = {EDITION}\n'
    a = top + fixed_bytes
    # every picture is 8 dots wide and five rows, the bottom row first, and none crosses a page. The numbers are two to a picture
    font = FONT | {':': '... .X. ... .X. ...'}

    def strips(text):
        rows = [''.join(font[ch].split()[r].ljust(4, '.') for ch in text.ljust(12 if len(text) != 2 else 2)) for r in range(5)]
        return [int(rows[r][k:k + 8].replace('.', '0').replace('X', '1'), 2) for k in range(0, len(rows[0]), 8) for r in range(4, -1, -1)]
    for name, v in (('EndNum0', range(50)), ('EndNum50', range(50, 100))):
        a += '  ALIGN 256\n' + table(name, [b for k in v for b in strips(f'{k:2}')])
    a += '  ALIGN 256\nTexts\n'
    assert len(TEXTS) * 30 <= 256 + 8 * 30
    for i, (name, text) in enumerate(TEXTS):
        a += ('  ALIGN 256\n' if i == 8 else '') + table(f'X_{name}', strips(text))
    a += 'TextLo\n  .byte ' + ','.join(f'<X_{t}' for t, _ in TEXTS) + '\nTextHi\n  .byte ' + ','.join(f'>X_{t}' for t, _ in TEXTS) + '\n'
    a += ''.join(f'R_{t} = {i}\n' for i, (t, _) in enumerate(TEXTS))
    with open(os.path.join(out, 'endwords.inc'), 'w') as f:
        f.write(a)
    a = top + table('QrBase', base[:87] + base[99:]) + table('QrStart', qr.correction(start, ec)) + table('QrGen', [qr.LOG[v] for v in qr.generator(ec)])
    a += table('QrBits', KEPT) + table('QrTimesLo', [45 * i & 255 for i in range(32)]) + table('QrTimesHi', [45 * i >> 8 for i in range(32)])
    a += table('QrPath', where) + table('QrLog', qr.LOG) + table('QrExp', qr.EXP)
    with open(os.path.join(out, 'code.inc'), 'w') as f:
        f.write(a)


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    if sys.argv[1] == 'tables':
        sys.exit(tables(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'cart')))
    for name, v in read(sys.argv[1].rsplit('#', 1)[-1]).items():
        print(f'{name:8} {v}')
