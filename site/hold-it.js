/* A browser sketch of the mini-game Hold it, for one to four people, and the bag. */
(function () {
  'use strict';
  var WHO = [
    { id: 'lolly', name: 'Lolly', c: 'var(--lolly)' }, { id: 'toffee', name: 'Toffee', c: 'var(--toffee)' },
    { id: 'baby', name: 'Baby', c: 'var(--baby)' }, { id: 'allsort', name: 'Allsort', c: 'var(--allsort)' }
  ];
  var KEYS = { 1: [' '], 2: ['q', 'p'], 3: ['q', 'b', 'p'], 4: ['q', 'c', 'n', 'p'] };
  var $ = function (id) { return document.getElementById(id); };
  var pads = $('pads'), big = $('big'), line = $('line'), go = $('go'), out = $('out');
  var n = 2, state = 'idle', target = 0, last = 0, start = 0, timer = 0, P = [], count = 0, hidden = false;

  function say(a, b) { big.textContent = a; line.textContent = b; }
  function keyName(k) { return k === ' ' ? 'SPACE' : k.toUpperCase(); }

  function seat(count) {
    n = count; state = 'idle'; clearTimeout(timer); out.hidden = true; pads.hidden = false; go.hidden = false; go.textContent = 'Give us a time';
    pads.style.setProperty('--n', n); pads.className = 'pads' + (n > 2 ? ' many' : ''); pads.textContent = '';
    P = WHO.slice(0, n).map(function (w, i) {
      var b = document.createElement('button');
      b.type = 'button'; b.className = 'pad'; b.style.setProperty('--c', w.c);
      b.innerHTML = '<img class="px" src="assets/' + w.id + '.png" width="64" height="80" alt=""><span></span>';
      b.lastChild.textContent = keyName(KEYS[n][i]);
      b.setAttribute('aria-label', w.name + ': hold this, or the ' + keyName(KEYS[n][i]) + ' key');
      var p = { w: w, el: b, down: false, held: null, medals: [0, 0, 0], pts: 0 };
      b.addEventListener('pointerdown', function (e) { e.preventDefault(); try { b.setPointerCapture(e.pointerId); } catch (x) {} press(p); });
      ['pointerup', 'pointercancel', 'lostpointercapture'].forEach(function (t) { b.addEventListener(t, function () { release(p); }); });
      b.addEventListener('contextmenu', function (e) { e.preventDefault(); });
      pads.appendChild(b);
      return p;
    });
    say('Hold it', n === 1 ? 'Can you count seconds in your head?' : 'Who can count seconds in their head?');
    Array.prototype.forEach.call($('seats').children, function (b) { if (b.dataset.n) b.setAttribute('aria-pressed', String(+b.dataset.n === n)); });
  }

  function round() {
    do { target = 5 + Math.floor(Math.random() * 11); } while (target === last);
    last = target; count++; hidden = n > 1 && count % 3 === 0; state = 'ready'; out.hidden = true; pads.hidden = false; go.hidden = true;
    P.forEach(function (p) { p.held = null; p.down = false; p.el.classList.remove('down'); });
    say(target + ' seconds', n === 1 ? 'Hold the button down. Let go when you think the time is up.'
      : (hidden ? 'Hidden round: nobody can see who has let go. ' : '') + 'Everyone hold your button down. The clock starts when the last one is down.');
  }

  function press(p) {
    if (p.down || (state !== 'ready')) return;
    p.down = true; p.el.classList.add('down');
    if (P.every(function (q) { return q.down; })) {
      state = 'holding'; start = performance.now();
      say(target + ' seconds', hidden ? 'Hidden round. Let go when you think the time is up.' : 'Holding. Let go when you think the time is up. Watch the others.');
      timer = setTimeout(function () { P.forEach(release); }, (target * 2 + 5) * 1000);
    }
  }
  function release(p) {
    if (!p.down) return;
    p.down = false;
    if (state !== 'holding' || !hidden) p.el.classList.remove('down');   // a hidden round keeps every pad looking held
    if (state !== 'holding') return;                       // let go before the clock started
    p.held = (performance.now() - start) / 1000;
    if (P.every(function (q) { return q.held !== null; })) { clearTimeout(timer); reveal(); }
  }

  function reveal() {
    state = 'shown'; P.forEach(function (p) { p.el.classList.remove('down'); });
    var off = function (p) { return Math.round(Math.abs(p.held - target) * 100); };
    P.forEach(function (p) { p.place = P.filter(function (q) { return off(q) < off(p); }).length; });
    var close = P.slice().sort(function (a, b) { return off(a) - off(b); })[0];
    if (n > 1) P.forEach(function (p) { if (p.place < 3) { p.medals[p.place]++; p.pts += 3 - p.place; } });
    var firsts = P.filter(function (p) { return p.place === 0; });
    if (n === 1) say(off(close) <= 100 ? 'Medal!' : 'Not quite', 'You held for ' + close.held.toFixed(2) + ' of ' + target + ' seconds. Within one second wins the medal.');
    else say(firsts.length > 1 ? 'A tie!' : close.w.name + ' wins', 'The time was ' + target + ' seconds. Closest wins, over or under.');

    var max = Math.max.apply(null, P.map(function (p) { return p.held; }).concat(target)) * 1.06;
    var bars = $('bars'); bars.textContent = '';
    P.forEach(function (p) {
      var d = document.createElement('div'); d.className = 'bar'; d.style.setProperty('--c', p.w.c);
      d.innerHTML = '<b></b><div class="track"><i></i><u></u></div><span></span>';
      d.children[0].textContent = p.w.name;
      d.children[1].lastChild.style.left = (target / max * 100) + '%';
      var diff = p.held - target;
      d.children[2].textContent = (off(p) / 100).toFixed(2) + (off(p) === 0 ? ' off' : diff < 0 ? ' under' : ' over');
      bars.appendChild(d);
      requestAnimationFrame(function () { requestAnimationFrame(function () { d.children[1].firstChild.style.width = (p.held / max * 100) + '%'; }); });
    });

    var pod = $('podium'); pod.textContent = ''; pod.hidden = n === 1; $('tally').hidden = n === 1;
    if (n > 1) {
      [[1, 74, '#c9ccd6'], [0, 112, '#f5c02c'], [2, 46, '#c97b3d'], [3, 0, 'transparent']].forEach(function (s) {
        var on = P.filter(function (p) { return p.place === s[0]; });
        if (s[0] === 3 && !on.length) return;
        if (s[0] === 2 && n === 2) return;
        var d = document.createElement('div'); d.className = 'step';
        d.innerHTML = '<div class="who"></div><div class="block"></div>';
        on.forEach(function (p) { var i = new Image(); i.src = 'assets/' + p.w.id + '.png'; i.className = 'px'; i.alt = p.w.name; i.width = 64; i.height = 80; d.firstChild.appendChild(i); });
        d.lastChild.style.cssText = 'height:' + s[1] + 'px;background:' + s[2] + (s[1] ? '' : ';padding:0');
        if (s[1]) d.lastChild.textContent = s[0] + 1;
        pod.appendChild(d);
      });
      var body = $('rows'); body.textContent = '';
      P.slice().sort(function (a, b) { return b.pts - a.pts || b.medals[0] - a.medals[0] || b.medals[1] - a.medals[1]; }).forEach(function (p) {
        var tr = document.createElement('tr'); tr.style.setProperty('--c', p.w.c);
        [p.w.name].concat(p.medals, p.pts).forEach(function (v) { var td = document.createElement('td'); td.textContent = v; tr.appendChild(td); });
        body.appendChild(tr);
      });
    }
    pads.hidden = true; out.hidden = false; go.hidden = false; go.textContent = 'Another time';
  }

  go.addEventListener('click', function () { round(); go.blur(); });
  $('seats').addEventListener('click', function (e) { var b = e.target.closest('button'); if (b) { seat(+b.dataset.n); b.blur(); } });
  function player(e) {
    if (e.ctrlKey || e.metaKey || e.altKey) return null;
    var i = KEYS[n].indexOf(e.key.toLowerCase());
    return i < 0 ? null : P[i];
  }
  document.addEventListener('keydown', function (e) {
    if (state !== 'ready' && state !== 'holding') return;
    var p = player(e);
    if (p) { e.preventDefault(); if (!e.repeat) press(p); }
  });
  document.addEventListener('keyup', function (e) { var p = player(e); if (p && p.down) { e.preventDefault(); release(p); } });
  window.addEventListener('blur', function () {            // keys let go elsewhere are never heard: start the round again
    if (state === 'holding' || state === 'ready') { clearTimeout(timer); seatKeep(); }
  });
  function seatKeep() {
    state = 'idle'; P.forEach(function (p) { p.down = false; p.held = null; p.el.classList.remove('down'); });
    go.hidden = false; go.textContent = 'Give us a time'; say('Hold it', 'The page lost the keys, so that round does not count.');
  }
  seat(2);

  /* the bag */
  var MIX = {
    assorted: ['hold', 'many', 'potato', 'shoot', 'duck', 'sack', 'catch', 'stack', 'copy', 'doors', 'together', 'outbid'],
    one: ['hold', 'many', 'potato', 'shoot', 'duck', 'stack', 'doors', 'together'], heads: ['hold', 'many', 'copy', 'doors', 'outbid'], hands: ['duck', 'sack', 'catch', 'stack']
  };
  var bins = Array.prototype.slice.call($('bins').children), rounds = 10;
  function chosen() { return bins.filter(function (b) { return b.getAttribute('aria-pressed') === 'true'; }).map(function (b) { return b.dataset.g; }); }
  function show() {
    var c = chosen(), key = c.join();
    Array.prototype.forEach.call($('mixes').querySelectorAll('button'), function (b) { b.setAttribute('aria-pressed', String(MIX[b.dataset.m].join() === key)); });
    Array.prototype.forEach.call($('rounds').querySelectorAll('button'), function (b) { b.setAttribute('aria-pressed', String(+b.dataset.r === rounds)); });
    var mins = Math.max(1, Math.round(rounds * 35 / 60));
    $('sum').textContent = !c.length ? 'The bag is empty. Put at least one game in it.'
      : c.length + (c.length === 1 ? ' kind' : ' kinds') + ' in the bag, ' + rounds + ' games to play: about ' + mins + (mins === 1 ? ' minute' : ' minutes') + ' with a podium after each. '
      + (c.length === 1 ? 'The same one every time.' : c.length < rounds ? 'Some come up more than once, never twice in a row.' : 'Nothing comes up twice.');
  }
  $('bins').addEventListener('click', function (e) { var b = e.target.closest('button'); if (!b) return; b.setAttribute('aria-pressed', String(b.getAttribute('aria-pressed') !== 'true')); show(); });
  $('mixes').addEventListener('click', function (e) { var b = e.target.closest('button'); if (!b) return; bins.forEach(function (x) { x.setAttribute('aria-pressed', String(MIX[b.dataset.m].indexOf(x.dataset.g) >= 0)); }); show(); });
  $('rounds').addEventListener('click', function (e) { var b = e.target.closest('button'); if (!b) return; rounds = +b.dataset.r; show(); });
  show();
}());
