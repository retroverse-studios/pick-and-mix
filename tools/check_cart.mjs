// Plays the cartridge without a window, two joysticks and all, and checks what happens.
//   node tools/check_cart.mjs [--shots FOLDER]
// Needs the 6502.ts emulator: set EMU to a folder whose node_modules holds it.
import { createRequire } from 'node:module';
import { deflateSync, crc32 } from 'node:zlib';
import { execFileSync, spawn } from 'node:child_process';
import os from 'node:os';
import fs from 'node:fs';
import path from 'node:path';

const EMU = process.env.EMU ?? path.join(os.homedir(), '.claude/skills/atari-2600/scripts');
const require = createRequire(path.join(EMU, 'x.js'));
const un = (m) => { while (m && typeof m === 'object' && 'default' in m) m = m.default; return m; };
const S = '6502.ts/lib/machine/stella/';
const [Board, Config, Factory] = ['Board', 'Config', 'cartridge/CartridgeFactory'].map((n) => un(require(S + n)));
const root = path.join(path.dirname(new URL(import.meta.url).pathname.replace(/%20/g, ' ')), '..');
const built = process.env.PM_BUILD || path.join(root, 'build');      // a run of many parts plays a copy, so a new build cannot change it half way
const rom = new Uint8Array(fs.readFileSync(path.join(built, 'pick-and-mix.a26')));
const sym = new Map(fs.readFileSync(path.join(built, 'pick-and-mix.sym'), 'utf8').split('\n').map((l) => l.split(/\s+/)).filter((l) => /^[0-9a-f]{4}$/i.test(l[1] ?? '')).map((l) => [l[0], parseInt(l[1], 16)]));
const at = process.argv.indexOf('--shots');
const shots = at > 0 ? process.argv[at + 1] : null;
if (shots) fs.mkdirSync(shots, { recursive: true });

const TITLE = 0, READY = 1, HOLD = 2, REVEAL = 3, PODIUM = 4, TABLE = 5, FINAL = 6, SOON = 7, FALL = 8, ASK = 9, COUNT = 10, HOT = 11, PASS = 12, BANG = 13, SHOOT = 14, WAIT = 15, BELL = 16, SHOT = 17, READYM = 18, MORE = 19;

const ALL = { padstick: [0, 1, 2] };      // the seats with something to hold, where it is not all four
const PADS = { pads: [false, 'both'], padright: [false, 'right'], padquad: ['right', 'left'], padstick: [false, 'left'] };      // two pairs; a stick and a pair; a pair and a Quadtari; a pair and a stick
const START = +(process.env.START ?? 1 + Math.floor(Math.random() * 1e6));      // what is in the memory when it is switched on. START=... plays a check again exactly
async function console_(quad, pads) {
  const how_ = PADS[quad] ? quad : null; if (how_) [quad, pads] = PADS[how_];
      // pads: 'left', 'right' or 'both' ports have a pair of paddles
  const board = new Board(Config.create({ tvMode: 0, emulatePaddles: !!pads, randomSeed: START }), await new Factory().createCartridge(rom));
  const video = board.getVideoOutput(), bus = board.getBus(), w = video.getWidth(), h = video.getHeight();
  const c = { frames: 0, odd: [], last: null };
  let line = 0, before = 0;
  video.setSurfaceFactory(() => { const px = new Uint32Array(w * h); const f = { getWidth: () => w, getHeight: () => h, getBuffer: () => px, getByteOrder: () => 0, fill: (v) => (px.fill(v), f) }; return f; });
  video.newFrame.addHandler((s) => {
    c.last = new Uint32Array(s.getBuffer());
    const n = line - before; before = line; c.frames++;
    if (c.frames > 60 && n !== 262) { c.odd.push([c.frames, n, c.get('state'), `game ${c.get('game')} part ${c.get('part4')} for ${c.get('pa')},${c.get('pb')} knobs ${c.get('potx')},${c.get('potx', 1)} t ${c.get('t')}`]); if (process.env.ODD) console.log('odd', c.frames, n, 'state', c.get('state'), 'part4', c.get('part4'), 'game', c.get('game'), 'for', c.get('pa'), c.get('pb'), 'potx', c.get('potx'), c.get('potx', 1), 't', c.get('t')); }
  });
  c.get = (n, i = 0) => bus.peek(sym.get(n) + i);
  c.set = (n, v, i = 0) => { const a = sym.get(n) + i; bus.write(a >= 0x1080 ? a - 128 : a, v); };      // the cartridge's own memory is written 128 lower
  const pads_ = [board.getJoystick0(), board.getJoystick1()];
  c.fire = (p, on) => pads_[p].getFire().toggle(on);
  c.push = (p, way, on) => pads_[p][{ left: 'getLeft', right: 'getRight', up: 'getUp', down: 'getDown' }[way]]().toggle(on);
  c.lever = (p, way) => { const j = pads_[p][{ left: 'getLeft', right: 'getRight', up: 'getUp', down: 'getDown' }[way]](); j.toggle(true); c.run(4); j.toggle(false); c.run(4); };
  c.select = () => { const b = board.getControlPanel().getSelectSwitch(); b.toggle(true); c.run(4); b.toggle(false); c.run(4); };
  c.pick = (n) => { while (c.get('bag') !== n + BAGS - 1) c.select(); };      // one game on its own, 1 to 12
  c.reset = (on) => board.getControlPanel().getResetButton().toggle(on);
  c.run = (n) => { const end = c.frames + n; let guard = 0; while (c.frames < end) { board.tick(228); line++; if (++guard > n * 1000 + 5000) throw new Error('the picture stopped'); } };
  c.until = (s, max = 4000) => { let n = 0; while (c.get('state') !== s) { c.run(1); if (++n > max) throw new Error(`never reached state ${s}, still in ${c.get('state')}`); } };
  c.press = (p) => { c.fire(p, true); c.run(6); c.fire(p, false); c.run(6); };
  c.skip = (s) => { let n = 0; while (c.get('state') !== s) { c.run(24); if (c.get('state') !== s) c.press(0); if (++n > 200) throw new Error(`never skipped to state ${s}`); } };   // fire moves things on
  c.shot = (name) => { if (shots) { c.run(1); fs.writeFileSync(path.join(shots, name + '.png'), png(c.last, w, h)); } };
  c.picture = (f) => fs.writeFileSync(f, png(c.last, w, h));
  // the lines from one VSYNC to the next, and how far down the picture is turned on
  let on = 0, was = 0, lit = 0; c.sync = [];
  const tia = board._tia, write = tia.write.bind(tia);
  tia.write = (a, v) => { const r = a & 63; if (r === 0) { if (v & 2 && !on) { c.sync.push([line - was, lit, c.get('state')]); was = line; } on = v & 2; } else if (r === 1 && !(v & 2)) lit = line - was; return write(a, v); };
  // a Quadtari in both ports: sticks 2 and 3 are read while bit 7 of VBLANK is on, and the first line of each port is low, the second high
  let second = 0, since = 0; const far = [{}, {}], pia = board._pia, readTia = tia.read.bind(tia), readPia = pia.read.bind(pia), low = tia.write;
  tia.write = (a, v) => { if ((a & 63) === 1 && (v >> 7) !== second) { second = v >> 7; since = line; } return low(a, v); };
  // paddles 0 to 3: the knob as how many lines its line takes to go high, 380 when it is turned all the way left; the buttons are where a stick has right and left
  c.knob = (p, lines) => board.getPaddle(p).setValue(Math.max(0, Math.min(1, lines / 380 * 1.0018 - 0.0018)));
  c.trig = (p, on) => pads_[p >> 1][p & 1 ? 'getLeft' : 'getRight']().toggle(on);
  c.unplug = () => { const was_ = tia.read.bind(tia); tia.read = (a) => { const r = a & 15, v = was_(a); return r >= 8 && r < 12 ? v & 127 : v; }; };
  c.msg = (n) => sym.get('M_' + n);
  c.click = (p) => { c.trig(p, true); c.run(6); c.trig(p, false); c.run(6); };
  if (pads && pads !== 'both') { const off = pads === 'left' ? 10 : 8; tia.read = (a) => { const r = a & 15, v = readTia(a); return r === off || r === off + 1 ? v & 127 : v; }; }
  if (quad === 'right') {      // and a Quadtari beside a pair of paddles
    const was_ = tia.read; tia.read = (a) => { const r = a & 15, v = was_(a); return r === 11 ? (v & 127) | (second ? 0 : 128) : r === 13 && second ? (v & 127) | (far[1].fire ? 0 : 128) : v; };
    pia.read = (a) => { const v = readPia(a); return (a & 0x287) !== 0x280 || !second ? v : (v & 0xF0) | (15 ^ ['up', 'down', 'left', 'right'].reduce((m, w, i) => m | (far[1][w] ? 1 << i : 0), 0)); };
    const f = c.fire, u = c.push; c.fire = (p, on) => (p < 2 ? f(p, on) : (far[p - 2].fire = on)); c.push = (p, way, on) => (p < 2 ? u(p, way, on) : (far[p - 2][way] = on));
  } else if (quad) {
    tia.read = (a) => { const r = a & 15, v = readTia(a);
      if (r >= 8 && r < 12) return (v & 127) | (!second && r & 1 && (r < 10 || quad !== 'left') ? 128 : 0);
      if (r === 12 || r === 13) { if (line - since < 1) throw new Error('a button read too soon after changing sticks'); return second && (r === 12 || quad !== 'left') ? (v & 127) | (far[r - 12].fire ? 0 : 128) : v; }
      return v; };
    pia.read = (a) => { if ((a & 0x287) !== 0x280 || !second) return readPia(a); if (line - since < 1) throw new Error('the levers read too soon after changing sticks');
      const right = quad === 'left' ? readPia(a) & 15 : -1, both = 255 ^ [0, 1].reduce((n, p) => n | ['up', 'down', 'left', 'right'].reduce((m, w, i) => m | (far[p][w] ? 1 << i : 0), 0) << (p ? 0 : 4), 0); return right < 0 ? both : (both & 0xF0) | right; };
    const f = c.fire, u = c.push; c.fire = (p, on) => (p < 2 ? f(p, on) : (far[p - 2].fire = on)); c.push = (p, way, on) => (p < 2 ? u(p, way, on) : (far[p - 2][way] = on));
  }
  // how much time is left when the rules are done, before and after the picture, in steps of 64 cycles. Below nothing is a frame that is too long
  c.spare = {}; const pr = pia.read.bind(pia), pw = pia.write.bind(pia); let set = 0, asked = true;
  pia.write = (a, v) => { if ((a & 0x297) === 0x296) { set = v; asked = false; } return pw(a, v); };
  pia.read = (a) => { const v = pr(a); if ((a & 0x287) === 0x284 && !asked) { asked = true; if (set === 43 || set === 35) { const st = c.get('state'), k = `${set === 43 ? 'before' : 'after'} ${st}/${st === 22 ? c.get('part4') : 'game ' + c.get('game')}`, left = v > 127 ? v - 256 : v; if (!(c.spare[k] <= left)) c.spare[k] = left; } } return v; };
  c.pad = () => false;
  if (how_) {      // who has what: a seat's own button and lever, whichever it is. Left and right on a knob are its two ends, and letting go is the middle
    const KNOB = { pads: [0, 1, 2, 3], padright: [-1, 2, -1, 3], padquad: [0, 1], padstick: [0, 1] }[how_], f = c.fire, u = c.push, kn = c.knob; c.pad = (p) => (KNOB[p] ?? -1) >= 0;
    const to = (p) => (p === 2 ? 1 : 3);
    c.fire = (p, on) => (c.pad(p) ? c.trig(KNOB[p], on) : how_ === 'padright' ? p || f(0, on) : p === 2 ? f(1, on) : how_ === 'padquad' && f(3, on));
    c.push = (p, way, on) => { if (c.pad(p)) { if (way === 'left' || way === 'right') kn(KNOB[p], on ? { left: 330, right: 30 }[way] : 145); } else if (how_ !== 'padright') { if (p === 2 || how_ === 'padquad') u(to(p), way, on); } else if (!p) u(0, way, on); };
    c.turn = (p, lines) => kn(KNOB[p], lines); for (const k of KNOB) if (k >= 0) kn(k, 145);
  }
  board.boot();
  c.run(70);
  for (let i = 0; i < 3; i++) c.set('buf', 0xA5, 30 + i);      // the last bytes the stack may reach
  return c;
}

function png(px, w, h) {
  const W = w * 4, H = h * 2, raw = Buffer.alloc((W * 3 + 1) * H);
  let o = 0;
  for (let y = 0; y < H; y++) { raw[o++] = 0; for (let x = 0; x < W; x++) { const p = px[(y >> 1) * w + (x >> 2)]; raw[o++] = p & 255; raw[o++] = (p >> 8) & 255; raw[o++] = (p >> 16) & 255; } }
  const chunk = (t, d) => { const b = Buffer.concat([Buffer.from(t), d]), l = Buffer.alloc(4), s = Buffer.alloc(4); l.writeUInt32BE(d.length); s.writeUInt32BE(crc32(b)); return Buffer.concat([l, b, s]); };
  const head = Buffer.alloc(13); head.writeUInt32BE(W, 0); head.writeUInt32BE(H, 4); head[8] = 8; head[9] = 2;
  return Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', head), chunk('IDAT', deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]);
}

const GAMES = 12, BAGS = 5, MIX = 20, ONE = (n) => n + BAGS - 1;
const IN = [[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], [0, 1, 2, 3, 4, 7, 9, 10], [0, 1, 8, 9, 11], [4, 5, 6, 7]], MANY = [3, 5, 10, 15];      // what is in each bag, and how many games
// Make game n the next one out of the bag: every other one has been out.
const next_ = (c, n) => { const m = 0xFFF & ~(1 << n); c.set('played', m & 255); c.set('played', m >> 8, 1); if (c.get('game') === n) c.set('game', 255); };
const same = (got, want, what) => { if (JSON.stringify(got) !== JSON.stringify(want)) throw new Error(`${what}: got ${JSON.stringify(got)}, wanted ${JSON.stringify(want)}`); };
const pair = (c, n) => [c.get(n), c.get(n, 1)];
const steady = (c) => {      // sum up as state: lines x frames
  const n = {}; for (const [, l, s] of c.odd) n[`state ${s}: ${l} lines`] = (n[`state ${s}: ${l} lines`] ?? 0) + 1;
  same(n, {}, `frames that were not 262 lines, the first at frame ${c.odd[0]?.[0]}, ${c.odd[0]?.[3]}`);
  same(c.sync.slice(3).filter(([l]) => l !== 262).length, 0, 'every VSYNC 262 lines after the last');
  same([30, 31, 32].map((i) => c.get('buf', i)), [0xA5, 0xA5, 0xA5], 'the stack reached the variables');
};

// Two people play one round. off = how many frames early (-) or late (+) each lets go.
function round(c, off, look) {
  c.until(READY); c.run(5);
  const goal = c.get('target') * 60, kind = c.get('kind');
  if (goal < 300 || goal > 1800) throw new Error(`a time of ${goal / 60} seconds`);
  look?.('ready', c);
  c.fire(0, true); c.run(20); c.fire(0, false); c.run(20);
  same(c.get('state'), READY, 'letting go before everyone holds must not start the clock');
  c.fire(0, true); c.run(3); c.fire(1, true); c.until(HOLD);
  const t0 = c.frames, first = off[0] <= off[1] ? 0 : 1;
  c.run(30); look?.('hold', c);
  const go = (p) => { while (c.frames - t0 < goal + off[p] - 1) c.run(1); c.fire(p, false); };
  go(first);
  const gap = Math.abs(off[0] - off[1]);
  if (gap > 30) { c.run(25); same(c.get('ty', first), kind === 1 ? sym.get('HANG') : 0, `kind ${kind}: does the first to let go drop where all can see`); look?.('let-go', c); }
  go(1 - first);
  c.until(REVEAL); c.run(3);
  if (process.env.SHOW) console.log(off, [0, 1].map((p) => [c.get('over', p), c.get('err', p)]));
  return { goal, kind };
}

// The shapes that will fall, worked out here from the cartridge's own table.
const falling = (c) => Array.from({ length: c.get('rows') * 2 }, (_, i) => rom[(sym.get('MixR') & 0xFFF) + 0x3000 + ((c.get('seed') + i) & 255)] & 3);

// Two people answer one How many? round. off = how far each guess is from right.
function count(c, off, look) {
  c.until(SOON); c.run(20);
  const n = c.get('answer'), shape = c.get('shape'), all = falling(c);
  same(n, all.filter((s) => s === shape).length, 'the answer against the shapes in the table');
  if (n < 3 || n > 15) throw new Error(`asks about ${n}`);
  look?.('soon'); c.until(FALL); const from = c.frames; c.run(200); look?.('fall'); c.until(ASK);
  const secs = (c.frames - from) / 60; if (secs < 5 || secs > 9.5) throw new Error(`falls for ${secs} seconds`);
  c.run(20); const tap = (p) => { c.fire(p, true); c.run(3); c.fire(p, false); c.run(3); };
  tap(0); c.run(5); same([c.get('hl'), c.get('hr')], [3, 0], 'a step under the one who has started');
  look?.('ask');
  for (let i = 1; i < n + off[0]; i++) tap(0);
  for (let i = 0; i < n + off[1]; i++) tap(1);
  same(pair(c, 'guess'), [n + off[0], n + off[1]], 'the taps');
  c.until(COUNT); c.run(130); look?.('count');
  while (c.get('count') < n) { c.run(1); same(c.get('state'), COUNT, 'the recount stopped short'); }
  c.run(60); same(c.get('count'), n, 'the recount'); look?.('counted');
}

