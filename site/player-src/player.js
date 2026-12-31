// The Pick & Mix player: 6502.ts's embeddable emulator, Stellerator (MIT,
// Christian Speckner and contributors), with the console's switches as page
// buttons. Taken from County Seat's site/player-src, which goes back to Long
// Haul's, Wake Diver's and Deep Six's. Built into ../player/player.js by
// `npm run build`.
//
//   PickMixPlayer.mount({ canvas, rom: 'pick-and-mix.a26', worker: 'player/worker.js', keys: element })
//   -> { start(), press(name, down), reset(down), select(down), sound(on), resize(), stop() }
//
// Two joysticks on one keyboard: the arrows and Space, and I J K L with F or B.
// press() is for buttons on the page, so two people can share a phone.
import * as stelleratorModule from '6502.ts/lib/web/embedded/stellerator/Stellerator';
import * as keyboardModule from '6502.ts/lib/web/stella/driver/KeyboardIO';

// The modules are CommonJS and bundlers wrap their exports in different ways.
function unwrap(m, name) {
  let v = m;
  while (v && typeof v !== 'function' && name in v) v = v[name];
  while (v && typeof v !== 'function' && 'default' in v) v = v.default;
  return v;
}
const Stellerator = unwrap(stelleratorModule, 'Stellerator');
const KeyboardIO = unwrap(keyboardModule, 'KeyboardIO');
KeyboardIO.defaultMappings.push({ action: 11, spec: 70 });     // F is the right joystick's button, as in Stella

const VOLUME = 0.5;     // Stellerator's own default
const KEYS = { left: 37, up: 38, right: 39, down: 40, fire: 32, fire2: 70 };

function mount({ canvas, rom, worker, keys }) {
  const s = new Stellerator(canvas, worker, {
    keyboardTarget: keys,
    fullscreenViaKeyboard: false,
    pauseViaKeyboard: false,
    resetViaKeyboard: false,
    enableGamepad: true,
    enableTouch: false,
    paddleViaMouse: false,
    tvEmulation: 'composite',
    scalingMode: 'qis',
    phosphorLevel: 0.3,
    scanlineLevel: 0.15,
    volume: VOLUME,
  });
  const panel = () => s.getControlPanel();
  let bytes = null;
  return {
    async start() {
      if (!bytes) {
        const r = await fetch(rom, { cache: 'no-cache' });
        if (!r.ok) throw new Error(`Could not load ${rom}: ${r.status}`);
        bytes = new Uint8Array(await r.arrayBuffer());
      }
      const state = await s.run(bytes, 'ntsc', { cartridgeType: 'bankswitch_64k_EF', emulatePaddles: false });      // or the game would find paddles that nobody has
      if (state === 'error') throw s.lastError() || new Error('The emulator could not start the game.');
      s.resize();
    },
    press(name, down) {
      const e = new Event(down ? 'keydown' : 'keyup', { cancelable: true });
      Object.defineProperty(e, 'keyCode', { value: KEYS[name] });
      keys.dispatchEvent(e);
    },
    // RESET and SELECT are buttons: held while down.
    reset(down) { panel().reset().toggle(down); },
    select(down) { panel().select().toggle(down); },
    // Sound off sets the volume to nothing; the game plays on as before.
    sound(on) { s.setVolume(on ? VOLUME : 0); },
    resize() { s.resize(); },
    async stop() { await s.stop(); },
  };
}

window.PickMixPlayer = { mount };
