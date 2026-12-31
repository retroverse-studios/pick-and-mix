# Journal

What was asked, what came back, what was turned down and why, in the order it happened. Newest at the bottom. Where Michael's words are in quotation marks, only spelling and slips are changed. "The model" is the generative AI model in the session. This is the raw material for a `MAKING-OF.md` later. The full record of each session is kept on Michael's machine in `journal-raw/`, which is not in git.

## 2026-12-21, session 1: from a tank to a party

**It began with *Battlezone*.** Michael asked: "Is there a hack for the Atari 2600 Battlezone to use two joysticks, one for each track?" There is: *Battlezone TC*, by Thomas Jentzsch.

He then thought of a hack page for it, like the studio's *Combat* and *Berzerk* ones, and an open world where you choose a battle of the Second World War. The model said yes to a small patch, noted that the game is not set in that war, and suggested one desert in place of a list of battles. Michael would have wanted an invented place, so as not to get real history wrong. Then he dropped it: "Perhaps we leave it, the hacks I am suggesting are not new, so not bringing too much to the table."

**Two more ideas from him.** A Formula 1 world circuit, "or is it going to be hard to improve on Enduro?" And: "How about a 'Mario Party' style game? Perhaps use some of the famous sprites in Atari games as characters, move around a board to mini-games, get 'badges' (like from Activision)."

**Came back.** Pass on the racing, because *Enduro* and Activision's *Grand Prix* are there already. Yes to the party. No to the famous sprites, because they belong to other people and this is a cartridge to give away. The model offered the studio's own characters in their place, each with a mini-game from its own world.

**Turned down.** Michael was "not sure about linking them to my existing games", and wanted them "generic, so simple shoot-out, or duck shoot, or hacky sack; hot potato sounds fun."

**His mini-games.**

- "Guess the time, so you have to hold the button for 30 seconds and let go. Go over, lose, closest under wins, or even allow to go over, and closest wins."
- "Falling patterns, say stars, balls, squares. At the end, guess the number of one shape (the shape could be the surprise)."

He pointed at Nintendo's *Game & Watch* for the rest: "simple catch, bounce, stack games."

**Controllers.** He asked if two sets of paddles would work, or two joysticks shared between two to four people, or the Quadtari. All three can, if every mini-game needs only left, right and one button. That became the first rule.

**A change of mind.** The model first said to build *Catch*, to test four pictures on the screen at once. After Michael's two ideas it said *Hold it* and *How many?* should come first, because they need little drawing and show soonest whether the game is fun.

**The podium.** Michael: "So a podium after each game? Get 'medals' and keep a tally." He also saw that there were two games here: one where everybody plays a series at once, and one where you roll, move and play what you land on. He asked if they were two cartridges. The model said to make the party first and leave that open.

## 2026-12-22, session 1 continued: a project

**Decided by Michael.** "The board game version uses the same games and provides an alternative way to play, so I see this as one cart. Party and Board."

**Asked.** Names. A folder in git with a README, a journal with this conversation in it, and an AI-use page. The mini-games listed, "and we will work through them". A podium cut scene and a medal tally board. Two to four players, on two joysticks, a Quadtari or two sets of paddles, chosen in the options menu or detected. Once there is a name, a landing page.

**Came back.** This folder: `SPEC.md`, `MINI-GAMES.md` and `PRIOR-ART.md`.

- **Detecting the controllers looks possible.** Stella's source shows that a Quadtari holds one paddle line high and one low in each port, so it can be told from joysticks and from paddles. The plan is to detect, show what was found, and let the options screen overrule it. It has not been tried on a console.
- **Paddles and the Quadtari do not mix.** Stella passes on only the buttons of paddles behind one.
- **Four people on two joysticks**, a suggestion: one has the lever and the other the button, and either counts as a press. It suits every game that needs one press.

**Mistake, caught before the first commit.** The model had the Quadtari's high and low lines the wrong way round in the table, and found it by going back to Stella's source.