// One Hot potato: passes[p]: 1 passes it on at once, 0 never does, 2 is the computer. Returns the bangs.
function potato(c, passes, look) {
  c.until(HOT); c.run(20); look?.('hot');
  const throws = [0, 0], fuses = [];
  for (let b = 1; b <= 5; b++) {
    c.until(PASS); const from = c.frames, start = c.get('holder'); let flew = 0, longest = 0;
    if (b === 1) {      // too soon: nothing happens
      c.fire(start, true); c.run(3); c.fire(start, false); c.run(3); same([c.get('holder'), c.get('fly')], [start, 0], 'passed on too soon');
    }
    while (c.get('state') === PASS) {
      const h = c.get('holder');
      if (c.get('fly')) { if (++flew === 8) look?.('fly' + b); longest = Math.max(longest, flew); } else flew = 0;
      if (passes[h] === 1 && !c.get('fly') && !c.get('wait')) { throws[h]++; c.fire(h, true); c.run(2); c.fire(h, false); same(c.get('state') === PASS ? c.get('holder') : 1 - h, 1 - h, 'passed on'); }
      c.run(1);
    }
    fuses.push((c.frames - from) / 60);
    if (longest > 18) throw new Error(`in the air for ${longest} frames`);
    c.run(3); same(pair(c, 'bangs')[0] + pair(c, 'bangs')[1], b, 'bangs so far');
    if (b === 1) { look?.('bang'); c.run(25); look?.('soot'); }
    if (b < 5) { const h = c.get('holder'); c.until(PASS); same(c.get('holder'), h, 'the one who was caught starts'); }
  }
  const bangs = pair(c, 'bangs'); c.until(PODIUM);
  if (passes.includes(0) && bangs[passes[0] ? 0 : 1] > 1) throw new Error(`never passing it on should lose: ${bangs}`);
  return { bangs, throws, fuses };
}
// One draw of Shoot-out. press[p]: frames after the bell, 'early', or null for not at all.
function draw(c, press, d, look) {
  c.until(WAIT); same([c.get('draws'), ...pair(c, 'early')], [d, 0, 0], 'a new draw'); const from = c.frames;
  c.run(15); look?.('wait');
  const tap = (ps) => { ps.forEach((p) => c.fire(p, true)); c.run(3); ps.forEach((p) => c.fire(p, false)); };
  for (const p of [0, 1]) if (press[p] === 'early') { tap([p]); same(c.get('early', p), 1, 'pressed early'); c.run(4); look?.('early'); }
  if (press[0] === 'early' && press[1] === 'early') { c.until(SHOT, 5); return 0; }
  c.until(BELL, 400); const secs = (c.frames - from) / 60; if (secs < 1.9 || secs > 6.5) throw new Error(`the bell after ${secs} seconds`);
  look?.('bell');
  const at = c.frames, times = [...new Set(press.filter((t) => typeof t === 'number'))].sort((a, b) => a - b);
  for (const t of times) { while (c.frames - at < t) c.run(1); tap([0, 1].filter((p) => press[p] === t)); }
  c.until(SHOT, 130); c.run(12); look?.('shot'); return secs;
}
async function shoot() {
  const c = await console_(); c.pick(4); c.press(0); c.press(1); c.until(SHOOT, 1200); c.run(5); c.shot('shoot-ready');
  const plays = [[[10, 14], [1, 0]], [[12, 'early'], [2, 0]], [[9, 9], [3, 1]], [['early', 'early'], [3, 1]], [[null, null], [3, 1]]];
  const waits = plays.map(([press, want], d) => { const s = draw(c, press, d, d < 3 ? (n) => c.shot(`shoot${d + 1}-${n}`) : null); same(pair(c, 'wins'), want, `draw ${d + 1}`); return s.toFixed(1); });
  c.until(PODIUM); same(pair(c, 'place'), [0, 1], 'most draws wins');
  c.skip(SHOOT); c.until(WAIT); c.set('clunk', 40); c.set('bell', 60); c.until(BELL, 130); same(pair(c, 'early'), [0, 0], 'a false bell changes nothing');
  steady(c); return `Shoot-out: first, early, a tie, both early and nobody, waits of ${waits}`;
}
async function shootComputer(level) {
  const c = await console_(); c.pick(4); c.set('level', level); c.press(0); const took = [];
  for (let d = 0; d < 5; d++) { c.until(WAIT, 1500); c.until(BELL, 400); const at = c.frames; c.until(SHOT, 60); took.push(c.frames - at); }
  same(pair(c, 'wins'), [0, 5], 'the computer wins against nobody'); const [lo, hi] = [[25, 42], [17, 34], [11, 28]][level];
  if (took.some((t) => t < lo || t > hi)) throw new Error(`level ${level}: the computer took ${took}`);
  steady(c); return `Shoot-out: the computer at level ${level} presses after ${took} sixtieths`;
}
// One Duck shoot. aim[p]: 1 shoots at its own ducks, 2 shoots all the time, 0 not at all. Works out where each duck goes from the table in the cartridge.
function ducks(c, aim, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); const from = c.frames;
  const seen = [0, 0], fired = [0, 0], held = [0, 0], old = Array(8).fill(255), crossed = [[], []], start = Array(8).fill(0); let snapped = 0, spoiled = 0, before = [0, 0]; const past = [];      // the last eight frames
  while (c.get('state') === MORE) {
    if (c.get('wave') === 8) break;      // over: the scoring uses the ducks' bytes
    const x = old.map((_, i) => c.get('duck', i)), hits = pair(c, 'hits');
    x.forEach((v, i) => {
      if (old[i] === 255 && v !== 255) { seen[i >> 2]++; start[i] = c.frames; }
      if (old[i] !== 255 && v === 255 && (old[i] < 10 || old[i] > 135)) crossed[i >> 2].push(c.frames - start[i]);
      if (old[i] !== 255 && v === 255 && old[i] >= 10 && old[i] <= 135 && hits[i >> 2] === before[i >> 2]) spoiled++;
    });
    for (const p of [0, 1]) {
      if (held[p]) { if (--held[p] === 0) c.fire(p, false); continue; }
      if (!aim[p] || c.get('shot', p)) continue;
      const gun = [28, 124][p]; let go = aim[p] === 2;
      if (aim[p] === 1) for (let b = 0; b < 4; b++) { const i = p * 4 + b; const was = past[0]?.[i]; if (x[i] !== 255 && was !== undefined && was !== 255 && past.length === 8) { const v = (x[i] - was) / 8; if (Math.abs(x[i] + v * (b * 8 + 5) - gun + 3) < 4) go = true; } }
      if (go) { c.fire(p, true); held[p] = 3; }
    }
    past.push(x); if (past.length > 8) past.shift();
    if (!snapped && x.filter((v) => v !== 255).length >= 6 && c.get('shot')) { snapped = 1; look?.('sky'); }
    before = hits; x.forEach((v, i) => { old[i] = v; }); c.run(1);
    fired[0] = c.get('fired'); fired[1] = c.get('fired', 1);
  }
  old.forEach((v, i) => { if (v !== 255) crossed[i >> 2].push(c.frames - start[i]); });      // the last one across
  if (c.get('state') === MORE) c.run(1);
  same(seen, [32, 32], 'as many ducks each');
  return { secs: (c.frames - from) / 60, hits: before, fired, spoiled, crossed };
}
async function duck(level, aim, want) {
  const c = await console_(); c.pick(5); c.set('level', level); c.press(0); if (aim[1] !== 'cpu') c.press(1); c.until(READYM, 1200);
  const r = ducks(c, aim.map((a) => (a === 'cpu' ? 0 : a)), level === 1 ? (n) => c.shot('duck-' + n) : null);
  if (r.secs < 18 || r.secs > 48) throw new Error(`${r.secs} seconds`);
  if (!aim[0]) same(r.hits[0], 0, 'no shots, no ducks');
  if (aim[0] === 0 && aim[1] === 0) { const sum = r.crossed.map((l) => [l.length, l.reduce((a, b) => a + b, 0)]); same(sum[0], sum[1], 'the same ducks for both'); }
  want?.(r, pair(c, 'place')); steady(c);
  return `Duck shoot, level ${level}: ${r.secs.toFixed(0)} seconds, hits ${r.hits.join(' to ')} of 32, shots ${r.fired.join(' and ')}, ${r.spoiled} spoiled`;
}
// One Hacky sack. who[p]: 1 gets under the sacks and kicks, 2 stands still and taps all the time, 0 does nothing, 'cpu' is the computer.
function sacks(c, who, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); const from = c.frames; let seen = 0, most = 0; const drops = [0, 0], came = []; let old = Array(6).fill(255), hops = [0, 0];
  const lever = (p, dx) => { c.push(p, 'left', dx < -2); c.push(p, 'right', dx > 2); };
  while (c.get('state') === MORE) {
    const at = old.map((_, i) => c.get('sackp', i)), hits = pair(c, 'hits');
    at.forEach((v, i) => { if (old[i] !== 255 && v === 255) drops[i & 1]++; if (old[i] === 255 && v !== 255 && i > 1) came.push([i, c.frames - from]); const x = c.get('sackx', i); if (v !== 255 && (x < 4 || x > 152)) throw new Error(`a sack at ${x}`); });
    for (const p of [0, 1]) {
      const x = c.get('sx', p); if (x < 4 || x > 148) throw new Error(`a sweet at ${x}`);
      if (who[p] === 1) {
        const mine = [0, 2, 4].map((k) => p + k).filter((i) => at[i] !== 255 && at[i] > 15).sort((a, b) => at[b] - at[a]);
        const to = mine.length ? c.get('sackx', mine[0]) - 2 : x; lever(p, to - x);
        const ready = mine.length && at[mine[0]] > 55 && Math.abs(to - x) < 8 && !c.get('kick', p); if (ready && !hops[p]) { c.fire(p, true); hops[p] = 3; } else if (hops[p] && --hops[p] === 0) c.fire(p, false);
      } else if (who[p] === 2) c.fire(p, c.frames % 8 < 4);
    }
    const up = at.filter((v) => v !== 255).length; most = Math.max(most, up); if (up === 4 && !seen) { seen = 1; look?.('busy'); }
    old = at; look && c.frames - from === 90 && look('one'); c.hits = hits; c.run(1);
  }
  for (const p of [0, 1]) { lever(p, 0); c.fire(p, false); }
  return { secs: (c.frames - from) / 60, hits: c.hits, drops, most, came };
}
async function sack(level, who, want, wait = 0) {
  const c = await console_(); c.run(wait); c.pick(6); c.set('level', level); c.press(0); if (who[1] !== 'cpu') c.press(1); c.until(READYM, 1200);
  const r = sacks(c, who, level === 1 && who[0] === 1 ? (n) => c.shot('sack-' + n) : null);
  if (r.secs < 28 || r.secs > 31) throw new Error(`${r.secs} seconds`);
  const second = r.came.filter(([i]) => i === 2 || i === 3); if (second.length !== 2 || second[0][1] !== second[1][1]) throw new Error(`second sacks at ${JSON.stringify(second)}`);
  c.until(PODIUM); same(pair(c, 'place'), r.hits[0] === r.hits[1] ? [0, 0] : r.hits[0] > r.hits[1] ? [0, 1] : [1, 0], 'most kicks wins');
  want?.(r); steady(c); return `Hacky sack, level ${level}: ${r.secs.toFixed(0)} seconds, kicks ${r.hits.join(' to ')}, dropped ${r.drops.join(' and ')}, up to ${r.most} sacks at once`;
}
// One Catch. who[p]: 1 goes for the sweets, 0 stands still, 'cpu' is the computer.
function catches(c, who, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); const from = c.frames, n = { sweets: 0, big: 0, bricks: 0 }; let old = Array(6).fill(255), hits, dazed = [0, 0], was = [0, 0], shown = 0;
  while (c.get('state') === MORE) {
    const at = old.map((_, i) => c.get('sackp', i)); hits = pair(c, 'hits');
    for (const k of [0, 2, 4]) if (at[k] === 0 && old[k] !== 0) { same([c.get('sackx', k), at[k]], [c.get('sackx', k + 1), at[k + 1]], 'the same drops for both'); n[k < 4 ? 'sweets' : c.get('big') ? 'big' : 'bricks']++; }
    [0, 1].forEach((p) => { const d = c.get('kick', p); if (d > was[p]) dazed[p]++; was[p] = d; });
    for (const p of [0, 1]) if (who[p] === 1) {
      const goals = [0, 2].concat(c.get('big') ? [4] : []).filter((i) => at[i] !== 255).sort((a, b) => at[b] - at[a]), x = c.get('sx', p), dx = goals.length ? c.get('sackx', goals[0]) - 2 - x : 0;
      c.push(p, 'left', dx < -2); c.push(p, 'right', dx > 2);
    }
    if (look && !shown && at.filter((v) => v !== 255).length === 6 && c.frames - from > 300) { shown = 1; look('fall'); }
    old = at; c.run(1);
  }
  for (const p of [0, 1]) for (const way of ['left', 'right']) c.push(p, way, false);
  return { secs: (c.frames - from) / 60, n, hits, dazed };
}
async function catching(level, who, want) {
  const c = await console_(); c.pick(7); c.set('level', level); c.press(0); if (who[1] !== 'cpu') c.press(1); c.until(READYM, 1200);
  const { secs, n, hits, dazed } = catches(c, who, level === 1 && who[0] === 1 ? (k) => c.shot('catch-' + k) : null); if (secs < 28 || secs > 31) throw new Error(`${secs} seconds`);
  c.until(PODIUM); same(pair(c, 'place'), hits[0] === hits[1] ? [0, 0] : hits[0] > hits[1] ? [0, 1] : [1, 0], 'most sweets wins');
  want?.(hits, n, dazed); steady(c); return `Catch, level ${level}: ${n.sweets} sweets, ${n.big} big and ${n.bricks} bricks fell; caught ${hits.join(' to ')}, dazed ${dazed.join(' and ')} times`;
}
// One Stack. who[p]: 1 drops when it is right over, 2 drops every two seconds whatever, 0 never, 'cpu' is the computer. Keeps its own pile and compares.
function stack(c, who, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); const from = c.frames, piles = [[[6, 7]], [[6, 7]]], tall = [0, 0]; let hits, was = [0, 0], held = [0, 0]; const from2 = [null, null];
  while (c.get('state') === MORE) {
    hits = pair(c, 'hits'); if (c.frames - from > 1) for (const p of [0, 1]) {
      const fall = c.get('fall', p), sl = c.get('sl', p), sw = c.get('sw', p), pile = piles[p], [l, w] = pile[pile.length - 1];
      if (fall === 9 && was[p] !== 9) from2[p] = [sl, sw];
      if (was[p] && !(fall && sw) && from2[p]) {      // it has landed: where should it be?
        const [a, b] = from2[p]; same(b, w, 'a piece as wide as the one below'); const left = Math.max(a, l), right = Math.min(a + b, l + w); from2[p] = null;
        if (right > left) pile.push([left, right - left]); else same(sw, 0, 'a miss ends the pile');
        same(hits[p], pile.length - 1, 'how tall'); for (let r = 0; r <= Math.min(6, hits[p]); r++) { const [x, n] = pile[pile.length - 1 - Math.min(6, hits[p]) + r]; same(c.get('cell', r * 2 + p), x * 8 + n, `player ${p}, row ${r}`); }
      }
      was[p] = sw ? fall : 0;
      if (held[p]) { if (--held[p] === 0) c.fire(p, false); } else if (!fall && ((who[p] === 1 && sl === l) || (who[p] === 2 && (c.frames - from) % 120 === 100))) { c.fire(p, true); held[p] = 2; }
    }
    if (look && c.frames - from === 330) look('early'); if (look && c.frames - from === 1500) look('tall'); c.run(1);
  }
  [0, 1].forEach((p) => c.fire(p, false)); return { secs: (c.frames - from) / 60, hits };
}
async function stacking(level, who, want) {
  const c = await console_(); c.pick(8); c.set('level', level); c.press(0); if (who[1] !== 'cpu') c.press(1); c.until(READYM, 1200);
  const r = stack(c, who, level === 1 && who[0] === 1 ? (n) => c.shot('stack-' + n) : null), { hits } = r; if (r.secs > 39) throw new Error(`${r.secs} seconds`);
  c.until(PODIUM); same(pair(c, 'place'), hits[0] === hits[1] ? [0, 0] : hits[0] > hits[1] ? [0, 1] : [1, 0], 'tallest wins');
  want?.(hits); steady(c); return `Stack, level ${level}: ${r.secs.toFixed(0)} seconds, piles of ${hits.join(' and ')}`;
}
// One Copy me. who[p]: 1 gives every tune back as it was lit up, 2 gets the last note wrong in every other tune, 0 does nothing, 'cpu' is the computer.
function copies(c, who, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); const from = c.frames, score = [0, 0], lengths = [], took = [];
  const listen = (part) => { const heard = []; let was = 255; while (c.get('part') === part) { const lit = c.get('lit'); if (lit !== 255 && was === 255) heard.push(lit); if (look && lit !== 255 && heard.length === 2 && !lengths.length && part === 0) look('lit' + lit); was = lit; c.run(1); } return heard; };
  const WAYS = ['up', 'down', 'left', 'right'];
  for (let n = 0; n < 6; n++) {
    const tune = listen(0); lengths.push(tune.length); same(c.get('part'), 1, 'time to give it back'); const start = c.frames; c.run(10); if (n === 1) look?.('ask'); let k = 0;
    while (c.get('part') === 1) {
      const step = k % 12, i = Math.floor(k / 12); k++;
      for (const p of [0, 1]) if ((who[p] === 1 || who[p] === 2) && i < tune.length) { const wrong = who[p] === 2 && n % 2 && i === tune.length - 1; if (step === 0) c.push(p, WAYS[wrong ? tune[i] ^ 1 : tune[i]], true); if (step === 6) for (const w of WAYS) c.push(p, w, false); }
      c.run(1);
    }
    took.push(((c.frames - start) / 60).toFixed(1)); for (const p of [0, 1]) for (const w of WAYS) c.push(p, w, false);
    same(listen(2), tune, 'the tune is played again the same'); same(c.get('part'), 3, 'who was right'); c.run(4); if (n === 1) look?.('tell');
    const right = pair(c, 'hits').map((h, p) => h - score[p]); who.forEach((w, p) => { if (w !== 'cpu') same(right[p], w === 1 ? 1 : w === 2 ? 1 - n % 2 : 0, `player ${p}, tune ${n + 1}`); score[p] += right[p]; });
    while (c.get('state') === MORE && c.get('part') === 3) c.run(1);
  }
  return { secs: (c.frames - from) / 60, hits: score, lengths, took };
}
async function copying(level, who, want) {
  const c = await console_(); c.pick(9); c.set('level', level); c.press(0); if (who[1] !== 'cpu') c.press(1); c.until(READYM, 1200);
  const r = copies(c, who, level === 1 && who[0] === 1 ? (n) => c.shot('copy-' + n) : null), { hits } = r; same(r.lengths, [0, 1, 2, 3, 4, 5].map((i) => i + 2 + level), 'a note more each time');
  c.until(PODIUM); same(pair(c, 'place'), hits[0] === hits[1] ? [0, 0] : hits[0] > hits[1] ? [0, 1] : [1, 0], 'most tunes wins');
  want?.(hits); steady(c); return `Copy me, level ${level}: ${r.secs.toFixed(0)} seconds, tunes ${hits.join(' to ')}, answers took ${r.took}`;
}
// Begin one of the later games on its own, play it, and check the medals and the frames.
async function alone(game, level, human, play, wait = 0) {
  const c = await console_(); c.run(wait); c.pick(game); c.set('level', level); c.press(0); if (human) c.press(1); c.until(READYM, 1200);
  const r = play(c); c.until(PODIUM); r.place = pair(c, 'place'); steady(c); return r;
}
const medals = (a, b) => (a === b ? [0, 0] : a > b ? [0, 1] : [1, 0]);
const quick = (c, p) => { c.fire(p, true); c.run(2); c.fire(p, false); c.run(2); };
// Secret doors. taps(round, p): how many times each taps, or 'cpu'.
function doors(c, taps, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); const from = c.frames, score = [0, 0], picks = [], tap = typeof taps === 'function' ? taps : (_, p) => taps[p];
  for (let n = 0; n < 5; n++) {
    while (c.get('part') !== 1) c.run(1); const start = c.frames; c.run(3); if (n === 0) look?.('shut');
    for (const p of [0, 1]) for (let k = 0; k < tap(n, p); k++) quick(c, p);
    c.run(4); if (n === 0) look?.('begun'); while (c.get('part') === 1) c.run(1); if (n === 4) look?.('time' + Math.round((c.frames - start) / 6) / 10);
    const want = [0, 1].map((p) => (tap(n, p) === 'cpu' ? c.get('pick', p) : tap(n, p) && (tap(n, p) - 1) % 3 + 1)); same(pair(c, 'pick'), want, 'the doors'); if (tap(n, 1) === 'cpu') { picks.push(want[1]); if (!(want[1] >= 1 && want[1] <= 3)) throw new Error('the computer picked nothing'); }
    if (want[0] !== want[1]) want.forEach((d, p) => { score[p] += d; }); same(pair(c, 'hits'), score, `the score after doors ${want}`);
    c.run(20); look?.(`open${n + 1}`); while (c.get('state') === MORE && c.get('part') === 3) c.run(1);
  }
  return { secs: (c.frames - from) / 60, score, picks };
}
// All together. how[p]: 1 lets go when the wobble starts, 2 never lets go, 3 after a second, 0 never holds, 'cpu'.
function jars(c, how, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); const from = c.frames, log = [];
  for (let n = 0; n < 5; n++) {
    while (c.get('part') !== 1) c.run(1); const start = c.frames, was = pair(c, 'hits'); c.run(3); for (const p of [0, 1]) if ([1, 2, 3].includes(how[p])) c.fire(p, true);
    let most = was, shown = 0;
    while (c.get('part') === 1) {
      for (const p of [0, 1]) if ((how[p] === 1 && Math.abs(c.get('jarx') - 64) >= 1) || (how[p] === 3 && c.frames - start > 60)) c.fire(p, false);
      most = pair(c, 'hits'); if (look && n === 0 && c.frames - start === 50) look('pour'); if (look && !shown && Math.abs(c.get('jarx') - 64) >= 2) { shown = 1; look('wobble' + n); } c.run(1);
    }
    for (const p of [0, 1]) c.fire(p, false); c.run(1); const tipped = c.get('tipped'), now = pair(c, 'hits'); same(now, tipped ? was : most, tipped ? 'it tipped: nobody keeps any' : 'they keep them');
    log.push(`${((c.frames - start) / 60).toFixed(1)}${tipped ? ' tipped' : ''}`); c.run(15); look?.((tipped ? 'tipped' : 'safe') + n); while (c.get('state') === MORE && c.get('part') === 3) c.run(1); c.hits = now;
  }
  return { secs: (c.frames - from) / 60, score: c.hits, log };
}
// Outbid. off[p]: how far from the right number each guesses, or 'cpu'.
function outbid(c, off, look) {
  c.until(READYM); c.run(30); look?.('ready'); c.until(MORE); c.run(2); const from = c.frames, won = [0, 0], miss = [0, 0], log = [];
  for (let n = 0; n < 2; n++) {
    const right = c.get('jcount'), rows = c.get('jrows'), seed = c.get('jseed'), dots = Array.from({ length: rows }, (_, i) => [0, 32].map((k) => { let v = rom[(sym.get('Dots') & 0xFFF) + 0x1000 + seed + i + k], b = 0; while (v) { b += v & 1; v >>= 1; } return b; })).flat().reduce((a, b) => a + b);
    same(right, dots, 'the count against the dots in the jar'); if (n === 0) look?.('jar'); while (c.get('part') === 0) c.run(1);
    for (let g = 0; g < 2; g++) {
      const p = c.get('who'); same(p, n ^ g, 'whose turn'); same(c.get('second'), g, 'which guess');
      if (off[p] === 'cpu') { let k = 0; while (c.get('part') === 1 && c.get('who') === p && c.get('second') === g) { c.run(1); if (++k > 500) throw new Error('the computer never guessed'); } }
      else {
        const goal = Math.max(1, right + off[p]); let k = 0; if (g === 1 && n === 0) look?.('guess');
        while (c.get('hits', p) !== goal && k++ < 300 && c.get('part') === 1) { const way = c.get('hits', p) < goal ? 'up' : 'down'; c.push(p, way, true); c.run(1); if (Math.abs(c.get('hits', p) - goal) < 3 || k % 2) { c.push(p, way, false); c.run(1); } c.push(p, way === 'up' ? 'down' : 'up', false); }
        c.push(p, 'up', false); c.push(p, 'down', false); same(c.get('hits', p), goal, 'the guess it was set to'); c.run(1); quick(c, p);
      }
    }
    const guess = pair(c, 'hits'); if (guess[0] === guess[1] || guess.some((v) => v < 1 || v > 99)) throw new Error(`guesses ${guess}`);
    while (c.get('jshown') < rows) c.run(1); c.run(3); same(c.get('seen'), right, 'the recount'); if (n === 0) look?.('count');
    const far = guess.map((v) => (v > right ? 255 : right - v)); guess.forEach((v, p) => { miss[p] += v > right ? 40 : right - v; }); if (Math.min(...far) < 255) won[far[0] < far[1] ? 0 : 1]++; same(pair(c, 'lots'), won, `guesses ${guess} of ${right}`);
    log.push(`${guess.join(' and ')} of ${right}`); while (c.get('state') === MORE && c.get('part') === 3) c.run(1);
  }
  return { secs: (c.frames - from) / 60, score: won[0] === won[1] ? miss.map((m) => -m) : won, log };
}
const picture = (c, name, on) => (on ? (n) => c.shot(`${name}-${n}`) : null);
async function door(level, taps, want, wait) { const r = await alone(10, level, taps[1] !== 'cpu', (c) => doors(c, taps, picture(c, 'doors', want)), wait); same(r.place, medals(...r.score), 'most points wins'); if (want) same(r.score, want, 'points'); return `Secret doors, level ${level}: ${r.secs.toFixed(0)} seconds, points ${r.score.join(' to ')}${r.picks.length ? `, the computer picked ${r.picks}` : ''}`; }
async function jar(level, how, want, wait) { const r = await alone(11, level, how[1] !== 'cpu', (c) => jars(c, how, picture(c, 'jar', want)), wait); same(r.place, medals(...r.score), 'most sweets wins'); want?.(r); return `All together, level ${level}: ${r.secs.toFixed(0)} seconds, sweets ${r.score.join(' to ')}, jars of ${r.log.join(', ')}`; }
async function lot(level, off, show, wait) { const r = await alone(12, level, off[1] !== 'cpu', (c) => outbid(c, off, picture(c, 'lot', show)), wait); same(r.place, medals(...r.score), 'most jars, then the least far out'); return `Outbid, level ${level}: ${r.secs.toFixed(0)} seconds, ${r.log.join('; ')}`; }
async function hot(level, seats) {
  const c = await console_(); c.pick(3); c.set('level', level); c.shot('title-hot');
  c.press(0); if (seats === 2) c.press(1); c.until(HOT, 1200);
  const r = potato(c, [1, seats === 2 ? 1 : 2], level === 1 ? (n) => c.shot('hot-' + n) : null);
  same(pair(c, 'place'), r.bangs[0] < r.bangs[1] ? [0, 1] : [1, 0], 'fewest bangs wins');
  const lo = [4, 3, 2][level]; if (r.fuses.some((f) => f < lo - 0.1 || f > lo + 4.5)) throw new Error(`fuses of ${r.fuses}`);
  c.run(90); if (level === 1) c.shot('hot-podium'); c.skip(HOT); steady(c);
  return `Hot potato, level ${level}, ${seats} playing: bangs ${r.bangs.join(' to ')}, ${r.throws[0]} and ${r.throws[1]} throws, fuses ${r.fuses.map((f) => f.toFixed(1))}`;
}

