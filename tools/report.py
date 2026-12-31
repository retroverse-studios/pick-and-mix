"""The report of a party: what its link holds after the #.

    python3 tools/report.py LINK         read one back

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
  4        the last of them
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


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for name, v in read(sys.argv[1].rsplit('#', 1)[-1]).items():
        print(f'{name:8} {v}')
