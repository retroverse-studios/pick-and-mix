# Pick & Mix: the plan

Written 2026-12-22. **Decided** means Michael said so. **Proposed** means a suggestion waiting for his word. **Built** is not used yet.

## The game in one paragraph

Decided: one cartridge for two to four players, with a choice of **Party** or **Board** on the title screen. Both use the same mini-games. A podium follows each one, and a tally of medals decides the winner.

## Party

- Decided: no board. Everyone plays at once, through a series of mini-games.
- Proposed: the last game is worth double.

## Filling the bag

Decided: the players choose which mini-games they play and how many, and there are ready-made choices for people who want to start at once.

**On the cartridge since 2026-12-25:** the four ready-made bags, each game on its own, and how many games. They are chosen on the title, with the level: up and down move between the three settings, left and right change the one that is lit. YOUR MIX came on 2026-12-29. The names are proposed.

**Which games?**

| Bag | What is in it | For |
| --- | --- | --- |
| **ASSORTED** | Everything | The one it starts on, so fire twice starts a party |
| **ONE BUTTON** | Hold it, How many?, Hot potato, Shoot-out, Duck shoot, Stack, Secret doors, All together | New players, and four people on two joysticks |
| **HEADS** | Hold it, How many?, Copy me, Secret doors, Outbid | Watching, counting and guessing |
| **HANDS** | Duck shoot, Hacky sack, Catch, Stack | Quick fingers |
| **YOUR MIX** | You tick them | Everyone else |

**How many?** 3, 5, 10 or 15. It starts at 10. Ten takes about six minutes, at 35 seconds a game with its podium.

- Built: YOUR MIX is a shelf with a place for each mini-game. The lolly walks along it with left and right, and the button puts the game above it in the bag or takes it out, so it can work with a paddle too. The last place is DONE. Pressing on YOUR MIX on the title opens it, and whoever presses DONE has joined in. It starts empty.
- Built: the first game out is never the last one of the party before. *Hold it* is a plain round if it is the first game, and any of its three kinds after that. *How many?* has more shapes in some rounds than in others in the same way.
- The bag is shuffled and played through. If you asked for more games than are in it, it is shuffled again, and nothing comes twice in a row.
- It remembers your mix until the console is switched off.
- A bag needs at least one game. A game that will not work with what is plugged in is shown but cannot be ticked.

## Board

- Decided: roll, move, play what you land on.
- **One to four players.** The computer takes empty seats, so one person plays against the computer's sweets. Whoever has the most points at the end wins, with the same points as the party: 3, 2 and 1.
- **A turn:** press to stop the dice, your sweet walks round the shelf, and you play the square it lands on.
- **Three kinds of square** (Michael said yes, 2026-12-29):
  - *Alone:* beat a target, and win 3 points. Nobody else plays.
  - *Duel:* pick a rival. The winner has 3 points.
  - *Everyone:* a game for all, with a podium, as in the party.
- **A short loop,** 15 to 20 minutes.
- **One joystick is enough**, because the turns go round. If the two in a duel share a stick, they have a turn each.

Built on 2026-12-29:

- PARTY or BOARD is the fifth setting on the title. How many games becomes turns each: 3, 4, 6 or 8.
- Ten squares: three for everyone, three duels and four alone. Three rows of colours show which is which, yellow, red and blue. Each sweet has a shelf of its own under them, with the points at the end, so all four can stand on the same square and nothing flickers.
- *Everyone* takes the next game out of the bag. *Duel* and *Alone* take one of the five that two strips or one can play: *Duck shoot*, *Hacky sack*, *Catch*, *Stack* and *Copy me*, at half length.
- A level duel gives 1 point each. A level finish goes to whoever has more golds, and then to one more game for everyone.
- A computer's duel with a computer, and a computer's *Alone* square, are over at once. In the board and with four in a party, a pair of two computers is not played out either.
- Proposed, not built: *Hold it*, *How many?* and *Shoot-out* on *Alone* squares, and a jar or a paper bag on the shelf that does something odd.

