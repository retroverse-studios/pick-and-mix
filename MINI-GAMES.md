# Mini-games

To be worked through one at a time. **M** is Michael's idea. The rest are suggestions.

**Stage:** *idea*, then *agreed* (the rules below are settled), *built*, *played*, *in* or *out*.

| # | Game | In one line | Needs | Works alone on the board? | Stage |
| --- | --- | --- | --- | --- | --- |
| 1 | **Hold it** (M) | Hold the button for the time shown, with no clock | One press | Yes: get within a second | built |
| 2 | **How many?** (M) | Shapes fall, then it asks how many there were of one | One press (tap it in) | Yes: exactly right | built |
| 3 | **Hot potato** (M) | Pass it on before the fuse runs out | One press | No | built |
| 4 | **Shoot-out** (M) | Wait for the bell, then press first | One press | Against the computer | built |
| 5 | **Duck shoot** (M) | Ducks cross, your gun stays still | One press | Yes: hit a number | built |
| 6 | **Hacky sack** (M) | Get under it and kick | Left, right, button | Yes: keep it up | built |
| 7 | **Catch** | Sweets drop from a ledge; dodge the odd brick | Left, right | Yes: catch a number | built |
| 8 | **Stack** | Drop a swinging block on the pile | One press | Yes: reach a height | built |
| 9 | **Copy me** | A tune grows by one note each time | Left, right, button | Yes: reach a length | built |
| 10 | **Secret doors** | Pick a door that nobody else picks | One press (tap it in) | No | built |
| 11 | **All together** | Take sweets from one jar, but don't tip it over | One press | No | built |
| 12 | **Outbid** (name to come) | Guess in turn, seeing the guesses before yours, like *The Price Is Right* | Up, down, button | No | built |

The one-press games come first: four people can play them on two joysticks (see Controllers in [`SPEC.md`](SPEC.md)).

## 1. Hold it

The screen says a time: **12 SECONDS**. Everyone holds the button down, and the clock starts when the last one is down. The clock is hidden. Let go when you think it is up.

- **Who wins:** closest, over or under (M suggested both this and the next). Everyone gets a place.
- **Later round, DON'T GO OVER:** closest under wins, and anyone over is out (M).
- **Times:** a different one each round, from 5 to 30 seconds. Easy stops at 15 and Hard starts there.
- **To put you off:** a beat that slowly drifts away from a second.
- **The reveal:** four bars grow from the left together. Each stops where that player let go, and a line shows the true time. With four players the bars are columns, and the sweets ride up on them.
- **Seeing others let go:** yes (M, 2026-12-22). When you let go, your sweet drops down, so everyone still holding sees it and may start to doubt their own count. It adds to the excitement.
- **HIDDEN round:** now and then (about one round in three), nobody can see who has let go (M, 2026-12-22).

## 2. How many?

Stars, balls and squares fall for about eight seconds. The screen clears and names one: **HOW MANY STARS?** Tap fire once for each one you saw.

- **Who wins:** closest. The shape is a surprise (M), so you choose what to watch.
- **Later questions:** which came most, which came last, which never came.
- **The reveal:** that shape falls again on its own, with the count going up.
- **No flicker:** the shapes fall in rows with at most two side by side, so every one is drawn on every frame. Later rounds have more shapes, and the level (Easy, Normal, Hard) sets how many and how fast: see Level in [`SPEC.md`](SPEC.md). Some places in the rows are gaps. It never asks about fewer than 3 or more than 15.
- **Others' numbers:** hidden (M, 2026-12-22). The screen is shared, so the game can only make peeking hard, not stop it.
- **TAP IT IN (M, 2026-12-22):** no numbers on screen. Everyone taps fire once for each one they saw, all at the same time, and one steady mark beside each player shows that they have started. No tick or sound for each tap, or everyone could count yours. It needs one button only, so it works for four on two joysticks.
- **Time to tap (M):** a solid bar across the screen that shrinks from both ends towards the middle. No numbers. When it is gone, the guesses are in. About eight seconds, to be tried. The 2600 can draw this cheaply: its background graphics can mirror the left half onto the right.
- **Then:** each player's guess appears under their sweet, and the shape falls again with the count going up. A guess lights up as the count passes it.

## 3. Hot potato

One player has it. Press to pass it on. The fuse is a sound that gets faster, but unevenly.