// A party, or the part of it from one round to another.
async function party(from, to) {
  const c = await console_(); c.set('many', 3); next_(c, from % GAMES);
    c.shot('title'); c.press(0); c.run(4); c.shot('joined'); c.press(1);
    // who wins each round: 0 the left, 1 the right. Six each, so that it ends level. The bag is set so that the games come out in order.
    const wins = [1, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 1], plays = wins.map((w) => [w, w ? [1, 0] : [0, 1]]), one = (w) => (w ? [0, 1] : [1, 0]);
    const GAME = [null, (w) => count(c, w ? [2, -1] : [0, 1]), (w) => potato(c, one(w)), (w) => { for (let d = 0; d < 5; d++) draw(c, one(w).map((o) => (o ? 9 : null)), d); },
      (w) => ducks(c, one(w)), (w) => sacks(c, one(w)), (w) => catches(c, one(w)), (w) => stack(c, one(w)), (w) => copies(c, one(w)), (w) => doors(c, w ? [0, 2] : [2, 0]), (w) => jars(c, one(w)), (w) => outbid(c, w ? [-9, -2] : [-2, -9])]; same(GAME.length, GAMES, 'a way to play each game');
    const pts = [0, 0];
    plays.slice(0, from).forEach(([, want]) => want.forEach((w, p) => { pts[p] += [3, 2, 0][w]; }));
    c.set('round', from); pts.forEach((v, p) => { c.set('points', v, p); c.set('golds', plays.slice(0, from).filter(([, want]) => want[p] === 0).length, p); });      // the title waits a moment before round one, time to set these
    for (let i = from; i < to; i++) {
      const [w, want] = plays[i], off = w ? [-40, 10] : [10, -40];
      if (i % GAMES) { GAME[i % GAMES](w); c.until(PODIUM); }
      else {
        c.until(READY); c.set('target', 5 + i);
        const { kind } = round(c, off, (n) => c.shot(`round${i + 1}-${n}`));
        same(kind, i / GAMES, 'kind of round');
        const e = [0, 1].map((p) => c.get('esec', p) * 100 + parseInt(c.get('ehun', p).toString(16)));
        e.forEach((v, p) => { if (Math.abs(v - Math.abs(off[p]) * 100 / 60) > 3.4) throw new Error(`round ${i + 1}, player ${p}: shows ${v / 100} off, played ${off[p] / 60}`); });
        c.run(300); c.shot(`round${i + 1}-reveal`);
      }
      same(pair(c, 'place'), want, `round ${i + 1}, places`);
      want.forEach((w, p) => { pts[p] += [3, 2, 0][w]; });
      same(pair(c, 'points'), pts, 'points');
      c.until(PODIUM); c.run(90); c.shot(`round${i + 1}-podium`);
      same(pair(c, 'hl')[0], [12, 6, 0][want[0]], 'left step');
      next_(c, (i + 1) % GAMES); if (i === 11) c.set('round', 15);      // the twelfth counts as the last of fifteen
      c.until(TABLE); c.run(5); c.shot(`round${i + 1}-table`); c.press(0); c.run(30); if (c.get('state') === TABLE) c.press(0);
    }
    if (to < 12) { steady(c); return `rounds ${from + 1} to ${to} of a party, points ${pts.join(' to ')}`; }
    same(pts, [30, 30], 'level after twelve rounds'); c.run(5); same([c.get('round'), c.get('game')], [16, 0], 'a deciding round');
    { c.until(READY); c.set('kind', 0); c.set('target', 5); round(c, [-30, -5]); }
    c.until(PODIUM); same(pair(c, 'place'), [1, 0], 'the decider'); pts[0] += 2; pts[1] += 3;
    c.until(FINAL); c.run(100); c.shot('final');
    same(pair(c, 'place'), pts[0] > pts[1] ? [0, 1] : [1, 0], 'champion');
    c.press(1); c.until(TITLE); steady(c);
    return `rounds 11 and 12, level, a decider and the champion, points ${pts.join(' to ')}`;
  }

// Nobody taps on the left and the computer sits on the right.
async function manyComputer(levels) {
    const c = await console_(); c.pick(2); c.press(0); const seen = [];
    for (const [i, level] of levels.entries()) {
      c.set('round', level); c.until(SOON, 1200); c.run(20); same(c.get('rows'), [10, 12, 14][level], 'how many rows fall'); const n = c.get('answer'); c.until(ASK); c.until(COUNT);
      same(c.get('guess'), 0, 'nobody tapped'); same(c.get('place', 1), 0, 'the computer beats silence');
      const off = c.get('guess', 1) - n; seen.push(off); if (Math.abs(off) > 2) throw new Error(`the computer is ${off} out`);
      if (i < levels.length - 1) { c.until(PODIUM); c.until(TABLE); }
    }
    steady(c); return `the computer counts too, out by ${seen.join(', ')}`;
}

// Fill YOUR MIX by hand: both sticks and both buttons, DONE with nothing in it, and what is kept.
async function mixing() {
  const c = await console_(), DONE = GAMES; const mix = () => c.get('mix') | c.get('mix', 1) << 8;
  for (let i = 0; i < 4; i++) c.select(); same(c.get('bag'), 4, 'four on from ASSORTED'); c.run(5); c.shot('title-mix');
  c.press(0); same([c.get('state'), c.get('cur'), mix(), ...pair(c, 'joined')], [MIX, 0, 0, 0, 0], 'the first press opens it, empty'); c.shot('mix-empty');
  c.lever(1, 'left'); same(c.get('cur'), DONE, 'left from the first is DONE'); c.press(1); same([c.get('state'), c.get('cur')], [MIX, 0], 'DONE with nothing in it goes back to the first');
  let want = 0; const flip = (p, n) => { while (c.get('cur') !== n) c.lever(p, 'right'); c.press(p); want ^= 1 << n; same(mix(), want, `after game ${n}`); same(c.get('inbag'), want.toString(2).split('1').length - 1, 'the count'); };
  flip(0, 0); c.run(30); flip(1, 2); flip(0, 5); c.run(30); c.shot('mix-some'); flip(1, 7); flip(0, 8); flip(1, 11); flip(0, 2); flip(1, 3); c.run(30); c.shot('mix-more');
  while (c.get('cur') !== 0) c.select(); for (let n = 0; n < GAMES; n++) if (!(want >> n & 1)) flip(n & 1, n); same(want, 0xFFF, 'all twelve'); c.run(30); c.shot('mix-all'); for (const n of [1, 9, 10]) flip(1, n);
  c.reset(true); c.run(5); c.reset(false); same([c.get('state'), c.get('bag'), mix()], [TITLE, 4, want], 'RESET keeps it');
  c.press(1); same([c.get('state'), c.get('cur')], [MIX, DONE], 'opened again it starts at DONE'); c.run(20); c.shot('mix-done'); c.press(1); same([c.get('state'), ...pair(c, 'joined')], [TITLE, 0, 1], 'who says DONE has joined in');
  c.press(0); c.run(200); if (!(want >> c.get('game') & 1)) throw new Error(`game ${c.get('game')} is not in it`); same(c.get('round'), 1, 'and off it goes');
  // YOUR MIX chosen with nothing in it after somebody has joined: it plays them all
  c.reset(true); c.run(5); c.reset(false); c.set('mix', 0); c.set('mix', 0, 1); c.set('bag', 3); c.press(0); c.select(); same(c.get('bag'), 4, 'YOUR MIX, too late to fill it'); c.press(1); c.run(200); same(c.get('round'), 1, 'it starts all the same');
  steady(c); return 'YOUR MIX filled with both sticks, DONE, RESET, and an empty one';
}

// Deal out whole parties from one bag, skipping the games themselves: what comes out, and when it ends.
async function bagful(bag, own) {
  const c = await console_(), IS = own ?? IN[bag], n = Array(GAMES).fill(0), first = new Set(), kinds = [0, 0, 0]; let last = 255, dealt = 0;
  const deal = () => { c.set('state', TABLE); c.set('t', 250); c.run(2); };
  for (let k = 0; k < 24; k++) {
    const many = k % 4; c.until(TITLE); c.run(2 + k * 7 % 31); while (c.get('bag') !== bag) c.select(); while (c.get('menu') !== 1) c.lever(0, 'down'); while (c.get('many') !== many) c.lever(0, 'right');
    if (own) { const m = own.reduce((a, n) => a | 1 << n, 0); c.set('mix', m & 255); c.set('mix', m >> 8, 1); c.press(0); same(c.get('state'), MIX, 'the first press opens it'); }
    c.press(0); c.press(1); while (c.get('state') === TITLE) c.run(1);
    let out = [], round = 0;
    while (c.get('state') !== FINAL) {
      const g = c.get('game'); same(c.get('round'), ++round, 'the round'); if (!IS.includes(g)) throw new Error(`game ${g} is not in bag ${bag}`);
      if (g === last && IS.length > 1) throw new Error(`game ${g} twice running`); if (out.includes(g)) throw new Error(`game ${g} again before the bag was empty: ${out}`);
      out.push(g); if (out.length === IS.length) out = []; n[g]++; dealt++; last = g; if (round === 1) { first.add(g); if (g === 0) same(c.get('kind'), 0, 'the first game is a plain one'); } else if (g === 0) kinds[c.get('kind')]++;
      if (round === MANY[many]) { c.set('points', 9); c.set('points', 0, 1); } else { c.set('points', 0); c.set('points', 0, 1); c.set('golds', 0); c.set('golds', 0, 1); }
      c.run(3 + (round * 5 + k) % 23); deal(); if (round > 15) throw new Error('it never ends');
    }
    same(round, MANY[many], 'how many games'); c.reset(true); c.run(5); c.reset(false); same([c.get('bag'), c.get('many')], [bag, many], 'RESET keeps the bag');
  }
  const mean = dealt / IS.length, seen = IS.map((g) => n[g]); if (Math.min(...seen) < mean * 0.6 || Math.max(...seen) > mean * 1.4 || first.size < IS.length / 2) throw new Error(`a poor shuffle: ${seen}, first ${[...first]}`);
  if (IS.includes(0) && Math.min(...kinds) < 1) throw new Error(`kinds of Hold it: ${kinds}`);
  steady(c); return `bag ${bag}: 24 parties, each game came out ${seen} times, ${first.size} different first games, Hold it plain, hidden, don't go over: ${kinds}`;
}