## The podium

Decided: there is one after each game, as a short cut scene. Proposed, in about five seconds:

1. The screen goes dark. A drum roll.
2. The three steps rise out of the ground, bronze, then silver, then gold.
3. The players hop up in the same order, so the winner comes last.
4. The medal drops on the winner, with a fanfare of four or five notes. The winner jumps. Fourth place stands beside the steps and claps.
5. Straight on to the medal table.

- Fire skips it at any point.
- **Ties** share a step. After two golds the next medal is bronze, as at the Olympics.
- **Nobody did it:** if everyone is out, the steps rise, stay empty, and sink again to a sad tune. No medals.
- **Two players:** gold and silver only. The bronze step stays down.
- **The final podium** is longer: taller steps, a full tune, and the colours of the winner filling the sky.

To test: three figures in three colours side by side. The 2600 has two sprites, each one colour to a line, so either the colour changes part way across the line or the figures flicker. The steps themselves are playfield and cost little.

## The medal table

Decided: a tally is kept and shown. Proposed:

```
          GOLD  SILVER  BRONZE   POINTS
RED         2      1       0        8
BLUE        1      1       1        6
GREEN       1      0       2        5
YELLOW      0      2       1        5
                             GAME 4 OF 10
```

- Gold 3, silver 2, bronze 1.
- One row for each player, in that player's colour. Rows are stacked, so each has the line to itself, which suits the machine.
- The new medal slides into its row and the points count up. If someone overtakes, the two rows change places.
- Equal points: more golds is ahead, then more silvers. Still equal at the end: one round of *Hold it* between them.

## Controllers

Decided: two joysticks, two sets of paddles, or a Quadtari, for two to four players. Chosen in the options menu or found by the cartridge.

Proposed: **both.** The cartridge looks for itself and shows what it found. The options screen can overrule it.

### What it can tell

From Stella's source for the Quadtari and the paddle ports (`QuadTari.cxx`, `TIA.cxx`) and the *Stella Programmer's Guide*, read on 2026-12-22. This is worked out on paper and has to be tried on a real console.

| Plugged in, left port | INPT0 | INPT1 |
| --- | --- | --- |
| Joystick | never goes high | never goes high |
| Quadtari | never goes high | high straight away |
| Paddles | high after a wait set by the first knob | high after a wait set by the second knob |

The right port is the same with INPT2 and INPT3. Built on 2026-12-31: the title looks at the top of the picture, just after the circuits are let go, and again at the bottom. Low and then high is a pair of paddles. A paddle turned right round to the left takes longer than a frame, so it is not seen until it is turned back a little. A push up or down, or a joystick's button, says that it was a joystick after all.

### How each is read

- **Quadtari.** Bit 7 of VBLANK picks the pair: 0 for the first stick in each port, 1 for the second. Wait at least a line after changing it.
- **Paddles.** The same bit empties the paddle circuits, and the wait until each fills is the position. Built: no game watches more than two at once, and most watch one. In *Outbid* the circuits are emptied every other picture, so a knob has two pictures to answer in and twice the turn. The four buttons are on SWCHA.
- **Not together.** Stella supports only the buttons of paddles behind a Quadtari, so paddles go straight in the console.
- **Who sits where.** A pair in the left port is Lolly and Toffee, because two people who want to play each other have one pair. The right port is then Jelly and Allsort. A pair in the right port alone is Toffee and Allsort, and the left stick is Lolly.
- **In Stella** the emulator decides what is plugged in, by looking for the text `QUADTARI` or for paddle code in the ROM. One ROM can only be guessed one way, so the manual must say how to choose the others.

### How many are playing

Built on 2026-12-29: **press your button to join.** Your sweet lights up, and that is the count. The computer takes empty seats. With three people it plays the fourth.

