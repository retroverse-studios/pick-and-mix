// Switches the cartridge on in the page, and gives it buttons for people without a keyboard.
(function () {
  'use strict';
  var $ = function (id) { return document.getElementById(id); };
  var screen = $('screen'), power = $('power'), note = $('status');
  var held = ['fire1', 'fire2', 'left', 'right', 'up', 'down', 'reset', 'select'];
  if (!window.PickMixPlayer) {            // the player's script did not arrive
    power.disabled = true;
    note.textContent = 'The player did not load. Reload the page to try again.';
    return;
  }
  var player = window.PickMixPlayer.mount({ canvas: $('tv'), rom: 'pick-and-mix.a26', worker: 'player/worker.js', keys: screen });
  power.addEventListener('click', function () {
    power.disabled = true;
    note.textContent = 'Loading...';
    player.start().then(function () {
      $('cover').hidden = true;
      held.forEach(function (id) { $(id).disabled = false; });
      screen.focus({ preventScroll: true });
    }).catch(function (e) {
      power.disabled = false;
      note.textContent = 'The emulator could not start: ' + e.message;
    });
  });
  // A button is held for as long as it is down, and for a tenth of a second at least,
  // because the game looks once a frame. Two people can hold two buttons on one phone.
  held.forEach(function (id) {
    var button = $(id), since = 0, isDown = false;
    function press(on) {
      if (id === 'reset') player.reset(on);
      else if (id === 'select') player.select(on);
      else player.press(id === 'fire1' ? 'fire' : id, on);
    }
    function down(e) {
      e.preventDefault();
      if (isDown || button.disabled) return;
      isDown = true; since = Date.now(); button.classList.add('down'); press(true);
      if (e.pointerId !== undefined) button.setPointerCapture(e.pointerId);
    }
    function up() {
      if (!isDown) return;
      isDown = false; button.classList.remove('down');
      setTimeout(function () { if (!isDown) press(false); }, Math.max(0, 100 - (Date.now() - since)));
    }
    button.addEventListener('pointerdown', down);
    button.addEventListener('pointerup', function () { up(); screen.focus({ preventScroll: true }); });
    button.addEventListener('pointercancel', up);
    button.addEventListener('contextmenu', function (e) { e.preventDefault(); });
    button.addEventListener('keydown', function (e) { if (e.key === ' ' || e.key === 'Enter') down(e); });
    button.addEventListener('keyup', up);
    button.addEventListener('blur', up);
  });
  var soundOn = true;
  $('sound').addEventListener('click', function () {
    soundOn = !soundOn;
    player.sound(soundOn);
    $('sound').textContent = soundOn ? 'Sound on' : 'Sound off';
    screen.focus({ preventScroll: true });
  });
  // The arrow keys and Space must not scroll the page while the game has them.
  screen.addEventListener('keydown', function (e) {
    if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', ' '].indexOf(e.key) !== -1) e.preventDefault();
  });
  window.addEventListener('resize', function () { player.resize(); });
  // ?on switches on without a click, for checking the page.
  if (/[?&]on\b/.test(location.search)) power.click();
})();