// The level, the third setting on the title, and what it changes.
async function levels(level) {
  const c = await console_(); same(c.get('level'), 1, 'starts at normal');
  c.lever(0, 'up'); same(c.get('menu'), 4, 'up goes round to party or board'); c.lever(0, 'up'); c.lever(0, 'up'); same(c.get('menu'), 2, 'then the joysticks, then the level'); c.lever(0, 'right'); same(c.get('level'), 2, 'right is harder'); c.lever(1, 'right'); same(c.get('level'), 0, 'and round to easy'); c.shot('title-easy');
  c.lever(1, 'left'); same([c.get('level'), c.get('bag'), c.get('many')], [2, 0, 2], 'left goes back, and the bag stays');
  while (c.get('level') !== level) c.lever(0, 'left');
  next_(c, 0);
  c.press(0); c.press(1); const times = [], rows = [], [lo, hi] = [[5, 15], [5, 30], [15, 30]][level];
  for (let i = 0; i < 4; i++) {
    c.until(READY); c.run(5); times.push(c.get('target')); c.set('target', 5);
    c.fire(0, true); c.fire(1, true); c.until(HOLD); c.run(20 + i); c.fire(0, false); c.fire(1, false); c.set('bag', 0); next_(c, 1); c.skip(SOON); c.set('bag', ONE(1)); c.set('state', PODIUM); c.skip(READY); c.set('round', 1);
    if (i < 3) { c.set('bag', ONE(2)); c.set('round', i); c.set('state', TABLE); c.skip(SOON); rows.push([c.get('rows'), c.get('speed')]); c.set('bag', ONE(1)); c.set('state', PODIUM); c.skip(READY); c.set('round', 1); }
  }
  if (times.some((t) => t < lo || t > hi)) throw new Error(`level ${level}: times ${times}`);
  same(rows, [[[8, 2], [10, 2], [12, 2]], [[10, 2], [12, 2], [14, 3]], [[12, 2], [14, 3], [20, 4]]][level], 'rows and speeds');
  c.reset(true); c.run(5); c.reset(false); same(c.get('level'), level, 'RESET keeps the level');
  return `level ${['easy', 'normal', 'hard'][level]}: times ${times}, rows and speeds ${rows.join(' then ')}`;
}