- **On a Quadtari** all four sticks join with their own buttons. The cartridge finds a Quadtari in either port, or both, while the title is up.
- **Two to a stick:** once you are in, push your stick up and a friend joins on it. Push down to take that back. A second press of the button does nothing, so that somebody who mashes it does not bring in a player who is not there.
- **On paddles** each button joins its own sweet. Nobody shares a paddle.
- **What the cartridge can tell.** It can tell a Quadtari, a joystick and a pair of paddles apart, by the table above. It cannot tell a joystick from an empty port, because a joystick nobody is touching looks like nothing at all. That does not matter: a seat is taken by pressing its button.
- **Paddles and *Copy me*.** It cannot go in YOUR MIX, is left out of the ready-made bags and the board, and cannot be started by itself while any paddle is plugged in. The message is STICKS ONLY: NEEDS A STICK is a letter too long for a line. Asked for by Michael on 2026-12-29, built on 2026-12-31.

### One joystick, passed round

Michael, 2026-12-29: with one controller, take turns and hand it on, and show the results when everybody has played. Where a game needs the others, let the computer play them. It may drag, so it is an option, not the usual way.

Built on 2026-12-29. On the title, push down three times for the joystick setting and right for ONE JOYSTICK. It starts as OWN JOYSTICK. The first person presses the button, and a push up seats each friend. The name of whoever is next comes up, and it waits for their button. The computer has the empty seats, so all four sweets always play. One person alone plays the computer, as before.

| Game | Passed round |
| --- | --- |
| Hold it, How many? | A turn each, with no result. Then everybody's together. In *How many?* you all watch the same shapes fall first |
| Secret doors | A turn each to tap, while the rest look away. Then the doors open for everybody. Three goes |
| Hot potato | The joystick is the potato. Press, and hand it over while the fuse burns |
| Shoot-out | Each of you alone against the bell, twice. The two times are averaged, in hundredths of a second, and too early counts as 99. The quickest wins |
| Duck shoot, Hacky sack, Catch, Stack, Copy me | A turn each, about half as long as usual. The computer's players each keep somebody company. When there are none left, you play alone. The ducks are the same for everybody. Drops, sacks and tunes are not |
| Outbid | As it is now, but the time for a guess starts when the stick is touched |
| All together | Each of you has a turn at a jar with the computer's players pouring too, because it needs more than one at a time. Two jars each |

### What the controllers allow

- **Four players at most.** The console has two ports. A Quadtari puts two joysticks on a port, and a pair of paddles is two controllers on one port.
- **A pair of paddles in one port and a joystick or a Quadtari in the other** can be read together. Paddles behind a Quadtari cannot be counted on.
- **A joystick** has left, right, up, down and a button. **A paddle** has a knob and a button.
- **Eight games need only a button**, so any controller will do: the ones in the ONE BUTTON bag. *Hacky sack*, *Catch* and *Outbid* use a knob, and so do aiming in *Hot potato* and choosing a rival on the board. *Copy me* needs four directions, so it is left out for paddles.
- **Three places on one knob** are wide on purpose. The middle one is about a quarter of the turn, so that it can be found without looking at your hand.
- **Two people sharing a joystick** can play at the same moment only where a button is enough. One has the button and the other has the lever.

### Four at once, or in pairs

Built on 2026-12-29.

1. **All four at once** where a button is enough: *Hold it*, *How many?*, *Hot potato*, *Shoot-out*, *Secret doors* and *All together*. On a shared stick, one has the button, and any push of the lever is the friend's press.
2. **One after another:** *Outbid*. The one whose turn it is has the whole stick.
3. **In pairs** for the other five, which are drawn for two. Lolly and Toffee play, then Jelly and Allsort, and the four results are put together. Nothing is given away in between. The sticks change hands once a game, because the pair who have them start the next one.

## Rules for every mini-game

- Proposed: left, right and one button, or less. One line of words explains it.
- Proposed: about 20 seconds. *Hold it* can run to 30.
- No scores to learn: who did best is plain from the picture.
- NTSC counts 60 frames a second and PAL about 50, so times are set for each.

