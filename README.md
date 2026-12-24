# Pick & Mix

A party game for the **Atari 2600**. Two to four people, a bag of small games of about 20 seconds each, and a podium after every one. Fill the bag yourselves, or take one that is ready made.

**[The game's page](https://pick-and-mix.retroverse.studio/)**, where you can try the first mini-game with your friends, as a sketch in the browser.

One cartridge, two ways to play:

- **Party.** Everyone plays every mini-game at once, one after another. Gold, silver and bronze after each, and a medal table.
- **Board.** Roll, move, and play what you land on. The same mini-games, another way round.

It is meant to work with two joysticks, two sets of paddles, or four joysticks on a Quadtari.

**Status, 2026-12-24:** a specification, a list of mini-games, and a sketch of *Hold it* on the web page. The test cartridge has *Hold it*, *How many?*, *Hot potato*, *Shoot-out* and *Duck shoot* for two players, from joining in to the medal table.

## Read

| File | What |
| --- | --- |
| [`SPEC.md`](SPEC.md) | The two ways to play, the podium, the medal table and the controllers: what is decided, what is proposed |
| [`MINI-GAMES.md`](MINI-GAMES.md) | The list of mini-games, to be worked through one at a time |
| [`PRIOR-ART.md`](PRIOR-ART.md) | The games this one learns from |
| [`cart/`](cart/) | The cartridge, in 6507 assembly. `sh tools/cart.sh` builds `build/pick-and-mix.a26` with [dasm](https://dasm-assembler.github.io/), and `sh tools/cart.sh check` plays it without a window, with the [6502.ts](https://github.com/6502ts/6502.ts) emulator |
| [`site/`](site/) | The web page. `sh tools/site.sh` draws its pictures and makes pages from these documents, with the studio's [landing kit](https://github.com/retroverse-studios/landing-kit) |
| [`JOURNAL.md`](JOURNAL.md) | How it came about, step by step |
| [`AI-USE.md`](AI-USE.md) | Which parts generative AI models made, what Michael did, and how the work is checked |

## Who made this, and how

I have followed the Atari 2600 scene for years and I am not an expert on this machine. The people credited in [`PRIOR-ART.md`](PRIOR-ART.md) are. The documents, pictures and web page here were made by generative AI models under my direction. I brought the idea and most of the first mini-games, and I choose what the game is. [`AI-USE.md`](AI-USE.md) has the details.

## Licence

Code under the MIT licence ([`LICENSE`](LICENSE)). Documents and pictures under CC BY-NC-SA 4.0 ([`LICENSE-DOCS`](LICENSE-DOCS)).
