"""QR codes, as playfield: the report of a party, for tools/report.py.

Points & Crossings' own. Version 3 of the standard (29 by 29), with
correction level M, so 15 squares in 100 can be read wrongly and it still opens, and one mask, always the same.
"""
MASK = 0
SIZES = {3: (29, 22, (44,), 26), '3L': (29, 22, (55,), 15)}   # across, the small eye, data bytes in each block, correction bytes
LEVELS = {3: 0b00, '3L': 0b01}      # M, and L, which holds more and stands 7 squares in 100 read wrongly
ALNUM = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:"

EXP = [1]
for _ in range(254):
    v = EXP[-1] << 1
    EXP.append(v ^ 0x11D if v > 255 else v)
LOG = [0] * 256
for _i, _v in enumerate(EXP):
    LOG[_v] = _i
EXP.append(1)


def mul(a, b):
    return EXP[(LOG[a] + LOG[b]) % 255] if a and b else 0


def generator(n):
    """Its coefficients after the leading 1, highest first."""
    g = [1]
    for i in range(n):
        g = [a ^ mul(b, EXP[i]) for a, b in zip(g + [0], [0] + g)]
    return g[1:]


def correction(data, n):
    g, r = generator(n), [0] * n
    for d in data:
        f = d ^ r[0]
        r = [a ^ mul(f, c) for a, c in zip(r[1:] + [0], g)]
    return r


# ------------------------------------------------------------------ the bits
def number(n, bits):
    return f"{n:0{bits}b}"


def alnum(s):
    out = "0010" + number(len(s), 9)
    for i in range(0, len(s), 2):
        p = [ALNUM.index(c) for c in s[i:i + 2]]
        out += number(p[0] * 45 + p[1], 11) if len(p) == 2 else number(p[0], 6)
    return out


def octets(s):
    return "0100" + number(len(s), 8) + "".join(number(ord(c), 8) for c in s)


def data(bits, size):
    """The message as bytes, filled up as the standard says."""
    bits += "0" * min(4, size * 8 - len(bits))
    assert len(bits) <= size * 8, "too long for this code"
    bits += "0" * (-len(bits) % 8)
    out = [int(bits[i:i + 8], 2) for i in range(0, len(bits), 8)]
    return out + [(0xEC, 0x11)[i % 2] for i in range(size - len(out))]


# ------------------------------------------------------------------ the squares
def frame(version):
    """The squares every code of this size has: {(row, column): dark}, the mask's own mark among them."""
    n, eye, _, _ = SIZES[version]
    g = {}
    for r0, c0 in ((0, 0), (0, n - 7), (n - 7, 0)):
        for r in range(-1, 8):
            for c in range(-1, 8):
                if 0 <= r0 + r < n and 0 <= c0 + c < n:
                    g[r0 + r, c0 + c] = 0 <= r < 7 and 0 <= c < 7 and max(abs(r - 3), abs(c - 3)) != 2
    for r in range(-2, 3):
        for c in range(-2, 3):
            g[eye + r, eye + c] = max(abs(r), abs(c)) != 1
    for i in range(8, n - 8):
        g[6, i] = g[i, 6] = i % 2 == 0
    f = v = (LEVELS[version] << 3) | MASK
    for _ in range(10):
        v = v << 1 ^ (0x537 if v & 0x200 else 0)
    f = (f << 10 | v) ^ 0x5412
    a = [(8, c) for c in (0, 1, 2, 3, 4, 5, 7, 8)] + [(r, 8) for r in (7, 5, 4, 3, 2, 1, 0)]
    b = [(r, 8) for r in range(n - 1, n - 8, -1)] + [(8, c) for c in range(n - 8, n)]
    for spots in (a, b):
        for i, at in enumerate(spots):
            g[at] = bool(f >> (14 - i) & 1)
    g[n - 8, 8] = True
    return g


def squares(version):
    """The free squares, in the standard's order."""
    n, used, out, up = SIZES[version][0], frame(version), [], True
    for right in range(n - 1, 0, -2):
        c = right if right > 6 else right - 1
        for r in range(n - 1, -1, -1) if up else range(n):
            out += [(r, k) for k in (c, c - 1) if (r, k) not in used]
        up = not up
    return out


def path(version):
    """For each byte in the console's order, its eight squares."""
    _, _, blocks, ec = SIZES[version]
    s, order = squares(version), []
    for b in range(len(blocks)):
        order += [i * len(blocks) + b for i in range(blocks[b])]
        order += [sum(blocks) + i * len(blocks) + b for i in range(ec)]
    return [s[i * 8:i * 8 + 8] for i in order]


def empty(version):
    """The code whose bits are all 0: the frame, and the mask."""
    g = frame(version)
    return g | {(r, c): (r + c) % 2 == 0 for r, c in squares(version)}


def code(version, bits):
    _, _, blocks, ec = SIZES[version]
    g, p, d = empty(version), iter(path(version)), data(bits, sum(blocks))
    for size in blocks:
        block, d = d[:size], d[size:]
        for byte, spots in zip(block + correction(block, ec), p):
            for i, at in enumerate(spots):
                g[at] ^= bool(byte >> (7 - i) & 1)
    n = SIZES[version][0]
    return [[g[r, c] for c in range(n)] for r in range(n)]


def strip(version, column):
    """Which of the playfield's six bytes a column is in, and its bit there."""
    x = column + (40 - SIZES[version][0]) // 2
    side, x = divmod(x, 20)
    k, bit = (0, 0x10 << x) if x < 4 else (1, 0x80 >> (x - 4)) if x < 12 else (2, 1 << (x - 12))
    return side * 3 + k, bit


def picture(version, g):
    """The six strips, each from the bottom row up."""
    n = SIZES[version][0]
    out = [0] * (6 * n)
    for r in range(n):
        for c in range(n):
            if g[r][c]:
                k, bit = strip(version, c)
                out[k * n + n - 1 - r] |= bit
    return out