## Options

Every console switch the game uses also has a place on the options screen, and the switches keep working.

- Controllers: found / joysticks / paddles / Quadtari
- Computer players: off / easy / normal / hard
- Podium: full / short

## Level

One setting for the whole party: **EASY, NORMAL or HARD** (M, 2026-12-23, after playing *How many?* and finding it a little fast). It starts at Normal, and every mini-game says what it changes.

| Game | Easy | Normal | Hard |
| --- | --- | --- | --- |
| Hold it | 5 to 15 seconds | 5 to 30 seconds | 15 to 30 seconds |
| How many?, places for shapes in the first, second and later rounds | 16, 20, 24, all slow | 20, 24, then 28 a little faster | 24, then 28 a little faster, then 40 fast |
| Hot potato, length of the fuse | 4 to 8 seconds, ticking almost evenly | 3 to 7 seconds, uneven | 2 to 6 seconds, very uneven |
| Hot potato, wait before you can pass | a quarter of a second | half | three quarters |
| Shoot-out, false bells | about 1 draw in 8 | 1 in 3 | 1 in 2 |
| Shoot-out, the computer presses after | about half a second | a bit under | about a third |
| Duck shoot | slow ducks | a little faster | fast ducks, and a computer that aims well |
| Hacky sack | slow sacks; the second after 13 seconds, the third after 21 | 9 and 17 seconds | fast sacks, after 4 and 9 seconds |
| Catch | slow | a third faster | faster again |
| Stack | slow swing | faster | faster again |
| Copy me | 2 to 7 notes | 3 to 8 | 4 to 9, played quickly |
| Secret doors, time to pick | under 4 seconds | under 3 | under 2 |
| All together | the jar tips late, after a long wobble | sooner | soonest, with little warning |
| Outbid | up to 6 rows of sweets | up to 8 | up to 14, and less time to look |

## First test

Built so far (2026-12-29): one to four players, joining, *Hold it*, *How many?*, *Hot potato*, *Shoot-out*, *Duck shoot*, *Hacky sack*, *Catch*, *Stack*, *Copy me*, *Secret doors*, *All together* and *Outbid*, the podium, the medal table and a champion after 3, 5, 10 or 15 games out of a ready-made bag or your own. The bag, the number and the level are chosen on the title. The SELECT switch is the next bag. The other two settings are one joystick passed round, and party or board. If only one person joins a party, the computer takes the other seat after five seconds.

It is a 64K cartridge with 128 bytes of extra memory (type EFSC, no processor of its own) in sixteen parts of 4K: three for pictures, four for rules and sounds, one for words, one for games taken in turns, one for the board, one for the paddles, one for the last page of a party and one for its QR code. Three are empty. The parts are swapped during every frame. The console's own memory has 13 bytes left, of which the program uses up to 10 while it runs, and the extra memory is full. So there is plenty of room for more games, and hardly any for them to remember things in.

Stella plays the type. Harmony's 1.06 firmware added it, together with support for the Encore, and the UnoCart's manual lists it. Neither has been tried yet with this cartridge.

## Open

1. The look. Proposed: the four players are sweets (a red lolly, a blue toffee, a green jelly baby and a yellow allsort), the mini-games come out of a paper bag, and the board is a shelf of sweet jars.
2. Cartridge size and type. No ARM chip. Measure after the first test.
3. The names of the bags.
4. **The certificate and the report.** Asked for on 2026-12-25, and again on 2026-12-31 as a report or a winner's certificate. It is both, on one page of the [report site](https://reports.retroverse.studio/pick-and-mix/), which is made. The cartridge's part is built in `cart/`, and waits for a phone to read it before it goes on the page: after CHAMPION, push right for everybody's medals, and right again for a QR code. Left goes back, and the button still goes to the title. With paddles, which cannot be pushed, the button turns the pages. What the code holds is in `tools/report.py`. How the lead changed from game to game is left out, because the 128 bytes of extra memory are full.