const parts = {
  duck_fair: () => duck(1, [0, 0], (r, place) => same(place, [0, 0], 'nobody hit anything: a tie')),
  duck_aim: () => duck(1, [1, 2], (r, place) => { if (r.hits[0] < 10) throw new Error(`a careful shot hit only ${r.hits[0]}`); if (!r.spoiled) throw new Error('nobody spoiled a duck'); same(place, r.hits[0] > r.hits[1] ? [0, 1] : [1, 0], 'most ducks wins'); }),
  duck_easy: () => duck(0, [0, 'cpu'], (r) => { if (r.hits[1] < 5 || r.hits[1] > 20) throw new Error(`the computer hit ${r.hits[1]}`); }),
  duck_hard: () => duck(2, [0, 'cpu'], (r) => { if (r.hits[1] < 12) throw new Error(`the computer hit ${r.hits[1]}`); }),
  sack_still: () => sack(1, [0, 0], (r) => same(r.hits, [0, 0], 'nobody kicked')),
  sack_play: () => sack(1, [1, 2], (r) => { if (r.hits[0] < 25 || r.hits[0] < 2 * r.hits[1]) throw new Error(`playing well ${r.hits[0]}, tapping ${r.hits[1]}`); }),
  sack_easy: () => sack(0, [1, 'cpu'], (r) => { if (r.hits[1] < 5 || r.hits[1] > 22) throw new Error(`the computer kicked ${r.hits[1]}`); }), sack_hard: () => sack(2, [1, 'cpu'], (r) => { if (r.hits[1] < 24) throw new Error(`the computer kicked ${r.hits[1]}`); }),
  catch_still: () => catching(1, [0, 0], (h) => same(h[0], h[1], 'standing still in the same place')),
  catch_easy: () => catching(0, [1, 'cpu']), catch_play: () => catching(1, [1, 'cpu']), catch_hard: () => catching(2, [1, 'cpu']),
  stack_still: () => stacking(1, [0, 0], (h) => same(h, [0, 0], 'nobody dropped')), stack_play: () => stacking(1, [1, 2], (h) => { if (h[0] < 15 || h[1] > 6) throw new Error(`careful ${h[0]}, careless ${h[1]}`); }),
  stack_easy: () => stacking(0, [1, 'cpu']), stack_normal: () => stacking(1, [1, 'cpu']), stack_hard: () => stacking(2, [2, 'cpu']),
  copy_still: () => copying(1, [0, 0]), copy_play: () => copying(1, [1, 2], (h) => same(h, [6, 3], 'tunes right')),
  copy_easy: () => copying(0, [1, 'cpu']), copy_normal: () => copying(1, [2, 'cpu']), copy_hard: () => copying(2, [1, 'cpu']),
  door_play: () => door(1, (n, p) => [[1, 2], [3, 3], [4, 0], [0, 0], [2, 3]][n][p], [4, 5]), door_easy: () => door(0, [2, 'cpu']), door_normal: () => door(1, [3, 'cpu'], null, 9), door_hard: () => door(2, [2, 'cpu']),
  jar_play: () => jar(1, [1, 3], (r) => { if (r.score[0] <= r.score[1] || r.log.some((l) => l.includes('tipped'))) throw new Error(`careful ${r.score}`); }), jar_greedy: () => jar(1, [2, 3], (r) => { same(r.score, [0, 0], 'one never lets go'); }),
  jar_still: () => jar(1, [0, 0]), jar_easy: () => jar(0, [1, 'cpu']), jar_hard: () => jar(2, [1, 'cpu']),
  lot_play: () => lot(1, [-3, -6], true), lot_over: () => lot(1, [4, 9]), lot_easy: () => lot(0, [-4, 'cpu']), lot_normal: () => lot(1, [-4, 'cpu'], null, 17), lot_hard: () => lot(2, [-2, 'cpu']),
  shoot, shoot_easy: () => shootComputer(0), shoot_hard: () => shootComputer(2),
  hot_easy: () => hot(0, 2), hot_normal: () => hot(1, 2), hot_hard: () => hot(2, 1),
  easy: () => levels(0), normal: () => levels(1), hard: () => levels(2),
  async howmany() {
    const c = await console_();
    c.lever(0, 'left'); same(c.get('bag'), ONE(12), 'lever left'); c.lever(1, 'right'); same(c.get('bag'), 0, 'lever right'); c.lever(1, 'down'); c.lever(1, 'left'); same([c.get('many'), c.get('bag')], [1, 0], 'down, then left: fewer games'); for (let i = 0; i < 6; i++) c.select(); same([c.get('bag'), c.get('many')], [ONE(2), 1], 'SELECT is always the bag');
    c.set('level', 2); c.run(4); c.shot('title-how-many'); c.press(0); c.press(1);      // hard: the most shapes, the fastest
    const plays = [[[0, -1], [0, 1]], [[2, -1], [1, 0]], [[-2, 2], [0, 0]], [[1, 0], [1, 0]]];
    for (const [i, [off, want]] of plays.entries()) {
      count(c, off, (n) => c.shot(`many${i + 1}-${n}`));
      same(pair(c, 'place'), want, `off by ${off}, places`);
      c.until(PODIUM); c.run(90); if (!i) c.shot('many-podium'); c.skip(SOON);
    }
    steady(c); return 'four rounds of How many?, the counts, the taps and the places';
  },
  many_computer_a: () => manyComputer([0, 1, 2]),
  many_computer_b: () => manyComputer([2, 1]),
  mix_fill: mixing, bag_mix: () => bagful(4, [2, 5, 6, 8, 11]), bag_all12: () => bagful(4, IN[0]), bag_two: () => bagful(4, [3, 9]), bag_single: () => bagful(4, [8]),
  bag_all: () => bagful(0), bag_one: () => bagful(1), bag_heads: () => bagful(2), bag_hands: () => bagful(3),
  party_start: () => party(0, 3),
  party_middle: () => party(3, 5), party_more: () => party(5, 7), party_late: () => party(7, 8),
  party_last: () => party(8, 10), party_end: () => party(10, 12),
  async rules(part_cases) {
    const c = await console_(); c.pick(1); c.press(0); c.press(1);
    const cases = part_cases ?? [[0, [-5, 5], [0, 0]], [0, [0, 3], [0, 1]], [2, [4, 9], [2, 2]], [2, [-200, -10], [1, 0]], [2, [30, -200], [2, 0]], [2, [-1, 1], [0, 2]]];
    for (const [kind, off, want] of cases) {
      c.until(READY); c.set('kind', kind); c.set('target', 5);
      round(c, off); same(pair(c, 'place'), want, `kind ${kind}, off by ${off}`);
      c.set('round', 1); if (want[0] === 2 && want[1] === 2) { c.until(PODIUM); c.run(80); c.shot('nobody'); }
      c.skip(READY);
    }
    steady(c); return `${cases.length} close calls, over and under`;
  },
  async computer() {
    const c = await console_(); c.pick(1); c.set('level', 2); c.press(1); c.until(READY, 1000); same(pair(c, 'cpu'), [1, 0], 'the computer takes the empty seat');
    const seen = [];
    for (let i = 0; i < 6; i++) {
      if (i) c.skip(READY); c.set('target', 5 + i); c.set('round', 1 + (i % 3)); c.run(50); c.fire(1, true); c.until(HOLD); c.run((5 + i) * 60); c.fire(1, false); c.until(REVEAL);
      seen.push(c.get('esec') + c.get('ehun') / 256); if (c.get('esec') > 1) throw new Error('the computer is hopeless: ' + seen);
    }
    c.reset(true); c.run(5); c.reset(false); same([c.get('state'), ...pair(c, 'points')], [TITLE, 0, 0], 'RESET');
    steady(c); return 'the computer takes a seat and plays, and RESET goes back to the title';
  },
  async forever() {
    const c = await console_(); c.pick(1); c.press(0); c.press(1); c.until(READY); c.run(5); c.set('target', 30); c.fire(0, true); c.fire(1, true);
    c.until(HOLD); c.run(200); c.set('clock', 14, 1);          // skip ahead to a minute
    c.until(REVEAL, 700); c.run(400); c.shot('forever'); steady(c); return 'holding for ever ends by itself';
  },
};
// Each part runs in a process of its own.
const one = process.argv.indexOf('--part');
const setTo = (c, p, num, want, live) => { let l = 100; const log = []; for (let n = 0; n < 60; n++) { c.turn(p, l); let v = -1, q = 0; while (q < 4) { const w = num(); q = w === v ? q + 1 : 0; v = w; c.run(1); if (!live()) throw new Error(`out of time: ${num()} for ${want}, knob ${log}`); } const d = v - want; log.push(`${l.toFixed(1)}:${v}`); if (!d) return l; l = Math.max(20, Math.min(230, l + (Math.abs(d) > 2 ? d * 0.8 : Math.sign(d) * 1.5))); } throw new Error(`${num()} for ${want}`); };      // turn a knob, look at the number, turn it a little more
// ---- three and four players
const NEXT = 21, FOUR = 22, S4 = [0, 1, 2, 3], all4 = (c, n) => S4.map((i) => c.get(n, i));
// how: 'quad' four sticks, 'share' two to a stick, 'left' a Quadtari on the left only and the allsort sharing, 'three' without the allsort
async function party4(how, game) {
  const c = await console_(how === 'share' ? false : how === 'left' || PADS[how] ? how : true), own = [true, true, how !== 'share' && how !== 'padright', ['quad', 'pads', 'padquad', 'padright'].includes(how)], three = how === 'three' || how === 'padstick';
  c.pick(game); c.how = how;
  // each player's own button: the friend on a shared stick has the lever, any way
  c.btn = (p, on) => (own[p] || !(p > 1) ? c.fire(p, on) : c.push(p - 2, S4.map((k) => ['up', 'down', 'left', 'right'][k])[(game + p) % 4], on));
  c.own = own; c.press(0); c.press(1);
  if (own[2]) c.press(2); else c.lever(0, 'up');
  if (!three) { if (own[3]) c.press(3); else c.lever(1, 'up'); }
  same(all4(c, 'joined'), [1, 1, 1, three ? 0 : 1], 'who is in');
  c.until(game === 2 ? SOON : game > 4 && game < 10 ? READYM : FOUR, 900); same([c.get('four'), all4(c, 'cpus')], [1, [0, 0, 0, three ? 1 : 0]], 'four play');
  return c;
}
// work out the places from what each did (less is better, null is out), and check places, medals and points against the cartridge's
function places4(c, did, before = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]) {
  c.until(PODIUM, 9000); c.run(6); const want = did.map((v) => (v === null ? 3 : did.filter((w) => w !== null && w < v).length));
  same(all4(c, 'rank'), want, `the places of ${did}`);
  const N = ['golds', 'silvers', 'bronzes']; N.forEach((n, k) => same(all4(c, n), want.map((r, p) => before[k][p] + (r === k ? 1 : 0)), n)); same(all4(c, 'points'), want.map((r, p) => before[3][p] + [3, 2, 1, 0][r]), 'points'); return want;
}
const err4 = (c) => S4.map((p) => { const h = c.get('errh', p); return h === 255 ? null : h * 256 + c.get('errl', p); });
async function hold4(how, kind) {
  const c = await party4(how, 1); c.set('kind', kind); c.set('target', 5); c.run(5); S4.forEach((p) => c.btn(p, false)); c.run(3);
  if (how === 'three') { c.btn(0, true); c.run(20); c.btn(0, false); c.run(10); same(c.get('part4'), 0, 'letting go before everyone holds'); }
  S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, true); }); while (c.get('part4') !== 1) c.run(1); const from = c.frames, off = [-40, 25, -90, 60], order = [2, 0, 1, 3];
  for (const p of order) { while (c.frames - from < 300 + off[p]) c.run(1); c.btn(p, false); if (p === 2) { c.run(20); same(c.get('aim', 2), kind === 1 ? 46 : 0, 'does the first to let go drop?'); } }
  while (c.get('part4') !== 2) c.run(1); c.run(2); const did = err4(c); if (kind !== 2) same(did.map((v, p) => (c.get('cpus', p) ? 0 : Math.abs(v - Math.abs(off[p])) <= 2 ? 0 : v)), [0, 0, 0, 0], 'how far off'); else same(did.map((v) => v === null), off.map((v, p) => (c.get('cpus', p) ? did[p] === null : v > 0)), 'who is out');
  while (c.get('beat') !== 1 || c.get('t') < 60) c.run(1); c.run(5); const up = all4(c, 'feet'); off.forEach((v, p) => { if (!c.get('cpus', p) && Math.abs(up[p] - (300 + v) / 10) > 1.5) throw new Error(`a column ${up[p]} high for ${300 + v} frames`); });
  c.shot(kind === 2 ? 'four-out' : kind === 1 ? 'four-hidden' : 'four-hold'); const w = places4(c, did); c.run(100); c.shot('four-podium'); c.until(TABLE); same(c.get('heat'), 15, 'no second pair'); steady(c); return `Hold it, four at once, ${how}, kind ${kind}: ${did} sixtieths off, places ${w}`;
}
async function many4(how) {
  const c = await party4(how, 2); c.until(FOUR, 2000); const n = c.get('answer'), g = [n + 2, n, n - 1, n + 2]; c.run(12); let shown = 0;
  for (let i = 0; i < n + 2; i++) { S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, i < g[p]); }); c.run(3); S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, false); }); c.run(3); if (!shown++) { c.shot('four-ask'); same(c.get('look') & 128, 0, 'no numbers yet'); } }
  c.until(COUNT, 900); const num = all4(c, 'num'); same(num.filter((_, p) => !c.get('cpus', p)), g.filter((_, p) => !c.get('cpus', p)), 'the taps'); while (c.get('count') < n) c.run(1); c.run(30); c.shot('four-count');
  const w = places4(c, num.map((v) => Math.abs(v - n))); steady(c); return `How many?, four at once, ${how}: ${num} for ${n}, places ${w}`;
}
async function shoot4(how) {
  const c = await party4(how, 4), num = [0, 0, 0, 0], plays = [[9, 14, 20, 30], ['early', 12, 12, 25], [40, 'early', 11, null], ['early', 'early', 'early', 'early'], [15, 10, null, 10]]; let shown = 0;
  for (const [d, press] of plays.entries()) {
    while (c.get('part4') !== 4) c.run(1); c.run(14); const at0 = c.frames;
    press.forEach((v, p) => { if (v === 'early' && !c.get('cpus', p)) c.btn(p, true); }); c.run(3); S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, false); }); same(all4(c, 'flag'), press.map((v, p) => (v === 'early' && !c.get('cpus', p) ? 2 : 0)), 'pressed early');
    while (c.get('part4') === 4) c.run(1); if (c.get('part4') === 5) { const at = c.frames, secs = (at - at0) / 60; if (secs > 6.5) throw new Error(`the bell after ${secs}`);
      while (c.get('part4') === 5) { press.forEach((v, p) => { if (typeof v === 'number' && !c.get('cpus', p)) c.btn(p, c.frames - at >= v && c.frames - at < v + 3); }); c.run(1); } }
    c.run(8); if (!shown++) c.shot('four-shot'); const t = S4.map((p) => (c.get('flag', p) === 1 ? c.get('timel', p) : null)); t.forEach((v, p) => { if (v !== null) num[p] += 3 - t.filter((w) => w !== null && w < v).length; }); same(all4(c, 'num'), num, `points after draw ${d + 1}`); S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, false); });
    while (c.get('state') === FOUR && c.get('part4') === 6) c.run(1);
  }
  const w = places4(c, num.map((v) => 99 - v)); steady(c); return `Shoot-out, four at once, ${how}: points ${num}, places ${w}`;
}
async function hot4(how) {
  const c = await party4(how, 3), WAY = { left: 3, right: 1, up: 2, down: 2 }; let throws = 0, n = 0; const bangs = [0, 0, 0, 0], caught = new Set();
  while (c.get('state') === FOUR) {
    const part = c.get('part4'), h = c.get('holder4');
    if (part === 8 && !c.get('fly4') && !c.get('wait4') && !c.get('cpus', h) && (h !== 1 || bangs[1] > 1) && c.pad(h)) {      // a knob aims: right the next one, the middle the one opposite, left the one before
      const w = n++ % 3, to = (h + 1 + w) & 3; c.turn(h, [40, 145, 330][w]); c.run(12); if (c.get('part4') !== 8) continue; same([0, 1, 2, 3].filter((q) => q !== h && c.get('feet', q)), [to], 'the one it is meant for stands up'); if (!n || n === 2) c.shot('pad-potato'); c.fire(h, true); c.run(2); if (c.get('part4') === 8) { same(c.get('holder4'), to, `knob ${w} from ${h}`); throws++; } c.fire(h, false); while (c.get('part4') === 8 && c.get('fly4')) c.run(1);
    } else if (part === 8 && !c.get('fly4') && !c.get('wait4') && !c.get('cpus', h) && (h !== 1 || bangs[1] > 1)) {      // the toffee keeps it until it has been caught twice
      const alone = c.own[h] && !(h < 2 && !c.own[h + 2]), ways = ['fire', ...(alone ? ['left', 'right', 'up', 'down'] : [])], w = ways[n++ % ways.length]; c.run(1); if (c.get('part4') !== 8) continue;
      if (h < 2 && !alone) { c.push(h, 'up', true); c.run(2); same(c.get('holder4'), h, 'the lever is the friend\'s'); c.push(h, 'up', false); c.run(1); if (c.get('part4') !== 8) continue; }
      if (w === 'fire') c.btn(h, true); else c.push(h, w, true); c.run(2); if (c.get('part4') === 8) { same(c.get('holder4'), (h + (WAY[w] ?? 1)) & 3, `${w} from ${h}`); throws++; } if (throws === 2) { c.run(6); c.shot('four-fly'); } if (w === 'fire') c.btn(h, false); else c.push(h, w, false);
      while (c.get('part4') === 8 && c.get('fly4')) c.run(1); if (c.get('part4') === 8) { const x = c.get('bx4'); c.run(1); if (c.get('part4') === 8) same([x, c.get('bx4')], Array(2).fill([27, 59, 91, 123][c.get('holder4')]), 'it lands on the head it was thrown to'); }
    }
    if (part === 9 && c.get('t') === 3 && !caught.has(c.frames)) { bangs[h]++; caught.add(c.frames); while (c.get('part4') === 9 && c.get('state') === FOUR) c.run(1); }
    c.run(1);
  }
  same(bangs.reduce((a, b) => a + b), 5, 'five bangs'); const w = places4(c, bangs); if (throws < 3) throw new Error(`only ${throws} throws`); steady(c); return `Hot potato, four at once, ${how}: ${throws} throws, bangs ${bangs}, places ${w}`;
}
// a game for two strips: one pair, then the other. Checks who has the controls in each, and who gets what
async function pairs4(how, game) {
  const c = await party4(how, game), did = [], WAYS = ['up', 'down', 'left', 'right'], seen = [];
  for (const h of [0, 1]) {
    if (h) {
      c.until(NEXT, 6000); c.run(30); same([c.get('pairn'), c.get('down'), c.get('down', 1), all4(c, 'golds')], [1, 1, how === 'three' || how === 'padstick' ? 0 : 1, [0, 0, 0, 0]], 'waiting for the other pair, with nothing given away'); c.shot('four-next'); c.run(200); same(c.get('state'), NEXT, 'it waits');
      for (const p of [2, 3]) if (!c.get('cpus', p)) c.press(c.own[p] ? p : p - 2);
    }
    c.until(READYM, 300); c.run(10); same([c.get('pairn'), c.get('Own'), c.get('Own', 1)], [h, [0x44, 0xC6][h], [0x86, 0x1A][h]], 'their colours');
    c.until(MORE); c.run(3); const main = [0, 1].map((x) => { const p = h * 2 + x; return c.own[p] ? p : p - 2; });
    for (const x of [0, 1]) { if (c.get('cpu', x)) continue; c.fire(main[x], true); c.run(1); same([c.get('now'), c.get('now', 1)], [1 - x, x], 'whose button'); c.fire(main[x], false); c.run(2); if (!c.pad(main[x])) WAYS.forEach((w, i) => { c.push(main[x], w, true); c.run(1); same(255 ^ c.get('sticks'), 1 << (i + (x ? 0 : 4)), 'whose lever'); c.push(main[x], w, false); c.run(1); }); }
    // and somebody else's stick does nothing
    if (how === 'pads') { c.fire(main[0] ^ 2, true); c.fire(main[1] ^ 2, true); c.run(2); same([c.get('now'), c.get('now', 1)], [0, 0], 'the other pair\'s paddles do nothing'); c.fire(main[0] ^ 2, false); c.fire(main[1] ^ 2, false); }
    if (how === 'quad') { c.fire(main[0] ^ 2, true); c.push(main[1] ^ 2, 'left', true); c.run(2); same([c.get('now'), c.get('now', 1), c.get('sticks')], [0, 0, 255], 'the other pair\'s sticks do nothing'); c.fire(main[0] ^ 2, false); c.push(main[1] ^ 2, 'left', false); }
    let k = 0; if (h) c.shot(`four-game${game}`); while (c.get('state') === MORE) { for (const x of [0, 1]) if (!c.get('cpu', x)) { const m = (k + x * 7) % (h ? 40 : 60); c.fire(main[x], m < 3); c.push(main[x], WAYS[(k >> 5) + x & 3], k % 32 < 16); } k++; if (h && k === 400) c.shot(`four-game${game}`); c.run(1); }
    main.forEach((m) => { c.fire(m, false); WAYS.forEach((w) => c.push(m, w, false)); }); c.run(1); for (const x of [0, 1]) did.push(c.get('errh', h * 2 + x) * 256 + c.get('errl', h * 2 + x));
  }
  const w = places4(c, did); c.until(TABLE); c.run(10); c.shot('four-table'); steady(c); return `game ${game}, four in pairs, ${how}: ${did}, places ${w}`;
}
// Secret doors, five of them. taps[go][player], 0 for nobody; six taps come round to the first door
async function doors4(how) {
  const c = await party4(how, 10), COL = [0x44, 0x86, 0xC6, 0x1A], num = [0, 0, 0, 0], from = c.frames; let shown = 0;
  for (const [g, taps] of [[5, 4, 3, 1], [5, 5, 4, 2], [6, 2, 2, 2], [0, 3, 5, 3], [1, 0, 4, 4]].entries()) {
    while (c.get('part4') !== 12) c.run(1); same(S4.map((d) => c.get('doorc', d)), [0x24, 0x24, 0x24, 0x24], 'shut'); const at = c.frames;
    for (let k = 0; k < 6; k++) { S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, k < taps[p]); }); c.run(3); S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, false); }); c.run(3); }
    S4.forEach((p) => { if (!c.get('cpus', p)) same([c.get('flag', p), c.get('dim', p)], [taps[p] && (taps[p] - 1) % 5 + 1, taps[p] ? 0 : 1], 'the taps'); }); if (!shown++) c.shot('doors4-pick');
    while (c.get('part4') === 12) c.run(1); const secs = (c.frames - at) / 60; if (secs < 1.5 || secs > 4) throw new Error(`${secs} seconds to pick`);
    const at0 = all4(c, 'flag'), alone = at0.map((d) => d > 0 && at0.filter((e) => e === d).length === 1); at0.forEach((d, p) => { if (alone[p]) num[p] += d; if (c.get('cpus', p) && (d < 1 || d > 5)) throw new Error(`the computer picked ${d}`); });
    same(all4(c, 'num'), num, `points after go ${g + 1}`); same([1, 2, 3, 4, 5].map((d) => c.get('doorc', d - 1)), [1, 2, 3, 4, 5].map((d) => { const n = S4.filter((p) => at0[p] === d); return n.length === 0 ? 0 : n.length > 1 ? 6 : COL[n[0]]; }), 'the doors'); same(all4(c, 'dim'), alone.map((a) => (a ? 0 : 1)), 'who lights up');
    c.run(30); if (g < 2) c.shot(`doors4-open${g}`); if (g < 4) while (c.get('part4') !== 11) c.run(1);
  }
  const w = places4(c, num.map((v) => 99 - v)); steady(c); return `Secret doors, four at once, ${how}: points ${num}, places ${w}, ${Math.round((c.frames - from) / 60)} s`;
}
// All together. Each plan is how many frames each holds, 0 for not at all; the jar is made to tip at the tilt given
async function jars4(how) {
  const c = await party4(how, 11), from = c.frames; let num = [0, 0, 0, 0], shown = 0; const log = [];
  for (const [g, [hold, limit]] of [[[60, 90, 30, 120], 130], [[90, 20, 90, 90], 30], [[0, 0, 0, 0], 100], [[150, 0, 0, 0], 120], [[40, 40, 80, 100], 110]].entries()) {
    while (c.get('part4') !== 15) c.run(1); c.set('jlimit', limit); if (how === 'three' || how === 'padstick') { c.set('planl', 25, 3); c.set('planh', 9, 3); } const at = c.frames, got = [0, 0, 0, 0], down = [0, 0, 0, 0]; let full = 0;
    while (c.get('part4') === 15) { const k = c.frames - at; S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, k >= 5 && k < 5 + hold[p]); }); c.run(1); const n = S4.filter((p) => c.get('flag', p) === 1).length; full = Math.max(full, n); S4.forEach((p) => { if (c.get('flag', p) === 1) down[p]++; }); if (k === 45 && !shown++) c.shot('jars4-pour'); if (k > 900) throw new Error('the jar never ends'); }
    const over = c.get('jtipped'); S4.forEach((p) => { got[p] = c.get('got', p); if (!c.get('cpus', p) && Math.abs(got[p] - down[p] / 16) > 1.01) throw new Error(`${got[p]} sweets for ${down[p]} frames`); });
    same(over, g === 1 ? 1 : 0, 'did it tip?'); if (!over) num = num.map((v, p) => v + got[p]); same(all4(c, 'num'), num, `sweets after jar ${g + 1}`); if (g === 2 && how !== 'three' && how !== 'padstick') { const s = (c.frames - at) / 60; if (s < 3.5 || s > 5) throw new Error(`${s} seconds for nobody`); }
    log.push(`${over ? 'tipped' : got} in ${((c.frames - at) / 60).toFixed(1)}s`); S4.forEach((p) => { if (!c.get('cpus', p)) c.btn(p, false); }); c.run(30); if (g < 2) c.shot(`jars4-end${g}`); if (g < 4) while (c.get('part4') !== 14) c.run(1);
  }
  const w = places4(c, num.map((v) => 99 - v)); steady(c); return `All together, four at once, ${how}: ${log.join(' | ')}, places ${w}, ${Math.round((c.frames - from) / 60)} s`;
}
// how long a jar lasts when everybody holds on, and what the computers make of it
async function tips4(level) {
  const c = await console_(true); c.set('level', level); c.pick(11); c.press(3); c.until(FOUR, 900); const secs = []; let tipped = 0;
  for (let g = 0; g < 5; g++) { while (c.get('part4') !== 15) c.run(1); const at = c.frames; for (const p of [0, 1, 2]) c.set('planl', 255, p); while (c.get('part4') === 15) { c.fire(3, c.frames - at > 5); c.run(1); } secs.push(((c.frames - at) / 60).toFixed(1)); tipped += c.get('jtipped'); c.fire(3, false); while (c.get('part4') === 16) c.run(1); }
  same(tipped, 5, 'if nobody lets go it always tips'); if (secs.some((s) => s < 1 || s > 6)) throw new Error(`jars of ${secs}`); steady(c); return `All together, level ${level}: jars that tip after ${secs} s with all four holding`;
}
// Outbid. off[jar][player] is how far each guess is from right
async function lots4(how, level = 1, off = [[-3, 2, -1, -6], [1, 4, 2, 3]]) {
  const c = await party4(how, 12), from = c.frames; c.set('level', level); const won = [0, 0, 0, 0], miss = [0, 0, 0, 0], orders = []; let shown = 0;
  for (let jar = 0; jar < 2; jar++) {
    while (c.get('part4') !== 18) c.run(1); const n = c.get('lcount'), order = [], g = [100, 100, 100, 100]; if (!jar) { c.run(20); c.shot('lots4-look'); }
    for (let k = 0; k < 4; k++) {
      while (c.get('part4') !== 19 || c.get('lturn') !== jar * 4 + k) c.run(1); c.run(2); const p = c.get('lwho'), at = c.frames; order.push(p);
      if (c.get('cpus', p)) { while (c.get('part4') === 19 && c.get('lturn') === jar * 4 + k) c.run(1); g[p] = c.get('num', p); continue; }
      const stick = c.own[p] ? p : p - 2, other = stick ^ 1; c.push(other, 'up', true); c.fire(other, true); c.run(30); same([c.get('lwho'), c.get('lturn')], [p, jar * 4 + k], 'only the one whose turn it is'); c.push(other, 'up', false); c.fire(other, false);
      let want = n + off[jar][p]; while (g.includes(want)) want--; const way = want > c.get('num', p) ? 'up' : 'down'; let guard = 0;
      if (c.pad(p)) setTo(c, p, () => c.get('num', p), want, () => c.get('lturn') === jar * 4 + k);
      while (c.get('num', p) !== want) { const d = Math.abs(c.get('num', p) - want); if (d > 6) c.push(stick, way, true); else { c.push(stick, way, false); c.run(2); const w = want > c.get('num', p) ? 'up' : 'down'; if (c.get('num', p) !== want) { c.push(stick, w, true); c.run(2); c.push(stick, w, false); } } c.run(2); if (c.get('lturn') !== jar * 4 + k || guard++ > 200) throw new Error(`out of time: ${c.get('num', p)} for ${want}`); }
      if (!c.pad(p)) c.push(stick, way, false); if (!shown++ || k === 3) c.shot(`lots4-turn${jar}${k}`); g[p] = want; c.fire(stick, true); c.run(3); c.fire(stick, false); if (c.frames - at > 60 * 5.2) throw new Error('a turn took too long');
    }
    orders.push(order); while (c.get('part4') !== 21) c.run(1); same([c.get('target'), all4(c, 'num')], [n, g], 'the recount and the guesses'); if (new Set(g).size < 4) throw new Error(`the same guess twice: ${g}`);
    const d = g.map((v) => (v > n ? 99 : n - v)), best = Math.min(...d); d.forEach((v, p) => { miss[p] += v === 99 ? 40 : v; if (v === best && v < 99) won[p]++; }); same([all4(c, 'flag'), all4(c, 'miss4')], [won, miss], 'jars won, and how far out'); c.run(30); c.shot(`lots4-end${jar}`);
  }
  same(orders[1], [...orders[0]].reverse(), 'the second jar the other way round'); const w = places4(c, won.map((v, p) => (99 - v) * 256 + miss[p])); steady(c); return `Outbid, four in turn, ${how}, level ${level}: order ${orders[0]}, jars ${won}, out by ${miss}, places ${w}, ${Math.round((c.frames - from) / 60)} s`;
}
// four computers in all but name: what they guess, over many jars
async function bids4(level) {
  const c = await console_(true); c.set('level', level); c.pick(12); c.press(3); c.until(FOUR, 900); c.set('cpus', 1, 3); let over = 0, all = 0; const by = [0, 0, 0, 0]; let out = 0;
  for (let game = 0; game < 6; game++) { for (let jar = 0; jar < 2; jar++) { while (c.get('part4') !== 21) c.run(1); const n = c.get('lcount'), g = all4(c, 'num'), s = c.get('lstart'); if (new Set(g).size < 4 || g.some((v) => v < 1 || v > 99)) throw new Error(`guesses ${g}`); const d = g.map((v) => (v > n ? 99 : n - v)), best = Math.min(...d); all += 4; over += d.filter((v) => v === 99).length; if (best < 99) by[jar ? (s - d.indexOf(best) + 7) & 3 : (d.indexOf(best) - s + 4) & 3]++; else out++; while (c.get('part4') === 21 && c.get('state') === FOUR) c.run(1); }
    c.until(TABLE, 2000); c.until(FOUR, 2000); }
  steady(c); return `Outbid, level ${level}: ${over} of ${all} computer guesses over, jars won by first to last ${by}, nobody ${out}`;
}
Object.assign(parts, {
  four_hold: () => hold4('quad', 0), four_hidden: () => hold4('share', 1), four_over: () => hold4('quad', 2), three_hold: () => hold4('three', 0), four_many: () => many4('share'), three_many: () => many4('three'), four_shoot: () => shoot4('quad'), four_shoot2: () => shoot4('share'), three_shoot: () => shoot4('three'),
  four_hot: () => hot4('quad'), four_hot2: () => hot4('share'), three_hot: () => hot4('three'),
  ...Object.fromEntries([5, 6, 7, 8, 9].map((g) => [`four_game${g}`, () => pairs4(['quad', 'share', 'three'][g % 3], g)])),
  ...Object.fromEntries(['quad', 'share', 'three'].flatMap((h) => [[`doors_${h}`, () => doors4(h)], [`jars_${h}`, () => jars4(h)], [`lots_${h}`, () => lots4(h)]])),
  lots_left: () => lots4('left', 2, [[1, 5, 2, 3], [-1, -2, 0, -4]]), lots_easy: () => lots4('quad', 0, [[9, -9, 3, 0], [2, -7, -3, 1]]),
  ...Object.fromEntries([0, 1, 2].flatMap((l) => [[`tips4_${l}`, () => tips4(l)], [`bids4_${l}`, () => bids4(l)]])),
  left_hold: () => hold4('left', 0), left_hot: () => hot4('left'), left_game9: () => pairs4('left', 9),
  // one person on the fourth stick and three computers, four games at a time: whatever comes out, the frames and the medals are right
  ...Object.fromEntries([0, 4, 8].map((from) => [`four_party${from / 4 + 1}`, async () => {
    const c = await console_(true); c.set('level', from / 4); c.set('many', 3); next_(c, from); c.press(3); const sum = [0, 0, 0, 0], names = [];
    for (let g = from; g < from + 4; g++) {
      let k = 0; while (c.get('state') !== PODIUM) { const f = k++ % 50; c.fire(3, f < (g === 0 ? 40 : 4)); c.push(3, ['left', 'right'][k >> 6 & 1], f < 25); c.run(1); if (k > 12000) throw new Error(`game ${g} never ends`); }
      c.fire(3, false); c.push(3, 'left', false); c.push(3, 'right', false); same(c.get('game'), g, 'the game'); c.run(6); const did = err4(c), want = did.map((v) => (v === null ? 3 : did.filter((w) => w !== null && w < v).length)); same(all4(c, 'rank'), want, 'places'); want.forEach((w, p) => { sum[p] += [3, 2, 1, 0][w]; }); same(all4(c, 'points'), sum, 'points'); names.push(want.join('')); if (g < from + 3) next_(c, g + 1); c.until(TABLE);
    }
    steady(c); return `four, with three computers, games ${from + 1} to ${from + 4}: places ${names}`;
  }])),
  four_join: async () => {
    let c = await console_(false); c.pick(5); for (let i = 0; i < 9; i++) { c.fire(0, true); c.run(3); c.fire(0, false); c.run(3); } same([all4(c, 'joined'), c.get('quad')], [[1, 0, 0, 0], 0], 'mashing the button brings nobody else in');
    c.lever(1, 'up'); same(all4(c, 'joined'), [1, 0, 0, 0], 'no friend before you are in'); c.lever(0, 'up'); same(all4(c, 'joined'), [1, 0, 1, 0], 'a friend'); c.run(20); c.shot('four-friend'); c.lever(0, 'down'); same(all4(c, 'joined'), [1, 0, 0, 0], 'and without'); c.lever(0, 'right'); same(c.get('bag'), ONE(6), 'left and right still change the game');
    c.press(1); const from = c.frames; c.until(READYM, 400); same([c.get('four'), all4(c, 'cpus')], [0, [0, 0, 0, 0]], 'two players'); const wait = (c.frames - from) / 60; if (wait < 1.2 || wait > 3) throw new Error(`two players waited ${wait}`); steady(c);
    c = await console_(false); c.pick(5); c.press(1); c.lever(1, 'up'); c.until(READYM, 900); same([c.get('four'), all4(c, 'cpus')], [1, [1, 0, 1, 0]], 'two on one stick: the computer has the other two'); c.reset(true); c.run(5); c.reset(false); same([c.get('state'), c.get('four'), all4(c, 'joined'), all4(c, 'cpus')], [TITLE, 0, S4.map(() => 0), S4.map(() => 0)], 'RESET'); steady(c);
    c = await console_(true); c.pick(5); c.press(3); same(all4(c, 'joined'), [0, 0, 0, 1], 'the fourth stick first'); c.until(READYM, 900); same([c.get('four'), all4(c, 'cpus'), c.get('ownm') & 15], [1, [1, 1, 1, 0], 15], 'one person and three computers'); steady(c);
    c = await console_(true); for (let i = 0; i < 4; i++) c.select(); c.press(2); same(c.get('state'), MIX, 'any stick opens YOUR MIX'); c.press(3); c.lever(0, 'left'); c.press(2); c.run(3); same([c.get('state'), all4(c, 'joined')], [TITLE, [0, 0, 1, 0]], 'and says DONE'); steady(c);
    return 'joining: two, three and four, on two sticks and on a Quadtari, mashing, DONE and RESET';
  },
  four_final: async () => {
    const c = await party4('quad', 4), set = (n, v) => v.forEach((x, p) => c.set(n, x, p)), to = () => { c.set('state', TABLE); c.set('t', 250); };
    c.set('round', 10); set('points', [9, 12, 12, 3]); set('golds', [1, 3, 3, 0]); to(); c.run(3); same([c.get('state'), c.get('round')], [FOUR, 11], 'two level at the top: another game');
    set('golds', [1, 3, 4, 0]); to(); c.until(FINAL, 5); c.run(3); same(all4(c, 'rank'), [2, 1, 0, 3], 'points, then golds'); c.run(120); c.shot('four-final'); c.run(40); c.press(3); c.run(3); same([c.get('state'), all4(c, 'points')], [TITLE, S4.map(() => 0)], 'any stick goes back to the title'); steady(c); return 'four: a decider, then the champion';
  },
});
// ---- one joystick, passed round. n people, and the computer in the other seats. Only the left stick is ever touched, but for a push at the other to see that it does nothing
const CALL = 22, OWNS = [0x44, 0x86, 0xC6, 0x1A];
async function oneParty(game, n, level = 1) {
  const c = await console_(false); c.set('level', level); if (game) c.pick(game);
  for (let k = 0; k < 3; k++) c.lever(0, 'down'); same([c.get('menu'), c.get('stick')], [3, 0], 'the joystick setting is the fourth'); c.lever(0, 'right'); same(c.get('stick'), 1, 'one joystick'); if (!game || game === 1) c.shot('one-title');
  c.press(1); same(all4(c, 'joined'), [0, 0, 0, 0], 'the other stick does not join'); c.press(0); c.lever(0, 'up'); c.lever(0, 'up'); same(all4(c, 'joined'), [1, 1, 1, 0], 'up, two friends'); c.lever(0, 'down'); same(all4(c, 'joined'), [1, 1, 0, 0], 'down, one fewer');
  for (let k = 2; k < n; k++) c.lever(0, 'up'); if (n === 1) c.lever(0, 'down');
  c.until([2, 5, 6, 7, 8, 9].includes(game) ? (game === 2 ? SOON : n > 1 ? NEXT : READYM) : game ? FOUR : c.get('state'), 900); if (game) same([c.get('pass'), c.get('four'), all4(c, 'cpus')], n > 1 ? [1, 1, S4.map((p) => (p < n ? 0 : 1))] : [0, 0, [0, 1, 0, 0]], 'who plays');
  return c;
}
// player p's turn comes: it waits, the other stick does nothing, and the button starts it
const theirs = (c, p, wait = 90) => { let k = 0; while (c.get('state') !== FOUR || c.get('part4') !== CALL) { c.run(1); if (++k > 2000) throw new Error(`no turn for ${p}: state ${c.get('state')}, part ${c.get('part4')}`); }
  same(c.get('turnp'), p, 'whose turn'); c.run(wait); c.press(1); same([c.get('part4'), c.get('turnp')], [CALL, p], 'it waits for them'); c.fire(0, true); c.run(2); if (c.get('part4') === CALL) throw new Error('the button did not start it'); };
