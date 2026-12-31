"""The numbers in EIGHT-PARTIES.md that are not in the manual, worked out from the cartridge's own tables.

    python3 tools/guide_numbers.py        prints them, and writes build/guide.json

The rules here follow the cartridge's code, and every table is read from cart/. Where a thing has few enough
ways to go, all of them are counted. The rest is played many thousands of times.
"""
import json, os, random, re
from collections import Counter
from fractions import Fraction as F

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
ASM = ''.join(open(os.path.join(ROOT, 'cart', f)).read() + '\n' for f in ('pick-and-mix.asm', 'board.inc', 'lots.inc', 'rules.inc'))
LEVELS = ['easy', 'normal', 'hard']
d = random.Random(2600)


def table(label):
    out = []
    for ln in re.split(rf'^{label}\b.*\n', ASM, maxsplit=1, flags=re.M)[1].splitlines():
        if not re.match(r'\s+\.byte', ln):
            break
        out += [int(v[1:], 16) if v[0] == '$' else int(v[1:], 2) if v[0] == '%' else int(v) for v in re.sub(r';.*|\s', '', ln).replace('.byte', '').split(',') if re.match(r'[$%\d]', v)]
    return out


out = {}
# ---- How many? The shape asked about, for every place in the table and every shape, 3 to 15 of it
mix, rows = table('MixR'), table('HowRows')
assert len(mix) == 256
out['many'] = {}
for total in rows:
    n = Counter()
    for shape in (1, 2, 3):
        for seed in range(256):
            k = sum(mix[(seed + i) & 255] & 3 == shape for i in range(total * 2))
            if 3 <= k <= 15:
                n[k] += 1
    s = sum(n.values())
    best = max(range(3, 16), key=lambda g: sum(v for k, v in n.items() if abs(k - g) <= 1))
    out['many'][total * 2] = dict(mean=round(sum(k * v for k, v in n.items()) / s, 1), usual=n.most_common(1)[0][0], guess=best, near=round(100 * sum(v for k, v in n.items() if abs(k - best) <= 1) / s),
                                  low=min(k for k in n), high=max(n))
out['shapes'] = {LEVELS[lv]: [rows[lv + t] * 2 for t in range(3)] for lv in range(3)}
# some places in the fall are empty, so how many things fall in all is not fixed
out['gaps'] = round(100 * sum(v & 3 == 0 for v in mix) / 256)

# ---- the beat in Hold it: 44 to 75 sixtieths
out['beat'] = {s: round((sum((sum(44 + d.randrange(32) for _ in range(s)) / 60 - s) ** 2 for _ in range(20000)) / 20000) ** .5, 2) for s in (5, 10, 20, 30)}

# ---- Secret doors
up, low, mid = table('Upto'), table('Low'), table('Middle')
out['doors2'], out['doors4'] = {}, {}
for lv, name in enumerate(LEVELS):
    p = [low[lv] / 256, (mid[lv] - low[lv]) / 256, 1 - mid[lv] / 256]
    out['doors2'][name] = dict(picks=[round(100 * x) for x in p], worth=[round((i + 1) * (1 - x), 2) for i, x in enumerate(p)])
    c = [0] + up[4 * lv:4 * lv + 4] + [256]
    p = [(b - a) / 256 for a, b in zip(c, c[1:])]
    out['doors4'][name] = dict(picks=[round(100 * x) for x in p], worth=[round((i + 1) * (1 - x) ** 3, 2) for i, x in enumerate(p)])
# four people who all choose as well as can be: every door they use is worth the same
lo, hi = 0.0, 5.0
for _ in range(60):
    w = (lo + hi) / 2
    q = [max(0, 1 - (w / v) ** (1 / 3)) for v in range(1, 6)]
    lo, hi = (w, hi) if sum(q) > 1 else (lo, w)
out['doorsfair'] = [round(100 * x) for x in q]

