"""The charts of EIGHT-PARTIES.md, and the parties for the report page's samples.

    python3 tools/eight_parties.py list     what is in build/parties, a line each
    python3 tools/eight_parties.py          draws the eight, and writes art/parties.json

The parties were played on the cartridge by its own computer players, with tools/play_parties.js.
"""
import glob, html, json, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..')
sys.path.insert(0, HERE)
import report                               # noqa: E402

GAMES = ['Hold it', 'How many?', 'Hot potato', 'Shoot-out', 'Duck shoot', 'Hacky sack', 'Catch', 'Stack', 'Copy me', 'Secret doors', 'All together', 'Outbid']
SEATS, INK = ['Lolly', 'Toffee', 'Jelly', 'Allsort'], ['#d92c47', '#2f74dc', '#23894f', '#a87800']
BAGS = ['ASSORTED', 'ONE BUTTON', 'HEADS', 'HANDS', 'YOUR MIX']
PICKED = json.load(open(os.path.join(HERE, 'eight.json'))) if os.path.exists(os.path.join(HERE, 'eight.json')) else []     # [file, title], in order


def load(name):
    t = open(os.path.join(ROOT, 'build', 'parties', name + '.txt')).read()
    return json.loads(t.split('PARTY ')[1].split('\n')[0]) if 'PARTY ' in t and '\nright' in t else None


def chart(p):
    """Everybody's points after each game, or on the board after each turn."""
    who = [i for i in range(4) if p['link']['seats'][i]]
    rows, W, L, R, T, H = p['log'], 860, 40, 128, 16, 300
    most = max(max(r['points']) for r in rows)
    n = len(rows)
    X, Y = lambda k: L + (W - L - R) * k / n, lambda v: T + H * (1 - v / most)
    foot = 34 if p.get('board') else 104
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {T + H + foot}" width="{W}" height="{T + H + foot}" font-family="Lexend, Verdana, sans-serif" font-size="13">', f'<rect width="{W}" height="{T + H + foot}" fill="#fff"/>']
    step = 10 if most > 14 else 5
    for v in range(0, most + 1, step):
        out.append(f'<path d="M{L} {Y(v):.1f}H{W - R}" stroke="#e9d3dc"/><text x="{L - 8}" y="{Y(v) + 4:.1f}" text-anchor="end" fill="#75485f">{v}</text>')
    for k, r in enumerate(rows, 1):
        if 'medals' in r and not p.get('board'):
            out.append(f'<text transform="translate({X(k) + 4:.1f} {T + H + 14}) rotate(-50)" text-anchor="end" fill="#2b0a1e">{html.escape(GAMES[r["game"]])}</text>')
        elif 'medals' in r:                                    # on the board: a tick where everybody played
            out.append(f'<path d="M{X(k):.1f} {T}V{T + H}" stroke="#f5c02c" stroke-width="7" opacity=".28"/>')
    if p.get('board'):
        out.append(f'<text x="{L}" y="{T + H + 24}" fill="#75485f">{n} turns, one after the other. A yellow stripe is a game for everybody</text>')
    ends = []
    for i in who:
        pts = [(X(0), Y(0))] + [(X(k), Y(r['points'][i])) for k, r in enumerate(rows, 1)]
        shift = (who.index(i) - (len(who) - 1) / 2) * 2.2          # so that lines on top of each other all show
        out.append(f'<path d="M{" L".join(f"{x:.1f} {y + shift:.1f}" for x, y in pts)}" fill="none" stroke="{INK[i]}" stroke-width="3" stroke-linejoin="round"/>')
        out += [f'<circle cx="{x:.1f}" cy="{y + shift:.1f}" r="3.6" fill="{INK[i]}"/>' for x, y in pts[1:]] if not p.get('board') else []
        ends.append([pts[-1][1], i])
    ends.sort(key=lambda e: (e[0], place(p).index(e[1])))
    for a, b in zip(ends, ends[1:]):
        b[0] = max(b[0], a[0] + 17)
    over = max(0, ends[-1][0] - (T + H))
    for y, i in ends:
        out.append(f'<text x="{W - R + 10}" y="{y - over + 5:.1f}" fill="{INK[i]}" font-weight="700" font-size="15">{SEATS[i]} {rows[-1]["points"][i]}</text>')
    return '\n'.join(out + ['</svg>'])


def place(p):
    r = p['link']
    return sorted((i for i in range(4) if r['seats'][i]), key=lambda i: (-r['points'][i], -r['golds'][i]))


def main():
    done = []
    for k, (name, title) in enumerate(PICKED, 1):
        p = load(name)
        svg = chart(p)
        open(os.path.join(ROOT, 'site', 'assets', f'party-{k}.svg'), 'w').write(svg)
        g = report.code(report.link(p['link']))
        n = len(g)
        dots = ''.join(f'M{x + 4} {y + 4}h1v1h-1z' for y in range(n) for x in range(n) if g[y][x])
        open(os.path.join(ROOT, 'site', 'assets', f'party-{k}-code.svg'), 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {n + 8} {n + 8}" width="150" height="150" shape-rendering="crispEdges"><path fill="#fff" d="M0 0h{n + 8}v{n + 8}H0z"/><path d="{dots}"/></svg>\n')
        done.append(dict(p, title=title, link=dict(p['link'], link=report.link(p['link']))))
        print(k, title, done[-1]['link']['link'])
    json.dump(done, open(os.path.join(ROOT, 'art', 'parties.json'), 'w'))


def listed():
    for f in sorted(glob.glob(os.path.join(ROOT, 'build', 'parties', '*.txt'))):
        name = os.path.basename(f)[:-4]
        p = load(name)
        if not p:
            print(name, 'WRONG', open(f).read()[-200:])
            continue
        who = [i for i in range(4) if p['link']['seats'][i]]
        if p.get('board'):
            s = ' '.join(f"{SEATS[r['who']][0]}{'?ad'[r['square']] if r['square'] < 3 else 'd'}{'x' + SEATS[r['rival']][0] if r['square'] > 1 else ''}:" + '/'.join(str(v) for v in r['points']) if 'square' in r else f"[{GAMES[r['game']]}]:" + '/'.join(str(v) for v in r['points']) for r in p['log'])
        else:
            s = ' '.join(f"{GAMES[r['game']]}:" + '/'.join(str(r['points'][i]) for i in who) for r in p['log'])
        print(name, p['minutes'], 'min', p['link']['games'], 'games', s)


if __name__ == '__main__':
    listed() if sys.argv[1:] == ['list'] else main()