- **Who wins:** fewest bangs (M, 2026-12-22). About five bangs in a game, and everyone stays in for all of them, so nobody sits and watches. The same number of bangs shares the place.
- **After a bang:** whoever was caught starts with the next potato.
- **Stops button-mashing:** you must hold it for a moment before you can pass: a quarter of a second on Easy, half on Normal, three quarters on Hard (M, 2026-12-24).
- **In the air:** it belongs to the player it is flying to, so a bang on the way counts against them.
- **Fuse:** a new length each time, never shown. The level sets how short it can be and how uneven the ticking is: see Level in [`SPEC.md`](SPEC.md).
- **With one real joystick:** the joystick itself could be the potato, handed round the room.
- **Who gets it (agreed 2026-12-22):** you choose, wherever the controllers allow it. With two players choosing and next are the same, so you just pass.
  - **Four joysticks (Quadtari):** built on 2026-12-29 with the sweets in a row. Push left or right for the one beside you, going round the end, and up or down for the one opposite. The button is the next one along.
  - **Two pairs of paddles:** turn the knob to aim, and whoever you are aiming at stands on tiptoe. Press the button to throw.
  - **Four people on two joysticks:** next player only, because each person has only a lever or a button.
  - **One joystick as the potato:** push towards a player, then hand them the stick. The fuse keeps running while you do. The game knows who has the stick because you told it.

## 4. Shoot-out

The sweets stand in a row, facing the bell. A wait of two to six seconds, never the same, then the bell rings. First to press wins.

- **Draws:** five in a game, about five seconds each. A draw gives places by how quickly each player pressed, counted in sixtieths of a second. The places add up to the game's result, like the medal table.
- **The bell:** a sound and a flash of the whole screen together, so it is fair to anyone who can't hear well or isn't looking.
- **False bell:** now and then a different sound with no flash, a clunk instead of a ring. Press on it and that counts as pressing early.
- **Press early:** you come last in that draw (M, 2026-12-22), and play on in the next. Your sweet falls over and gets up for the next draw.
- **Same sixtieth:** a tie, and both share the place.
- **With four players (built 2026-12-29):** three points for the first in each draw, two for the second and one for the third. Most points after five draws wins.
- **With two players:** the first to press wins the draw, and most draws wins. The loser, and anyone early, drops through the floor to the shoulders and turns grey until the next draw.
- **Alone on the board:** against the computer, which presses after a time that gets a little quicker each draw.

## 5. Duck shoot

Ducks cross the screen. Your gun is fixed at the bottom and cannot move, so you press when a duck is about to come over it. The shot takes a moment to rise, so you must aim ahead.

- **Each duck has its own speed**, and some bob up and down. A wave every few seconds, about 30 seconds in all.
- **One shot in the air at a time**, so pressing over and over does not help.
- **Who wins:** most ducks. Fewest shots breaks a tie.
- **Alone on the board:** hit a set number.
- **Built for two:** eight waves of four ducks each, 32 ducks a player. The players' ducks are mirror images: whatever one gets in a wave, the other gets the other way round in the next.
- **One sky, ducks in each player's colour (M, 2026-12-22):** the guns stand in a line along the bottom. Every duck is one player's colour, and only its owner scores for it, so the gun a duck reaches first has no advantage. The other colours get in the way of your eye. Each player gets the same number of ducks. (Split rows were the other idea: fair, but dull, and Michael asked whether the lower rows would be easier.)
- **Four shots at once:** the 2600 has only three small moving objects for shots. The guns never move, so each shot can be drawn by the background graphics in its gun's column instead. To be tried.
- **Hit a rival's duck:** it is gone, so you have spoiled their chance. You score only for ducks in your colour, with no penalty and no option to change it (M, 2026-12-22: "it's just a game, don't make it too flexible"). Firing at random is already held back by one shot at a time and fewest shots breaking a tie.

## 6. Hacky sack

Your sweet runs left and right along the ground. Get under the sack and press to kick it up. Let it touch the ground and it is dropped.

- **A second sack comes in, then a third,** for everyone at the same moments.
- **Each player has a strip of the screen**, with their own ground, sweet and sack, so nobody is nearer the ground than anyone else. Four players and four sacks moving at once is too many for the 2600 in one picture; four strips stacked can reuse the same two sprites down the screen.
- **Alone on the board:** reach a number of kicks.
- **Drop it and carry on (M, 2026-12-22):** most kicks in about 30 seconds wins. A dropped sack is gone; you may still have others in the air. With none left, a new sack drops in after a short pause.
- **Built for two (2026-12-24):** the sack also goes the way your foot sends it. All sacks in reach go up with one kick.

## 7. Catch

Sweets drop from a ledge in Game & Watch style. Move left and right to catch them, and dodge the odd brick. Kept in, with this twist, so it is not a second Hacky sack (M, 2026-12-22).

- **A strip each,** as in Hacky sack, and every strip gets the same drops at the same moments. So it does not matter which sweet falls where: everyone gets the same.
- **The sweets in your strip are your own kind** (lolly, toffee, jelly baby, allsort), only so you can find your strip at a glance.
- **Scoring (agreed 2026-12-22):** each sweet 1. Now and then a big sweet worth 3, the same moment for everyone. Catch a brick and you are dazed for a second, so you miss what comes next.
- **Alone on the board:** catch a number.
- **Built for two (2026-12-24).** The next sweet is never too far from the last to reach.

