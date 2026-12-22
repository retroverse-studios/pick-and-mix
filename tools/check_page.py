"""Plays the web page's sketch of Hold it, and fills the bag, in a real browser.

    python3 tools/check_page.py [PART] [FOLDER]

PART is hold, bag or phone, and all three without it. They do not depend on
each other, so tools/site.sh runs them side by side. FOLDER: save pictures there.

Needs Playwright and Google Chrome.
"""
import functools, http.server, os, re, sys, threading, time
from playwright.sync_api import sync_playwright

SITE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "site")
KEYS = {1: [" "], 2: list("qp"), 3: list("qbp"), 4: list("qcnp")}
PARTS = ("hold", "bag", "phone")
args = sys.argv[1:]
parts = [a for a in args if a in PARTS] or PARTS
shots = next((a for a in args if a not in PARTS), None)


class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass


class Server(http.server.ThreadingHTTPServer):
    request_queue_size = 128                   # the usual 5 drops pictures when a page asks for many


srv = Server(("127.0.0.1", 0), functools.partial(Quiet, directory=SITE))
threading.Thread(target=srv.serve_forever, daemon=True).start()
URL = f"http://127.0.0.1:{srv.server_port}/"


def shot(page, name, full=False):
    if shots:
        page.screenshot(path=os.path.join(shots, name + ".png"), full_page=full)


def open_page(browser, errors):
    page = browser.new_page(viewport={"width": 1200, "height": 850})
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.clock.install()                       # the test moves the page's clock itself
    page.goto(URL, wait_until="load")
    page.clock.pause_at(page.evaluate("Date.now()") + 1000)   # time moves only when the test says, so a tie is a true tie
    bad = page.evaluate("Array.from(document.images).filter(i => i.loading !== 'lazy' && !i.naturalWidth).map(i => i.src)")
    assert not bad, bad
    return page


def hold(browser, errors):
    page = open_page(browser, errors)
    shot(page, "wide", True)
    # each player lets go a set time from the target, in seconds
    plays = {1: [0.4], 2: [-0.5, 0.2], 3: [1.5, -0.3, 0.8], 4: [-2, 0.1, 1, -0.6]}
    ties = {2: [0.25, 0.25]}
    for n, offs in list(plays.items()) + list(ties.items()):
        page.click(f'#seats [data-n="{n}"]')
        page.click("#go")
        target = int(re.match(r"(\d+) seconds", page.inner_text("#big"), re.I).group(1))
        assert 5 <= target <= 15, target
        # letting go before everyone is down must not count
        page.keyboard.down(KEYS[n][0])
        if n > 1:
            page.keyboard.up(KEYS[n][0]); page.clock.run_for(3000); page.keyboard.down(KEYS[n][0])
        for k in KEYS[n][1:]:
            page.keyboard.down(k)
        hidden = "Hidden round" in page.inner_text("#line")
        assert hidden == (n == 3), (n, hidden)     # rounds 3, 6, 9 of a visit are hidden; this is the third
        now = 0
        for k, (t, i) in enumerate(sorted((round((target + o) * 1000), i) for i, o in enumerate(offs))):
            page.clock.run_for(t - now); now = t
            page.keyboard.up(KEYS[n][i])
            if k < n - 1:                          # others still holding: can they see this one let go?
                held = page.evaluate(f"document.querySelectorAll('#pads .pad')[{i}].classList.contains('down')")
                assert held == hidden, (n, i, held, hidden)
        assert page.is_visible("#out"), n
        got = [float(x.split()[0]) for x in page.locator("#bars .bar > span").all_inner_texts()]
        assert all(abs(g - abs(o)) < 0.06 for g, o in zip(got, offs)), (n, got, offs)
        if n > 1:
            place = [sum(abs(q) < abs(p) for q in offs) for p in offs]
            rows = {r.split()[0].lower(): [int(x) for x in r.split()[1:]] for r in page.locator("#rows tr").all_inner_texts()}
            for who, pl in zip(["lolly", "toffee", "baby", "allsort"], place):
                want = [int(pl == m) for m in range(3)] + [max(0, 3 - pl)]
                assert rows[who] == want, (n, who, rows[who], want)
        print(f"Hold it, {n} playing, let go {offs}{', hidden round' if hidden else ''}: right")
        page.clock.run_for(2500)
        if n == 4:
            if shots:
                time.sleep(2)              # the bars grow in real time
            page.locator(".booth").scroll_into_view_if_needed(); shot(page, "result")


def bag(browser, errors):
    page = open_page(browser, errors)
    on = lambda: page.locator('#bins [aria-pressed="true"]').count()
    assert on() == 12
    for m, k in (("one", 8), ("heads", 5), ("hands", 4), ("assorted", 12)):
        page.click(f'[data-m="{m}"]'); assert on() == k, (m, on())
    page.click('[data-m="hands"]'); page.click('[data-g="duck"]')
    assert on() == 3 and page.locator('#mixes [aria-pressed="true"]').count() == 0
    page.click('[data-r="5"]'); assert "3 kinds in the bag, 5 games" in page.inner_text("#sum"), page.inner_text("#sum")
    page.locator("#bag").scroll_into_view_if_needed(); shot(page, "bag")
    for g in ("sack", "catch", "stack"):
        page.click(f'[data-g="{g}"]')
    assert "empty" in page.inner_text("#sum")
    print("The bag: right")


def phone(browser, errors):
    # every page on a phone: nothing wider than the screen
    small = browser.new_page(viewport={"width": 375, "height": 760})
    small.on("pageerror", lambda e: errors.append(str(e)))
    for f in sorted(x for x in os.listdir(SITE) if x.endswith(".html") and not x.startswith("._")):
        small.goto(URL + f)
        w = small.evaluate("document.documentElement.scrollWidth")
        assert w <= 375, (f, w)
        if f in ("index.html", "spec.html"):
            shot(small, "phone-" + f[:-5], True)
    print("Every page fits a phone")


with sync_playwright() as pw:
    browser = pw.chromium.launch(channel="chrome")
    errors = []
    for part in parts:
        {"hold": hold, "bag": bag, "phone": phone}[part](browser, errors)
    assert not errors, errors
    browser.close()