**Names put forward.** Pick & Mix, Pass & Play, Press & Hold, Push & Shove, Rumpus Room, Last One Holding. The folder is called `party-game` until one is chosen.

**Open.** The name, and the questions for Michael under the first three games in `MINI-GAMES.md`.

## 2026-12-22, session 1 continued: Pick & Mix

**Decided by Michael.** "Let's go with Pick & Mix." And an idea that suits the name: players "can choose which and how many for a game, with some predefined defaults."

**Came back.** Five bags in `SPEC.md`: everything, one button, heads, hands, and your own mix, with 3, 5, 10 or 15 games. The folder was renamed, and the repository and the web page were made.

**On the page.** A sketch of *Hold it* for one to four people, with bars, a podium and a tally, so the first mini-game can be tried on friends before any of it is written for the console. The players are drawn as sweets. That is a suggestion for the look, not a decision.

**Open.** The look, the names of the bags, and the questions under the first three games.

**Published.** Michael added the address in Cloudflare. GitHub's certificate did not come until the custom address was taken off and put back; HTTPS is now enforced.

**Hold it agreed.** Michael: seeing others let go "add[s] to the excitement and may make other players second guess their guess." So when you let go, the others see it. He took up the suggestion of a hidden round now and then, where nobody can see. The page sketch now makes every third round hidden.

**Test fixed.** The page test's tie (two players letting go at the same moment) failed once in three. The test clock still ran in real time between the two key releases; it now moves only when the test moves it. Six runs at once all passed.

**How many? agreed.** Michael wants the guesses hidden, and asked how, on one shared screen. Proposed and taken: TAP IT IN, one tap of fire per shape, no number shown. His idea for the time to tap: "a solid bar decreasing from the end towards the middle (like a mirrored timer), no need to use numbers." When it is gone, the guesses show. Because the answer now takes one button, How many? joins the One button bag. *The Price Is Right* way, where you see the guesses before yours, is kept for another game (Outbid, name to come).

**Hot potato agreed.** Michael: with two players, choosing and passing to the next are the same; with one joystick handed round, choosing still works, and the time lost handing it over is part of it; and asked whether choosing works on paddles. It does: turn the knob to aim, press to throw. So you choose wherever the controllers let you.

**Shoot-out agreed.** Five draws, a bell with a flash, a false bell now and then. Michael chose that pressing early puts you last in that draw only.

**Duck shoot agreed.** Michael asked whether split rows would make the lower ones easier, and put forward ducks in each player's colour in one sky, scoring only your own. He thought about rewarding precision and penalising a rival's duck, then settled on the simple rule: hit a rival's duck and it is gone, you score only for your own, no option. "It's just a game, don't make it too flexible."

**Hacky sack agreed.** A strip each. Michael: carry on after a drop, "as you might have other sacks in the air; if no other sack, small delay, and new sack." Most kicks wins.

**Mac files in `.git`.** Git warned about `._` files in `.git/objects/pack`. These are the extra files macOS writes on this drive (exFAT). `.gitignore` already had `._*`, and none were in the repository or on GitHub. The 52 inside `.git` were checked (each starts with the AppleDouble header) and removed; `git fsck` is clean. They will come back while the repo lives on this drive.

**Catch kept, with a twist.** Michael asked whether each player should get a different sweet, or sweets worth more, or whether strips make it not matter. Strips: every strip gets the same drops, your own kind of sweet so you can find your strip, 1 a sweet, a big one worth 3 now and then, a brick dazes you for a second. "Sounds good."

**Stack agreed.** A column each, side by side, in chunky blocks; the swing speeds up; tallest pile wins.

**Hot potato changed.** Reading the list back showed that going out at the bang left players watching, which Shoot-out and Hacky sack had avoided. Michael agreed: everyone stays in, and fewest bangs wins.