const tapped = (c, n) => { c.fire(0, false); c.run(3); for (let k = 0; k < n; k++) { c.fire(0, true); c.run(3); c.fire(0, false); c.run(3); } };
async function one1(game, n) {
  const c = await oneParty(game, n), people = S4.slice(0, n), from = c.frames; let did, note = '';
  if (game === 1) {
    c.set('kind', n === 3 ? 2 : 0); c.set('target', 5); const off = [-40, 25, -90, 60];
    for (const p of people) { theirs(c, p); if (!p) c.shot('one-hold'); const at = c.frames; while (c.frames - at < 300 + off[p] - 2) c.run(1); c.fire(0, false); c.run(4); }
    while (c.get('part4') !== 2) c.run(1); c.run(2); did = err4(c); people.forEach((p) => { if (n === 3 && off[p] > 0) same(did[p], null, 'over is out'); else if (Math.abs(did[p] - Math.abs(off[p])) > 4) throw new Error(`${p} was ${did[p]} off, not ${off[p]}`); }); c.run(120); c.shot('one-hold-end');
  } else if (game === 2) {
    c.until(FOUR, 2000); const a = c.get('answer'), g = [a + 2, a, a - 1, a + 2];
    for (const p of people) { theirs(c, p); if (!p) c.shot('one-many'); tapped(c, g[p]); }
    c.until(COUNT, 900); same(people.map((p) => c.get('num', p)), people.map((p) => g[p]), 'the taps'); did = S4.map((p) => Math.abs(c.get('num', p) - a)); while (c.get('count') < a) c.run(1); c.run(30); c.shot('one-many-end');
  } else if (game === 3) {
    let throws = 0; while (c.get('state') === FOUR) { const h = c.get('holder4'); if (c.get('part4') === 8 && !c.get('fly4') && !c.get('wait4') && h < n) { c.push(0, 'left', true); c.run(2); if (c.get('part4') === 8) same(c.get('holder4'), h, 'only the button'); c.push(0, 'left', false); c.run(1); if (c.get('part4') === 8) { c.fire(0, true); c.run(2); if (c.get('part4') === 8) { same(c.get('holder4'), (h + 1) & 3, 'to the next one along'); throws++; } c.fire(0, false); } } c.run(1); }
    if (throws < 3) throw new Error(`only ${throws} throws`); note = `, ${throws} throws`;
  } else if (game === 4) {
    const quick = [[12, 20, 9, 30], [18, 'early', 15, null]], sum = [0, 0, 0, 0];
    for (const [r, q] of quick.entries()) for (const p of people) { theirs(c, p, 20); if (!p && !r) c.shot('one-shoot'); c.fire(0, false); c.run(14); if (q[p] === 'early') { c.press(0); same(c.get('num', p), 99, 'too early'); sum[p] += 99; continue; }
      while (c.get('part4') === 25) c.run(1); same(c.get('part4'), 26, 'the bell'); if (q[p] === null) { c.run(62); same(c.get('num', p), 99, 'too slow'); } else { c.run(q[p]); c.fire(0, true); c.run(2); const h = c.get('num', p); if (Math.abs(h - q[p] * 1.65) > 5) throw new Error(`${h} hundredths for ${q[p]} frames`); if (!p && !r) c.shot('one-shoot-shot'); c.fire(0, false); } sum[p] += c.get('num', p); }
    while (c.get('part4') !== 29) c.run(1); c.run(5); same(people.map((p) => c.get('num', p)), people.map((p) => sum[p] >> 1), 'halfway between'); did = all4(c, 'errl'); c.shot('one-shoot-end');
  } else if (game === 10) {
    const num = [0, 0, 0, 0]; for (const [g, taps] of [[5, 4, 3, 1], [5, 5, 4, 2], [6, 2, 0, 3]].entries()) {
      for (const p of people) { theirs(c, p); tapped(c, taps[p]); if (!p && !g) c.shot('one-doors'); } while (c.get('part4') !== 13) c.run(1); c.run(2); const f = all4(c, 'flag'); same(people.map((p) => f[p]), people.map((p) => taps[p] && (taps[p] - 1) % 5 + 1), 'the taps');
      f.forEach((d, p) => { if (d && f.filter((e) => e === d).length === 1) num[p] += d; if (p >= n && (d < 1 || d > 5)) throw new Error(`the computer picked ${d}`); }); same(all4(c, 'num'), num, `points after go ${g + 1}`); if (!g) { c.run(30); c.shot('one-doors-open'); } c.run(3); }
    did = num.map((v) => 99 - v);
  } else if (game === 11) {
    const num = [0, 0, 0, 0]; for (let r = 0; r < 2; r++) for (const p of people) { theirs(c, p); c.fire(0, false); same(all4(c, 'cpus'), S4.map((q) => (q === p ? 0 : 1)), 'the computer pours with them'); while (c.get('part4') !== 15) c.run(1); const at = c.frames; while (c.get('part4') === 15) { c.fire(0, c.frames - at > 5 && c.frames - at < 60); c.run(1); if (!p && !r && c.frames - at === 45) c.shot('one-jars'); if (c.frames - at > 900) throw new Error('the jar never ends'); } c.fire(0, false); c.run(2);
      if (!c.get('jtipped')) { num[p] += c.get('got', p); if (!p) S4.slice(n).forEach((q) => { num[q] += c.get('got', q); }); } while (c.get('state') === FOUR && c.get('part4') === 16) c.run(1); c.run(1); if (c.get('state') === FOUR) { same(all4(c, 'num'), num, 'the sweets so far'); same(all4(c, 'cpus'), S4.map((q) => (q < n ? 0 : 1)), 'everybody is themselves again'); } }
    did = num.map((v) => 99 - v); note = `, sweets ${num}`;
  } else if (game === 12) {
    let turns = 0; while (c.get('state') === FOUR) { if (c.get('part4') === 19 && c.get('lwho') < n) { const p = c.get('lwho'), k = c.get('lturn'); c.run(400); same([c.get('lwho'), c.get('lturn'), c.get('barl')], [p, k, 20], 'the time waits for them'); if (!turns) c.shot('one-lots'); const v = c.get('num', p); c.push(0, turns % 2 ? 'down' : 'up', true); c.run(40); c.push(0, turns % 2 ? 'down' : 'up', false); if (c.get('num', p) === v && v > 2) throw new Error('the lever does nothing'); c.run(3); same(c.get('lturn'), k, 'still theirs'); c.press(0); turns++; } c.run(1); }
    same(turns, n * 2, 'two guesses each');
  } else {
    const seen = [], errs = [0, 0, 0, 0], WAYS = ['up', 'down', 'left', 'right']; let secs = []; let cpu = n;
    for (const p of people) {
      c.until(NEXT, 6000); c.run(120); c.press(1); same([c.get('state'), c.get('pa'), c.get('pb'), c.get('msg1')], [NEXT, p, cpu < 4 ? cpu : 4, c.get('msg1')], 'who is next'); if (p < 2 || p === n - 1) c.shot(`one-next${game}${p}`); const rival = cpu < 4 ? cpu++ : 4; c.press(0);
      c.until(READYM, 300); c.run(10); same([c.get('Own'), c.get('Own', 1), c.get('cpu'), c.get('cpu', 1)], [OWNS[p], rival < 4 ? OWNS[rival] : 0x5E, 0, rival < 4 ? 1 : 2], 'their colours'); c.until(MORE); const at = c.frames; let k = 0;
      while (c.get('state') === MORE) { c.fire(0, k % 41 < 3); c.push(0, WAYS[(k >> 5) & 3], k % 32 < 16); if (rival === 4 && k % 60 === 0 && c.get('hits', 1)) throw new Error('nobody scored'); if (k === 500 || (k === 260 && game === 9)) c.shot(`one-game${game}${rival === 4 ? 'alone' : ''}`); k++; c.run(1); } secs.push(Math.round((c.frames - at) / 60)); c.fire(0, false); WAYS.forEach((w) => c.push(0, w, false)); c.run(1);
      for (const q of [p, rival]) if (q < 4) errs[q] = c.get('errh', q) * 256 + c.get('errl', q);
    }
    did = errs; note = `, goes of ${secs} s`;
  }
  let w; if (did) w = places4(c, did); else { c.until(PODIUM, 9000); c.run(6); w = all4(c, 'rank'); } c.until(TABLE); steady(c); return `one stick, game ${game}, ${n} people${note}, places ${w}, ${Math.round((c.frames - from) / 60)} s`;
}
Object.assign(parts, Object.fromEntries(Array.from({ length: 12 }, (_, i) => [[`one_${i + 1}`, i % 3 + 2], [`one_${i + 1}b`, (i + 2) % 3 + 2]]).flat().map(([k, n]) => [k, () => one1(parseInt(k.slice(4)), n)])));
// a party of three on one stick, all kinds of games, with the button mashed and the stick waved about
Object.assign(parts, Object.fromEntries([0, 1, 2].map((level) => [`one_party${level}`, async () => { const c = await oneParty(0, 3, level), games = []; c.set('many', 1); let k = 0; const W = ['up', 'down', 'left', 'right'];
  while (c.get('state') !== FINAL) { k++; c.fire(0, k % 97 < 60 && k % 7 < 3); if (k % 5 === 0) W.forEach((w, i) => c.push(0, w, (k >> 4) % 6 === i)); c.run(1); if (c.get('state') === TABLE && games.length < c.get('round')) games.push(c.get('game')); if (k > 90000) throw new Error('it never ends'); }
  if (new Set(games).size < 5) throw new Error(`games ${games}`); steady(c); return `a party of three on one stick, level ${level}: games ${games}, ${Math.round(k / 3600)} minutes, points ${all4(c, 'points')}`; }])));
Object.assign(parts, { one_alone: async () => { const c = await oneParty(6, 1); c.until(MORE); same([c.get('pa'), c.get('pb'), c.get('pass')], [0, 1, 0], 'one person has the computer for company, as ever'); c.reset(true); c.run(4); c.reset(false); c.run(4); same([c.get('state'), c.get('pass'), c.get('stick')], [TITLE, 0, 1], 'RESET, and the setting stays'); steady(c); return 'one joystick, one person'; } });
// ---- the board
const BOARD_ = async (n, how = false, one = 0, level = 1) => { const c = await console_(how); c.set('level', level); if (PADS[how]) c.set('mode', 1); else { for (let k = 0; k < 4; k++) c.lever(0, 'down'); same([c.get('menu'), c.get('mode')], [4, 0], 'party or board is the fifth setting'); c.lever(0, 'right'); } same(c.get('mode'), 1, 'the board'); if (n === 1) c.shot('board-title'); if (one) c.set('stick', 1);
  c.press(0); if (n > 1) { if (one) c.lever(0, 'up'); else c.press(1); } if (n > 2) { if (how && !one) c.press(2); else c.lever(0, 'up'); } if (n > 3) { if ((how === 'quad' || PADS[how]) && !one) c.press(3); else c.lever(one ? 0 : 1, 'up'); }
  let k = 0; while (c.get('part4') < 32 || c.get('state') !== FOUR) { c.run(1); if (++k > 900) throw new Error('the board never comes'); } same([c.get('four'), all4(c, 'cpus')], [1, S4.map((p) => (p < n ? 0 : 1))], 'who plays'); return c; };

