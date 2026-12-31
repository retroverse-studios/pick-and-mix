// Whole parties played on the cartridge by its own computer players, for EIGHT-PARTIES.md and the report page's samples.
//   SCRAP=tools/play_parties.js PARTY=0 node tools/check_cart.mjs --part scrap     prints one party as JSON
// People join, and then their seats are handed to the computer, so a seat can be named and still play by itself.
const P = JSON.parse(process.env.PARTY);      // { people, seats, board, bag, many, level, mix, rnd }
const c = await console_(false);
c.set('level', P.level); c.set('many', P.many); c.set('mode', P.board ? 1 : 0); c.set('bag', P.bag);
if (P.mix) { let lo = 0, hi = 0; for (const g of P.mix) if (g < 8) lo |= 1 << g; else hi |= 1 << (g - 8); c.set('mix', lo); c.set('mix', hi, 1); }
c.set('rnd', P.rnd || 77);
c.press(0); if (P.people > 1) c.press(1); if (P.people > 2) c.lever(0, 'up'); if (P.people > 3) c.lever(1, 'up');
const log = [], hand = () => { for (let i = 0; i < 4; i++) if (c.get('joined', i) && !c.get('cpus', i)) c.set('cpus', 1, i); if (!c.get('four') && c.get('state')) for (const i of [0, 1]) if (!c.get('cpu', i)) c.set('cpu', 1, i); };
let was = c.get('state'), k = 0, held = 0, people = null, pts = '', turn = -1; const from = c.frames;
while (c.get('state') !== FINAL) {
  if (c.get('state') !== TITLE) { people ??= [0, 1, 2, 3].map((i) => (!c.get('joined', i) ? 0 : c.get('cpus', i) ? 2 : 1)); hand(); }
  c.run(1); const st = c.get('state');
  if (st === TABLE && was !== TABLE) log.push({ game: c.get('game'), points: all4(c, 'points'), medals: [all4(c, 'golds'), all4(c, 'silvers'), all4(c, 'bronzes')], turn: P.board ? c.get('bround') * 4 + c.get('bturn') : c.get('round') });
  if (P.board && st === FOUR && c.get('part4') === 37 && turn !== c.get('bround') * 4 + c.get('bturn')) { turn = c.get('bround') * 4 + c.get('bturn'); c.run(2); log.push({ square: c.get('sq'), who: c.get('bturn'), rival: c.get('rival'), points: all4(c, 'points'), turn }); }
  // the button moves the podium and the table on, and nothing else
  const go = (st === PODIUM || st === TABLE) && c.get('t') > 90; if (go && !held) { c.fire(0, true); held = 4; } else if (held && !--held) c.fire(0, false);
  was = st; if (++k > 200000) throw new Error(`it never ends: state ${st}`);
}
c.fire(0, false); c.run(3); steady(c);
const link = { golds: all4(c, 'golds'), silvers: all4(c, 'silvers'), bronzes: all4(c, 'bronzes'), points: all4(c, 'points'), seats: people, board: P.board ? 1 : 0, bag: P.bag, many: P.many, level: P.level, passed: 0,
  mix: (P.mix || []).reduce((a, g) => a | 1 << (11 - g), 0), games: P.board ? log.filter((r) => r.medals).length : c.get('round'), last: c.get('game'), plugged: 0, chance: (P.rnd * 40503 + 7 * P.bag) & 0xFFFF };
console.log('PARTY ' + JSON.stringify({ ...P, link, log, minutes: +((c.frames - from) / 3600).toFixed(1), rank: P.board || P.people > 2 ? all4(c, 'rank') : pair(c, 'place') }));
// and then the last page: the code has to say what the party's own record says
if (P.code) { same(link.games, c.get('round'), 'the games everybody played, by the record and by the cartridge'); same(log.at(-1).points, all4(c, 'points'), 'the points'); link.chance = 0; const said = lastPage(c, false, 1); console.log('CODE ' + said); }
return 'a party';
