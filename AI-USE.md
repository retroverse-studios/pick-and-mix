# How AI was used to make Pick & Mix

Some people in the Atari 2600 scene would rather not play or support games made with AI. This page is here so they can decide with the facts in front of them. It will be updated as the game is built.

## Where the project is

The game is complete, as of 2026-12-31. It was started on 2026-12-22, and an early build came out on [its page](https://pick-and-mix.retroverse.studio/) on 2026-12-24, to play in the browser or download. The cartridge has all twelve mini-games, for one to four players. There is a manual, a box, labels and a trailer. The page also has a sketch of *Hold it* for four people.

## What generative AI models did

- **Design.** Wrote the specification, the list of mini-games, the prior-art list, the journal and the README. Proposed the rule that every mini-game uses left, right and one button or less, the medal points, the kinds of square on the board, and some of the mini-games. [`MINI-GAMES.md`](MINI-GAMES.md) marks which ones are mine.
- **Name.** Proposed Pick & Mix, among others.
- **Web page.** Wrote the page, its words and the browser sketch of *Hold it*, and drew its small pictures dot by dot in a script.
- **Cartridge.** Wrote the 6507 assembly, the letters, the sweets and the sounds of the test cartridge, and the program that tests it.
- **Manual.** Wrote it, from the rules in the cartridge.
- **The last page and its code.** Wrote both, on the pattern of the code maker in *Points & Crossings*. The idea of a summary, a QR code and a winner's certificate was Michael's.
- **Guide.** Wrote [the hints and the stories](EIGHT-PARTIES.md), and the programs that worked out the numbers from the cartridge's tables and had it play forty parties by itself. The guide has eight of them. The idea of a guide was Michael's.
- **Paintings.** An image model painted the four sweets on the page, the box, the labels, the two posters, the certificates and in the trailer. [`art/README.md`](art/README.md) has the words it was given. The words on the box, labels and posters are written by a model too, and set by a script.
- **Trailer.** Wrote its words, spoke them, composed its music and cut it, with [Trailerwright](https://trailerwright.retroverse.studio/). The game footage is the cartridge running in an emulator. A program holds the left joystick and the cartridge's own computer player has the right.
- **Research.** Searched for earlier games of this kind, and read the Stella emulator's source to learn how a program can tell which controllers are plugged in.

More than one model may be used as the work goes on.

## What I did

I brought the idea: a party game for the 2600 with a board, mini-games and badges to win, with small games in the manner of the *Game & Watch* series. I chose generic mini-games over ones tied to our other games. The shoot-out, the duck shoot, hacky sack, hot potato, guessing a time by holding the button, and counting a shape that is only named afterwards are mine. So are the podium after each game, the medals and the tally. I decided that the party and the board are one cartridge with the same mini-games, and that it should take joysticks, paddles or a Quadtari. Passing one joystick round was my idea, and so was leaving out *Copy me*, with a message, when paddles are plugged in. I asked for a poster for each way to play. I chose the name, and asked that players choose which games they play and how many, with some ready-made choices.

I am a long-time watcher of the 2600 scene who makes things with AI. I am not an expert on this machine. The people credited in [`PRIOR-ART.md`](PRIOR-ART.md) are.

## The song

*What's in the Bag?*, the song on the game's page, is not in the cartridge. Generative AI models wrote its words, from the game's plan, its list of mini-games and its README, and made its music and singing. Michael Borck picked it by ear from three takes. [How the song was made](https://third-voice.retroverse.studio/making-of.html) is told in the Third Voice project, which keeps a song for each game.

## What AI did not make

The games this one learns from, credited in [`PRIOR-ART.md`](PRIOR-ART.md), the Quadtari, the [dasm](https://dasm-assembler.github.io/) assembler, the [6502.ts](https://github.com/6502ts/6502.ts) emulator that the tests and the player on the web page run on, and the [Stella](https://stella-emu.github.io/) emulator.

## How the work is checked

- I will play the cartridge in Stella, in the browser, and from a Harmony cartridge on a real Atari 2600, early in the build and again when it is finished. The paddles have only been tried in an emulator so far, and I will try them on the console next. I also have an UnoCart and a Wi-Fi cartridge and plan to test on those.
- I check the work by playing it. I do not review the code line by line; the automated checks below do that job.
- The cartridge is checked by a program that plays it with two joysticks, four on an imitation Quadtari, or imitation paddles, and no window: every game in one party, 192 parties dealt out of ready-made and home-made bags to see that the shuffle is fair, a bag filled by hand with both sticks, close calls to a sixtieth of a second, ties, going over, how many shapes fall and are counted back, five bangs of *Hot potato*, *Shoot-out* with early presses and ties, whether both players get the same ducks in *Duck shoot* and the same drops in *Catch*, where every block lands in *Stack*, every tune of *Copy me*, the doors, the jars and the guesses, the three levels, the computer's seat and the RESET switch. It plays every game with four people, on shared sticks, on a Quadtari in one port and in both, and with three people, and works out the places, medals and points for itself to compare. It does the same with one pair of paddles, two pairs, and a pair beside a joystick or a Quadtari, and plays whole boards with them. It also checks that every TV frame has 262 lines.
- The code at the end of a party is read off the picture by a QR reader, not by our own program, and compared with the cartridge's memory: 35 parties, with every kind of controller.
- The web page is checked by a script that plays the cartridge in a browser, with the keys and with the buttons on a phone-sized screen, and plays rounds of *Hold it* for one to four players in a browser, and by the landing kit's check of every link and page.

Mistakes may remain. If you find one, please [open an issue](https://github.com/retroverse-studios/pick-and-mix/issues) or send a pull request.

## The project history

Commits made with a model's help carry a co-author line. Treat the whole of *Pick & Mix* as made with AI help.

More of this kind of work is at [2600.retroverse.studio](https://2600.retroverse.studio/) and [worlds.retroverse.studio](https://worlds.retroverse.studio/), and the way of working is the subject of the book [*Design the Game, Direct the AI*](https://michael-borck.github.io/design-the-game-direct-ai/).
