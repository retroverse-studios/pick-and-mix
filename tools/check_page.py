"""Plays the cartridge on the web page and the sketch of Hold it, and fills the bag, in a real browser.

    python3 tools/check_page.py [PART] [FOLDER]

PART is play, touch, hold, bag or phone, and all of them without it. They do not depend on
each other, so tools/site.sh runs them side by side. FOLDER: save pictures there.

Needs Playwright, Pillow and Google Chrome.
"""
import functools, http.server, io, os, re, sys, threading, time
from PIL import Image
from playwright.sync_api import sync_playwright

SITE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "site")
KEYS = {1: [" "], 2: list("qp"), 3: list("qbp"), 4: list("qcnp")}
PARTS = ("play", "touch", "hold", "bag", "phone")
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


RED, BLUE, GREEN = (180, 50, 50), (66, 72, 200), (72, 160, 72)      # the lolly, the toffee and the jelly baby, once they have joined in


def has(page, colour):
    """How much of the game's picture is near this colour. It is read from a picture of the page."""
    im = Image.open(io.BytesIO(page.locator("#tv").screenshot())).convert("RGB").resize((160, 120))
    im = im.crop((0, 66, 160, 120))            # the floor, under the title, which is red and blue itself
    return sum(all(abs(a - b) < 48 for a, b in zip(p, colour)) for p in im.getdata())


def where(page, colour):
    """How far across, 0 to 1, the sweet of this colour stands in its strip."""
    im = Image.open(io.BytesIO(page.locator("#tv").screenshot())).convert("RGB").resize((160, 120))
    im = im.crop((0, 53, 160, 60) if colour == RED else (0, 93, 160, 100))
    xs = [x for x in range(160) for y in range(7) if all(abs(a - b) < 48 for a, b in zip(im.getpixel((x, y)), colour))]
    return sum(xs) / len(xs) / 160 if xs else 0.5


def wait_for(page, what, *colours):
    end = time.time() + 20
    while time.time() < end:
        if all(has(page, c) > 25 for c in colours):
            return
        time.sleep(0.15)
    shot(page, "failed-" + what.replace(" ", "-"))
    raise AssertionError((what, [has(page, c) for c in colours]))


def switch_on(browser, errors, **kind):
    page = browser.new_context(**kind).new_page()
    page.on("pageerror", lambda e: errors.append(str(e)))
    page.goto(URL, wait_until="load")
    page.click("#power")
    page.wait_for_selector("#cover", state="hidden", timeout=30000)
    time.sleep(1.5)
    assert has(page, BLUE) < 8, "the toffee is lit before anyone joined"
    return page


def play(browser, errors):
    page = switch_on(browser, errors, viewport={"width": 1200, "height": 900})
    shot(page, "play-title")
    top = page.evaluate("scrollY")
    for _ in range(5): page.keyboard.press("ArrowRight", delay=120); time.sleep(0.15)      # past the five bags to Hold it alone
    time.sleep(0.5); shot(page, "play-chosen")
    page.keyboard.press("Space", delay=120)
    wait_for(page, "the lolly joins", RED)
    assert has(page, BLUE) < 8, "Space lit the toffee too"
    page.keyboard.press("ArrowUp", delay=120)
    wait_for(page, "a friend on the lolly's stick", GREEN); shot(page, "play-friend")
    page.keyboard.press("ArrowDown", delay=120); time.sleep(0.4)
    assert has(page, GREEN) < 8, "down did not take the friend away"
    page.keyboard.press("f", delay=120)
    wait_for(page, "the toffee joins", BLUE)
    assert page.evaluate("scrollY") == top, "the keys scrolled the page"
    time.sleep(5); shot(page, "play-round")
    # Hacky sack with the computer: K and L are Toffee's stick on the page, so check that they move it
    page.click("#reset"); time.sleep(1)
    for _ in range(5): page.keyboard.press("l", delay=120); time.sleep(0.15)      # from Hold it to Hacky sack, on the right stick
    page.keyboard.press("Space", delay=120); page.keyboard.press("f", delay=120)
    time.sleep(6.3); page.keyboard.down("l"); page.keyboard.down("ArrowLeft"); time.sleep(1.6); shot(page, "play-sticks")
    left, right = where(page, RED), where(page, BLUE)
    page.keyboard.up("l"); page.keyboard.up("ArrowLeft")
    assert left < 0.2 and right > 0.8, ("the sticks did not move the sweets", left, right)
    page.click("#reset"); time.sleep(1)
    assert has(page, BLUE) < 8, "RESET did not go back to the title"
    assert page.evaluate("document.activeElement.id") == "screen"
    print("The cartridge on the page, with the keys: right")


def touch(browser, errors):
    page = switch_on(browser, errors, viewport={"width": 390, "height": 844}, has_touch=True, is_mobile=True)
    page.locator("#play").scroll_into_view_if_needed()
    page.tap("#fire1"); wait_for(page, "the lolly joins by touch", RED)
    page.tap("#fire2"); wait_for(page, "the toffee joins by touch", BLUE)
    # both fire buttons in reach under the picture, at once
    tv, one, two = (page.locator(q).bounding_box() for q in ("#tv", "#fire1", "#fire2"))
    assert one["y"] == two["y"] and two["y"] + two["height"] - tv["y"] < 844, (tv, one, two)
    shot(page, "touch")
    print("The cartridge on a phone, with the buttons: right")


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
        {"play": play, "touch": touch, "hold": hold, "bag": bag, "phone": phone}[part](browser, errors)
    assert not errors, errors
    browser.close()