## 8. Stack

A block swings from side to side above your pile. Press to drop it. Any part that hangs over the block below is cut off, so the pile gets narrower. Miss altogether and your block is gone.

- **A column each, side by side (agreed 2026-12-22).** A pile grows upwards, so strips stacked down the screen would be too short. Four columns across the screen fit.
- **Drawn with the background graphics,** in chunky blocks, Game & Watch style. Four swinging blocks in one row are more than the 2600's sprites can draw, but the background can.
- **The swing speeds up a little** with each block, the same for everyone at the same height.
- **The end:** when your block is cut to nothing, your pile is finished. Tallest pile wins. About 40 seconds at most; when time runs out, piles are measured as they stand.
- **Alone on the board:** reach a height.
- **Built for two (2026-12-24):** seven squares wide at the start, on a screen 20 squares wide each. Dropping exactly on top has its own sound.

## 9. Copy me

The four sweets light up one after another, each with its own note. Repeat the tune. It grows by one note each time.

- **Four notes, four directions:** the sweets sit at the top, bottom, left and right, as in Hot potato. Push towards the one you want. It needs a joystick, so it is left out when paddles are plugged in.
- **Everyone answers at once, in silence (M, 2026-12-22, to be tried):** only a tick shows that a note went in, so nobody can copy by ear. The mirrored bar is the time to answer. Then the tune plays again and shows who had it right.
- **Get it wrong and carry on:** a point for each tune you get right, about six tunes in a game. Most points wins.
- **Four people on two joysticks:** two heats, because a lever or a button alone cannot pick from four notes.
- **Alone on the board:** reach a length.
- **If that does not play well:** take turns, each player repeating the tune and adding a note of their own.
- **Built for two (2026-12-24)** with everyone answering at once. Six tunes take 40 to 50 seconds, the longest of the games. Still to be tried with people.

## 10. Secret doors

A row of numbered doors, one more than there are players. Everyone picks one in secret. Then they all open: alone behind your door, you win what is there. Two or more behind the same door get nothing.

- **Each door is worth its number, shown on the door (M, 2026-12-22: different amounts, shown):** 1 to 5 with four players, 1 to 3 with two. Everyone wants the big one, so you have to guess who will be greedy.
- **Pick by tapping:** tap fire once for door 1, twice for door 2, and so on, while the mirrored bar shrinks. One button, so four can play on two joysticks. A push of the joystick would give your choice away.
- **Nothing gives the count away:** one steady mark shows that you have started, not a tick for each tap.
- **Five rounds,** most points wins.
- **Built for four (2026-12-29)** with five doors. A door takes the colour of whoever is alone behind it, or grey for two or more. On Hard the computer never picks door 1, and picks 5 a third of the time.
- **Built for two (2026-12-24)** with three doors. On Hard the computer picks 2 and 3 in the mix that is hardest to beat: 3 a little more often, and 1 almost never.

## 11. All together

If everyone wins a medal or everyone loses one, nobody moves on the medal table. So the group shares the danger, but not the prize.

- **The jar:** one big jar of sweets in the middle. Hold your button and sweets pour from it to you. The more people holding, the faster it tilts. Let go and you stop collecting; you keep what you have if the jar stays up.
- **If it tips over, everyone loses** what they took from that jar, even those who had let go (M, 2026-12-22: "more shouting that way"). Nobody can see exactly when it will go, but it wobbles more as it gets close.
- **Five jars,** most sweets wins. One button, so four can play on two joysticks.
- **Built for four (2026-12-29):** the jar tilts twice as fast with four holding as with one, not four times, so that a jar lasts two to four seconds. Everybody who holds gets a sweet at the same moment.
- **Built for two (2026-12-24):** letting go is final for that jar. If nobody holds for four seconds, the jar is over.

## 12. Outbid

The name is still to come. A jar of sweets is shown for a few seconds, too many to count. Each player in turn guesses how many, and can see every guess made before theirs.

- **No two guesses the same,** so you can go one above somebody, which is the fun of it.
- **Going last is the best place,** so the order changes and everyone goes last once: two jars for two players, four for four.
- **Setting a guess:** up and down, then press, with the mirrored bar as the time limit. On paddles, turn the knob and press. One joystick is enough, passed round.
- **It may run long:** four players and four jars is sixteen guesses, which is over the 35 seconds the other games take. To be timed.
- **Who wins a jar:** closest without going over (M, 2026-12-22: "like the show"). If every guess is over, nobody wins that jar.
- **Built for four (2026-12-29)** with two jars, not four, because sixteen guesses would take too long. The second jar goes round the other way, so the first to guess is then the last. A game takes about 25 seconds.
- **Built for two (2026-12-24)** as OUTBID until it has a better name. With two jars a game is often one each, so whoever was less far out altogether wins then. A guess that went over counts as 40 out. Two players take 14 to 20 seconds.
