# How AI was used to make Pick & Mix

Some people in the Atari 2600 scene would rather not play or support games made with AI. This page is here so they can decide with the facts in front of them. It will be updated as the game is built.

## Where the project is

A specification and a [web page](https://pick-and-mix.retroverse.studio/), started on 2026-12-22. The page has a sketch of one mini-game that runs in the browser. The cartridge, its art and its sound have not been started.

## What generative AI models did

- **Design.** Wrote the specification, the list of mini-games, the prior-art list, the journal and the README. Proposed the rule that every mini-game uses left, right and one button or less, the medal points, the kinds of square on the board, and some of the mini-games. [`MINI-GAMES.md`](MINI-GAMES.md) marks which ones are mine.
- **Name.** Proposed Pick & Mix, among others.
- **Web page.** Wrote the page, its words and the browser sketch of *Hold it*, and drew the pictures dot by dot in a script.
- **Research.** Searched for earlier games of this kind, and read the Stella emulator's source to learn how a program can tell which controllers are plugged in.

More than one model may be used as the work goes on.

## What I did

I brought the idea: a party game for the 2600 with a board, mini-games and badges to win, with small games in the manner of the *Game & Watch* series. I chose generic mini-games over ones tied to our other games. The shoot-out, the duck shoot, hacky sack, hot potato, guessing a time by holding the button, and counting a shape that is only named afterwards are mine. So are the podium after each game, the medals and the tally. I decided that the party and the board are one cartridge with the same mini-games, and that it should take joysticks, paddles or a Quadtari. I chose the name, and asked that players choose which games they play and how many, with some ready-made choices.

I am a long-time watcher of the 2600 scene who makes things with AI. I am not an expert on this machine. The people credited in [`PRIOR-ART.md`](PRIOR-ART.md) are.

## What AI did not make

The games this one learns from, credited in [`PRIOR-ART.md`](PRIOR-ART.md), the Quadtari, and the [Stella](https://stella-emu.github.io/) emulator.

## How the work is checked

- When there is a cartridge, I will play it in Stella, in the browser, and from a Harmony cartridge on a real Atari 2600, early in the build and again when it is finished. I also have an UnoCart and a Wi-Fi cartridge and plan to test on those.
- I check the work by playing it. I do not review the code line by line; automated checks will do that job, and they will be described here when the first ones are written.
- The web page is checked by a script that plays rounds of *Hold it* for one to four players in a browser, and by the landing kit's check of every link and page.

Mistakes may remain. If you find one, please [open an issue](https://github.com/retroverse-studios/pick-and-mix/issues) or send a pull request.

## The project history

Commits made with a model's help carry a co-author line. Treat the whole of *Pick & Mix* as made with AI help.

More of this kind of work is at [2600.retroverse.studio](https://2600.retroverse.studio/) and [worlds.retroverse.studio](https://worlds.retroverse.studio/), and the way of working is the subject of the book [*Design the Game, Direct the AI*](https://michael-borck.github.io/design-the-game-direct-ai/).