// a whole game on the board. Everything that is played is played badly, and every square, point and turn is checked
const KINDS = [0, 1, 2, 1, 0, 2, 1, 2, 0, 1], ROUNDS = [3, 4, 6, 8];
async function board(n, how, one, level, many = 0) {
  const c = await BOARD_(n, how, one, level); c.set('many', many); if (process.env.SEED) c.set('rnd', +process.env.SEED); const spot = [0, 0, 0, 0], pts = [0, 0, 0, 0], tally = { alone: 0, won: 0, duel: 0, turns: 0, every: 0, level: 0 }, W = ['up', 'down', 'left', 'right'], games = [], from = c.frames; let turn = 0, tag = `${n}${how || ''}${one ? 'one' : ''}`;
  const add = (p, v) => { pts[p] = Math.min(99, pts[p] + v); };
  const human = (p) => p < n, stick = (p) => (one ? 0 : p < 2 ? p : how === 'left' ? (p === 2 ? 2 : 1) : how ? p : p - 2);
  const quiet = () => { for (const s of how ? ALL[how] ?? [0, 1, 2, 3] : [0, 1]) { c.fire(s, false); W.forEach((w) => c.push(s, w, false)); } };
  for (let guard = 0; c.get('state') !== FINAL; guard++) {
    if (guard > 200) throw new Error('it never ends');
    let k = 0; while (c.get('state') !== FINAL && !(c.get('state') === FOUR && c.get('part4') === 32)) { c.run(1); if (c.get('bround') >= ROUNDS[many]) { if (k === 20 && c.get('state') !== FINAL) tally.decider = 1; if (k > 2) { for (const s of how ? ALL[how] ?? [0, 1, 2, 3] : [0, 1]) c.fire(s, (k + s * 13) % 90 < 50 && k % 8 < 4); if (k > 25000) throw new Error('the decider never ends'); k++; continue; } } if (++k > 3000) throw new Error(`no next turn: state ${c.get('state')} part ${c.get('part4')}`); } if (c.get('state') === FINAL) break;
    quiet(); const p = turn & 3; same([c.get('bturn'), c.get('bround'), all4(c, 'spot'), all4(c, 'points')], [p, turn >> 2, spot, pts], `turn ${turn}: whose, how far round, where, and the points`); turn++;
    if (human(p)) { c.run(130); same(c.get('part4'), 32, 'it waits'); const o = [0, 1, 2, 3].find((s) => s !== stick(p) && (how || s < 2)); c.press(o); same(c.get('part4'), 32, 'somebody else\'s button does nothing'); c.press(stick(p)); } else { k = 0; while (c.get('part4') === 32) { c.run(1); if (++k > 200) throw new Error('the computer does not roll'); } }
    same(c.get('part4'), 33, 'walking'); const die = c.get('bdie'); if (die < 1 || die > 6) throw new Error(`a die of ${die}`); k = 0; while (c.get('part4') === 33) { c.run(1); if (++k > 200) throw new Error('it walks for ever'); }
    spot[p] = (spot[p] + die) % 10; const kind = KINDS[spot[p]]; same([all4(c, 'spot'), c.get('sq')], [spot, kind], 'where it stops, and on what'); quiet();
    if (kind === 0) {      // everybody
      tally.every++; k = 0; while (c.get('state') !== TABLE) { k++; const st = c.get('state'); for (const s of how ? ALL[how] ?? [0, 1, 2, 3] : [0, 1]) { c.fire(s, (k + s * 13) % 90 < 50 && k % 8 < 4); W.forEach((w, i) => c.push(s, w, (k >> 4) % 7 === (i + s) % 7)); } c.run(1); if (k > 30000) throw new Error(`a game for everybody never ends: state ${st}, part ${c.get('part4')}, game ${c.get('game')}`); } games.push(c.get('game')); quiet();
      const r = all4(c, 'rank'); r.forEach((v, q) => add(q, [3, 2, 1, 0][Math.min(v, 3)])); same(all4(c, 'points'), pts, `three, two and one: places ${r}`); c.shot(`board-table${tag}`); continue;
    }
    while (c.get('part4') === 34) c.run(1); c.run(2);
    if (kind === 1) {
      tally.alone++; if (!human(p)) { same(c.get('part4'), 37, 'the computer has been'); const g = c.get('points', p) - pts[p]; if (g !== 0 && g !== 3 && pts[p] < 96) throw new Error(`${g} points`); if (g) tally.won++; add(p, g ? 3 : 0); c.shot('board-tell'); while (c.get('state') === FOUR && c.get('part4') === 37) c.run(1); continue; }
      same([c.get('part4'), c.get('pa'), c.get('pb')], [36, p, 4], 'what there is to beat'); const g = c.get('game'), goal = c.get('target'); games.push(g); if (g < 4 || g > 8 || !goal) throw new Error(`game ${g}, goal ${goal}`); c.run(20); c.shot(`board-goal${g}`); const lucky = tally.alone % 2, at = c.frames;
      c.until(MORE, 900); k = 0; while (c.get('state') === MORE) { k++; c.fire(stick(p), k % 41 < 3); W.forEach((w, i) => c.push(stick(p), w, (k >> 5) % 4 === i && k % 32 < 16)); if (lucky && k === 300) c.set('hits', goal); c.run(1); if (k > 3000) throw new Error('a game alone never ends'); } const secs = (c.frames - at) / 60; if (secs > 32) throw new Error(`${secs} seconds alone`); quiet(); c.run(1); const got = c.get('hits') >= goal;
      if (got) { tally.won++; add(p, 3); } same([c.get('state'), c.get('part4'), all4(c, 'points')], [FOUR, 37, pts], `${c.get('hits')} against ${goal}`); c.run(20); c.shot(got ? 'board-won' : 'board-lost'); while (c.get('part4') === 37 && c.get('state') === FOUR) c.run(1); continue;
    }
    tally.duel++; same(c.get('part4'), 35, 'who is the rival?'); let q = c.get('rival'); if (q === p || q > 3) throw new Error(`rival ${q} for ${p}`);
    if (human(p) && c.pad(p)) { const others = [0, 1, 2, 3].filter((x) => x !== p); others.concat(others[tally.duel % 3]).forEach((x) => { c.turn(p, [330, 145, 30][others.indexOf(x)]); c.run(8); same(c.get('rival'), x, 'the knob goes along the other three'); }); c.shot('board-rival'); c.run(20); q = c.get('rival'); c.press(p); }
    else if (human(p)) { const s = stick(p), seen = [q]; for (let i = 0; i < 2 + tally.duel % 3; i++) { c.push(s, 'right', true); c.run(4); c.push(s, 'right', false); c.run(4); seen.push(c.get('rival')); } for (let i = 1; i < seen.length; i++) same(seen[i], [1, 2, 3].map((d) => (seen[i - 1] + d) & 3).find((v) => v !== p), 'the next rival'); const b4 = c.get('rival'); c.push(s, 'left', true); c.run(4); c.push(s, 'left', false); c.run(4); if (c.get('rival') === b4 || c.get('rival') === p) throw new Error('left'); c.push(s, 'right', true); c.run(4); c.push(s, 'right', false); c.run(4); same(c.get('rival'), b4, 'left and right again'); c.shot('board-rival'); c.run(20); q = c.get('rival'); c.press(s); }
    else { q = c.get('rival'); while (c.get('state') === FOUR && c.get('part4') === 35) c.run(1); }
    if (!human(p) && !human(q)) { const d = [0, 1, 2, 3].map((x) => c.get('points', x) - pts[x]); if (d[p] + d[q] !== 3 && pts[p] < 96 && pts[q] < 96) throw new Error(`points ${d}`); [p, q].forEach((x) => add(x, d[x])); same([c.get('part4'), all4(c, 'points')], [37, pts], 'two computers'); while (c.get('state') === FOUR && c.get('part4') === 37) c.run(1); continue; }
    const turns = human(p) && human(q) && stick(p) === stick(q); if (turns) tally.turns++; same(c.get('sq'), turns ? 3 : 2, 'together, or a turn each'); games.push(c.get('game'));
    for (const go of turns ? [p, q] : [p]) { if (go === q) { c.until(NEXT, 300); c.run(60); same([c.get('pa'), c.get('pb'), c.get('state')], [q, 4, NEXT], 'the rival waits for the stick'); c.shot('board-next'); c.press(stick(q)); } c.until(MORE, 900); same([c.get('pa'), c.get('pb')], [go, turns ? 4 : q], 'who is playing'); c.run(3); if (human(go)) { c.fire(stick(go), true); c.run(1); same(c.get('now'), 1, 'whose button'); c.fire(stick(go), false); c.run(1); } if (!turns && human(q)) { c.fire(stick(q), true); c.run(1); same(c.get('now', 1), 1, 'and the rival\'s'); c.fire(stick(q), false); }
      k = 0; while (c.get('state') === MORE) { k++; for (const x of [p, q]) if (human(x)) { c.fire(stick(x), (k + x * 9) % 41 < 3); W.forEach((w, i) => c.push(stick(x), w, ((k >> 5) + x) % 4 === i && k % 32 < 16)); } c.run(1); if (k === 200) c.shot(`board-duel${c.get('game')}`); if (k > 3000) throw new Error('a duel never ends'); } quiet(); }
    c.run(1); const e = [p, q].map((x) => c.get('errh', x) * 256 + c.get('errl', x)); if (e[0] === e[1]) { tally.level++; add(p, 1); add(q, 1); } else add(e[0] < e[1] ? p : q, 3); same([c.get('state'), c.get('part4'), all4(c, 'points')], [FOUR, 37, pts], `a duel, ${e}`); c.run(20); c.shot('board-duel-end'); while (c.get('part4') === 37 && c.get('state') === FOUR) c.run(1);
  }
  c.run(3); if (turn < ROUNDS[many] * 4) throw new Error(`only ${turn} turns`); const r = all4(c, 'rank'), top = Math.max(...pts); same(pts.filter((v) => v === top).length >= 1 && all4(c, 'points')[r.indexOf(0)], Math.max(...all4(c, 'points')), 'the champion has the most points'); same(r.filter((v) => v === 0).length, 1, 'one champion'); quiet(); c.run(100); c.shot('board-final'); if (c.get('pads')) for (const page of [0, 1]) { c.press(0); same([c.get('state'), c.get('vPage')], [FINAL, page], 'with paddles the button turns the pages'); } c.press(0); c.run(4); same([c.get('state'), c.get('sq'), c.get('mode')], [TITLE, 0, 1], 'and back to the title');
  steady(c); return `the board, ${n} people${how ? `, ${how}` : ''}${one ? ', one stick' : ''}, level ${level}: ${turn} turns, ${JSON.stringify(tally).replace(/[{}"]/g, '')}, points ${pts}, games ${games}, ${((c.frames - from) / 3600).toFixed(1)} minutes`;
}
parts.board_level = async () => { const c = await BOARD_(2), end = (pts, golds) => { c.run(2); [pts, golds].forEach((v, i) => v.forEach((x, p) => c.set(['points', 'golds'][i], x, p))); c.set('bturn', 3); c.set('bround', 2); c.set('many', 0); c.set('part4', 37); c.set('t', 200); };
  end([9, 9, 3, 1], [1, 2, 0, 0]); c.until(FINAL, 20); c.run(3); same(all4(c, 'rank'), [1, 0, 2, 3], 'golds decide it'); c.run(120); c.press(1); c.run(3); same(c.get('state'), TITLE, 'the title'); c.press(0); c.press(1); let k = 0; while (c.get('part4') !== 32 || c.get('state') !== FOUR) { c.run(1); if (++k > 900) throw new Error('no second board'); } same([all4(c, 'spot'), all4(c, 'points'), c.get('bround')], [[0, 0, 0, 0], [0, 0, 0, 0], 0], 'a second game starts afresh');
  c.set('bag', 7); end([9, 9, 3, 1], [1, 1, 0, 0]); c.run(4); same([c.get('game'), c.get('sq'), c.get('pa'), c.get('pb')], [2, 0, 0, 1], 'level in both: one more for everybody'); k = 0; while (c.get('state') !== TABLE) { c.run(1); if (++k > 9000) throw new Error('the decider never ends'); } c.until(FINAL, 9000); steady(c); return 'the board: golds, then a decider, then the title and a fresh board'; };
Object.assign(parts, { board_1: () => board(1, false, 0, 1), board_1b: () => board(1, false, 0, 0, 1), board_2: () => board(2, false, 0, 2), board_3: () => board(3, false, 0, 1), board_4: () => board(4, false, 0, 1), board_quad: () => board(4, 'quad', 0, 1), board_left: () => board(4, 'left', 0, 0), board_one2: () => board(2, false, 1, 1), board_one4: () => board(4, false, 1, 2) });
if (process.env.TRY) parts.try = async () => { const [l, w] = process.env.TRY.split(',').map(Number); return sack(l, [1, 'cpu'], null, w); };
// ---- paddles
const NOCOPY = (c) => { if (c.get('game') === 8) throw new Error('Copy me, with paddles'); };
Object.assign(parts, {
  pad_title: async () => {
    const c = await console_(false, 'both'), bags = new Set(), menus = new Set(); same([c.get('pads'), c.get('bag'), c.get('menu')], [255, 0, 0], 'both pairs are found, and nothing moves until a knob does'); [0, 1].forEach((p) => c.knob(p, 200)); c.run(5); c.set('menu', 0);
    for (let l = 200; l < 260; l += 1.5) { c.knob(0, l); c.run(2); } same(c.get('bag'), 0, 'turned left, the first bag'); for (let l = 260; l > 30; l--) { c.knob(0, l); c.run(1); bags.add(c.get('bag')); } same([...bags].sort((a, b) => a - b), Array.from({ length: BAGS + GAMES }, (_, i) => i), 'one turn goes through every bag and game'); same(c.get('menu'), 0, 'and nothing else');
    c.knob(0, 45); c.run(5); const b = c.get('bag'); for (let l = 100; l < 260; l++) { c.knob(1, l); c.run(1); } for (let l = 260; l > 30; l--) { c.knob(1, l); c.run(1); menus.add(c.get('menu')); } same([...menus].sort(), [0, 1, 2, 3, 4], 'the other knob goes through the settings'); same(c.get('bag'), b, 'and changes none of them');
    for (const [m, n, l] of [['many', 4, 1], ['level', 3, 2], ['stick', 2, 3], ['mode', 2, 4]]) { c.knob(0, 200); c.run(3); c.set('menu', l); const got = new Set(); for (let k = 260; k > 30; k -= 1) { c.knob(0, k); c.run(1); got.add(c.get(m)); } same([...got].sort(), Array.from({ length: n }, (_, i) => i), m); same(c.get('bag'), b, 'the bag stays'); }
    c.set('stick', 0); c.set('mode', 0); c.set('menu', 0); c.shot('pad-title'); for (let l = 0; l < 40; l++) { const m = c.get('bag'); c.knob(0, 120 + l % 2); c.run(1); if (l > 5) same(c.get('bag'), m, 'a trembling knob changes nothing'); }
    c.set('bag', 13); c.run(3); same(c.get('msg2'), c.msg('Sticks'), 'STICKS ONLY'); c.shot('pad-copy'); for (const p of [0, 1, 2, 3]) c.click(p); same(all4(c, 'joined'), [0, 0, 0, 0], 'nobody can join Copy me'); c.set('bag', 5); c.click(3); c.click(0); c.click(2); c.click(1); same(all4(c, 'joined'), [1, 1, 1, 1], 'each button joins'); steady(c);
    const d = await console_(false, 'both'); [0, 1, 2, 3].forEach((p) => d.knob(p, 380)); d.set('pads', 0); d.run(10); same(d.get('pads'), 0, 'at the end of their turn they sleep'); d.knob(1, 200); d.run(3); same(d.get('pads'), 0xF0, 'turning one wakes its pair'); const j = d.fire; j(0, true); d.run(3); j(0, false); return 'paddles on the title: found, two knobs for the settings, every bag, and no Copy me'; },
  pad_swap: async () => { const c = await console_(false, 'both'); c.knob(0, 100); c.knob(1, 100); c.run(5); same(c.get('pads') & 0xF0, 0xF0, 'found'); c.unplug(); c.run(3); c.lever(0, 'up'); c.lever(1, 'up'); same(c.get('pads'), 0, 'a stick in their place is found by a push'); c.lever(0, 'down'); c.lever(0, 'right'); c.press(0); c.lever(0, 'up'); same(all4(c, 'joined'), [1, 0, 1, 0], 'and a friend can share it'); steady(c); return 'paddles swapped for sticks on the title'; },
  pad_mix: async () => { const c = await console_('pads'); c.set('bag', 4); c.run(3); c.fire(0, true); c.run(5); c.fire(0, false); c.run(3); same(c.get('state'), MIX, 'opened'); const seen = new Set(); for (let l = 260; l > 30; l -= 0.5) { c.turn(0, l); c.run(1); seen.add(c.get('cur')); } same([...seen].sort((a, b) => a - b), Array.from({ length: 13 }, (_, i) => i), 'the knob goes along the shelf');
    let want = 0; const to = (g) => { for (let l = 260; c.get('cur') !== g; l -= 0.5) { c.turn(0, l); c.run(1); if (l < 20) throw new Error(`never at ${g}`); } c.run(3); }; for (const g of [5, 8, 11]) { to(g); c.fire(0, true); c.run(4); if (g === 8) { same([c.get('msg2'), c.get('ticked')], [c.msg('Sticks'), 0], 'STICKS ONLY'); c.shot('pad-mix'); } c.fire(0, false); c.run(4); if (g !== 8) want |= 1 << g; same(c.get('mix') | c.get('mix', 1) << 8, want, 'what is in it'); } to(12); c.press(0); same([c.get('state'), all4(c, 'joined')], [TITLE, [1, 0, 0, 0]], 'DONE'); steady(c); return 'paddles fill YOUR MIX, all but Copy me'; },
  pad_two: async () => { const c = await console_('padstick'), games = []; c.set('many', 3); c.press(0); c.press(1); let k = 0; while (c.get('state') !== FINAL) { k++; for (const p of [0, 1]) { c.fire(p, (k + p * 13) % 90 < 50 && k % 8 < 4); c.turn(p, 145 + 110 * Math.sin(k / 37 + p * 2)); } c.run(1); if (c.get('state') === TABLE && games.length < c.get('round')) games.push(c.get('game')); if (k > 90000) throw new Error('it never ends'); }
    same([c.get('four'), games.length, games.includes(8)], [0, 15, false], 'fifteen games for two on one pair, and no Copy me'); steady(c); return `two on one pair: games ${games}, points ${all4(c, 'points')}`; },
  pad_one: async () => { const c = await console_('padstick'), games = []; c.set('stick', 1); c.set('many', 1); c.press(0); c.press(1); c.press(1); same(all4(c, 'joined'), [1, 1, 1, 0], 'one paddle: the other button seats a friend'); let k = 0; while (c.get('state') !== FINAL) { k++; c.fire(0, k % 97 < 60 && k % 7 < 3); c.turn(0, 145 + 110 * Math.sin(k / 37)); c.run(1); NOCOPY(c); if (c.get('state') === TABLE && games.length < c.get('round')) games.push(c.get('game')); if (k > 90000) throw new Error('it never ends'); } same(c.get('pass'), 1, 'it went round'); steady(c); return `three on one paddle: games ${games}, points ${all4(c, 'points')}`; },
  pad_steer: async () => { const out = []; for (const g of [6, 7]) { const c = await console_('pads'); c.pick(g); c.press(0); c.press(1); c.until(MORE, 1500); const at = []; for (let l = 230; l >= 60; l -= 10) { c.turn(0, l); c.turn(1, 290 - l); c.run(70); at.push([c.get('sx'), c.get('sx', 1)]); if (l === 100) { c.shot(`pad-steer${g}`); const s = new Set(); for (let k = 0; k < 30; k++) { c.turn(0, 100 + k % 2); c.run(1); s.add(c.get('sx')); } if (Math.max(...s) - Math.min(...s) > 2) throw new Error('it trembles'); } if (c.get('state') !== MORE) break; }
      const a = at.map((v) => v[0]); if (a.some((v, i) => i && v < a[i - 1] - 2) || a[0] > 12) throw new Error(`places ${a}`); out.push(`${a[0]} to ${a[a.length - 1]}`); steady(c); } return `knobs steer in Hacky sack and Catch: ${out.join(', ')}`; },
  pad_bid: async () => { const out = []; for (const level of [0, 1, 2]) { const c = await console_('padstick'); c.pick(12); c.set('level', level); c.press(0); c.press(1); const got = []; for (let k = 0; k < 4; k++) { let g = 0; while (c.get('part') !== 1 || c.get('state') !== MORE || (k % 2 !== c.get('second'))) { c.run(1); if (++g > 2000) throw new Error('no turn'); } c.run(3); const p = c.get('who'), want = c.get('jcount') + (k % 2 ? 2 : -3); const l = setTo(c, p, () => c.get('hits', p), want, () => c.get('part') === 1 && c.get('who') === p); for (let i = 0; i < 12; i++) { c.turn(p, l + i % 2); c.run(1); } const s = new Set(); for (let i = 0; i < 20; i++) { c.turn(p, l + i % 2); c.run(1); s.add(c.get('hits', p)); } if (s.size > 1) throw new Error(`it trembles: ${[...s]}`); c.shot('pad-bid'); c.press(p); got.push(want); } steady(c); out.push(got.join('/')); } return `knobs set the guesses in Outbid: ${out}`; },
  pad_taken: async () => { const c = await party4('pads', 12); while (c.get('part4') !== 19) c.run(1); c.run(3); const p = c.get('lwho'), others = [0, 1, 2, 3].filter((x) => x !== p), stops = []; for (const from of [160, 90]) { others.forEach((x, i) => c.set('num', 48 + i, x)); c.turn(p, from); c.set('barl', 20); c.run(70); for (let l = 135; l > 115; l -= 1) { c.turn(p, l); c.set('barl', 20); c.run(30); const s = new Set(); for (let i = 0; i < 12; i++) { c.run(1); s.add(c.get('num', p)); } if (s.size > 1) throw new Error(`it hops: ${[...s]} at ${l}`); if (others.some((x) => c.get('num', x) === c.get('num', p))) throw new Error('the same number twice'); stops.push([...s][0]); } } steady(c); return `Outbid: a knob on numbers that have gone stops beside them: ${[...new Set(stops)]}`; },
  pad_hold: () => hold4('pads', 1), pad_many: () => many4('pads'), pad_shoot: () => shoot4('padquad'), pad_hot: () => hot4('pads'), pad_hot2: () => hot4('padquad'), pad_hot3: () => hot4('padstick'), pad_hot4: () => hot4('padright'),
  ...Object.fromEntries([5, 6, 7, 8].map((g, i) => [`pad_game${g}`, () => pairs4(['pads', 'padquad', 'pads', 'padstick'][i], g)])), pad_game6b: () => pairs4('padright', 6), pad_game7b: () => pairs4('padstick', 7),
  pad_doors: () => doors4('padright'), pad_jars: () => jars4('pads'), pad_lots: () => lots4('pads'), pad_lots2: () => lots4('padquad', 2, [[1, 5, 2, 3], [-1, -2, 0, -4]]), pad_lots3: () => lots4('padstick', 0, [[2, -4, 3, 0], [2, -3, -3, 1]]), pad_lots4: () => lots4('padright'),
  pad_board4: () => board(4, 'pads', 0, 1), pad_board3: () => board(3, 'padstick', 0, 2), pad_boardq: () => board(4, 'padquad', 0, 0),
});
// what was in the memory before a game must not matter: a sack that nobody can see once had no place, and cost a line for the whole game
for (const g of [5, 6, 7, 8, 9]) parts[`rubbish_${g}`] = async () => { let n = 0; for (const [one, v] of [[1, 255], [1, 170], [0, 255], [0, 250], [0, 170]]) { const c = await console_(false); c.pick(g); if (one) c.set('stick', 1); c.press(0); if (one) c.lever(0, 'up'); let k = 0; while (c.get('state') !== MORE) { if (c.get('state') === NEXT && k % 60 === 59) c.press(0); if (c.get('state') === READYM) for (let i = 0; i < 6; i++) c.set('sackx', v, i); c.run(1); if (++k > 2500) throw new Error('it never starts'); } for (k = 0; k < 700 && c.get('state') === MORE; k++) { c.fire(0, k % 41 < 3); c.run(1); n++; } steady(c); } return `game ${g}: ${n} frames after rubbish in the memory, all 262 lines`; };
// a small mix that has all been out is the slowest deal there is. Once it could take too long with the game that came after it
for (const four_ of [false, true]) parts[`deal_${four_ ? 4 : 2}`] = async () => { const out = {}, c = await console_(false); c.set('level', 2); c.set('many', 3); const start = () => { c.press(0); c.press(1); if (four_) { c.lever(0, 'up'); c.lever(1, 'up'); } let k = 0; while (c.get('state') === TITLE && k++ < 900) c.run(1); c.run(30); }; c.pick(1); start(); for (let g = 0; g < 12; g++) for (let r = 0; r < 16; r++) {   const o = (g + 1 + r % 11) % 12, m = 1 << g | 1 << o;   c.set('bag', 4); c.set('mix', m & 255); c.set('mix', m >> 8, 1); c.set('played', m & 255); c.set('played', m >> 8, 1); c.set('game', o); c.set('round', 3); c.set('level', 2);   if (four_) for (let i = 0; i < 4; i++) c.set('cpus', i < r % 5 ? 1 : 0, i);   c.set('rnd', 1 + (r * 67 + g * 5) % 255); c.odd.length = 0; c.set('y', 0); c.set('state', TABLE); c.set('t', 254); c.run(1); let k = 0; while (c.get('state') === TABLE && k++ < 300) { c.set('t', 254); c.run(1); }   c.run(14); for (const x of c.odd) { const key = `game ${c.get('game')} ${x[3].split(' for')[0].slice(5)} t${x[3].split(' t ')[1]} state ${x[2]}`; out[key] = [(out[key]?.[0] || 0) + 1, Math.max(out[key]?.[1] || 0, x[1])]; } } same(out, {}, 'frames that were too long just after a deal'); return `the slowest deal into each game, for ${four_ ? 'four' : 'two'}: never too long`; };
parts.doors_plan = async () => { const c = await console_(false); c.set('level', 1); c.pick(10); c.press(0); c.press(1); c.lever(0, 'up'); c.lever(1, 'up'); let k = 0; while (c.get('state') !== FOUR && k++ < 900) c.run(1); const seen = [0, 1, 2, 3].map(() => new Set()), late = []; for (let r = 0; r < 14; r++) { for (let i = 0; i < 4; i++) { c.set('planh', 99, i); c.set('planl', 250, i); c.set('cpus', 1, i); } c.set('rnd', 1 + r * 17); c.set('dgo', 0); c.set('state', TABLE); c.set('t', 254); c.set('round', 2); c.run(30); while (c.get('part4') !== 12 || c.get('state') !== FOUR) { c.run(1); if (++k > 9000) throw new Error('no doors: part ' + c.get('part4')); } all4(c, 'planh').forEach((v, i) => seen[i].add(v)); late.push(all4(c, 'planl')); } seen.forEach((v, i) => { if (v.has(99) || v.size < 3) throw new Error(`the computer in seat ${i} only picks ${[...v]}`); }); if (late.flat().some((t) => t > 70)) throw new Error('a plan that comes too late'); return `every computer player picks a door: ${seen.map((v) => [...v].sort().join('')).join(' ')}`; };
// The last page and its code. What the code says is read off the picture by a real reader, and has to be what the party's memory says
const LET = '0123456789ABCDEFGHIJKLMNOPQRSTUV';
const linkOf = (c, chance) => { const bit = (n, x) => (c.get(n) & x ? 1 : 0), Y = c.get('bag') === 4, m = Y ? (c.get('mix') | c.get('mix', 1) << 8) || 0xFFF : 0;
  const v = [...['golds', 'silvers', 'bronzes', 'points'].flatMap((n) => all4(c, n)), ...S4.map((i) => (c.get('joined', i) ? 1 + c.get('cpus', i) : 0)), c.get('mode'), c.get('bag'), c.get('many'), c.get('level'), c.get('pass') ? 1 : 0,
    [...Array(12).keys()].reduce((n, g) => n | (m >> g & 1) << (11 - g), 0), c.get('round'), c.get('game'), ['ownm', 'quad', 'pads'].reduce((n, k) => n << 2 | bit(k, 0x80) << 1 | bit(k, 1), 0), chance, 1, 0];
  const w = [...Array(12).fill(5), 7, 7, 7, 7, 2, 2, 2, 2, 1, 5, 2, 2, 1, 12, 6, 4, 6, 16, 2, 22], b = v.map((x, i) => x.toString(2).padStart(w[i], '0')).join('');
  if (b.length !== 175) throw new Error('a figure too big for its place: ' + v); const l = b.match(/.{5}/g).map((x) => parseInt(x, 2)); return 'M' + [...l, l.reduce((a, x) => 5 * a + x & 31, 0)].map((x) => LET[x]).join(''); };