# ---- All together, two or four pouring: sweets each and the time left when the jar starts to shake and to tick
steady, warn, rate = table('Steady'), table('Warn'), table('Rate4')
out['jar'] = {}
for lv, name in enumerate(LEVELS):
    row = dict(safe=steady[lv], most=steady[lv] + 63, shake=warn[lv], tick=(warn[lv] - 1) // 2 + (warn[lv] % 2))
    row['two'] = dict(tilt=30, sweets=60 / 18, shake=round(warn[lv] / 30, 1), tick=round(row['tick'] / 30, 1), alone=round(row['tick'] / 15, 1), safe=round(steady[lv] / 30, 1), got=int(steady[lv] / 30 * 60 / 18))
    r4 = rate[3] / 256 * 60
    row['four'] = dict(tilt=round(r4, 1), tick=round(row['tick'] / r4, 1), safe=round(steady[lv] / r4, 1), got=int(steady[lv] / r4 * 60 / 16))
    # the computer lets go at a tilt it picked before; how often is that too late, if it pours to the end with one more like it?
    brave = table('Brave')[lv]
    row['late'] = round(100 * sum(steady[lv] + (a & brave) >= steady[lv] + b for a in range(256) for b in range(64)) / (256 * 64))
    out['jar'][name] = row

# ---- Outbid: every jar there can be, and the last to guess against a computer
pops, r1, r3 = table('Pops'), table('Rows1'), table('Rows3')
row_ = [pops[i] + pops[i + 32] for i in range(32)]
out['lots'] = dict(row=[min(row_), round(sum(row_) / 32, 1), max(row_)])
vague, under = table('Vague'), table('Under')
for lv, name in enumerate(LEVELS):
    jars = [(n, sum(row_[(s + i) % 32] for i in range(n))) for s in range(32) for n in range(r1[lv], r1[lv] + r3[lv] + 1) if (n - r1[lv]) & ~r3[lv] == 0]
    c = [k for _, k in jars]
    off = [v - under[lv] for v in range(vague[lv] + 1)]
    out['lots'][name] = dict(rows=[r1[lv], r1[lv] + r3[lv]], least=min(c), most=max(c), middle=sorted(c)[len(c) // 2], off=[min(off), max(off)], over=round(100 * sum(o > 0 for o in off) / len(off)))

# ---- Shoot-out
out['bell'] = dict(false=[round(100 * v / 256) for v in table('ClunkOdds')], after=[round(15 * 2 / 60, 1), round(46 * 2 / 60, 1)], ring=[2.0, round(187 * 2 / 60, 1)],
                   computer={LEVELS[i]: [round((v) / 60, 2), round((v + 7) / 60, 2), round((v - 8) / 60, 2), round((v - 1) / 60, 2)] for i, v in enumerate(table('ReactFrom'))})

# ---- Hot potato: throw as soon as you can against somebody slower. Who has it at the bang?
fuse, keep, think = table('FuseFrom'), table('HoldOn'), table('ThinkMask')


def bangs(lv, dither, n=30000):
    mine = 0
    for _ in range(n):
        left, who = (fuse[lv] + d.randrange(64)) * 4, d.randrange(2)
        while True:
            left -= keep[lv] + (dither if who == 0 else 3 + (d.randrange(256) & think[lv]))
            if left <= 0:
                break
            who ^= 1
            left -= 16
            if left <= 0:
                break
        mine += who == 0
    return round(100 * mine / n)


out['potato'] = {LEVELS[lv]: {t: bangs(lv, t) for t in (6, 15, 30, 60)} for lv in range(3)}

# ---- Duck shoot: how far a duck goes while the shot rises to each row, bottom to top, in duck widths of 8 dots
fast = table('Faster')
out['duck'] = {LEVELS[lv]: [[round(8 * r * (s + fast[lv]) / 4 / 8, 1) for s in (2, 5)] for r in range(4)] for lv in range(3)}
out['miss'] = round(104 / 3 / 60, 2)

# ---- Copy me: the computer's chance of a whole tune, the first and the last
wrong = table('Wrong')
out['copy'] = {LEVELS[lv]: [round(100 * (1 - wrong[lv] / 256) ** n) for n in (lv + 2, lv + 7)] for lv in range(3)}

# ---- the board
sq = table('Squares')
out['squares'] = dict(all=[sq.count(k) for k in (0, 1, 2)], first=[sum(sq[i] == k for i in range(1, 7)) for k in (0, 1, 2)], chance=[round(100 * v / 256) for v in table('Chance')], goals=table('Goals'), order=sq)


# ---- how safe is a lead? Everybody as good as everybody else, every order as likely
def lead(players, games, by):
    held = n = 0
    for _ in range(40000):
        p, w = [0] * players, (3, 2, 1, 0)
        for g in range(games):
            if g == games // 2:
                s = sorted(p, reverse=True)
                ahead = p.index(s[0]) if s[0] - s[1] == by else None
            for i, k in enumerate(d.sample(range(players), players)):
                p[k] += w[i]
        while p.count(max(p)) > 1:            # level: they play on until it is settled
            for i, k in enumerate(d.sample(range(players), players)):
                p[k] += w[i]
        if ahead is not None:
            n += 1
            held += p[ahead] == max(p)
    return round(100 * held / n)


out['lead'] = {f'{n} players, {by} ahead': lead(n, 10, by) for n in (2, 4) for by in (1, 3)}
os.makedirs(os.path.join(ROOT, 'build'), exist_ok=True)
json.dump(out, open(os.path.join(ROOT, 'build', 'guide.json'), 'w'), indent=1)
if __name__ == '__main__':
    for k, v in out.items():
        print(k, json.dumps(v))