**Copy me agreed, to be tried.** Michael: everyone answers at once. Taking turns is kept as the other way if it does not play well.

**Secret doors agreed.** Michael: different amounts, shown on the door. You tap the number you want, so it joins the One button bag. A tick for each tap would let the others count, so here and in How many? one steady mark shows that you have started.

**All together rethought.** If everyone wins or loses a medal alike, the medal table does not move. Put forward instead: one shared jar that everyone takes from, and that tips over if they are too greedy.

**All together agreed.** One jar, and when it tips everyone loses what they took from it. Michael: "Everyone loses, more shouting that way."

**Outbid agreed,** closest without going over, "like the show." All twelve games now have rules. None has been built for the console.

**The first cartridge.** Michael was happy with the players as sweets: "Happy, start building." *Hold it* is built for two players on two joysticks, with joining, five rounds (normal, hidden, don't go over, normal, hidden), the podium, the medal table and a champion. Your sweet hangs from a bar while you hold, and drops when you let go. If only one person joins, the computer takes the other seat.

**What went wrong on the way.** The seconds and hundredths were worked out wrongly past the first few seconds, and silver could turn into gold in a "don't go over" round; both were found by reading the code again before it first ran. The reveal took a different number of lines as the bars grew, which would have made the picture jump on a real TV; each bar now has a fixed time to be worked out in. The first medals looked like ox heads and are now coins.

**Size.** 4K, with 70 bytes left. Much of it is shared by every game: the letters, the podium, the table. The next game needs an 8K cartridge.

## 2026-12-23, session 1 continued

**Two games on one cartridge.** Michael: "start on How many? and move to 8K." The cartridge is now two halves of 4K, one for the pictures and one for the rules and sounds. *How many?* is built: get ready, seven or eight seconds of falling stars, balls and squares, the question, eight seconds to tap it in while the bar shrinks towards the middle, then the shape falls again on its own and is counted. A little step comes up under your sweet when you have started tapping, and nothing else shows. Each guess lights up when the count reaches it.

**Choices made while building, for Michael to change.** The two games take turns and a party is six rounds, three of each. Left or right on the title picks both games or only one of them, which is the first small piece of the bag. Colours mean nothing in *How many?*: only the shape counts. More shapes fall, and faster, in each later round.

**What went wrong on the way.** One table was written on a line too long for the assembler, which gave a puzzling message about something else. Holding the button for over a minute took too long to score and stretched one frame; it now counts four seconds at a time. The recount screen first had stray bars above the names.

**Easy, normal, hard.** Michael played it: "overall this is looking good", but *How many?* was perhaps a little fast, and players could choose slow, medium or fast, or easy, normal or hard, with the same setting for other games. It is one level for the whole party, on up and down on the title. Normal is slower than what he played, and that speed is now Hard. In *Hold it* the level changes how long the times are.

## 2026-12-24, session 1 continued

**Hot potato built.** The potato sits on your sweet's head and flies across when you press. Five bangs, a tally of them on the screen, one yellow flash, and whoever is caught is covered in soot and starts the next one. The rule about who pays for a bang in the air was missing: it is the player it is flying to. All three games of the first test are now on the cartridge, and a party is two rounds of each.

**What went wrong on the way.** The bang screen was one line too tall, which would have made the picture jump. One test expected the computer never to pass the potato on. The potato is a plain brown block, because it is drawn with the console's simplest moving object.

**The wait before you can pass** is now part of the level. Asked whether half a second felt right, Michael asked whether that belonged to easy, normal and hard. It does.

**Shoot-out built.** "Let's continue." Five draws, a wait of two to six seconds, a bell with one white flash, and now and then a clunk with no flash, which is the false bell. First to press wins the draw. Press early and you drop through the floor to your shoulders, grey, until the next draw. If both are early nobody has it, and nobody waits for the bell. A party is now eight rounds, two of each game.

**What went wrong on the way.** With one player out of the draw, choosing the colours took a few cycles too long and some frames were one line too tall. Only the check that counts lines showed it.

**Duck shoot built, on 16K.** The cartridge doubled again, with two new quarters mostly empty. Four rows of ducks cross one sky, a red one and a blue one to each row at most, and every other row bobs. Your shot goes up from your sweet's head and takes about half a second to reach the top row, so you have to aim ahead. Both players get exactly the same 32 ducks, mirrored, in turn. A rival's duck is just gone, with a duller sound. Black strips at the sides hide the ducks as they come and go.

A test that shot carefully hit 16 of its own ducks with 22 shots. One that fired all the time hit 10 with 51. So aiming pays, as Michael wanted when he asked for a reward for being precise.

**What went wrong on the way.** The whole screen was one line short, and bars from the sweets showed above the words, the same fault as in *How many?*.

**Released as an early build.** Michael asked for a landing page like the studio's other games, with paintings, a manual, box art and a cartridge label. Then: "Do we have a cart they can play in the browser and a ROM to download? I know we're not finished, but I am okay to release what we currently have." And a trailer.

The page now opens on a painting and the cartridge plays on it. Two people share one keyboard, or two large buttons on a phone. The browser sketch of *Hold it* stays, further down, because it seats four and the cartridge seats two. The manual has the rules of the five games as they are now.

**The paintings took three tries.** The image model used for the other games gave photographs of toys beside jars with made-up labels. Another model painted the four sweets well, but doubled the lolly and made the allsort a sandwich. Saying "exactly four, one of each" and describing the allsort as layers fixed most of it. In the box painting the duck is sitting on the hot potato. Nobody asked for that, and it stayed.

**The trailer** is a small sweet shop after closing time, told as if it were an epic. A program plays one round of each game against the cartridge's own computer player, and the big moment is a bang in *Hot potato*.

**"Let's finish the game, then we look at filling the bag."** The other seven games were built in one go, from the rules agreed on the first day: *Hacky sack*, *Catch*, *Stack*, *Copy me*, *Secret doors*, *All together* and *Outbid*. A party is now twelve rounds, one of each game.

*Hacky sack* and *Catch* share their drawing: a strip each, one above the other. *Stack* is drawn with the background, which the console can colour red on the left half and blue on the right. The last three share the two sweets standing below something to watch.

Things the agreed rules did not cover, decided while building: letting go is final for that jar in *All together*; two jars of *Outbid* often end one each, so the smaller total error decides; your foot steers the sack in *Hacky sack*.

**What went wrong on the way.** The easy computer never kicked a sack, because two random numbers drawn one after the other could never both suit it. Scores over 60 took too long to turn into digits, and the picture jumped. In *All together* the computer never touched the jar, because its patience and a falling sweet were kept in the same byte. The quarter of the cartridge with the pictures filled up, so the words moved next door. That took a little more time for each line of words, and the games' screens had to be measured again.

The checks play 57 parts now, in two halves of about a minute each.

## 2026-12-24: a song

*What's in the Bag?*, party ska, is on the page, with a **Listen to the song** button near the top. Generative AI models wrote the words from this project's own documents and made the music and singing, and Michael picked it by ear from three takes. It belongs to [Third Voice](https://third-voice.retroverse.studio/). It is not on the cartridge.

## 2026-12-25, session 1 continued

**The bag, first half.** Michael agreed to start with the ready-made bags and a number of games, before ticking games one by one. The title now has two lines of words. Left and right change what is lit; up and down move between the bag, the number of games (3, 5, 10 or 15) and the level. The four bags are the ones on the page: ASSORTED, ONE BUTTON, HEADS and HANDS. The twelve single games come after them.

The bag is shuffled. Nothing comes out twice until the bag is empty, and nothing comes twice in a row. *Hold it* had stopped having hidden and "don't go over" rounds once a party had one of each game. Now any round after the first can be one.

**What went wrong on the way.** The hidden round and "don't go over" were drawn with a random number too close to the one that picked the game, so one of them never turned up. The second line of words made the title a line too tall, then switched the picture on five lines late, which only shows at the moment the title gives way to a game. The first line of words is now made up before the picture starts.

**A thought for later.** Michael asked whether a QR code could sum up the game and add to a community page, or whether that makes no sense when each game stands alone. Proposed: a party card to keep or share, not a leaderboard. It is in the plan, and it needs the bigger cartridge.

## 2026-12-29, session 1 continued

**32K, and YOUR MIX.** Michael said yes to both. The cartridge is now eight parts of 4K instead of four: the words have one to themselves, and three are empty, waiting for the board. There is still no extra chip.

YOUR MIX is a shelf with twelve places. The lolly walks along under it, and the button puts a yellow sweet on the shelf for each game in the bag. Both players can walk it and press. The last place is DONE. It starts empty, and once it has something in it, it opens at DONE.

**Choices made while building.** Whoever presses DONE has joined in, so nobody presses twice. DONE with nothing in the bag makes a clunk and goes back to the first game. If somebody has already joined and the other one then moves to an empty YOUR MIX, the party plays all twelve.

**What went wrong on the way.** A bag with one game in it sent the shuffle round and round, looking for a different game to play next. It found its way out, but took so long that the picture jumped. That is now settled before the shuffle starts.

**Three and four players.** Michael chose this before the board. There are now four seats on the title: Lolly, Toffee, Jelly and Allsort. The cartridge finds a Quadtari for itself and gives each stick a seat. On two joysticks, a push up after joining seats a friend on the same stick. If there are three people, the computer is the fourth.

*Hold it*, *How many?*, *Hot potato* and *Shoot-out* now have all four playing at once, on a new screen with four small sweets side by side. The 2600 has two sprites, so each is drawn twice on a line and changes its picture and its colour in between. Nothing flickers. The other eight games are played by one pair, then the other, and the podium waits for both. The medal table has a row for each player, with bronze.

**Choices made while building.** The plan was a second press for a friend. Anybody who mashes the button would then have brought in a player who was not there, so it is a push up instead. In *Hot potato* the four stand in a row and not in a diamond, and a push says who gets it. The podium's steps are in the players' own colours.

**The cartridge** has 128 bytes of extra memory now, the old Superchip kind, because the console's own was nearly full. It still has no processor in it. Every part of the 32K is in use, so the board will probably mean 64K.

**What went wrong on the way.** Stella would have put paddles in the right-hand port. It guesses from how a program reads its buttons, and ours read them in a way it did not know. It now sees four joysticks. The third and fourth sticks did nothing in YOUR MIX. The scores of four players took too long to sort in the frame a game ends in, so the podium sorts them.

**Secret doors, All together and Outbid for all four.** These three go together better than in pairs, so they came before the board. Each has a picture over the four sweets now: five doors, one jar to pour from, one jar to guess at. Seven games are for everyone together and five for pairs.

**Choices made while building.** An open door takes the colour of whoever is alone behind it, so everybody can see at a glance who won what. The jar tilts twice as fast for four as for one. Four times as fast was over in a second. *Outbid* was to have four jars for four players, so that everybody went last once. That is sixteen guesses. There are two jars, and the second goes round the other way.

**What went wrong on the way.** The new pictures did not fit between the words and the floor. The words start eight lines higher in these three games, the jar's lid is a little flatter, and the numbers over the sweets are worked out through the processor's stack, because nothing else was quick enough. The first to guess in *Outbid* could run out of time on a full jar on HARD, so the lever moves faster and the bar is longer.

The checks played 108 parts at this point.

**One joystick, and the board.** Michael asked whether one controller could be handed round, with the results shown at the end and the computer standing in where a game needs other people. It can, for all twelve games. The plan has it as PASS THE STICK, and says what the controllers do and do not allow. He said yes to the board's three kinds of square. A game played alone is needed both for the board and for passing the stick, so that comes first, after the move to a 64K cartridge.

**64K.** The cartridge is sixteen parts of 4K now instead of eight, with the same 128 bytes of extra memory. Nothing in the game changed. The empty half is for games played alone, for passing one joystick round, and for the board. Harmony's 1.06 firmware and the UnoCart both list the type.

**What is plugged in.** Michael asked whether the cartridge can tell. It can tell a Quadtari and paddles from a joystick. When paddles go in, *Copy me* will be grey with NEEDS A STICK, because it needs four directions.

**What went wrong on the way.** The emulator used for the checks took the new cartridge for another type, and one check then ran for ever. The cartridge now carries the mark emulators look for, and a check that goes on too long counts as wrong.

**One joystick, passed round.** Two to four people can play all twelve games with a single joystick. It is a setting on the title, ONE JOYSTICK. A name comes up and the game waits for that person's button. This was Michael's idea. The computer takes the empty seats.

**Choices made while building.** PASS THE STICK is too long for a line of the screen, so the setting says OWN JOYSTICK or ONE JOYSTICK. *Shoot-out* against the bell gives a time in hundredths of a second and averages two goes, because one lucky guess should not win. In *All together* the computer pours for the people who are waiting, and only the sweets of the one with the stick are kept. Turns in the longer games are half as long.

**What went wrong on the way.** The name in YOUR MIX of whoever pressed DONE was forgotten, because the part that loads the sweets used the same byte.

**The board.** It is there: ten squares, a die, and one to four players. Yellow squares are a game for everyone, red ones are a duel with a rival you choose, and blue ones are a game alone against a number.

**Choices made while building.** The shelf of the plan became four shelves, one for each sweet, because four sweets on one square would have had to flicker. When only the computer's sweets are playing, the result comes at once, so nobody sits and watches. In a party with four seats two computers are no longer played out either.

**What went wrong on the way.** The checks played whole boards and found five things. Two people who never stopped firing could keep a round of *Duck shoot* from ending. That had been in the game since it was built. Halving the turns had stopped the second and third sacks from coming in *Hacky sack*. After a duel only the two who had fought could leave the champion's screen. The words of the board were one line too long after some games. And everybody's button stopped the die.

The checks play 146 parts now, and among them are whole boards for one to four players, on two sticks, on a Quadtari and on one stick handed round.

## 2026-12-31, session 1 continued

**Paddles.** Michael asked for them now, to try on the console when he is home in a couple of days. The cartridge finds them on the title, in either port or both. The button does what it always did, and the knob steers in *Hacky sack* and *Catch*, sets the number in *Outbid*, aims in *Hot potato* for four, and picks a rival on the board. On the title one knob changes a setting and the other moves between them.

*Copy me* is left out, as he had asked. The message is STICKS ONLY, because NEEDS A STICK is one letter too long for a line.

**Choices made while building.** A pair in the left port is Lolly and Toffee, not Lolly and Jelly, so that two people with one pair play each other. ONE JOYSTICK works for one paddle too: the second paddle's button seats the friends. In *Hot potato* whoever you are aiming at stands on tiptoe, because a knob gives no other sign of where it points.

**What went wrong on the way.** A paddle says where it is by how long it takes to answer, and it was asked while the picture is being drawn, so nearly every fault was a line too many or too few. In *Outbid* the number trembled between two values, then hopped from side to side of numbers that had gone, then could not reach a number next to one that had gone. The middle of the knob, for the player opposite, was about a tenth of the turn. It is now about a quarter. The emulator on the web page says that paddles are always plugged in unless it is told otherwise, so the page and Switchbox now tell it.

The last run of every check found three more. Looking for *Copy me* made dealing from a bag of two games too slow. *Duck shoot* was already so close to the end of its time that reading paddles pushed it over now and then, so it now works out where its ducks are once and not eight times. And in *Hacky sack* played alone, a sack that nobody can see could cost the picture a line for the whole game. That one had been there since the board was built. It showed up only because taking pictures of the checks shifted them by a frame.

None of this has met a real paddle. Real ones are old, and they jitter.

**Two posters.** Michael asked for two on the landing page, one for the games and one for the board, with words that make it sound exciting to play. An image model painted both, from the box's painting. Nine were thrown away: a second lolly, three legs, a tower of blocks with arms, and boxes of nonsense lettering, which came from asking for "box art".

**A certificate.** Michael came back to the QR code he had thought of on 2026-12-25: a summary at the end, then a report on the website, or perhaps a winner's certificate. The page is both. It comes first, with made-up parties, so that the look is settled before the cartridge is touched. The image model painted each of the four sweets jumping for joy, one for each certificate. The summary screen and the code on the television come next.

**A guide.** Michael liked the certificate page and asked: "Can we also put the samples into a book, guide, hints or something they can view online and/or download? Then work on the cartridge." It is [*Eight Parties*](EIGHT-PARTIES.md): hints for each game, and then eight parties with a chart and what decided each.

- **Real parties, not made-up ones.** The first certificates were made up by a program. For the guide the cartridge played forty parties by itself, with a computer player in every seat, and eight close ones were picked. They took the place of the made-up ones on the report page.
- **A fault nobody had seen.** Two of the forty made the picture jump for a frame. When everything in a small mix had been out, dealing the next game could take too long, and in the worst case a frame was 449 lines and not 262. The deal is now one pass and always takes the same short time. *Secret doors* for four also had one frame that was a line too long, because all the computer players chose a door at once. They take turns now.
- **A fault in the fix.** The first try at that left Lolly's computer player with no door at all. A check made for the purpose found it. Both checks stay in the suite.
- **A wrong hint.** The model had said you could count two shapes in *How many?* and take them away from the total. The total is not fixed: one place in six is empty. The hint is not in the guide, and the guide says why. The first draft also had the jar in *All together* wobbling for half as long as it does.
- **Checked against the record.** Each story was read beside the points from the cartridge, and four sentences were wrong and were put right.

**The end of a party.** After CHAMPION the words now change every second and a half to PUSH RIGHT. Right shows a page with everybody's medals and points, the winner at the top. Right again shows the QR code for the certificate. Left goes back and the button goes to the title.

- **Where it lives.** Five parts of the cartridge were empty. The medals page has one and the code has another. The page runs its own picture, so nothing else in the game had to change except the end of CHAMPION.
- **Memory.** The code's squares need all 128 bytes of extra memory. The party is over by then, so its figures are packed into the console's own memory first, and the settings on the title are left where they are.
- **Paddles.** A knob cannot be pushed, so with paddles the button turns the pages.
- **What went wrong.** The jump went to the wrong part at first and restarted the console, because the parts are numbered from 1 in the notes and from 0 in the program. Then the press that left the page also joined the next party. With paddles it still did, because clearing the memory made the title forget for a moment that they were there.
- **Checked** by reading the picture with a QR reader after 35 made-up endings and six short parties played right through. It has not gone on the page. A phone has to read it first.

**Held back once more.** The whole set of checks was still running when the code was sent to be scanned, and it came back with faults. The new pages started higher up the screen than the rest of the game, which made the emulator on the web page skip for a moment, so they now start level with the title. The new checks also found an old fault: with 80 points or more for Lolly, the medal table took a line too long. Nobody is likely to have got there. Both were fixed before anything was published.

**Read by a phone.** Michael scanned the picture of the code: "QR code scans on phone. All good to publish." The new cartridge went on the page, the manual has a section on the last page, and *Pick & Mix* is on the front page of the report site.

**Complete.** On 2026-12-31, getting the trailer ready for YouTube, Michael asked why it still came with a warning about an early build when the game was complete. The words had been left behind on the page, in the manual and on the box, so they came off all of them.