const readCode = (c) => { const f = path.join(os.tmpdir(), `pick-and-mix-${process.pid}.png`); c.run(1); c.picture(f); try { return execFileSync('zbarimg', ['-q', '--raw', f], { encoding: 'utf8' }).trim(); } finally { fs.unlinkSync(f); } };
const true262 = (c, what) => { const bad = c.sync.filter(([l]) => l !== 262); same(bad, [], what + ': VSYNC not 262 lines after the last'); c.sync.length = 0; };
// to CHAMPION, open the pages, read the code, and go back to the title
const lastPage = (c, how, d) => { c.until(FINAL, 400); c.run(25); const pads = how === 'pads' || how === 'padstick'; c.sync.length = 0;
  const on = pads ? () => { c.fire(d % 2, true); c.run(5); c.fire(d % 2, false); c.run(5); } : (p = how === 'pass' ? 0 : how === true ? d % 4 : d % 2) => { c.push(p, 'right', true); c.run(5); c.push(p, 'right', false); c.run(5); };
  same(c.get('msg2'), c.msg('Champ'), 'first it says who won'); c.run(150); same(c.get('msg2'), c.msg(pads ? 'Press' : 'Right'), 'and then what to do');
  const want = linkOf(c, 0), pts = all4(c, 'points'), gold = all4(c, 'golds'), keep = ['bag', 'many', 'level', 'stick', 'mode', 'mix'].map((n) => c.get(n)).concat(c.get('mix', 1)), n = c.get('four') ? 4 : 2;
  on(); same(c.get('vPage'), 0, 'the medals'); same(S4.slice(0, n).map((i) => c.get('vOrder', i)), S4.slice(0, n).sort((a, b) => pts[b] - pts[a] || gold[b] - gold[a] || a - b), 'who is above whom');
  if (d === 0) c.shot(`end-${how}`); on(); same(c.get('vPage'), 1, 'the code'); c.run(12); const chance = c.get('vChance') << 8 | c.get('vChance', 1), said = readCode(c), hash = 'HTTPS://REPORTS.RETROVERSE.STUDIO/#';
  const old = [...Array(1)].map(() => { const l = want.slice(1, -1).split('').map((x) => LET.indexOf(x)), b = l.map((x) => x.toString(2).padStart(5, '0')).join(''), at = 60 + 28 + 8 + 11 + 12 + 6 + 4 + 6, t = b.slice(0, at) + chance.toString(2).padStart(16, '0') + b.slice(at + 16), v = t.match(/.{5}/g).map((x) => parseInt(x, 2)); return 'M' + [...v, v.reduce((a, x) => 5 * a + x & 31, 0)].map((x) => LET[x]).join(''); })[0];
  same(said, hash + old, 'the code on the screen'); if (d === 0) c.shot(`end-code-${how}`);
  if (!pads) { c.push(d % 2 && how !== 'pass' ? 1 : 0, 'left', true); c.run(5); c.push(0, 'left', false); c.push(1, 'left', false); same(c.get('vPage'), 0, 'left goes back to the medals'); c.run(5); on(); c.run(12); same(readCode(c), hash + old, 'the same code again'); }
  true262(c, 'on the last pages'); same([30, 31, 32].map((i) => c.get('buf', i)), [0xA5, 0xA5, 0xA5], 'the stack reached the variables');
  if (d % 3 === 2) { c.reset(true); c.run(5); c.reset(false); } else { c.fire(0, true); c.run(5); c.fire(0, false); }
  c.run(8); same(c.get('state'), TITLE, 'then the title'); true262(c, 'going back'); same(all4(c, 'joined'), [0, 0, 0, 0], 'and nobody has joined');
  same(['bag', 'many', 'level', 'stick', 'mode', 'mix'].map((n) => c.get(n)).concat(c.get('mix', 1)), keep, 'the settings are as they were'); return old; };
for (const how of [false, true, 'left', 'pads', 'padstick', 'pass']) for (const four of how ? [true] : [false, true]) parts[`end_${how || 'sticks'}_${four ? 4 : 2}`] = async () => {
  const c = await console_(how === 'pass' ? false : how), links = new Set(); let r = START; const rnd = (n) => (r = (r * 1103515245 + 12345) % 2147483648, Math.floor(r / 65536) % n);
  for (let d = 0; d < 5; d++) {
    c.run(40); for (const [n, m] of [['bag', 17], ['many', 4], ['level', 3], ['mode', d === 3 && four ? 2 : 1]]) c.set(n, rnd(m)); if (d === 1) c.set('bag', 4); if (/^pad/.test(how) && c.get('bag') === 13) c.set('bag', 7);      // Copy me by itself will not start with paddles
    c.set('mix', d === 1 ? 0 : 1 + rnd(255)); c.set('mix', d === 1 ? 0 : rnd(16), 1); c.set('stick', how === 'pass' ? 1 : 0); c.run(3);
    const bag = c.get('bag'); if (bag === 4) c.set('bag', 0);      // YOUR MIX would open its shelf first
    c.press(0); if (how === true || how === 'left' || how === 'pads' || how === 'padstick') { for (const p of [1, 2, 3].slice(0, 1 + rnd(3))) if (how !== 'padstick' || p < 3) c.press(p); } else if (how === 'pass') { for (let i = rnd(4); i--;) c.lever(0, 'up'); } else { c.press(1); if (four) { c.lever(0, 'up'); if (rnd(2)) c.lever(1, 'up'); } }
    for (let k = 0; c.get('state') === TITLE; k++) { c.run(1); if (k > 900) throw new Error('no party'); } c.run(30); c.set('bag', bag); c.set('mode', c.get('mode') && c.get('four') ? 1 : 0);
    const G = S4.map((i) => (c.get('joined', i) ? rnd(d === 2 ? 32 : 8) : 0)), P = S4.map((i) => (c.get('joined', i) ? rnd(d === 2 ? 98 : 40) : 0)); const top = rnd(c.get('four') ? 4 : 2); P[top] = Math.max(...P) + 1; if (d === 4) { P[top ^ 1] = P[top]; G[top] = Math.min(31, G[top ^ 1] + 1); G[top ^ 1] = G[top] - 1; }
    G.forEach((v, i) => { c.set('golds', v, i); c.set('points', P[i], i); for (const n of ['silvers', 'bronzes']) c.set(n, c.get('joined', i) ? rnd(16) : 0, i); });
    c.set('round', [3, 5, 10, 15][c.get('many')] + rnd(4)); c.set('part4', 0); c.set('mode', 0); c.set('state', TABLE); c.set('t', 254); links.add(lastPage(c, how, d)); }
  same(links.size, 5, 'five parties, five links');
  c.set('bag', 7); c.set('many', 0); c.set('stick', 0); c.run(30); c.press(0); for (let k = 0; c.get('state') !== PODIUM; k++) { c.run(1); if (k > 6000) throw new Error('no game after the last page'); } true262(c, 'the party after'); c.sync.length = 0; steady(c);
  return `the last page and its code, ${how || 'two sticks'}, ${four ? 'four' : 'two'} players: read right five times, and another party after them`; };
for (const four_ of [false, true]) parts[`table_${four_ ? 4 : 2}`] = async () => { const c = await console_(false); c.press(0); c.press(1); if (four_) { c.lever(0, 'up'); c.lever(1, 'up'); } let k = 0; while (c.get('state') === TITLE && k++ < 900) c.run(1); c.run(30); for (let i = 0; i < 4; i++) { for (let p = 0; p < 100; p++) { S4.forEach((j) => c.set('points', j === i ? p : 5, j)); c.set('state', TABLE); c.set('t', 10); c.run(2); c.sync.length = 0; c.run(1); if (c.sync.some(([l]) => l !== 262)) { throw new Error(`the medal table is a line too long when seat ${i} has ${p} points`); } } } return `the medal table for ${four_ ? 'four' : 'two'}, 0 to 99 points in every seat: never too long`; };
if (process.env.GOALS) parts.goals = async () => { const out = [], level = +process.env.GOALS; for (const g of [5, 6, 7, 8, 9]) for (const seed of [11, 99, 180]) { const c = await oneParty(g, 2, level); c.set('rnd', seed); for (const p of [0, 1]) { c.until(NEXT, 6000); c.run(40); c.press(0); c.until(MORE, 900); let h = 0; while (c.get('state') === MORE) { h = c.get('hits', 1); c.run(1); } out.push(`${g}:${h}`); } } return `level ${level}: ${out.join(' ')}`; };      // how well the computer does in half a game
if (process.env.SCRAP) parts.scrap = eval(`async () => { ${fs.readFileSync(process.env.SCRAP, 'utf8')} }`);      // a scrap to try something out
if (one > 0) {
  try { console.log('right: ' + await parts[process.argv[one + 1]]()); } catch (e) { console.log(`WRONG: ${process.argv[one + 1]}: ${e.message} (START=${START})`); process.exit(1); }
  process.exit(0);
}
const half = process.argv.indexOf('--half') > 0 ? +process.argv[process.argv.indexOf('--half') + 1] : 0;      // --half 1 or 2: every other part
const some = process.argv.indexOf('--parts') > 0 ? process.argv[process.argv.indexOf('--parts') + 1].split(',') : null;      // --parts title,four_hold: only these
const names = some || Object.keys(parts).filter((_, i) => !half || i % 2 === half - 1), codes = [], LONG = 480;      // seconds: a check that never ends is a check that failed
const copy = fs.mkdtempSync(path.join(os.tmpdir(), 'pick-and-mix-')); for (const f of ['pick-and-mix.a26', 'pick-and-mix.sym']) fs.copyFileSync(path.join(built, f), path.join(copy, f));
const next = async () => { for (let n; (n = names.shift());) codes.push(await new Promise((done) => {
  const child = spawn(process.execPath, [new URL(import.meta.url).pathname.replace(/%20/g, ' '), ...process.argv.slice(2), '--part', n], { stdio: 'inherit', env: { ...process.env, PM_BUILD: copy } });
  const stop = setTimeout(() => { console.log(`WRONG: ${n}: still going after ${LONG} seconds`); child.kill('SIGKILL'); }, LONG * 1000);
  child.on('exit', (code) => { clearTimeout(stop); done(code); });
})); };
await Promise.all(Array.from({ length: Math.max(4, Math.floor(os.cpus().length * 0.6)) }, next));      // leave the computer some room
fs.rmSync(copy, { recursive: true });
console.log(`${codes.filter((c) => c === 0).length} right, ${codes.filter((c) => c !== 0).length} wrong`);
process.exit(codes.some((c) => c !== 0) ? 1 : 0);
