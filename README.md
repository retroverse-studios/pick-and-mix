# Pick & Mix

A party game for the **Atari 2600**. Two to four people, a bag of small games of about 20 seconds each, and a podium after every one. Fill the bag yourselves, or take one that is ready made.

**[Play the early build in your browser](https://pick-and-mix.retroverse.studio/)**, or [download the ROM](site/pick-and-mix.a26) (64K, type EFSC) for Stella or a cartridge of your own. [The manual](MANUAL.md) has the rules, and [the guide](EIGHT-PARTIES.md) has hints for every game and eight parties from start to finish. After a party, a QR code on the screen opens [the winner's certificate](https://reports.retroverse.studio/pick-and-mix/samples.html) on a phone.

![Four painted sweets on a winners' podium in an old sweet shop](site/assets/hero.jpg)

One cartridge, two ways to play:

- **Party.** Everyone plays every mini-game at once, one after another. Gold, silver and bronze after each, and a medal table.
- **Board.** Roll, move, and play what you land on: alone against a target, a duel, or a game for everyone.

It works with two joysticks, shared if there are more of you, with four joysticks on a Quadtari, with one or two pairs of paddles, or with one joystick or paddle passed round.

**Status, 2026-12-29:** an early build is out. It has all twelve mini-games for one to four players, from joining in to the medal table. Take one of four ready-made bags, fill your own, or stay with a single game, and play 3, 5, 10 or 15 rounds. With four, seven of the games are for everyone together, and the other five are played by one pair and then the other. The board has turns, a die and three kinds of square, for one to four players.

## Read

| File | What |
| --- | --- |
| [`MANUAL.md`](MANUAL.md) | How to play the early build |
| [`EIGHT-PARTIES.md`](EIGHT-PARTIES.md) | Hints with the numbers behind them, and eight parties played on the cartridge by its computer players |
| [`SPEC.md`](SPEC.md) | The two ways to play, the podium, the medal table and the controllers: what is decided, what is proposed |
| [`MINI-GAMES.md`](MINI-GAMES.md) | The list of mini-games, to be worked through one at a time |
| [`PRIOR-ART.md`](PRIOR-ART.md) | The games this one learns from |
| [`cart/`](cart/) | The cartridge, in 6507 assembly. `sh tools/cart.sh` builds `build/pick-and-mix.a26` with [dasm](https://dasm-assembler.github.io/), and `sh tools/cart.sh check` plays it without a window, with the [6502.ts](https://github.com/6502ts/6502.ts) emulator |
| [`site/`](site/) | The web page. `sh tools/site.sh` draws its pictures and makes pages from these documents, with the studio's [landing kit](https://github.com/retroverse-studios/landing-kit) |
| [`art/`](art/) | The paintings and the words they came from. `python3 tools/compose_print.py site/print` makes the box, labels and poster |
| [`JOURNAL.md`](JOURNAL.md) | How it came about, step by step |
| [`AI-USE.md`](AI-USE.md) | Which parts generative AI models made, what Michael did, and how the work is checked |

## Who made this, and how

I have followed the Atari 2600 scene for years and I am not an expert on this machine. The people credited in [`PRIOR-ART.md`](PRIOR-ART.md) are. The cartridge, documents, paintings, trailer and web page here were made by generative AI models under my direction. I brought the idea and most of the first mini-games, and I choose what the game is. [`AI-USE.md`](AI-USE.md) has the details.

## Licence

Code under the MIT licence ([`LICENSE`](LICENSE)). Documents and pictures under CC BY-NC-SA 4.0 ([`LICENSE-DOCS`](LICENSE-DOCS)).
