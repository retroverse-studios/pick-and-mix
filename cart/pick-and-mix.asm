; Pick & Mix, a party game for the Atari 2600
; Twelve mini-games for two to four players, on joysticks, a Quadtari or paddles
; 64K and 128 bytes of extra memory (EFSC): banks of 4K for the pictures, the rules, the words, passing one stick round, the board and the paddles, the last page with its QR code, the last page of a party, its QR code, and three empty.
; They swap during every frame.
; Copyright (c) 2026 Michael Borck. MIT licence.
; Build: sh tools/cart.sh

  processor 6502

VSYNC = $00
VBLANK = $01
WSYNC = $02
NUSIZ0 = $04
NUSIZ1 = $05
REFP0 = $0B
REFP1 = $0C
COLUP0 = $06
COLUP1 = $07
COLUPF = $08
COLUBK = $09
CTRLPF = $0A
PF0 = $0D
PF1 = $0E
PF2 = $0F
RESP0 = $10
AUDC0 = $15
AUDC1 = $16
AUDF0 = $17
AUDF1 = $18
AUDV0 = $19
AUDV1 = $1A
GRP0 = $1B
GRP1 = $1C
ENAM0 = $1D
ENAM1 = $1E
ENABL = $1F
HMP0 = $20
HMM0 = $22
HMM1 = $23
VDELP0 = $25
VDELP1 = $26
VDELBL = $27
HMOVE = $2A
HMCLR = $2B
INPT0 = $38
INPT1 = $39
INPT2 = $3A
INPT3 = $3B
INPT4 = $3C
INPT5 = $3D
SWCHA = $280
SWCHB = $282
INTIM = $284
TIM64T = $296

; colours
RED = $44
BLUE = $86
GREY = $06
SKY = $5E
INK = $1E
WHITE = $0E
GOLD = $1C
SILVER = $0A
BRONZE = $24
FLOOR = $42
POTATO = $F2
GREEN = $C6
YELLOW = $1A

HANG = 16               ; feet of a sweet hanging from the bar
GAMES = 12
BAGS = 5                ; four ready-made bags and YOUR MIX; after them, each game on its own
YOURS = 4

; what is happening
S_TITLE = 0
S_READY = 1
S_HOLD = 2
S_REVEAL = 3
S_PODIUM = 4
S_TABLE = 5
S_FINAL = 6
S_SOON = 7              ; How many?: get ready
S_FALL = 8              ; the shapes fall
S_ASK = 9               ; tap it in
S_COUNT = 10            ; the recount
S_HOT = 11              ; Hot potato: get ready
S_PASS = 12             ; it is going round
S_BANG = 13
BANGS = 5
S_SHOOT = 14            ; Shoot-out: get ready
S_WAIT = 15             ; wait for the bell
S_BELL = 16             ; press!
S_SHOT = 17             ; who was first
DRAWS = 5
S_READYM = 18           ; Duck shoot and every game after it: get ready
S_MORE = 19             ; and play
S_MIX = 20              ; filling YOUR MIX
S_NEXT = 21             ; the other pair's go
S_FOUR = 22             ; a game that all four play at once
G_DUCK = 4              ; the first of them
G_SACK = 5
G_CATCH = 6
G_STACK = 7
G_COPY = 8
G_DOORS = 9
G_JARS = 10
G_OUTBID = 11
TUNES = 6               ; tunes in a game of Copy me
WAVES = 8               ; four ducks each to a wave
DUCKEND = 145           ; ducks go from 0 to here
GONE = $FF
GUN0 = 28
GUN1 = 124

; kinds of round
K_NORMAL = 0
K_HIDDEN = 1
K_OVER = 2

  SEG.U vars
  ORG $80
state     ds 1
t         ds 1          ; frames in this state, stops at 255
rnd       ds 1
now       ds 4          ; is each button down? The first two are the pair who are playing; on the title, all four seats
hit       ds 4          ; was it pressed this frame?
sticks    ds 1          ; the levers of the pair who are playing, as SWCHA has them
cpu       ds 2          ; 1 when the computer has this seat
down      ds 2          ; holding on
let       ds 2          ; has let go
held      ds 4          ; frames held: low 0, low 1, high 0, high 1
clock     ds 2
cpugo     ds 2          ; when the computer lets go
target    ds 1          ; seconds
kind      ds 1
round     ds 1
place     ds 2          ; 0 gold, 1 silver, 2 nothing
y         ds 2          ; feet of each sweet, in steps of three lines
ty        ds 2          ; where they are going
hl        ds 1          ; height of the left and right podium steps
hr        ds 1
len       ds 2          ; bars in the reveal, or [0] the shrinking bar
err       ds 4          ; how far off: low 0, low 1, high 0, high 1
over      ds 2
esec      ds 2          ; and in seconds and hundredths
ehun      ds 2
msg1      ds 1
msg2      ds 1
tune      ds 1
tunet     ds 1
beat      ds 1
beatt     ds 1
bag       ds 1          ; 0 to 3 the ready-made bags, 4 YOUR MIX, then 5 Hold it, 6 How many?, ... 16 Outbid, each on its own
many      ds 1          ; how many games: 0 to 3 for 3, 5, 10, 15. bag, many and level stay together
level     ds 1          ; 0 easy, 1 normal, 2 hard
stick     ds 1          ; 1 for one joystick, passed round
mode      ds 1          ; 1 for the board. These two go with the three above
played    ds 2          ; a bit for each game that has come out of the bag: games 0-7, 8-11
mix       ds 2          ; YOUR MIX, a bit for each game in it, the same way
game      ds 1          ; this round: 0 Hold it, 1 How many?, 2 Hot potato, 3 Shoot-out, 4 Duck shoot, 5 Hacky sack, 6 Catch, 7 Stack, 8 Copy me, 9 Secret doors, 10 All together, 11 Outbid
tmp       ds 1          ; tmp and tmp2 stay together: they are a pointer too
tmp2      ds 1
tcol      ds 1
cnt       ds 1
row       ds 1
g1        ds 1
pl        ds 1
pr        ds 1
chr       ds 12
buf       ds 30
  ECHO "RAM left for the stack:", [$100 - .]d
menu      = kind        ; on the title: which setting left and right change, 0 the bag, 1 how many, 2 the level, 3 the joysticks, 4 party or board
; filling YOUR MIX
; the games that all four play at once
part4     = down        ; what is happening
barl      = down+1      ; the bar: 20 right across, 0 none
goal      = let         ; two: the time in frames. Hot potato: the fuse, in fours of frames, and the frames of four
clk       = clock       ; two: the time so far. Hot potato: frames to the next tick, and who threw it
bx4       = cpugo       ; the potato, and how high: 100 or more for none
by4       = cpugo+1
aim       = y           ; four: where each sweet is going
num       = hl          ; four: the number over each: 100 for none
flag      = esec        ; four: has let go, has pressed, or how many each has tapped
holder4   = esec
fly4      = esec+1
wait4     = esec+2
think4    = esec+3
; Secret doors for four. flag is the door each has tapped
dgo       = goal        ; which go this is
doorc     = held        ; five: the colour of each door (the fifth is clock)
; All together for four. flag is 0 not yet, 1 holding, 2 has let go
got       = held        ; four: the sweets each has from this jar
jgo       = beat        ; which jar this is
jtilt     = goal        ; how far the jar has gone. From here to jtipped it is all cleared together
jlimit    = goal+1      ; where it tips
jarx4     = place
jt4       = place+1     ; counts frames
jfrac     = clk
jidle     = clk+1       ; frames that nobody holds
jtipped   = bx4
; Outbid for four. num has the guesses, 100 for none yet; flag the jars won
miss4     = held        ; four: how far out, all told
lseed     = goal
lrows     = goal+1
lcount    = clk
lshown    = clk+1       ; how many rows of the jar show
lrep      = bx4         ; frames until a held lever steps again, or until the next row is counted
llast     = by4         ; how the lever was
lturn     = place       ; 0 to 7: four guesses to a jar
lwho      = place+1
lplan     = over        ; the computer's number
lstart    = over+1      ; who was first
feet      = err         ; four: how high each small sweet stands, in lines, on the title and the podium
anyin     = over        ; on the title: has anybody joined?
cur       = place       ; the game the lolly stands under, 12 for DONE
inbag     = place+1     ; how many are in it
hop       = held        ; four, on the title: frames left of a hop
potA      = let         ; on the title and in YOUR MIX, how long the two knobs in the left port took
potB      = let+1
lastk     = down        ; two: and where they were when they last did something
e0        = cpugo       ; each knob's line at the bottom of the title
e1        = cpugo+1
e2        = esec
e3        = esec+1
r2        = ehun        ; and the right port's at the top
r3        = ehun+1
ticked    = esec        ; not zero when this one is
bar       = chr         ; six playfield bytes, once the text is drawn

; How many? uses the bytes Hold it is not using
speed     = down        ; half lines a frame
shown     = down+1      ; which shapes to draw, a bit each
seed      = let         ; where in Mix this round's shapes start
rows      = let+1       ; how many rows fall, two shapes to a row
guess     = held        ; two
answer    = held+2
shape     = held+3      ; 1 star, 2 ball, 3 square
pos       = clock       ; two: how many lines have gone by
count     = cpugo
frac      = cpugo+1
howgo     = target      ; when the computer answers
; and so does Hot potato
bangs     = held        ; two: how many times each was caught
holder    = held+2      ; who has it, or who it is flying to
fly       = held+3      ; frames until it lands
wait      = clock       ; frames until it can be passed on
fuse      = clock+1     ; in fours of frames
fsub      = cpugo
tickt     = cpugo+1     ; frames to the next tick
think     = esec        ; frames until the computer passes it on
bx        = ehun        ; where the potato is
by        = ehun+1
bally     = chr+11      ; the same, for the stage: 128 for no potato
; and so does Shoot-out
wins      = held        ; two: draws won
draws     = held+2      ; draws played
early     = down        ; two: out of this draw
bell      = clock       ; until it rings, in twos of frames
clunk     = clock+1     ; when the false bell goes, 0 for none
half      = cpugo
react     = cpugo+1     ; when the computer presses
; and so does Duck shoot
shot      = down        ; two: how high each shot is, 0 for none
facing    = let         ; two: a bit for each duck going left
hits      = held        ; two
fired     = held+2      ; two
wave      = clock
wlo       = clock+1     ; frames of this wave
whi       = cpugo
duck      = len         ; eight: where across, four of the left player's from the bottom up, then the right's
; and so does Hacky sack. The sacks are 0 to 5: player + 2 times which of the three
sx        = down        ; two: where each sweet stands
kick      = let         ; two: frames until it can kick again
                        ; hits: the kicks
gap       = held+2      ; two: frames with no sack
                        ; wlo and whi: the time
lucky     = cpugo+1
sackx     = len         ; six
sackp     = len+6       ; six: how far through its flight, NOSACK for none
sackv     = y           ; six: which way and how fast across
; Catch is the same, with the sweets falling as 0 to 3, and a brick or a big sweet as 4 and 5
big       = gap         ; not zero when it is a big sweet
lastx     = gap+1       ; where the last one fell
                        ; kick: frames left dazed; lucky: counts the steps
; and so does Stack. The screen is 20 blocks wide for each player, and a piece is its left edge times 8, plus how wide it is
sl        = down        ; two: the left edge of the piece on the move
sw        = let         ; two: how wide it is, 0 when the pile is finished
phase     = held+2      ; two: how far through its swing, there and back
                        ; hits: the pieces on the pile
fall      = place       ; two: the row it is falling through, 0 while it swings
swait     = msg1        ; two: frames to its next step
cell      = y           ; 18: nine rows from the bottom up, left and right
STACKTOP  = 6           ; the pile's top row, once it is taller than the screen
WIDE      = 7
; and so does Copy me. The notes are 0 up, 1 down, 2 left, 3 right
nth       = down        ; two: how many notes each has given
fine      = let         ; two: 1 while every one was right
                        ; hits: the tunes each had right
tlen      = held+2      ; how many notes this tune has
tnum      = held+3      ; tunes gone by
part      = clock       ; what is happening
lit       = clock+1     ; which sweet is lit, $FF for none
nplay     = cpugo       ; the note being played
ptime     = cpugo+1     ; frames until the next thing
units     = place       ; the bar: the time left, in dots
usub      = place+1     ; frames to its next step
song      = y           ; ten notes
lastp     = y+10        ; two: how each lever was
nod       = y+12        ; two: frames left of a hop
cwait     = y+14        ; two: frames until the computer gives its next note
P_PLAY = 0              ; the tune is played
P_ASK = 1               ; everyone gives it back
P_AGAIN = 2             ; it is played again
P_TELL = 3              ; who had it right
; the last three games have the two sweets standing below. These are for the drawing:
ppx       = msg1        ; two: where each one stands
pcol      = y+16        ; two: its colour, 0 when it is not there
; Secret doors
pick      = down        ; two: the door each has tapped, 0 for none
plan      = y+10        ; two: what the computer means to do
; All together
grip      = down        ; two: 0 not yet, 1 holding, 2 has let go
tilt      = y           ; how far the jar has gone
limit     = y+1         ; and where it tips
jt        = y+2         ; counts frames
tipped    = y+3
before    = y+4         ; two: the sweets each had before this jar
pour      = y+6         ; two: frames until the next sweet lands
jarx      = y+8
drop      = let         ; two: how high the falling sweet is
; Outbid. The guesses are in hits
lots      = y           ; two: jars won
miss      = y+2         ; two: how far out, all told
who       = y+4         ; whose turn
second    = y+5         ; 1 for the second guess of a jar
jseed     = y+6
jrows     = y+7
jcount    = y+8
jshown    = y+9         ; how many rows of the jar show
rep       = y+14        ; frames until a held lever steps again
seen      = y+15        ; the recount
NOSACK    = $FF
SACKTOP   = 30          ; the top of the flight
SACKLOW   = 53          ; low enough to kick
SACKEND   = 63
; the drawing of it uses the letters' bytes
q0        = chr
q1        = chr+2
s0        = chr+4       ; the foot of each shot
s1        = chr+5
zb        = chr+6
bob       = chr+7
; and the drawing of the shapes uses the letters' bytes
p0        = chr
p1        = chr+2
zk        = chr+4       ; row being drawn
zr        = chr+5       ; lines of the top row that show
zf        = chr+6
zshow     = chr+7
zstop     = chr+8

; The cartridge's own 128 bytes: read here, written 128 lower (- WR). No inc, dec or asl on these.
WR        = $80
  SEG.U extra
  ORG $1080
LollyG    ds 16         ; what goes with the pair who are playing, all put here by LoadK: their sweets,
ToffeeG   ds 16
Own       ds 2          ; colours,
StripG    ds 2          ; sweets in a strip,
RedS      ds 2          ; two shades each,
BlueS     ds 2
NameMsg   ds 2          ; names,
DimCol    ds 2          ; and the colours of a guess
LitCol    ds 2
golds     ds 4          ; the medals of all four; gold, silver and bronze stay together
silvers   ds 4
bronzes   ds 4
points    ds 4
joined    ds 4          ; is anybody in this seat? 0 lolly, 1 toffee, 2 jelly baby, 3 allsort
cpus      ds 4          ; and is it the computer?
errl      ds 4          ; how each did in this game: less is better
errh      ds 4
rank      ds 4          ; 0 for the best
four      ds 1          ; four are playing
pairn     ds 1          ; which pair is playing: 0 lolly and toffee, 1 jelly baby and allsort
heat      ds 1          ; a bit for everybody who has been, 15 when the podium need not wait
ownm      ds 1          ; who has a stick of their own: $F0 the jelly baby, $0F the allsort
quad      ds 1          ; a Quadtari in the left port $F0, in the right $0F
quadt     ds 1          ; as it looks at the end of the picture
nthgo     ds 1          ; how many times this game has been played, or a surprise
pads      ds 1          ; paddles in the left port $F0, in the right $0F
potx      ds 2          ; which knob to time, for each of the two in a game for two, or the one whose turn it is: minus for none
padph     ds 1          ; Outbid: which half of the knob this picture sees, bit 7
dim       ds 4          ; grey: out of it
timel     ds 4          ; when each let go or pressed
timeh     ds 4
planl     ds 4          ; when the computer means to
planh     ds 4
look      ds 1          ; $80 the numbers show, $40 columns under the sweets and a line across, $20 columns
sky4      ds 1
sticksb   ds 1          ; the levers of the third and fourth sticks
pass      ds 1          ; one joystick is going round in this party
pa        ds 1          ; who is on the left in a game for two, and on the right: 4 for nobody
pb        ds 1
turnp     ds 1          ; whose turn it is with the stick
spot      ds 4          ; the board: the square everybody is on,
bturn     ds 1          ; whose turn it is,
bround    ds 1          ; how many times round everybody,
sq        ds 1          ; the kind of square, 0 for one that everyone plays,
rival     ds 1          ; and who else is in a duel
  ECHO "Extra memory: bytes free", [$1100 - .]d

; Every bank has the same bytes here, so a swap can happen in the middle of them.
; Banks: 0 pictures, 1 more pictures, 2 more rules, 3 rules, 4 words, 5 the party's pictures, 6 the party's rules, 7 the games all four play at once, 8 who plays next, 9 the board.
  MAC SWAPS
To{1}Pictures
  sta $1FE0
  jmp Pictures
To{1}Rules
  sta $1FE3
  jmp FrameBack
To{1}Sky
  sta $1FE1
  jmp MoreSky
To{1}Ground
  sta $1FE0
  jmp Ground
To{1}More
  sta $1FE2
  jmp More
To{1}Back
  sta $1FE3
  jmp MoreBack
To{1}Words
  sta $1FE4
  jmp Words
To{1}Said
  sta $1FE0
  jmp Said
{1}Boot
  sta $1FE3
  jmp Reset
{1}Far                             ; bank X, at the address on the stack
  sta $1FE0,x
  rts
  ENDM
  MAC FARJ                         ; go to a place, its bank, this bank's letter. It returns to whoever called, if X gives their bank
  lda #>[{1}-1]
  pha
  lda #<[{1}-1]
  pha
  ldx #{2}
  jmp {3}Far
  ENDM

; ============================================================ the pictures
  SEG code
  ORG $1000
  RORG $D000
  ds 256                ; the extra memory is here
PlaceX SUBROUTINE                  ; A = where across, X = 0 or 1 for the sweets, 2 for the marker; two lines
  sta WSYNC
  sec
.d
  sbc #15
  bcs .d
  eor #7
  asl
  asl
  asl
  asl
  sta HMP0,x
  sta RESP0,x
  sta WSYNC
  rts

TextPlace SUBROUTINE               ; five lines
  lda #53
  ldx #0
  jsr PlaceX
  lda #61
  inx
  jsr PlaceX
  sta WSYNC
  sta HMOVE
  lda #3
  sta NUSIZ0
  sta NUSIZ1
  sta VDELP0
  sta VDELP1
  rts

; A line of words. Set the timer, fill chr, then call this.
  MAC PACK                         ; chr to buf
  tsx
  stx tmp
  ldx #buf+29           ; the letters are packed into buf by pushing them
  txs
  ldx #10
{1}
  stx cnt
  ldy chr,x
  lda chr+1,x
  tax
ROW SET 4
  REPEAT 5
  lda Font+ROW,y
  eor Font+ROW,x
  and #$F0
  eor Font+ROW,x
  pha
ROW SET ROW-1
  REPEND
  ldx cnt
  dex
  dex
  bpl {1}
  ldx tmp
  txs
  ENDM
TextDraw SUBROUTINE
  PACK .c
TextShow                           ; buf, once the timer ends
  lda tcol
  sta COLUP0
  sta COLUP1
  lda #15
  sta cnt
  lda #0
  sta row
.w
  lda INTIM
  bne .w
  jmp .draw
  ALIGN 64
.draw
  sta WSYNC
  ldx row
  lda buf,x
  sta GRP0
  lda buf+5,x
  sta GRP1
  lda buf+10,x
  sta GRP0
  lda buf+25,x
  sta tmp
  ldy buf+20,x
  lda buf+15,x
  ldx tmp
  sta GRP1
  sty GRP0
  stx GRP1
  sta GRP0
  dec cnt
  ldx cnt
  lda Rows,x
  sta row
  bpl .draw
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0
  rts

ShowMsg SUBROUTINE                 ; X = message: copy it to chr. The words are in the next bank
  jmp ToPWords
Said
  rts

TwoDigits SUBROUTINE               ; A = 0 to 99, to chr+X; no leading nought
  ldy #0
  cmp #50               ; a big number takes no longer than a small one, or the medal table would be a line too long
  bcc .small
  sbc #50
  ldy #5
.small
  sec
.ten
  sbc #10
  bcc .units
  iny
  bcs .ten
.units
  adc #10
  pha
  tya
  beq .blank
  jsr Digit
.blank
  sta chr,x
  pla
  inx
  jsr Digit
  sta chr,x
  rts
Digit SUBROUTINE                   ; A = 0 to 9 to its letter code
  sta tmp
  asl
  asl
  adc tmp
  adc #C_0
  rts

HeadLine SUBROUTINE                ; the first line of words, with the time if it needs one
  ldx msg1
  jsr ShowMsg
  lda msg1
  cmp #M_Seconds
  beq .number
  cmp #M_Swt4
  bcc .nt
  cmp #M_ToWin+1
  bcs .nt
.number
  lda target
  ldx #1
  jsr TwoDigits
.nt
  rts

; the stage: two sweets, two steps, X = its height
  ALIGN 256
Stage SUBROUTINE
  lda #0
  sta g1
  sta pl
  sta pr
  sta tmp
.unit
  sta WSYNC
  lda tmp
  sta GRP0
  lda g1
  sta GRP1
  lda pl
  sta PF1
  dex
  txa                   ; the left sweet's next row
  sec
  sbc y
  cmp #16
  bcs .n0
  tay
  lda LollyG,y
  bcc .s0
.n0
  lda #0
  nop
.s0
  sta tmp
  nop
  lda pr
  sta PF1
  sta WSYNC
  lda pl
  sta PF1
  txa                   ; the right sweet's next row
  sec
  sbc y+1
  cmp #16
  bcs .n1
  tay
  lda ToffeeG,y
  bcc .s1
.n1
  lda #0
  nop
.s1
  sta g1
  cpx hl
  lda #0
  bcs .l
  lda #$7E
.l
  tay
  lda pr
  sta PF1
  sta WSYNC
  lda pl
  sta PF1
  sty pl
  cpx hr
  lda #0
  bcs .r
  lda #$7E
.r
  sta tmp2
  txa                   ; the potato, four steps tall (carry is set: there are no podium steps when there is a potato)
  sbc bally
  cmp #4
  lda #$FF
  adc #0
  sta ENABL
  lda pr
  sta PF1
  lda tmp2
  sta pr
  txa
  bpl .unit
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0              ; and the copy the words' double buffering would show
  sta PF1
  rts

Band SUBROUTINE                    ; X lines of bar[], six playfield bytes, on their own
.b
  sta WSYNC
  lda bar
  sta PF0
  lda bar+1
  sta PF1
  lda bar+2
  sta PF2
  nop
  nop
  nop
  nop
  lda bar+3
  sta PF0
  nop
  nop
  lda bar+4
  sta PF1
  nop
  nop
  lda bar+5
  sta PF2
  dex
  bne .b
  sta WSYNC
PfOff SUBROUTINE
  lda #0
  sta PF0
  sta PF1
  sta PF2
  rts

Knob2 SUBROUTINE                   ; is either knob in the left port still waiting? It counts for two
  bit INPT0
  bmi .a
  inc potA
  inc potA
.a
  bit INPT1
  bmi .b
  inc potB
  inc potB
.b
  rts
Skip SUBROUTINE                    ; X lines
  sta WSYNC
  dex
  bne Skip
  rts

FillBar SUBROUTINE                 ; bar[] = A dots, from the left
  ldx #0
.f
  sta tmp
  cmp #5
  bcc .a0
  lda #4
.a0
  tay
  lda LoMask,y
  asl
  asl
  asl
  asl
  sta bar,x
  lda tmp
  sec
  sbc #4
  jsr Up8
  lda HiMask,y
  sta bar+1,x
  lda tmp
  sec
  sbc #12
  jsr Up8
  lda LoMask,y
  sta bar+2,x
  lda tmp
  sec
  sbc #20
  bcs .more
  lda #0
.more
  inx
  inx
  inx
  cpx #6
  bne .f
  rts
Up8 SUBROUTINE                     ; Y = A kept between 0 and 8, carry clear means below 0
  bcs .pos
  ldy #0
  rts
.pos
  cmp #9
  bcc .ok8
  lda #8
.ok8
  tay
  rts

FillMirror SUBROUTINE              ; bar[] = A dots each side of the middle (use with CTRLPF = 1)
  sta tmp
  sec
  sbc #0
  jsr Up8
  lda HiMask,y
  sta bar+2
  sta bar+5
  lda tmp
  sec
  sbc #8
  jsr Up8
  lda LoMask,y
  sta bar+1
  sta bar+4
  lda tmp
  sec
  sbc #16
  jsr Up8
  lda HiMask,y
  sta bar
  sta bar+3
  rts

LoMask
  .byte $00,$01,$03,$07,$0F,$1F,$3F,$7F,$FF
HiMask
  .byte $00,$80,$C0,$E0,$F0,$F8,$FC,$FE,$FF
Rows
  .byte $FF,4,4,4,3,3,3,2,2,2,1,1,1,0,0

StagePlace SUBROUTINE              ; put the sweets on the stage: five lines
  lda #0
  sta VDELP0
  sta VDELP1
  lda #21
  ldx #0
  jsr PlaceX
  lda #117
  inx
  jsr PlaceX
  sta WSYNC
  sta HMOVE
  lda #5                ; double width
  sta NUSIZ0
  sta NUSIZ1
  lda #$31              ; mirrored, and a wide potato
  sta CTRLPF
  sta VDELBL
  lda #128
  sta bally
  rts

FloorDraw SUBROUTINE               ; the counter they stand on: eight lines
  ldx #8
.fl
  sta WSYNC
  lda FloorCol-1,x
  sta COLUBK
  dex
  bne .fl
  sta WSYNC
  stx COLUBK
  rts
FloorCol
  .byte $40,$40,$42,$42,$42,$42,$44,$46

; ---- title
ShowTitle SUBROUTINE
  jsr TextPlace         ; the first line of words is made up here, over the title, and shown under it
  sta WSYNC
  sta HMCLR
  lda #T_LINES
  sta TIM64T
  ldx msg1
  jsr ShowMsg
  PACK .p1
.top
  lda INTIM
  bne .top
  sta CTRLPF
  ldx #TOPSKIP
  jsr Skip
  sta VBLANK            ; the picture starts here, on the same line as every other screen's
  sta potA
  sta potB
  ldy #TOPGAP/4         ; the knobs are timed all the way down the title
.tg
  jsr Knob2
  ldx #4
  jsr Skip
  dey
  bne .tg
  ldy #LOGOROWS-1
.row
  lda LogoCol,y
  sta COLUPF
  ldx #3
.ln
  sta WSYNC
  lda Logo0,y
  sta PF0
  lda Logo1,y
  sta PF1
  lda Logo2,y
  sta PF2
  nop
  lda Logo3,y
  sta PF0
  nop
  lda Logo4,y
  sta PF1
  nop
  nop
  lda Logo5,y
  sta PF2
  dex
  beq .end
  lda INPT0-1,x         ; one knob on one line, the other on the next
  bmi .ln
  inc potA-1,x
  bpl .ln
.end
  dey
  bpl .row
  sta WSYNC
  jsr PfOff
  lda #T_GAP
  sta TIM64T
  jsr Knob2
  ldx #0
  jsr Tint
  jsr TextShow
  lda #T_LINES+1
  sta TIM64T
  jsr Knob2
  lda anyin             ; the second line: how many games, or the level, or the time left to join
  beq .words
  lda clock
  bmi .words
  lda #1
  sta CTRLPF
  lda #GOLD
  sta COLUPF
  lda len
  jsr FillMirror
  jsr Knob2
.bar
  lda INTIM
  bne .bar
  ldx #5
  jsr Skip
  ldx #6
  jsr Band
  ldx #4
  jsr Skip
  beq .placed
.words
  ldx msg2
  jsr ShowMsg
  jsr Knob2
  lda msg2
  cmp #M_Games
  bcc .nogames
  cmp #M_Turns+1
  bcs .nogames
  lda target
  ldx #2
  jsr TwoDigits
.nogames
  ldx #1
  jsr Tint
  jsr TextDraw
.placed
  FARJ FootTitle,5,P
TitleEnd
  jsr FloorDraw
  ldx #1
  jsr Skip
  jmp FrameEnd
Colour
  .byte RED,BLUE,GREEN,YELLOW
Names
  .byte M_Lolly,M_Toffee,M_Jelly,M_Allsort
Tint SUBROUTINE                    ; the colour of line X: while somebody is choosing, the one they are changing is lit
  lda clock
  bpl .plain
  lda menu
  beq .bag
  lda #1
.bag
  eor TintIs,x
  tax
  lda TintCol,x
  sta tcol
  rts
.plain
  lda TintCol+2,x
  sta tcol
  rts
TintIs
  .byte 0,1
TintCol
  .byte WHITE,GREY,WHITE,GOLD
LogoCol
  .byte $42,$44,$44,$46,$46,$48,$48,0,$84,$86,$86,$88,$88,$8A,$8A

; ---- YOUR MIX: a shelf of the twelve games, a sweet standing on it for each one in the bag
ShowMix SUBROUTINE
  ldx #1
  jsr Skip
  stx potA
  ldy #MIXTOP/3
.m
  jsr Knob2
  ldx #3
  jsr Skip
  dey
  bne .m
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #T_LINES
  sta TIM64T
  jsr Knob2
  ldx msg1
  jsr ShowMsg
  jsr Knob2
  lda inbag
  ldx #10
  jsr TwoDigits
  lda #WHITE
  sta tcol
  jsr TextDraw
  lda #T_LINES
  sta TIM64T
  jsr Knob2
  ldx msg2
  jsr ShowMsg
  jsr Knob2
  ldx #GREY
  lda ticked
  beq .out
  ldx #GOLD
.out
  stx tcol
  jsr TextDraw
  lda #MIXTIME          ; which dots of the shelf to light
  sta TIM64T
  jsr Knob2
  FARJ ShelfDots,10,P   ; in the paddles' bank, where there is room
MixShelf
  lda #GOLD
  sta COLUPF
.wait
  lda INTIM
  bne .wait
  bit INPT0
  bmi .k
  inc potA
  inc potA
.k
  ldx #14
  jsr Band
  ldx #5
.plank
  lda Shelf,x
  sta bar,x
  dex
  bpl .plank
  lda #FLOOR
  sta COLUPF
  ldx #3
  jsr Band
  jsr StagePlace
  sta WSYNC
  sta HMCLR
  jsr Knob2
  ldx cur
  lda StandAt,x
  ldx #0
  jsr PlaceX
  sta WSYNC
  sta HMOVE
  lda #RED
  sta COLUP0
  lda #SKY
  sta WSYNC
  sta COLUBK
  ldx #20
  jsr Stage
  jsr Knob2
  jsr FloorDraw
  jmp FrameEnd
StandAt
  .byte 0,12,24,36,48,60,72,84,96,108,120,132,138

; ---- the stage with two lines of words over it
ShowStage SUBROUTINE
  lda state
  cmp #S_HOT
  lda #80
  bcc .nopot
  lda bx
.nopot
  ldx #4                ; the potato
  jsr PlaceX
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #0                ; some of them start higher up: the picture is turned on where it always is
  sta VBLANK
  lda #T_LINES
  sta TIM64T
  jsr HeadLine
  lda #WHITE
  sta tcol
  jsr TextDraw
  lda #T_LINES
  sta TIM64T
  ldx msg2
  jsr ShowMsg
  lda msg2
  cmp #M_Bangs          ; BANGS and WINS are the last two messages
  bcc .notally
  lda bangs
  jsr Digit
  sta chr
  lda bangs+1
  jsr Digit
  sta chr+10
.notally
  lda #GOLD
  sta tcol
  jsr TextDraw
  lda four
  beq .pair
  lda state
  cmp #S_FOUR
  bne .podium
  FARJ FootFour,5,P
.podium
  cmp #S_PODIUM
  beq .yes
  cmp #S_FINAL
  bne .pair
.yes
  FARJ FootStage,5,P
.pair
  jsr StagePlace
  sta WSYNC
  sta HMCLR
  lda #5                ; always the same time, whatever the colours and the bar
  sta TIM64T
  lda Own
  sta COLUP0
  lda Own+1
  sta COLUP1
  lda #WHITE
  sta COLUPF
  ldy state
  cpy #S_HOT
  bcc .cold
  cpy #S_SHOOT
  bcs .shoot
  lda #POTATO
  ldx beatt             ; it glows with each tick
  beq .dull
  lda #GOLD
.dull
  sta COLUPF
  cpy #S_BANG
  beq .bang
  lda by
  sta bally
  jmp .cold
.bang
  ldx holder            ; covered in soot
  lda #$02
  sta COLUP0,x
  lda t                 ; one flash
  cmp #8
  lda #GOLD
  bcc .sky
  bcs .cold
.shoot
  ldx #1                ; out of it: grey
.out
  lda early,x
  beq .in
  lda #GREY
  sta COLUP0,x
.in
  dex
  bpl .out
  cpy #S_BELL           ; the bell is a flash too
  bne .cold
  lda t
  cmp #10
  lda #WHITE
  bcc .sky
.cold
  lda #SKY
  cpy #S_FINAL
  bne .sky
  lda t                 ; the sky changes colour for the champion
  asl
  and #$F0
  ora #$0C
.sky
  sta tmp2
  lda #0                ; the bar: they hang from it, or it is the time left
  cpy #S_ASK
  bne .notask
  lda len
.notask
  cpy #S_PODIUM
  bcs .fill
  lda #20
.fill
  jsr FillMirror
.wb
  lda INTIM
  bne .wb
  ldx #3
.hb
  sta WSYNC
  lda bar
  sta PF0
  lda bar+1
  sta PF1
  lda bar+2
  sta PF2
  dex
  bne .hb
  sta WSYNC
  lda tmp2
  sta COLUBK
  lda #0
  sta PF0
  sta PF1
  sta PF2
  ldx #32
  jsr Stage
  jsr FloorDraw
  jmp FrameEnd

; ---- the reveal
ShowReveal SUBROUTINE
  ldx #6
  jsr Skip
  lda #114              ; the marker stands at the true time
  ldx #2
  jsr PlaceX
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #T_LINES
  sta TIM64T
  jsr HeadLine
  lda #WHITE
  sta tcol
  jsr TextDraw
  lda #0
  sta CTRLPF
  sta g1                ; which player
.who
  lda #T_LINES+4         ; more to work out here
  sta TIM64T
  ldx g1
  lda Own,x
  sta tcol
  lda down,x            ; has the bar stopped?
  bne .off
  lda NameMsg,x
  tax
  jsr ShowMsg
  jmp .words
.off
  lda esec,x
  ora ehun,x
  bne .some
  ldx #M_Exact
  jsr ShowMsg
  jmp .words
.some
  ldy over,x
  beq .un
  ldy #1
  lda kind
  cmp #K_OVER
  bne .un
  iny
.un
  lda OffMsg,y
  tax
  jsr ShowMsg
  ldx g1
  lda esec,x
  ldx #0
  jsr TwoDigits
  ldx g1
  lda ehun,x
  pha
  lsr
  lsr
  lsr
  lsr
  jsr Digit
  sta chr+3
  pla
  and #15
  jsr Digit
  sta chr+4
.words
  jsr TextDraw
  lda #$10
  sta NUSIZ0
  ldx g1
  lda Own,x
  sta COLUPF
  lda #WHITE
  sta COLUP0
  lda #6                ; a longer bar takes longer to work out: always wait the same
  sta TIM64T
  lda len,x
  jsr FillBar
.wb
  lda INTIM
  bne .wb
  sta WSYNC
  lda #2
  sta ENAM0
  ldx #4
  jsr Skip
  ldx #14
  jsr Band
  ldx #4
  jsr Skip
  lda #0
  sta ENAM0
  lda #3
  sta NUSIZ0
  inc g1
  lda g1
  cmp #2
  beq .done
  ldx #6
  jsr Skip
  jmp .who
.done
  ldx #16
  jsr Skip
  jmp FrameEnd
OffMsg
  .byte M_Under,M_OverBy,M_Outside

; ---- the medal table
ShowTable SUBROUTINE
  lda four              ; four need every line there is
  bne .top
  ldx #4
  jsr Skip
.top
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #0
  sta g1
ShowWho
  lda #T_LINES
  sec
  sbc four
  sta TIM64T
  ldx g1
  lda Colour,x
  sta tcol
  lda Names,x
  tax
  jsr ShowMsg
  ldx g1
  lda points,x
  ldx #10
  jsr TwoDigits
  jsr TextDraw
  lda four
  bne .small
  lda #GOLD
  sta tcol
  ldx g1
  lda golds,x
  jsr Medals
  lda #SILVER
  sta tcol
  ldx g1
  lda silvers,x
  jsr Medals
  inc g1
  lda g1
  cmp #2
  bne ShowWho
  jmp FrameEnd
.small                  ; four players: the medals are drawn in the other bank
  FARJ FootTable,5,P
TableBack
  inc g1
  lda g1
  cmp #4
  beq TableEnd
  jmp ShowWho
TableEnd
  ldx #SKIP_TABLE
  jsr Skip
  jmp FrameEnd
SKIP_TABLE = 3
Medals SUBROUTINE                  ; a line of A medals
  ldy #T_LINES-2
  sty TIM64T
  ldx #11
  ldy #C_SPACE
.sp
  sty chr,x
  dex
  bpl .sp
  tax
  beq .none
  cpx #7
  bcc .fit
  ldx #6
.fit
  txa                   ; a medal is two letters wide
  asl
  tax
.put
  lda #C_MEDAL+5
  sta chr-1,x
  lda #C_MEDAL
  sta chr-2,x
  dex
  dex
  bne .put
.none
  jmp TextDraw

; ---- How many?: falling shapes, never more than two on a line, so nothing flickers
; Each row is 32 lines: eight to put the two shapes in place, 24 to draw them.
  MAC PLACED                       ; pointer, colour register, first place across, 0 or 1
  lda zk
  asl
  IF {4}
  sec
  ELSE
  clc
  ENDIF
  adc seed
  tay
  lda MixP,y            ; bits 0-1 shape, 2-4 across, 5-6 down, 6-7 colour
  sta tmp
  and #3
  tay
  lda Bits,y
  and zshow
  bne .ok
  ldy #0
.ok
  lda tmp
  and #$60
  lsr
  lsr
  lsr
  lsr
  clc
  adc ShapeLo,y
  sta {1}
  sta WSYNC
  lda tmp
  rol
  rol
  rol
  and #3
  tay
  lda ShapeCol,y
  sta {2}
  lda tmp
  and #$1C
  asl
  adc #{3}
  ldx #{4}
  jsr PlaceX
  ENDM

RowSet SUBROUTINE                  ; eight lines
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  PLACED p0,COLUP0,8,0
  jsr RowSet2
  sta WSYNC
  sta HMOVE
  dec zk
RowShow SUBROUTINE                 ; does row zk have anything to show?
  lda zk
  cmp rows
  lda #0
  bcs .none
  lda shown
.none
  sta zshow
  rts
RowSet2 SUBROUTINE
  PLACED p1,COLUP1,84,1
  rts

RowDraw SUBROUTINE                 ; from line Y of the row down to zstop
.l
  sta WSYNC
  lda (p0),y
  sta GRP0
  lda (p1),y
  sta GRP1
  dey
  cpy zstop
  bne .l
  rts

ShapeZone SUBROUTINE               ; X whole rows, and one more shared between the top and the bottom
  stx zf
  lda #5
  sta NUSIZ0
  sta NUSIZ1
  lda #0
  sta VDELP0
  sta VDELP1
  sta zstop
  lda #>Shapes
  sta p0+1
  sta p1+1
  sta WSYNC
  lda pos
  and #31
  sta zr
  lda pos
  lsr
  lsr
  lsr
  lsr
  lsr
  sta zk
  lda pos+1
  asl
  asl
  asl
  ora zk
  sta zk
  jsr RowShow
  jsr RowSet
  ldy zr                ; the foot of the row coming in
  beq .full
.blank
  cpy #25
  bcc .top
  sta WSYNC
  dey
  bne .blank
.top
  jsr RowDraw
.full
  jsr RowSet
  ldy #24
  jsr RowDraw
  dec zf
  bne .full
  ldx zr                ; the head of the row going out
  cpx #24
  bcs .wait
  jsr RowSet
  lda zr
  sta zstop
  ldy #24
  jsr RowDraw
  jmp .end
.wait
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  inx
  cpx #32
  bne .wait
.end
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0              ; and the copy the words' double buffering would show
  rts

Lip SUBROUTINE                     ; the shelf they fall from: six lines
  lda #FLOOR
  sta WSYNC
  sta COLUBK
  ldx #4
  jsr Skip
  lda #0
  sta COLUBK
  rts

ShowFall SUBROUTINE
  ldx #SKIP_FALL
  jsr Skip
  jsr Lip
  ldx #4
  jsr ShapeZone
  jsr FloorDraw
  jmp FrameEnd

ShowCount SUBROUTINE
  ldx #SKIP_COUNT
  jsr Skip
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #T_LINES
  sta TIM64T
  ldy shape
  ldx CountMsg,y
  jsr ShowMsg
  lda count
  ldx #0
  jsr TwoDigits
  lda #WHITE
  sta tcol
  jsr TextDraw
  ldx #3
  jsr Skip
  jsr Lip
  ldx #1
  jsr ShapeZone
  ldx #3
  jsr Skip
  lda four
  beq .two
  FARJ FootCount,5,P
.two
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #0
  sta g1
.who
  lda #T_LINES
  sta TIM64T
  ldx g1
  lda NameMsg,x
  tax
  jsr ShowMsg
  ldx g1
  lda guess,x
  ldx #10
  jsr TwoDigits
  ldx g1
  lda count             ; a guess lights up when the count gets there
  cmp guess,x
  lda DimCol,x
  bcc .dim
  lda LitCol,x
.dim
  sta tcol
  jsr TextDraw
  inc g1
  lda g1
  cmp #2
  bne .who
  jmp FrameEnd
CountMsg
  .byte 0,M_CStar,M_CBall,M_CSquare
Bits
  .byte 0,2,4,8
ShapeCol
  .byte $48,$1C,$C8,$9A

ShowMore SUBROUTINE
  sta WSYNC
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #T_LINES+2        ; numbers up to 99 take a little longer
  ldy game
  cpy #G_OUTBID
  bne .time
  lda #T_LINES+6        ; and three of them longer still
.time
  sta TIM64T
  ldy game
  ldx TallyMsg-G_DUCK,y
  jsr ShowMsg
  lda hits
  ldx #0
  jsr TwoDigits
  lda cpu+1             ; no score for nobody
  cmp #2
  beq .alone
  lda hits+1
  ldx #10
  jsr TwoDigits
.alone
  lda game              ; the right number, between the two guesses
  cmp #G_OUTBID
  bne .two
  lda part
  cmp #P_TELL
  bne .two
  lda seen
  ldx #5
  jsr TwoDigits
.two
  lda #GOLD
  sta tcol
  jsr TextDraw
  jmp ToPSky
TallyMsg
  .byte M_Ducks,M_Kicks,M_Sweets,M_Blocks,M_Tunes,M_Points,M_Sweets,M_Bids
Ground
  jsr FloorDraw
  jmp FrameEnd

Pictures SUBROUTINE                ; draw this state's screen
  ldx state
  lda ShowHi,x
  pha
  lda ShowLo,x
  pha
  rts
FrameEnd
  jmp ToPRules

T_LINES = 19
T_EARLY = 14
T_GAP = 12
TOPSKIP = 3
TOPGAP = 12
MIXTOP = 9
MIXTIME = 14
T_SCENE = 33
SKIP_FALL = 8
SKIP_COUNT = 2
  include "data.inc"
ShowLo
  .byte <[ShowTitle-1],<[ShowStage-1],<[ShowStage-1],<[ShowReveal-1],<[ShowStage-1],<[ShowTable-1],<[ShowStage-1]
  .byte <[ShowStage-1],<[ShowFall-1],<[ShowStage-1],<[ShowCount-1],<[ShowStage-1],<[ShowStage-1],<[ShowStage-1]
  .byte <[ShowStage-1],<[ShowStage-1],<[ShowStage-1],<[ShowStage-1],<[ShowStage-1],<[ShowMore-1],<[ShowMix-1],<[ShowStage-1],<[ShowStage-1]
ShowHi
  .byte >[ShowTitle-1],>[ShowStage-1],>[ShowStage-1],>[ShowReveal-1],>[ShowStage-1],>[ShowTable-1],>[ShowStage-1]
  .byte >[ShowStage-1],>[ShowFall-1],>[ShowStage-1],>[ShowCount-1],>[ShowStage-1],>[ShowStage-1],>[ShowStage-1]
  .byte >[ShowStage-1],>[ShowStage-1],>[ShowStage-1],>[ShowStage-1],>[ShowStage-1],>[ShowMore-1],>[ShowMix-1],>[ShowStage-1],>[ShowStage-1]
  ECHO "Pictures: bytes free", [$DFA0 - .]d

  ORG $1FA0
  RORG $DFA0
  SWAPS P
  ORG $1FFC
  RORG $DFFC
  .word PBoot
  .word PBoot

; ============================================================ more pictures
  ORG $2000
  RORG $B000
  ds 256                ; the extra memory is here
PlaceB SUBROUTINE                  ; the same as PlaceX, for this bank
  sta WSYNC
  sec
.d
  sbc #15
  bcs .d
  eor #7
  asl
  asl
  asl
  asl
  sta HMP0,x
  sta RESP0,x
  sta WSYNC
  rts

; One duck: player 0 or 1
  MAC DUCK
  ldx zb
  ldy bob
  lda duck+{1}*4,x
  cmp #GONE
  bne .here
  ldy #<[NoDuck-1]
  lda #0
.here
  sty q{1}
  pha
  lda facing+{1}
  and BandBit,x
  beq .right
  lda #8
.right
  sta REFP{1}
  pla
  ldx #{1}
  jsr PlaceB
  ENDM

; ---- Duck shoot: four rows of ducks, one of each colour to a row, and a shot each.
; A row is 24 lines: seven to put the ducks in place, 17 to draw them.
MoreSky SUBROUTINE
  ldx game
  lda SkyHi-G_DUCK,x
  pha
  lda SkyLo-G_DUCK,x
  pha
  rts
SkyLo
  .byte <[DuckSky-1],<[SackSky-1],<[SackSky-1],<[StackSky-1],<[CopySky-1],<[DoorSky-1],<[JarSky-1],<[LotSky-1]
SkyHi
  .byte >[DuckSky-1],>[SackSky-1],>[SackSky-1],>[StackSky-1],>[CopySky-1],>[DoorSky-1],>[JarSky-1],>[LotSky-1]
DuckSky SUBROUTINE
  lda #0
  sta VDELP0
  sta VDELP1
  lda #$20              ; shots four dots wide
  sta NUSIZ0
  sta NUSIZ1
  lda #GUN0
  ldx #2
  jsr PlaceB
  lda #GUN1
  inx
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  lda Own
  sta COLUP0
  lda Own+1
  sta COLUP1
  lda #5                ; a black frame at the sides, in front, for the ducks to come out of
  sta CTRLPF
  lda #>DuckG
  sta q0+1
  sta q1+1
  lda #0
  sta COLUPF
  sta HMM0
  sta HMM1
  ldx #1
.shot
  lda shot,x
  beq .none
  sec
  sbc #136              ; eight below the tip, with the 128 below
.none
  eor #128
  sta s0,x
  dex
  bpl .shot
  lda #3
  sta zb
  sta WSYNC
  lda #SKY
  sta COLUBK
  lda #$70
  sta PF0
.row
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  ldx zb
  lda wlo               ; every other row bobs up and down
  lsr
  lsr
  lsr
  and BobMask,x
  tay
  lda Bobs,y
  clc
  adc #<[DuckG-1]
  sta bob
  sta WSYNC
  jsr Duck0
  jsr Duck1
  sta WSYNC
  sta HMOVE
  ldx zb
  lda RowTop,x
  tax
  ldy #17
.line
  sta WSYNC
  lda (q0),y
  sta GRP0
  lda (q1),y
  sta GRP1
  txa
  sec
  sbc s0
  cmp #8
  lda #$FF
  adc #0
  sta ENAM0
  txa
  sec
  sbc s1
  cmp #8
  lda #$FF
  adc #0
  sta ENAM1
  dex
  dey
  bne .line
  dec zb
  bpl .row
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta ENAM0
  sta ENAM1
  sta REFP0
  sta REFP1
  lda #21               ; the sweets, below the sky
  ldx #0
  jsr PlaceB
  lda #117
  inx
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  lda #5
  sta NUSIZ0
  sta NUSIZ1
  ldy #15
.sweet
  sta WSYNC
  lda LollyG,y
  sta GRP0
  lda ToffeeG,y
  sta GRP1
  sta WSYNC
  dey
  bpl .sweet
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0              ; and the copy the words' double buffering would show
  sta PF0
  jmp ToSGround
; ---- Hacky sack and Catch: a strip each, one over the other. A strip is black for ten lines while things are put in place,
; then 56 lines of sky, then the ground. One player sprite is the sweet; the other sprite, a shot and the ball are the sacks.
u0        = chr+2       ; the foot of each sack, in steps of two lines
v0        = chr+5       ; and whether it shows on this line
strip     = chr+8
zk4       = chr+11
pot       = chr+9       ; two: the knobs. Each step is two lines
  MAC KNOBS                        ; {1} for each that is still waiting
  ldx potx
  lda INPT0,x
  bmi .n1
  REPEAT {1}
  inc pot
  REPEND
.n1
  ldx potx+1
  lda INPT0,x
  bmi .n2
  REPEAT {1}
  inc pot+1
  REPEND
.n2
  ENDM
KnobTwo SUBROUTINE
  KNOBS 2
  rts
SackSky SUBROUTINE
  lda #0
  sta pot
  sta pot+1
  sta VDELP0
  sta VDELP1
  sta VDELBL
  sta NUSIZ0
  sta strip
  sta PF0
  lda #$20              ; the shot and the ball four dots wide
  sta NUSIZ1
  sta CTRLPF
  lda #POTATO
  sta COLUP1
  lda #GOLD
  sta COLUPF
.strip
  sta WSYNC
  lda #0
  sta COLUBK
  sta HMCLR
  ldx strip
  lda Own,x
  sta COLUP0
  ldy game
  cpy #G_CATCH
  bne .sacks
  sta COLUP1            ; sweets of your own colour, and a brick or a big sweet
  ldy big
  bne .gold
  ldy #POTATO
  sty COLUPF
.gold
  lda #$30
  sta CTRLPF
  ldy kick,x
  beq .sacks
  lda #GREY             ; dazed
  sta COLUP0
.sacks
  lda sx,x
  ldx #0
  jsr PlaceB
  jsr KnobTwo
  ldx strip
  lda sackx,x
  ldx #1
  jsr PlaceB
  jsr KnobTwo
  ldx strip
  lda sackx+2,x
  ldx #3
  jsr PlaceB
  jsr KnobTwo
  ldx strip
  lda sackx+4,x
  ldx #4
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  ldx strip
  ldy sackp,x
  jsr Foot
  sta u0
  ldy kick,x            ; a hop with each kick
  lda game
  cmp #G_SACK
  beq .hops
  ldy #0
.hops
  lda StripG,x
  cpy #10
  bcc .still
  sbc #2
.still
  sta q0
  sta WSYNC
  ldy sackp+2,x
  jsr Foot
  sta u0+1
  lda #>StripL
  sta q0+1
  lda #0
  sta v0
  sta v0+1
  sta v0+2
  sta WSYNC
  ldy sackp+4,x
  jsr Foot
  sta u0+2
  ldx #27
  ldy #55
  sta WSYNC
  lda #SKY
  sta COLUBK
.line
  sta WSYNC
  lda (q0),y
  sta GRP0
  lda v0
  sta GRP1
  lda v0+1
  sta ENAM1
  lda v0+2
  sta ENABL
  dey
  txa
  sec
  sbc u0
  cmp #4
  lda #$FF
  adc #0
  and #$F0
  sta v0
  txa
  sec
  sbc u0+1
  cmp #4
  lda #$FF
  adc #0
  sta v0+1
  sta WSYNC
  lda (q0),y
  sta GRP0
  txa
  sec
  sbc u0+2
  cmp #4
  lda #$FF
  adc #0
  sta v0+2
  dey
  stx zk4
  KNOBS 1
  ldx zk4
  dex
  bpl .line
  sta WSYNC
  lda #FLOOR
  sta COLUBK
  lda #0
  sta GRP0
  sta GRP1
  sta ENAM1
  sta ENABL
  sta WSYNC
  inc strip
  lda strip
  cmp #2
  bcs .out
  jmp .strip
.out
  jmp ToSGround
Foot SUBROUTINE                    ; Y = how far through its flight, to how high it is
  lda #$80
  cpy #NOSACK
  beq .rts
  lda game
  cmp #G_SACK
  beq .arc
  tya                   ; straight down
  lsr
  eor #31
  rts
.arc
  lda SackArc,y
.rts
  rts
; ---- Stack: ten rows of the background, with a different colour for each half. Three lines to work out a row, ten to draw it.
z0        = chr         ; six bytes of background
c0        = chr+8       ; the two pieces in this row
c1        = chr+9
sh0       = chr+10      ; the shades go by turns, and stay with the pieces when the pile moves down
sh1       = chr+11
  MAC PIECE                          ; {1} to three bytes from {2}
  lda {1}
  lsr
  lsr
  lsr
  tay
  lda {1}
  and #7
  sty tmp
  clc
  adc tmp
  tax
  lda Edge0,x
  eor Edge0,y
  sta {2}
  lda Edge1,x
  eor Edge1,y
  sta {2}+1
  lda Edge2,x
  eor Edge2,y
  sta {2}+2
  ENDM
StackSky SUBROUTINE
  sta WSYNC
  ldx #1
.p
  lda hits,x
  sec
  sbc #STACKTOP
  bcs .tall
  lda #0
.tall
  sta sh0,x
  lda fall,x
  beq .swing
  cmp #9
  bne .none
.swing
  lda sw,x
  beq .none
  lda sl,x
  asl
  asl
  asl
  ora sw,x
  bne .c
.none
  lda #0
.c
  sta c0,x
  dex
  bpl .p
  lda #2                ; a colour for each half
  sta CTRLPF
  lda Own
  sta COLUP0
  lda Own+1
  sta COLUP1
  lda #18
  sta zb
  sta WSYNC
  lda #SKY
  sta COLUBK
  ldx #SKIP_STACK
.sk
  sta WSYNC
  dex
  bne .sk
  beq .work
.row
  sta WSYNC
  lda #0
  sta PF0
  sta PF1
  sta PF2
  ldx zb
  lda cell,x
  sta c0
  lda cell+1,x
  sta c1
  txa
  lsr
  sta tmp
  eor sh0
  and #1
  tay
  lda RedS,y
  sta COLUP0
  lda tmp
  eor sh1
  and #1
  tay
  lda BlueS,y
  sta COLUP1
.work
  sta WSYNC
  PIECE c0,z0
  sta WSYNC
  PIECE c1,z0+3
  ldy #10
.line
  sta WSYNC
  lda z0
  sta PF0
  lda z0+1
  sta PF1
  lda z0+2
  sta PF2
  nop
  nop
  nop
  nop
  lda z0+3
  sta PF0
  lda z0+4
  nop
  sta PF1
  lda z0+5
  nop
  nop
  nop
  sta PF2
  dey
  bne .line
  dec zb
  dec zb
  bmi .end
  jmp .row
.end
  sta WSYNC
  lda #0
  sta PF0
  sta PF1
  sta PF2
  lda #1
  sta CTRLPF
  jmp ToSGround
SKIP_STACK = 10
; ---- Copy me: four sweets, up, down, left and right, and below them the two who are playing
rk        = chr+8       ; the row
short     = chr+9       ; how much of the bar has gone
CopySky SUBROUTINE
  lda #0
  sta VDELP0
  sta VDELP1
  sta HMCLR
  sta rk
  lda #5
  sta NUSIZ0
  sta NUSIZ1
  sta WSYNC
  lda #SKY
  sta COLUBK
  lda #1
  sta CTRLPF
  lda #WHITE
  sta COLUPF
  lda #20
  sec
  sbc units
  sta short
.row
  ldx rk
  lda RowX0,x
  ldx #0
  jsr PlaceB
  ldx rk
  lda RowX1,x
  ldx #1
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  ldx rk
  lda RowG0,x
  sta q0
  lda RowG1,x
  sta q1
  lda #>BabyB
  sta q0+1
  sta q1+1
  ldy #GREY
  lda RowN0,x
  cmp lit
  bne .dim0
  ldy RowC0,x
.dim0
  sty COLUP0
  sta WSYNC
  ldy #GREY
  cpx #1                ; only the middle row has two
  bne .dim1
  lda #3
  cmp lit
  bne .dim1
  ldy #BLUE
.dim1
  sty COLUP1
  sta HMCLR
  ldy #15
.line
  sta WSYNC
  lda (q0),y
  sta GRP0
  lda (q1),y
  sta GRP1
  sta WSYNC
  dey
  bpl .line
  sta WSYNC
  iny
  sty GRP0
  sty GRP1
  inc rk
  lda rk
  cmp #3
  bne .row
  lda part              ; the time left, while the players are put in place
  cmp #P_ASK
  bne .nobar
  ldx short
  lda Edge0,x
  eor #$F0
  sta PF0
  lda Edge1,x
  eor #$FF
  sta PF1
  lda Edge2,x
  eor #$FF
  sta PF2
.nobar
  lda #28
  ldx #0
  jsr PlaceB
  lda #124
  inx
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  lda #0
  sta NUSIZ0
  sta NUSIZ1
  sta PF0
  sta PF1
  sta PF2
  ldx #1
.who
  lda StripG,x
  ldy nod,x
  beq .still
  sec
  sbc #2
.still
  sta s0,x
  dex
  bpl .who
  sta WSYNC
  lda s0
  sta q0
  lda s1
  sta q1
  lda #>StripL
  sta q0+1
  sta q1+1
  ldx Own
  lda part              ; grey for a wrong tune
  cmp #P_TELL
  bne .red
  ldy fine
  bne .red
  ldx #GREY
.red
  stx COLUP0
  ldx Own+1
  cmp #P_TELL
  bne .blue
  ldy fine+1
  bne .blue
  ldx #GREY
.blue
  stx COLUP1
  ldy #17
.line2
  sta WSYNC
  lda (q0),y
  sta GRP0
  lda (q1),y
  sta GRP1
  dey
  bpl .line2
  sta WSYNC
  iny
  sty GRP0
  sty GRP1
  sty GRP0
  jmp ToSGround
RowX0
  .byte 69,37,69
RowX1
  .byte 69,101,69
RowG0
  .byte <BabyB,<LollyB,<AllsortB
RowG1
  .byte <NoneB,<ToffeeB,<NoneB
RowN0
  .byte 0,2,1
RowC0
  .byte GREEN,RED,YELLOW
; ---- what the last three games share
m0        = chr+10      ; two: how high each falling sweet is
Begin SUBROUTINE                   ; the sky, and how much of the bar has gone
  lda #0
  sta VDELP0
  sta VDELP1
  sta HMCLR
  sta PF0
  lda #1
  sta CTRLPF
  lda #20
  sec
  sbc units
  sta short
  lda #$FF
  sta m0
  sta m0+1
  sta WSYNC
  lda #SKY
  sta COLUBK
  rts
Gap SUBROUTINE                     ; X lines
.g
  sta WSYNC
  dex
  bne .g
  rts
TimeBar SUBROUTINE                 ; six lines: the time left, while there is something to do
  lda #WHITE
  sta COLUPF
  ldx short
  lda part
  cmp #P_ASK
  beq .on
  ldx #20
.on
  sta WSYNC
  lda Edge0,x
  eor #$F0
  sta PF0
  lda Edge1,x
  eor #$FF
  sta PF1
  lda Edge2,x
  eor #$FF
  sta PF2
  ldx #4
  jsr Gap
  sta WSYNC
  stx PF0
  stx PF1
  stx PF2
  rts

People SUBROUTINE                  ; the two sweets, 81 lines, with something falling on each when m0 says so
  lda #$25
  sta NUSIZ0
  sta NUSIZ1
  lda ppx
  ldx #0
  jsr PlaceB
  lda ppx+1
  inx
  jsr PlaceB
  lda ppx
  clc
  adc #6
  inx
  jsr PlaceB
  lda ppx+1
  clc
  adc #6
  inx
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  ldx #1
.who
  lda StripG,x
  ldy nod,x
  beq .still
  sec
  sbc #2
.still
  ldy pcol,x
  sty COLUP0,x
  bne .here
  lda #<StripL+16       ; nobody
.here
  sta s0,x
  dex
  bpl .who
  sta WSYNC
  lda s0
  sta q0
  lda s1
  sta q1
  lda #>StripL
  sta q0+1
  sta q1+1
  sta HMCLR
  ldy #34
.line
  sta WSYNC
  lda (q0),y
  sta GRP0
  lda (q1),y
  sta GRP1
  tya
  sec
  sbc m0
  cmp #3
  lda #$FF
  adc #0
  sta ENAM0
  tya
  sec
  sbc m0+1
  cmp #3
  lda #$FF
  adc #0
  sta ENAM1
  sta WSYNC
  dey
  bpl .line
  sta WSYNC
  iny
  sty GRP0
  sty GRP1
  sty GRP0
  sty ENAM0
  sty ENAM1
  sty PF0
  sty PF1
  sty PF2
  rts

; ---- Secret doors: three doors with their numbers over them
DoorSky SUBROUTINE
  jsr Begin
  ldx #SKIP_DOORS
  jsr Gap
  jsr TimeBar
  lda #6                ; one sprite three times over, changed as the beam goes by
  sta NUSIZ0
  lda #WHITE
  sta COLUP0
  lda #41
  ldx #0
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  ldx #9
  jsr Gap
  sta HMCLR
  ldy #13
.digit
  sta WSYNC
  lda Door1,y
  sta GRP0
  ldx #5
.d
  dex
  bne .d
  nop
  nop
  lda Door2,y
  sta GRP0
  nop
  lda Door3,y
  sta GRP0
  dey
  bpl .digit
  sta WSYNC
  lda #0
  sta GRP0
  ldx #DOOR
  ldy part
  cpy #P_TELL           ; open: dark inside
  bne .shut
  tax
.shut
  stx COLUPF
  ldx #3
  jsr Gap
  lda #$07
  sta PF1
  lda #$E7
  sta PF2
  ldx #8
  jsr Gap
  jsr People
  jmp ToSGround
SKIP_DOORS = 16
DOOR = $24

; ---- All together: the jar
JarSky SUBROUTINE
  jsr Begin
  lda drop
  sta m0
  lda drop+1
  sta m0+1
  ldx #SKIP_JAR
  jsr Gap
  lda #7
  sta NUSIZ0
  sta NUSIZ1
  lda #WHITE
  sta COLUP0
  lda #GREEN
  sta COLUP1
  lda jarx
  ldx #0
  jsr PlaceB
  lda jarx
  inx
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  lda tilt              ; what is left in it
  lsr
  lsr
  lsr
  lsr
  eor #$FF
  sec
  adc #10
  sta zb
  lda #>JarUp
  sta q0+1
  sta q1+1
  ldx #<JarUp
  ldy #<JarIn
  lda tipped
  beq .up
  ldx #<JarOver
  ldy #<JarSpilt
.up
  stx q0
  sty q1
  sta HMCLR
  ldy #13
.row
  lda #0
  cpy zb
  bcs .empty
  lda (q1),y
.empty
  tax
  lda (q0),y
  sta WSYNC
  sta GRP0
  stx GRP1
  sta WSYNC
  sta WSYNC
  dey
  bpl .row
  sta WSYNC
  iny
  sty GRP0
  sty GRP1
  jsr People
  jmp ToSGround
SKIP_JAR = 12

; ---- Outbid: a jar full of dots, 14 rows of 16 places
LotSky SUBROUTINE
  jsr Begin
  lda #7
  sta NUSIZ0
  sta NUSIZ1
  lda #48
  ldx #0
  jsr PlaceB
  lda #80
  inx
  jsr PlaceB
  sta WSYNC
  sta HMOVE
  lda #RED+2
  sta COLUP0
  sta COLUP1
  lda #WHITE            ; the sides of the jar
  sta COLUPF
  lda #0
  sta chr+7
  ldy #13
.row
  sty tmp
  cpy jshown
  lda #0
  tax
  bcs .none
  tya
  clc
  adc jseed
  tay
  ldx Dots+32,y
  lda Dots,y
.none
  sta WSYNC
  sta GRP0
  stx GRP1
  lda #1
  sta PF1
  sta HMCLR
  ldx potx              ; the knob, on every line of the jar
  lda INPT0,x
  bmi .k1
  inc chr+7
.k1
  sta WSYNC
  lda INPT0,x
  bmi .k2
  inc chr+7
.k2
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  lda INPT0,x
  bmi .k
  inc chr+7
.k
  ldy tmp
  dey
  bpl .row
  sta WSYNC
  lda #$FF              ; and the bottom
  sta PF2
  sta WSYNC
  sta WSYNC
  lda #0
  sta PF1
  sta PF2
  jsr TimeBar
  ldx #SKIP_LOT
  jsr Gap
  jsr People
  jmp ToSGround
SKIP_LOT = 1
Duck0 SUBROUTINE
  DUCK 0
  rts
Duck1 SUBROUTINE
  DUCK 1
  rts
RowTop
  .byte 16,40,64,88
BandBit
  .byte 1,2,4,8
BobMask
  .byte 0,7,0,7
Bobs
  .byte 0,2,4,5,6,5,4,2
  include "sky.inc"
  ECHO "More pictures: bytes free", [$BFA0 - .]d
  ORG $2FA0
  RORG $BFA0
  SWAPS S
  ORG $2FFC
  RORG $BFFC
  .word SBoot
  .word SBoot

; ============================================================ more rules
  ORG $3000
  RORG $9000
  ds 256                ; the extra memory is here
Rnd SUBROUTINE
  lda rnd
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  rts

Say SUBROUTINE                     ; X = tune - 2: it starts with the next frame
  stx tune
  lda #1
  sta tunet
  rts

; ---- Duck shoot. A duck is one of 8 (X). Its speed and way come from a set of four, and the two players
; swap sets, mirrored, in the next wave: so each has had exactly the same ducks.

More SUBROUTINE                    ; one frame of a game: it ends with a jump to ToDBack, carry set when it is over
  ldx game
  lda MoreHi-G_DUCK,x
  pha
  lda MoreLo-G_DUCK,x
  pha
  rts
MoreLo
  .byte <[Ducks-1],<[Sacks-1],<[Catch-1],<[Stack-1],<[CopyMe-1],<[Doors-1],<[Jars-1],<[OutbidF-1]
MoreHi
  .byte >[Ducks-1],>[Sacks-1],>[Catch-1],>[Stack-1],>[CopyMe-1],>[Doors-1],>[Jars-1],>[OutbidF-1]

OutbidF
  FARJ Outbid,6,D

Which SUBROUTINE                   ; Y = its place in the sets
  txa
  lsr
  lsr
  eor wave
  and #1
  sta tmp
  lda wave
  and #6
  ora tmp
  asl
  asl
  sta tmp
  txa
  and #3
  ora tmp
  tay
  rts

Speed SUBROUTINE                   ; A = quarters of a dot a frame, for set place Y
  lda Sets,y
  and #15
  sty tmp2
  ldy level
  clc
  adc Faster,y
  ldy tmp2
  rts

Left SUBROUTINE                    ; carry set when duck Y of the sets goes left
  lda wave
  lsr
  lda Sets,y
  bcc .as
  eor #$80
.as
  asl
  rts

NewWave SUBROUTINE
  ldx #7
  lda #0
  sta wlo
  sta whi
  sta facing
  sta facing+1
.d
  lda #GONE
  sta duck,x
  jsr Which
  jsr Left
  txa
  bcc .right
  and #3
  tay
  lda Bit4,y
  cpx #4
  bcs .blue
  ora facing
  sta facing
  bne .right
.blue
  ora facing+1
  sta facing+1
.right
  dex
  bpl .d
  rts

Absent SUBROUTINE                  ; carry set when there is nobody to be player X
  lda cpu,x
  cmp #2
  rts
Short SUBROUTINE                   ; A = how long a game is: half of it when one stick goes round
  ldy pass
  bne .half
  ldy sq                ; and on a square for one or two
  beq .r
.half
  lsr
  adc #0
.r
  rts

Ducks SUBROUTINE
  lda t                 ; the first frame
  bne .on
  jsr NewWave
.on
  inc wlo
  bne .nohi
  inc whi
.nohi
  ldx #7
  jsr Which
  sty cnt               ; its place in the sets: worked out once, then counted down
  ldy level
  lda Faster,y
  sta tmp2
.d
  ldy cnt
  lda duck,x
  cmp #GONE
  bne .fly
  lda whi               ; is it time for this one?
  bne .next
  lda wlo
  cmp Delays,y
  bne .next
  cpx #4
  bcc .there
  lda cpu+1
  cmp #2
  beq .next
.there
  jsr Left
  lda #0
  bcc .set
  lda #DUCKEND
  bne .set
.fly
  lda Sets,y            ; as Speed does, but eight times a frame
  and #15
  clc
  adc tmp2
  asl
  asl
  sta tmp
  lda wlo
  and #3
  ora tmp
  sta tmp               ; which step of which speed
  jsr Left
  ldy tmp
  bcs .left
  lda duck,x
  clc
  adc Steps,y
  cmp #DUCKEND+1
  bcc .set
  lda #GONE
  bne .set
.left
  lda duck,x
  sec
  sbc Steps,y
  bcs .set
  lda #GONE
.set
  sta duck,x
.next
  dec cnt
  cpx #4
  bne .same
  lda cnt               ; the other player's four come from the set beside it
  clc
  adc #1
  eor #4
  ora #3
  sta cnt
.same
  dex
  bpl .d

  ldx #1
.gun
  lda shot,x
  beq .ready
  clc                   ; the shot rises
  adc #3
  cmp #104
  bcc .up
  lda #0
.up
  sta shot,x
  jsr Struck
  jmp .g
.ready
  lda cpu,x
  beq .human
  lsr                   ; 2: nobody there
  bne .g
  jsr Aim
  bcs .fire
  bcc .g
.human
  lda hit,x
  beq .g
.fire
  lda #1
  sta shot,x
  inc fired,x
  txa
  pha
  ldx #T_THROW-2
  jsr Say
  pla
  tax
.g
  dex
  bpl .gun

  lda whi               ; the wave is over when the last duck has gone
  bne .late
  lda wlo
  cmp #100
  bcc .rts
.late
  ldx #7
.any
  lda duck,x
  cmp #GONE
  bne .rts
  dex
  bpl .any
  lda shot              ; and there is nothing left to shoot at
  ora shot+1
  beq .clear
  lda #0
  sta shot
  sta shot+1
  beq .rts
.clear
  inc wave
  lda #WAVES
  jsr Short
  cmp wave
  beq .over
  jsr NewWave
.rts
  clc
  jmp ToDBack
.over                   ; most ducks wins, and fewest shots breaks a tie
  ldx #1
.e
  lda fired,x
  sta err,x
  lda #WAVES*4
  sec
  sbc hits,x
  sta err+2,x
  dex
  bpl .e
  sec
  jmp ToDBack

Struck SUBROUTINE                  ; has player X's shot reached a duck?
  lda shot,x
  beq .no
  ldy #0
.row
  cmp #24
  bcc .found
  sbc #24
  iny
  bne .row
.found
  cpy #4
  bcs .no
  cmp #3                ; between the rows
  bcc .no
  cmp #18
  bcs .no
  txa                   ; your own duck first
  beq .own
  iny
  iny
  iny
  iny
.own
  jsr Touch
  bcc .rival
  inc hits,x
  bne .gone
.rival
  tya
  eor #4
  tay
  jsr Touch
  bcc .no
.gone
  lda #GONE
  sta duck,y
  lda #0
  sta shot,x
  txa
  pha
  ldx #T_HIT-2
  tya                   ; a rival's duck: a duller sound
  lsr
  lsr
  sta tmp
  pla
  pha
  cmp tmp
  beq .own2
  ldx #T_BLIP-2
.own2
  jsr Say
  pla
  tax
.no
  rts

Touch SUBROUTINE                   ; carry set when duck Y is over player X's gun
  lda duck,y
  cmp #GONE
  beq .no
  lda Guns,x
  clc
  adc #2
  sec
  sbc duck,y
  cmp #11
  bcs .no
  sec
  rts
.no
  clc
  rts

Aim SUBROUTINE                     ; the computer looks at one row a frame: carry set to fire
  lda rnd               ; Rnd, but quicker
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  ldy level
  cmp Nerve,y
  bcc .no
  stx tmp2
  lda wlo
  and #3
  sta cnt               ; the row
  cpx #0
  beq .p0
  ora #4
.p0
  tax
  lda duck,x
  cmp #GONE
  beq .back
  lda tmp2
  pha
  jsr Which
  jsr Speed             ; how far it will go while the shot rises
  sta tmp
  lda cnt
  asl
  sta cnt
  lda tmp
.times
  dec cnt
  bmi .far
  clc
  adc tmp
  bne .times
.far
  sta tmp
  jsr Left
  lda duck,x
  bcs .left
  adc tmp
  bcc .aimed
.left
  sbc tmp
.aimed
  sta tmp
  pla
  tax
  lda tmp
  sec
  sbc Guns,x
  clc
  adc #3
  ldy level
  clc
  adc Slack,y
  cmp Slack2,y
  bcs .no
  sec
  rts
.back
  ldx tmp2
.no
  clc
  rts

; ---- Hacky sack. Thirty seconds. Both players get their second and third sacks at the same moments,
; and each kick sends the sack where the same list says, more or less, by where the foot met it.
Sacks SUBROUTINE
  lda t
  bne .on
  ldx #5
.none
  lda #NOSACK
  sta sackp,x
  lda #76               ; and a place, seen or not: one off the picture takes a line too many to get to
  sta sackx,x
  dex
  bpl .none
  sta sx
  sta sx+1
  lda rnd
  sta lucky
  lda #0
  sta wlo
  sta whi
  sta hits
  sta hits+1
  sta kick
  sta kick+1
  sta gap
  sta gap+1
  tax
  jsr Launch
  inx
  jsr Launch
.on
  inc wlo
  bne .moves
  inc whi
  lda #7
  jsr Short
  cmp whi
  bne .play
TimeUp                  ; the most wins
  ldx #1
.e
  lda #0
  sta err,x
  lda #99
  sec
  sbc hits,x
  sta err+2,x
  dex
  bpl .e
  sec
  jmp ToDBack
.play
  ldy level             ; is it time for another?
  lda whi
  ldx #2
  cmp Second,y
  beq .both
  ldx #4
  cmp Third,y
  bne .moves
.both
  jsr Launch
  inx
  jsr Launch
.moves
  lda wlo               ; easy: three steps in four frames, hard: five
  and #3
  bne .one
  lda level
  beq .still
  cmp #2
  bne .one
  jsr Fly
.one
  jsr Fly
.still
  ldx #1
.p
  lda kick,x
  beq .foot
  dec kick,x
.foot
  lda cpu,x
  bne .cpu
  jsr Lever
  jsr Walk
  lda hit,x
  beq .next
  bne .try
.cpu
  jsr Player
  bcc .next
.try
  lda kick,x
  bne .next
  lda #15
  sta kick,x
  jsr Boot
.next
  jsr Rest
  dex
  bpl .p
  clc
  jmp ToDBack

Launch SUBROUTINE                  ; sack X drops in from the top
  txa
  lsr
  bcc .some
  lda cpu+1
  cmp #2
  beq .rts
.some
  lda lucky
  and #63
  clc
  adc #44
  sta sackx,x
  lda #SACKTOP
  sta sackp,x
  lda #0
  sta sackv,x
.rts
  rts

Rest SUBROUTINE                    ; with no sack left, player X gets a new one after a moment
  lda sackp,x
  and sackp+2,x
  and sackp+4,x
  cmp #NOSACK
  bne .has
  inc gap,x
  lda gap,x
  cmp #45
  bcc .rts
  jsr Launch
.has
  lda #0
  sta gap,x
.rts
  rts

Lever SUBROUTINE                   ; A = 4 when player X pushes left, 8 for right
  lda pads
  beq .stick
  lda potx,x
  bmi .stick
  lda chr+9,x           ; a knob says where to be: two dots for each step
  asl
  sta tmp
  lda #KNOBAT
  sec
  sbc tmp
  sec
  sbc sx,x
  bcs .rt
  cmp #<-3
  lda #0
  bcs .none
  lda #4
.none
  rts
.rt
  cmp #4
  lda #0
  bcc .none
  lda #8
  rts
.stick
  lda sticks
  eor #$FF
  cpx #0
  bne .r
  lsr
  lsr
  lsr
  lsr
.r
  and #12
  rts

KNOBAT = 140
Walk SUBROUTINE                    ; A = 4 left, 8 right
  cmp #8
  beq .right
  cmp #4
  bne .rts
  lda sx,x
  cmp #6
  bcc .rts
  sbc #2
  sta sx,x
  rts
.right
  lda sx,x
  cmp #142
  bcs .rts
  adc #2
  sta sx,x
.rts
  rts

Fly SUBROUTINE                     ; one step for every sack
  ldx #5
.s
  lda sackp,x
  cmp #NOSACK
  beq .next
  and #7
  tay
  lda Bit8,y
  sta tmp
  lda sackv,x
  bpl .plus
  eor #$FF
  clc
  adc #1
.plus
  tay
  lda Across,y
  and tmp
  beq .up
  lda sackv,x
  bmi .left
  inc sackx,x
  lda sackx,x
  cmp #146
  bcs .turn
  bcc .up
.left
  dec sackx,x
  lda sackx,x
  cmp #6
  bcs .up
.turn                   ; off the wall
  lda #0
  sec
  sbc sackv,x
  sta sackv,x
.up
  inc sackp,x
  lda sackp,x
  cmp #SACKEND
  bcc .next
  lda #NOSACK           ; dropped
  sta sackp,x
  stx tmp2
  ldx #T_CLUNK-2
  jsr Say
  ldx tmp2
.next
  dex
  bpl .s
  rts

Reach SUBROUTINE                   ; carry clear when sack Y is near enough to player X to kick. A = how far right of the middle it is, plus 11
  lda sackp,y
  cmp #NOSACK
  beq .no
  cmp #SACKLOW
  bcc .no
  lda sackx,y
  sec
  sbc sx,x
  clc
  adc #9
  cmp #23
  rts
.no
  sec
  rts

Boot SUBROUTINE                    ; player X kicks: every sack in reach goes up again
  txa
  tay
.s
  jsr Reach
  bcs .next
  lsr                   ; 0 to 11: which side of the foot
  sec
  sbc #5
  sta tmp
  lda hits,x
  clc
  adc lucky
  sty tmp2
  and #15
  tay
  lda Nudge,y
  ldy tmp2
  clc
  adc tmp
  bmi .minus            ; no faster than 6 either way
  cmp #7
  bcc .set
  lda #6
  bne .set
.minus
  cmp #$FA
  bcs .set
  lda #$FA
.set
  sta sackv,y
  lda #0
  sta sackp,y
  lda hits,x
  cmp #99
  bcs .full
  inc hits,x
.full
  stx tmp
  sty tmp2
  ldx #T_THROW-2
  jsr Say
  ldx tmp
  ldy tmp2
.next
  iny
  iny
  cpy #6
  bcc .s
  rts

Player SUBROUTINE                  ; the computer: get under the sack that lands next. Carry set to kick
  jsr Rnd
  ldy level
  cmp Lazy,y
  bcc .no
  txa                   ; which is lowest on its way down?
  tay
  lda #SACKTOP-8
  sta tmp
  lda #$FF
  sta cnt
  lda #6
  sta tmp2
  lda game              ; and leave the bricks alone
  cmp #G_CATCH
  bne .s
  lda big
  bne .s
  lda #4
  sta tmp2
.s
  lda sackp,y
  cmp #NOSACK
  beq .next
  cmp tmp
  bcc .next
  sta tmp
  sty cnt
.next
  iny
  iny
  cpy tmp2
  bcc .s
  ldy cnt
  bmi .no
  lda sackx,y
  sec
  sbc sx,x
  clc
  adc #6                ; 4 when it is over the middle
  cmp #3
  bcc .left
  cmp #7
  bcc .under
  cmp #170
  bcs .left
  lda #8
  bne .go
.left
  lda #4
.go
  jsr Walk
.under
  ldy cnt
  jsr Reach
  bcs .no
  lda sackp,y           ; and wait until it is low
  cmp #SACKLOW+3
  bcc .no
  jsr Rnd               ; one roll follows from the last, so mix the time in
  eor wlo
  ldy level
  cmp Swing,y
  bcs .no
  sec
  rts
.no
  clc
  rts

; ---- Catch. Thirty seconds. The same things fall in both strips at the same moments.
Catch SUBROUTINE
  lda t
  bne .on
  ldx #5
.none
  lda #NOSACK
  sta sackp,x
  lda #76               ; and a place, as in Hacky sack
  sta sackx,x
  dex
  bpl .none
  sta sx
  sta sx+1
  sta lastx
  lda #0
  sta wlo
  sta whi
  sta hits
  sta hits+1
  sta kick
  sta kick+1
  sta lucky
.on
  inc wlo
  bne .moves
  inc whi
  lda #7
  jsr Short
  cmp whi
  bne .moves
  jmp TimeUp
.moves
  lda wlo               ; the levels, as in Hacky sack
  and #3
  bne .one
  lda level
  beq .still
  cmp #2
  bne .one
  jsr Fall
.one
  jsr Fall
.still
  ldx #1
.p
  lda kick,x
  beq .awake
  dec kick,x
  jmp .next
.awake
  lda cpu,x
  bne .cpu
  jsr Lever
  jsr Walk
  jmp .look
.cpu
  jsr Player
.look
  txa                   ; anything in reach?
  tay
.s
  jsr Reach
  bcs .no
  cmp #3                ; it has to land on you
  bcc .no
  cmp #17
  bcs .no
  cpy #4
  bcc .sweet
  lda big
  bne .three
  lda #60               ; a brick
  sta kick,x
  lda #T_CLUNK-2
  bne .gone
.three
  inc hits,x
  inc hits,x
  inc hits,x
  lda #T_HIT-2
  bne .gone
.sweet
  inc hits,x
  lda #T_BLIP-2
.gone
  pha
  lda hits,x
  cmp #100
  bcc .room
  lda #99
  sta hits,x
.room
  pla
  stx tmp
  tax
  jsr Say
  ldx tmp
  lda #NOSACK
  sta sackp,y
.no
  iny
  iny
  cpy #6
  bcc .s
.next
  dex
  bpl .p
  clc
  jmp ToDBack

Fall SUBROUTINE                    ; one step down for everything, and a new thing every sixteen steps or thirty-two
  ldx #5
.s
  lda sackp,x
  cmp #NOSACK
  beq .n
  inc sackp,x
  lda sackp,x
  cmp #SACKEND
  bcc .n
  lda #NOSACK
  sta sackp,x
.n
  dex
  bpl .s
  inc lucky
  lda lucky
  and #63
  ldx #1
  cmp #1
  beq .drop
  ldx #3
  cmp #33
  beq .drop
  cmp #17
  bne .rts
  jsr Rnd               ; one in four is a big sweet, and the others are bricks
  and #3
  cmp #1
  lda #0
  rol
  eor #1
  sta big
  jsr Rnd               ; close to the last sweet
  and #31
  clc
  adc lastx
  sec
  sbc #16
  ldx #5
  bne .place
.drop
  jsr Rnd               ; up to 48 dots from the last one
  lsr
  clc
  adc lastx
  bcs .far
  sbc #47               ; 0 to 127, less 48, then a little more or less
  bcc .low
  sec
  sbc #15
  bcc .low
  cmp #140
  bcc .keep
.far
  lda #132
  bne .keep
.low
  lda #14
.keep
  sta lastx
.place
  cmp #144
  bcc .in
  lda #140
.in
  cmp #8
  bcs .in2
  lda #8
.in2
  sta sackx,x
  sta sackx-1,x
  lda #0
  sta sackp,x
  sta sackp-1,x
  lda cpu+1
  cmp #2
  bne .rts
  lda #NOSACK           ; nobody there
  sta sackp,x
.rts
  rts

; ---- Stack. A piece swings over each pile; what hangs over is cut off. Under forty seconds.
Stack SUBROUTINE
  lda t
  bne .on
  sta wlo
  sta whi
  ldx #17
.none
  sta cell,x
  dex
  bpl .none
  sta hits
  sta hits+1
  ldx #1
  jsr Absent
  bcc .new
  dex                   ; nobody: that pile is finished
  stx sw+1
.new
  lda #[[20-WIDE]/2]*8+WIDE
  sta cell,x
  lda #WIDE
  sta sw,x
  jsr Fresh
  dex
  bpl .new
.on
  inc wlo
  bne .nohi
  inc whi
  lda #9
  jsr Short
  cmp whi
  beq .over
.nohi
  lda sw                ; or when both piles are finished
  ora sw+1
  bne .play
.over
  jmp TimeUp
.play
  ldx #1
.p
  lda sw,x
  beq .next
  lda fall,x
  beq .swing
  lda wlo               ; a row every other frame
  lsr
  bcs .next
  jsr Lower
  jmp .next
.swing
  dec swait,x
  bne .still
  jsr Step
  lda cpu,x
  beq .still
  jsr Dropper
  bcs .drop
  bcc .next
.still
  lda cpu,x
  bne .next
  lda hit,x
  beq .next
.drop
  lda #9
  sta fall,x
.next
  dex
  bpl .p
  clc
  jmp ToDBack

Range SUBROUTINE                   ; tmp = how many steps there are across
  lda #20
  sec
  sbc sw,x
  sta tmp
  rts

Fresh SUBROUTINE                   ; player X's next piece, from the left and the right by turns
  jsr Range
  lda #0
  sta fall,x
  sta phase,x
  lda hits,x
  lsr
  bcc Swing2
  lda tmp
  sta phase,x
  bcs Swing2
Step
  jsr Range
  inc phase,x
Swing2
  lda phase,x
  lsr
  cmp tmp
  bcc .in
  lda #0                ; there and back
  sta phase,x
.in
  lda phase,x
  cmp tmp
  bcc .there
  lda tmp
  asl
  sec
  sbc phase,x
.there
  sta sl,x
  lda hits,x            ; a frame quicker every four pieces
  lsr
  lsr
  sta tmp
  ldy level
  lda Swift,y
  sec
  sbc tmp
  bcc .least
  cmp Least,y
  bcs .set
.least
  lda Least,y
.set
  sta swait,x
  rts
Swift
  .byte 7,5,4
Least
  .byte 4,3,2

Top SUBROUTINE                     ; Y = the pile's top piece, among the cells. tmp = its left edge
  lda hits,x
  cmp #STACKTOP
  bcc .low
  lda #STACKTOP
.low
  asl
  sta tmp
  txa
  ora tmp
  tay
  lda cell,y
  lsr
  lsr
  lsr
  sta tmp
  rts

Lower SUBROUTINE                   ; one row down
  lda fall,x
  asl
  sta tmp2
  txa
  ora tmp2
  sta tmp2              ; the cell it is in
  cmp #18
  bcs .notyet           ; the row it swings in is not a cell
  tay
  lda #0
  sta cell,y
.notyet
  jsr Top
  iny
  iny
  cpy tmp2
  beq .land
  dec fall,x
  ldy tmp2
  dey
  dey
  lda sl,x
  asl
  asl
  asl
  ora sw,x
  sta cell,y
  rts
.land
  lda sl,x
  sec
  sbc tmp
  beq .right
  bcs .over
  eor #$FF              ; it hangs over on the left
  adc #1
  sta tmp2
  lda tmp
  sta sl,x
  lda tmp2
.over
  sta tmp2
  lda sw,x
  sec
  sbc tmp2
  beq .miss
  bcs .cut
.miss
  lda #0
  sta sw,x
  lda #T_CLUNK-2
  bne .say
.right
  lda #T_HIT-2          ; exactly on top
  bne .add
.cut
  sta sw,x
  lda #T_BLIP-2
.add
  pha
  inc hits,x
  lda hits,x
  cmp #STACKTOP+1
  bcc .room
  txa                   ; the pile moves down a row
  tay
.down
  lda cell+2,y
  sta cell,y
  iny
  iny
  cpy #STACKTOP*2
  bcc .down
.room
  jsr Top
  lda sl,x
  asl
  asl
  asl
  ora sw,x
  sta cell,y
  jsr Fresh
  pla
.say
  stx tmp
  tax
  jsr Say
  ldx tmp
  rts

Dropper SUBROUTINE                   ; the computer, after each step: carry set to drop it
  jsr Top
  jsr Rnd
  eor wlo
  sta tmp2
  ldy level
  lda sl,x
  sec
  sbc tmp
  beq .over
  cmp #1
  beq .near
  cmp #$FF
  bne .no
.near
  lda tmp2
  cmp Slip,y
  bcc .yes
.no
  clc
  rts
.over
  lda tmp2
  cmp Sure,y
  bcs .no
.yes
  sec
  rts
Sure                    ; how often it drops when it is right over the pile, out of 256
  .byte 130,170,215
Slip                    ; and one step out
  .byte 50,22,8

; ---- Copy me. A tune that grows by a note each time; everyone gives it back at once, with only a tick to hear.
CopyMe SUBROUTINE
  lda t
  bne .on
  sta hits
  sta hits+1
  sta tnum
  sta nod
  sta nod+1
  ldx level
  lda First,x
  sta tlen
  ldx #9                ; the whole song
.song
  jsr Rnd
  jsr Rnd
  jsr Rnd
  eor sticks
  and #3
  sta song,x
  dex
  bpl .song
  jsr Start
.on
  ldx #1
.n
  lda nod,x
  beq .nn
  dec nod,x
.nn
  dex
  bpl .n
  lda part
  cmp #P_ASK
  bne .tune
  jmp .ask
.tune
  dec ptime
  bne .more
  cmp #P_TELL
  bne .playing
  jmp .told
.playing
  lda lit               ; a note, then a gap, by turns
  bmi .note
  lda #$FF
  sta lit
  lda #6
  sta ptime
.more
  clc
  jmp ToDBack
.note
  ldx nplay
  cpx tlen
  bcs .played
  inc nplay
  lda song,x
  sta lit
  tax
  lda NoteT,x
  tax
  jsr Say
  ldx level
  lda Length,x
  ldy part
  beq .slow
  lda #9
.slow
  sta ptime
  jmp .more
.played
  lda part
  bne .tell
  lda #P_ASK
  sta part
  lda #20
  sta units
  sta usub
  ldx #1
.go
  lda #0
  sta nth,x
  lda #1
  sta lastp,x           ; a lever held from before does not count
  sta fine,x
  lda #40
  sta cwait,x
  dex
  bpl .go
  ldx #1
  jsr Absent
  bcc .both
  lda tlen              ; nobody: they have finished, and were not right
  sta nth+1
  lda #0
  sta fine+1
.both
  ldx #T_THROW-2
  jsr Say
  jmp .more
.tell
  lda #P_TELL
  sta part
  lda #70
  sta ptime
  ldy #T_CLUNK-2
  ldx #1
.who
  lda nth,x             ; right to the end?
  cmp tlen
  beq .all
  lda #0
  sta fine,x
.all
  lda fine,x
  beq .wrong
  inc hits,x
  lda #30
  sta nod,x
  ldy #T_HIT-2
.wrong
  dex
  bpl .who
  tya
  tax
  jsr Say
  jmp .more
.told
  inc tlen
  inc tnum
  lda #TUNES
  jsr Short
  cmp tnum
  bne .next
  jmp TimeUp
.next
  jsr Start
  jmp .more

.ask
  dec usub              ; the bar
  bne .bar
  lda tlen              ; two frames for each note and dot, and some to spare
  ldx level
  clc
  adc Spare,x
  sta usub
  dec units
  beq .up
.bar
  lda nth               ; or everyone has finished
  cmp tlen
  bne .busy
  lda nth+1
  cmp tlen
  bne .busy
  lda nod
  ora nod+1
  bne .busy
.up
  lda #P_AGAIN
  sta part
  lda #0
  sta nplay
  lda #30
  sta ptime
  jmp .more
.busy
  ldx #1
.p
  lda nth,x
  cmp tlen
  bcs .np
  lda cpu,x
  bne .cpu
  jsr Push
  bmi .np
  bpl .given
.cpu
  dec cwait,x
  bne .np
  ldy level
  lda Pace,y
  sta cwait,x
  jsr Rnd
  eor usub
  cmp Wrong,y
  bcs .true
  lda #0
  sta fine,x
.true
  ldy nth,x
  lda song,y
.given
  sta tmp
  ldy nth,x
  lda song,y
  cmp tmp
  beq .right
  lda #0
  sta fine,x
.right
  inc nth,x
  lda #6
  sta nod,x
  lda #2                ; the tick
  sta beatt
  lda #4
  sta AUDC1
  lda #6
  sta AUDF1
.np
  dex
  bpl .p
  jmp .more

Start SUBROUTINE                   ; play the tune
  lda #P_PLAY
  sta part
  sta nplay
  lda #$FF
  sta lit
  lda #40
  sta ptime
  rts

Push SUBROUTINE                    ; A = the way player X has newly pushed, 0 to 3, or minus for none
  lda sticks
  eor #$FF
  cpx #0
  bne .r
  lsr
  lsr
  lsr
  lsr
.r
  and #15
  tay
  beq .let              ; let go
  lda lastp,x
  bne .none
  lda Ways,y
  bmi .none
  sty lastp,x
  rts
.let
  sta lastp,x
.none
  lda #$FF
  rts
Ways                    ; one way at a time
  .byte $FF,0,1,$FF,2,$FF,$FF,$FF,3,$FF,$FF,$FF,$FF,$FF,$FF,$FF
NoteT
  .byte T_N0-2,T_N1-2,T_N2-2,T_N3-2
First                   ; notes in the first tune
  .byte 2,3,4
Length                  ; frames a note lasts
  .byte 24,17,11
Spare
  .byte 13,10,7
Pace                    ; how fast the computer gives them, and how often one is wrong, out of 256
  .byte 34,26,18
Wrong
  .byte 34,16,6

; ---- what the last three games share
Nods SUBROUTINE
  ldx #1
.n
  lda nod,x
  beq .nn
  dec nod,x
.nn
  dex
  bpl .n
  rts
BarStep SUBROUTINE                 ; A = frames to each step of the bar. Carry set when time is up
  dec usub
  bne .no
  sta usub
  dec units
  bne .no
  sec
  rts
.no
  clc
  rts
Clean SUBROUTINE                   ; the first frame
  lda #0
  sta hits
  sta hits+1
  sta tnum
  sta nod
  sta nod+1
  rts
Tick SUBROUTINE
  lda #2
  sta beatt
  lda #4
  sta AUDC1
  lda #6
  sta AUDF1
  rts
Home
  .byte 10,134

; ---- Secret doors. Tap for a door; alone behind it, you win its number. Five goes.
Doors SUBROUTINE
  lda t
  bne .on
  jsr Clean
  jsr Shut
.on
  jsr Nods
  lda part
  cmp #P_TELL
  beq .tell
  cmp #P_ASK
  beq .ask
  dec ptime
  bne .rts
  lda #P_ASK
  sta part
.rts
  clc
  jmp ToDBack
.tell
  dec ptime
  bne .rts
  inc tnum
  lda tnum
  cmp #5
  bcc .again
  jmp TimeUp
.again
  jsr Shut
  jmp .rts
.ask
  ldy level
  lda DoorT,y
  jsr BarStep
  bcs .open
  ldx #1
.p
  lda cpu,x
  beq .human
  dec cwait,x
  bne .np
  lda plan,x
  bne .set
.human
  lda hit,x
  beq .np
  ldy pick,x
  iny
  cpy #4
  bcc .ok
  ldy #1
.ok
  tya
.set
  sta pick,x
  lda Own,x             ; in colour: this one has begun
  sta pcol,x
.np
  dex
  bpl .p
  bmi .rts
.open
  lda #P_TELL
  sta part
  lda #110
  sta ptime
  ldy #T_CLUNK-2
  ldx #1
.o
  lda pick,x
  beq .nobody
  clc
  adc hits,x
  sta tmp
  stx tmp2
  ldx pick
  cpx pick+1
  beq .same
  ldx tmp2
  lda tmp
  sta hits,x
  lda #70
  sta nod,x
  ldy pick,x
  lda DoorX-1,y
  sta ppx,x
  ldy #T_HIT-2
  bne .next
.same
  ldx tmp2              ; two behind one door: side by side, and nothing for either
  ldy pick,x
  lda DoorX-1,y
  clc
  adc Beside,x
  sta ppx,x
  ldy #T_CLUNK-2
  lda #GREY
.nobody
  sta pcol,x
.next
  dex
  bpl .o
  tya
  tax
  jsr Say
  jmp .rts

Shut SUBROUTINE                    ; close the doors
  lda #P_PLAY
  sta part
  lda #30
  sta ptime
  lda #20
  sta units
  sta usub
  ldx #1
.p
  lda #0
  sta pick,x
  lda Home,x
  sta ppx,x
  lda #GREY
  sta pcol,x
  jsr Rnd               ; the computer makes up its mind
  and #63
  adc #5
  sta cwait,x
  jsr Rnd
  jsr Rnd
  jsr Rnd
  ldy level
  cmp Low,y
  bcc .one
  cmp Middle,y
  bcc .two
  lda #3
  bne .plan
.two
  lda #2
  bne .plan
.one
  lda #1
.plan
  sta plan,x
  dex
  bpl .p
  rts
DoorT
  .byte 11,8,5
DoorX
  .byte 36,68,100
Beside
  .byte <-6,6
Low                     ; how often the computer picks door 1, and door 1 or 2, out of 256
  .byte 85,30,3
Middle
  .byte 170,130,104

; ---- All together. Hold to pour; everyone who holds tilts it. If it tips, nobody keeps any of it. Five jars.
Jars SUBROUTINE
  lda t
  bne .on
  jsr Clean
  jsr NewJar
.on
  jsr Nods
  inc jt
  lda part
  cmp #P_ASK
  beq .ask
  dec ptime
  bne .rts
  cmp #P_TELL
  beq .told
  lda #P_ASK
  sta part
.rts
  clc
  jmp ToDBack
.told
  inc tnum
  lda tnum
  cmp #5
  bcc .again
  jmp TimeUp
.again
  jsr NewJar
  jmp .rts
.ask
  ldx #1
  lda #0
  sta cnt               ; how many hold
.p
  ldy cpu,x
  lda grip,x
  bne .begun
  lda hit,x
  cpy #0
  beq .take
  dec cwait,x
  bne .off
  lda #1
.take
  sta grip,x
  bpl .off
.begun
  cmp #1
  bne .off
  lda now,x
  cpy #0
  beq .let
  lda plan,x            ; the computer lets go at the tilt it planned
  cmp tilt
  lda #0
  rol                   ; 1 while the plan is not reached
.let
  cmp #0
  bne .holding
  lda #2
  sta grip,x
  bne .off
.holding
  inc cnt
  dec pour,x
  bne .falls
  lda #18
  sta pour,x
  lda hits,x
  cmp #99
  bcs .falls
  inc hits,x
.falls
  lda pour,x
  clc
  adc #14
  bne .drop
.off
  lda #$FF
.drop
  sta drop,x
  dex
  bpl .p

  lda grip              ; both have let go
  and grip+1
  cmp #2
  beq .safe
  lda cnt
  bne .hold
  dec usub              ; nobody holds: a few seconds, no more
  beq .safe
.hold
  lda jt
  and #3
  bne .shake
  lda tilt
  clc
  adc cnt
  sta tilt
  cmp limit
  bcs .tip
.shake
  lda limit             ; it wobbles more, the closer it gets
  sec
  sbc tilt
  ldy level
  ldx #0
  cmp Warn,y
  bcs .amp
  inx
  asl
  cmp Warn,y
  bcs .amp
  inx
  asl
  cmp Warn,y
  bcs .amp
  ldx #4
.amp
  stx tmp
  lda jt
  and #7
  bne .quiet
  cpx #2
  bcc .quiet
  jsr Tick
.quiet
  lda jt
  and #4
  beq .left
  lda tmp
  clc
  adc #64
  bne .x
.left
  lda #64
  sec
  sbc tmp
.x
  sta jarx
  jmp .rts
.tip
  inc tipped
  ldx #1
.t
  lda before,x
  sta hits,x
  lda #GREY
  sta pcol,x
  dex
  bpl .t
  ldx #T_CLUNK-2
  bne .tell
.safe
  ldx #1
.s
  lda hits,x
  cmp before,x
  beq .none
  lda #60
  sta nod,x
.none
  dex
  bpl .s
  ldx #T_HIT-2
.tell
  jsr Say
  lda #$FF
  sta drop
  sta drop+1
  lda #P_TELL
  sta part
  lda #100
  sta ptime
  jmp .rts

NewJar SUBROUTINE
  lda #P_PLAY
  sta part
  sta tilt
  sta tipped
  sta jt
  lda #30
  sta ptime
  lda #240
  sta usub
  lda #64
  sta jarx
  jsr Rnd
  eor tnum
  and #63
  ldy level
  clc
  adc Steady,y
  sta limit
  ldx #1
.p
  lda hits,x
  sta before,x
  lda #0
  sta grip,x
  lda #18
  sta pour,x
  lda #$FF
  sta drop,x
  lda Home,x
  sta ppx,x
  lda Own,x
  sta pcol,x
  jsr Rnd
  jsr Rnd
  jsr Rnd
  sta tmp
  and #31
  adc #5
  sta cwait,x
  lda tmp
  ldy level
  and Brave,y
  clc
  adc Steady,y
  sta plan,x
  dex
  bpl .p
  rts
Steady                  ; no jar tips before this much tilt
  .byte 70,50,35
Warn                    ; how long before the end the wobble starts
  .byte 48,36,22
Brave                   ; how far past that the computer dares to go
  .byte 63,31,15

Second                  ; when the second and third sacks come, in steps of four and a quarter seconds
  .byte 3,2,1
Third
  .byte 5,4,2
Lazy                    ; how often the computer stands still, out of 256
  .byte 150,90,20
Swing                   ; how often it kicks when it could
  .byte 50,90,170
Bit8
  .byte 1,2,4,8,16,32,64,128
Across                  ; the steps of eight on which a sack moves a dot across
  .byte $00,$10,$22,$4A,$55,$6B,$77,$7F
Nudge                   ; which way each kick sends it, as well as the foot
  .byte 2,-3,1,4,-2,3,-4,-1,3,-2,4,-3,1,-4,2,-1
Guns
  .byte GUN0,GUN1
Bit4
  .byte 1,2,4,8
Faster                  ; easy, normal, hard
  .byte 0,1,3
Nerve                   ; how often the computer hesitates, out of 256
  .byte 170,110,40
Slack                   ; and how well it aims, in dots
  .byte 12,8,5
Slack2
  .byte 25,17,11
Sets                    ; speed in quarters of a dot, and $80 for going left; from the bottom row up
  .byte $03,$82,$04,$82
  .byte $82,$03,$82,$04
  .byte $84,$03,$85,$03
  .byte $03,$84,$03,$85
  .byte $05,$04,$86,$84
  .byte $84,$05,$04,$86
  .byte $86,$05,$84,$85
  .byte $05,$86,$05,$04
Delays                  ; the frame each sets off
  .byte 40,5,60,15
  .byte 10,50,1,70
  .byte 30,5,70,20
  .byte 8,45,20,80
  .byte 60,10,90,25
  .byte 15,70,5,85
  .byte 90,30,5,55
  .byte 20,95,60,3
Steps                   ; how far each speed moves on each frame of four
SP SET 0
  REPEAT 10
  .byte SP/4, [SP*2]/4-SP/4, [SP*3]/4-[SP*2]/4, SP-[SP*3]/4
SP SET SP+1
  REPEND
  ECHO "More rules: bytes free", [$9FA0 - .]d
  ORG $3FA0
  RORG $9FA0
  SWAPS D
  ORG $3FFC
  RORG $9FFC
  .word DBoot
  .word DBoot

; ============================================================ the rules
  ORG $4000
  RORG $F000
  ds 256                ; the extra memory is here

Reset SUBROUTINE
  sei
  cld
  ldx #0
  txa
.clear
  dex
  txs
  pha
  bne .clear
  lda INTIM
  ora #1
  sta rnd
  lda #1
  sta level             ; normal
  lda #0
  ldx #127
.extra
  sta $1000,x
  dex
  bpl .extra
  lda #2
  sta many              ; ten games
  lda #$FF
  sta game              ; none played yet
  jsr GoTitle

; ------------------------------------------------------------ one TV frame
Frame SUBROUTINE
  lda SWCHA             ; the second pair of sticks on a Quadtari: they have been switched on since the picture ended
  sta tmp
  lda #0
  bit INPT5             ; Stella tells a joystick from paddles by a button read like this
  bpl .down
  lda #1
.down
  sta tmp2              ; bit 0 the right button, bit 7 the left, 1 when it is up
  lda INPT4
  and #$80
  ora tmp2
  sta tmp2
  lda #2                ; and back to the first pair, three lines and more before they are read
  sta VBLANK
  sta WSYNC
  sta VSYNC
  sta WSYNC
  sta WSYNC
  lda #0
  sta WSYNC
  sta VSYNC
  lda #43
  ldx state
  bne .long
  lda #T_EARLY          ; the title starts higher up, on lines that are black anyway: it needs the time for its words
.long
  cpx #S_FOUR
  bne .late
  tay
  lda look
  and #$10              ; and so do the games with something over the four sweets: five lines
  beq .same
  ldy #T_SCENE
.same
  tya
.late
  sta TIM64T
  jsr Buttons
  jsr Sound
.vb
  lda INTIM
  bne .vb
  sta WSYNC
  ldx state
  beq .t0               ; the title turns the picture on for itself
  cpx #S_FOUR
  bne .on
  lda look
  and #$10
  bne .title
.on
  lda #0
  sta VBLANK
.title
  jmp ToRPictures        ; draw this state's screen
.t0
  lda INPT2             ; are there knobs in the right port? They start low
  sta r2
  lda INPT3
  sta r3
  jmp ToRPictures        ; draw this state's screen

FrameBack SUBROUTINE               ; every screen comes back here
  sta WSYNC
  ldy #35
  ldx state
  bne .long
  ldy #30               ; the title has five more lines of picture
.long
  sty TIM64T
  jsr Ports
  sta quadt-WR
  lda #$82              ; black, and the second pair of sticks
  sta VBLANK
  jsr Random
  inc t
  bne .t
  dec t
.t
  lda SWCHB             ; the RESET switch
  lsr
  bcs .noreset
EndHome                            ; the last page comes back here too
  jsr GoTitle
  jmp .os
.noreset
  ldx state
  lda #>[.moved-1]
  pha
  lda #<[.moved-1]
  pha
  lda DoHi,x
  pha
  lda DoLo,x
  pha
  rts
.moved
  jsr Move
.os
  lda INTIM
  bne .os
  sta WSYNC
  jmp Frame

DoLo
  .byte <[DoTitle-1],<[DoReady-1],<[DoHold-1],<[DoReveal-1],<[DoPodium-1],<[DoTable-1],<[DoFinal-1]
  .byte <[DoSoon-1],<[DoFall-1],<[DoAsk-1],<[DoCount-1],<[DoHot-1],<[DoPass-1],<[DoBang-1]
  .byte <[DoShoot-1],<[DoWait-1],<[DoBell-1],<[DoShot-1],<[DoReadyM-1],<[DoMore-1],<[DoMix-1],<[DoNext-1],<[DoFour-1]
DoHi
  .byte >[DoTitle-1],>[DoReady-1],>[DoHold-1],>[DoReveal-1],>[DoPodium-1],>[DoTable-1],>[DoFinal-1]
  .byte >[DoSoon-1],>[DoFall-1],>[DoAsk-1],>[DoCount-1],>[DoHot-1],>[DoPass-1],>[DoBang-1]
  .byte >[DoShoot-1],>[DoWait-1],>[DoBell-1],>[DoShot-1],>[DoReadyM-1],>[DoMore-1],>[DoMix-1],>[DoNext-1],>[DoFour-1]

; ------------------------------------------------------------ small helpers
Random SUBROUTINE
  lda rnd
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  rts

Ports SUBROUTINE                   ; A = $F0 for a Quadtari on the left, $0F on the right: the first line of a port low, the second high
  lda #0
  bit INPT0
  bmi .noleft
  bit INPT1
  bpl .noleft
  lda #$F0
.noleft
  bit INPT2
  bmi .noright
  bit INPT3
  bpl .noright
  ora #$0F
.noright
  rts

Buttons SUBROUTINE                 ; now = down, hit = newly down. tmp and tmp2 have the second pair of sticks
  jsr Ports
  and quadt
  sta quad-WR
  lda #0
  bit INPT5
  bpl .down
  lda #1
.down
  sta cnt
  lda INPT4
  and #$80
  ora cnt
  sta g1                ; the first pair, the same way
  sta cnt
  lda SWCHA
  sta sticks
  lda tmp
  sta sticksb-WR
  lda pads
  beq .nopads
  jsr PadsV
  ldx state
  jmp .levers
.nopads
  lda pass
  ldx state             ; in a game for two, and on the board, whose stick is whose. Everywhere else each stick is its own
  cpx #S_READYM
  bcc .first
  cpx #S_MIX
  beq .first
  cpx #S_FOUR
  bne .two
  ldx part4
  cpx #B_FIRST
  bcc .first
.two
  jsr WhoHas
.first
  lda ownm
  ldx state
  beq .any
  cpx #S_MIX
  bne .own
.any
  lda quad              ; on the title and in YOUR MIX, any stick there is
.own
  eor #$FF
  ora tmp2
  sta pl
  cpx #S_FOUR
  bne .levers
  lda ownm              ; two to a stick: one has the button, and any push of the lever is the other's
  bmi .right
  lda sticks
  ora #$0F
  cmp #$FF
  beq .right
  asl pl
  lsr pl
.right
  lda ownm
  lsr
  bcs .levers
  lda sticks
  ora #$F0
  cmp #$FF
  beq .levers
  lsr pl
  asl pl
.levers
  lda pass              ; one stick: it is whoever's turn it is
  beq .each
  lda state
  cmp #S_FOUR
  bne .each
  ldx #0
  bit g1
  bpl .all
  ldx #$81
.all
  stx g1
  stx pl
.each
  ldx #3
.b
  txa
  lsr
  tay
  lda g1,y
  and SeatBit,x
  cmp #1
  lda #0
  rol
  eor #1                ; 1 when pressed
  tay
  eor now,x
  sty tmp
  and tmp
  sta hit,x
  sty now,x
  dex
  bpl .b
  rts
SeatBit
  .byte $80,1,$80,1
WhoHas
  FARJ BSticks,9,R
PadsV
  FARJ PadBtn,10,R

AnyHit SUBROUTINE                  ; not zero when somebody pressed, but not in the first third of a second
  lda t
  cmp #20
  bcc .none
  lda hit
  ora hit+1
  ora hit+2
  ora hit+3
  rts
.none
  lda #0
  rts

Move SUBROUTINE                    ; sweets move one step a frame towards where they are going
  lda state
  cmp #S_MORE           ; these games use the bytes for something else
  beq .rts
  cmp #S_FOUR
  beq .rts
  ldx #1
.m
  lda y,x
  cmp ty,x
  beq .same
  bcc .up
  dec y,x
  bcs .same
.up
  inc y,x
.same
  dex
  bpl .m
.rts
  rts

SetState SUBROUTINE                ; A = the new state
  sta state
  lda #0
  sta t
  rts

; ------------------------------------------------------------ sound
Sound SUBROUTINE
  ldx tune
  beq .quiet
  dec tunet
  bne .fade
  inx
  inx
  stx tune
  jsr LoadNote
  jmp .tick
.fade
  lda tunet
  cmp #3
  bcs .tick
  asl
  sta AUDV0
  jmp .tick
.quiet
  stx AUDV0
.tick
  lda beatt             ; the misleading clock: a short tick on the second voice
  beq .off
  dec beatt
  lda #8
.off
  sta AUDV1
  rts

Play SUBROUTINE                    ; X = tune
  stx tune
LoadNote SUBROUTINE
  lda Tunes+1,x
  sta tunet
  beq .end
  lda Tunes,x
  sta AUDF0
  lda #4
  sta AUDC0
  lda #8
  sta AUDV0
  rts
.end
  sta tune
  sta AUDV0
  rts

Tunes
  .byte 0,0
T_JOIN = . - Tunes
  .byte 23,5, 14,8, 0,0
T_GO = . - Tunes
  .byte 14,20, 0,0
T_DROP = . - Tunes
  .byte 11,3, 14,3, 19,3, 26,5, 0,0
T_WIN = . - Tunes
  .byte 29,9, 23,9, 19,9, 14,14, 19,8, 14,26, 0,0
T_SAD = . - Tunes
  .byte 19,14, 20,14, 22,14, 24,34, 0,0
T_BELL = . - Tunes
  .byte 6,3, 8,3, 6,3, 8,3, 6,3, 8,3, 6,12, 0,0
T_CLUNK = . - Tunes
  .byte 31,5, 0,0
T_HIT = . - Tunes
  .byte 14,2, 11,2, 8,5, 0,0
T_THROW = . - Tunes
  .byte 26,2, 21,2, 17,3, 0,0
T_N0 = . - Tunes
  .byte 14,12, 0,0
T_N1 = . - Tunes
  .byte 29,12, 0,0
T_N2 = . - Tunes
  .byte 23,12, 0,0
T_N3 = . - Tunes
  .byte 19,12, 0,0
T_BLIP = . - Tunes
  .byte 19,2, 0,0

; ------------------------------------------------------------ in the bank of the party's rules
GoTitle
  FARJ PGoTitle,6,R
DoTitle
  FARJ PTitle,6,R
DoMix
  FARJ PMix,6,R
DoNext
  FARJ PNext,6,R
DoFour
  lda part4
  cmp #K_CALL
  bcs .turns
  FARJ Four,7,R
.turns
  cmp #B_FIRST
  bcs .board
  FARJ Pass4,8,R
.board
  FARJ Board,9,R

; ------------------------------------------------------------ the next round
NewRound SUBROUTINE
  lda #0
  sta heat-WR
  lda round
  inc round
  ldx bag
  cpx #BAGS
  bcc .mixed
  tay                   ; one game on its own: how many times it has been played
  txa
  sbc #BAGS
  sta game
  tya
  jmp .nth
.mixed                  ; take a game out of the bag: not one that has been out, and not the one just played
  lda BagLo,x
  ldy BagHi,x
  cpx #YOURS
  bne .kind
  lda mix
  ldy mix+1
  bne .kind
  cmp #0
  bne .kind
  lda BagLo             ; nothing in YOUR MIX: ASSORTED
  ldy BagHi
.kind
  sta pl
  sty pr                ; what is in the bag
  ldx pads
  beq .left
  tya
  and #~1               ; Copy me is not for paddles
  sta pr
  ora pl
  bne .left
  lda BagLo             ; and there was nothing else in it
  sta pl
.left                   ; and what has not been out. One pass is enough, so this always fits in a frame
  lda played
  eor #$FF
  and pl
  sta tmp
  lda played+1
  eor #$FF
  and pr
  sta tmp2
  ora tmp
  bne .last
  sta played            ; the bag is empty: put them all back
  sta played+1
  lda pr
  sta tmp2
  lda pl
  sta tmp
.last
  ldy game              ; but not the one just played, unless it is the only one
  cpy #GAMES
  bcs .some
  lda Bit,y
  eor #$FF
  cpy #8
  bcs .hi
  and tmp
  tax
  ora tmp2
  beq .some
  stx tmp
  bne .some
.hi
  and tmp2
  tax
  ora tmp
  beq .some
  stx tmp2
.some
  jsr Random
  tay                   ; start anywhere
  lsr
  lsr
  lsr
  ora #1
  sta cnt               ; an odd step goes past all sixteen numbers
.try
  tya
  clc
  adc cnt
  and #15
  tay
  cpy #GAMES
  bcs .try
  lda Bit,y
  cpy #8
  bcs .high
  and tmp
  beq .try
  ora played
  sta played
  bcc .out
.high
  and tmp2
  beq .try
  ora played+1
  sta played+1
.out
  sty game
  ldx round             ; the first game is a plain one; after that there are surprises
  dex
  beq .plain
  jsr Random
  eor t
  eor tmp2
  and #3
  cmp #3
  bcc .nth
.plain
  lda #0
.nth                    ; Hold it and How many? change with this: how often it has been played, or a surprise
  sta nthgo-WR
StartGame SUBROUTINE               ; and here again for the second pair
  lda nthgo
  sta tmp2
  lda #0
  ldx #[clock+1-down]   ; down, let, held, clock
.z
  sta down,x
  dex
  bpl .z
  sta ty
  sta ty+1
  sta hl
  sta hr
  lda four
  beq .pair
  lda game
  cmp #G_DOORS
  bcs .go4
  cmp #G_DUCK
  bcs .pair
  cmp #1                ; How many? is the same until it asks
  beq .pair
  tax
  bne .go4
  jsr HoldRound         ; the time and the kind of round are chosen as ever
.go4
  lda pass
  bne .round
  FARJ Go4,7,R
.round
  FARJ PassGo,8,R
.pair
  lda pass              ; one stick: whoever is first waits for it too
  beq .begin
  lda game
  cmp #1
  beq .begin
  lda state
  cmp #S_NEXT
  beq .begin
  FARJ FirstHeat,8,R
.begin
  lda game
  beq HoldRound
  cmp #2
  beq .hot
  bcs .more
  jmp HowRound
.hot
  jmp HotRound
.more
  cmp #3
  bne .others
  jmp ShootRound
.others
  jmp MoreRound

Bit
  .byte 1,2,4,8,16,32,64,128,1,2,4,8
; the games in each bag, a bit each: ASSORTED, ONE BUTTON, HEADS, HANDS. The first eight games, and the other four
BagLo
  .byte %11111111,%10011111,%00000011,%11110000
BagHi
  .byte %00001111,%00000110,%00001011,%00000000

; ------------------------------------------------------------ Hold it
HoldRound SUBROUTINE
  lda tmp2
  sec
.k                      ; the kinds of round take turns
  sbc #5
  bcs .k
  adc #5
  tax
  lda Kinds,x
  sta kind
  tax
  lda KindMsg,x
  sta msg2
  lda heat              ; the second pair have the same time
  bne .same
.pick                   ; not the same twice
  jsr Random
  and #31
  ldx level
  cmp HoldSpan,x
  bcs .pick
  adc HoldFrom,x
  cmp target
  beq .pick
  sta target
.same
  lda #M_Seconds
  sta msg1
  lda #S_READY
  jmp SetState
HoldFrom                ; 5 to 15 seconds, 5 to 30, 15 to 30
  .byte 5,5,15
HoldSpan
  .byte 11,26,16
Kinds
  .byte K_NORMAL,K_HIDDEN,K_OVER,K_NORMAL,K_HIDDEN
KindMsg
  .byte M_Fire,M_Hidden,M_Over

DoReady SUBROUTINE
  lda t                 ; HOLD FIRE takes turns with the name of the round
  and #32
  bne .name
  lda #M_Fire
  bne .set
.name
  ldx kind
  lda KindMsg,x
.set
  sta msg2
  ldx #1
.p
  lda cpu,x
  beq .human
  lda t
  cmp #40
  lda #0
  rol                   ; the computer takes hold after a moment
  jmp .on
.human
  lda now,x
  beq .off
  lda down,x            ; a button still down from before does not count
  ora hit,x
.on
  tay
  lda #0
  cpy #0
  beq .off2
  lda #1
.off2
.off
  sta down,x
  tay
  beq .floor
  lda #HANG
.floor
  sta ty,x
  dex
  bpl .p
  lda down
  and down+1
  beq .wait
  jsr CpuPlan           ; everyone is holding: the clock starts
  lda #M_Holding
  sta msg2
  lda #60
  sta beat
  ldx #T_GO
  jsr Play
  lda #S_HOLD
  jmp SetState
.wait
  lda t                 ; keep the words taking turns
  cmp #255
  bne .ok
  lda #64
  sta t
.ok
  rts

CpuPlan SUBROUTINE                 ; the computer aims at the time, give or take
  jsr Goal
  jsr Random
  and #127
  sec
  sbc #64               ; about a second either way
  ldy kind
  cpy #K_OVER
  bne .any
  sbc #30               ; and careful when it must not go over
.any
  ldy #0
  cmp #0
  bpl .plus
  dey
.plus
  clc
  adc tmp
  sta cpugo
  tya
  adc tmp2
  sta cpugo+1
  rts

Goal SUBROUTINE                    ; tmp, tmp2 = the time in frames
  lda #0
  sta tmp
  sta tmp2
  ldx target
.g
  lda tmp
  clc
  adc #60
  sta tmp
  bcc .h
  inc tmp2
.h
  dex
  bne .g
  rts

DoHold SUBROUTINE
  inc clock
  bne .c
  inc clock+1
.c
  dec beat              ; a beat that is never quite a second
  bne .nobeat
  jsr Random
  and #31
  clc
  adc #44
  sta beat
  lda #2
  sta beatt
  lda #8
  sta AUDC1
  lda #4
  sta AUDF1
.nobeat
  ldx #1
.p
  lda let,x
  bne .next
  lda clock+1           ; nobody can hold for ever: 68 seconds
  cmp #16
  bcs .drop
  lda cpu,x
  beq .human
  lda clock
  cmp cpugo
  lda clock+1
  sbc cpugo+1
  bcc .next
  bcs .drop
.human
  lda now,x
  bne .next
.drop
  lda clock
  sta held,x
  lda clock+1
  sta held+2,x
  inc let,x
  lda kind
  cmp #K_HIDDEN
  beq .next             ; in a hidden round nothing shows and nothing sounds
  lda #0
  sta ty,x
  txa
  pha
  ldx #T_DROP
  jsr Play
  pla
  tax
.next
  dex
  bpl .p
  lda let
  and let+1
  bne .both
  sta t
  rts
.both
  lda #0
  sta ty
  sta ty+1
  lda t
  cmp #50
  bcs Judge
  rts

; ------------------------------------------------------------ who was closest
Judge SUBROUTINE
  jsr Goal
  ldx #1
.p
  lda #0
  sta len,x
  sta over,x
  lda held,x
  sec
  sbc tmp
  sta err,x
  lda held+2,x
  sbc tmp2
  sta err+2,x
  bcc .under
  ora err,x
  beq .sized            ; exactly right
  inc over,x
  bne .sized
.under
  lda #0
  sec
  sbc err,x
  sta err,x
  lda #0
  sbc err+2,x
  sta err+2,x
.sized
  dex
  bpl .p
  ldx #1                ; split into seconds and hundredths
.s
  lda err+2,x
  sta tmp2
  lda err,x
  ldy #0
.four                   ; four seconds at a time while there is a lot
  dec tmp2
  bmi .few
  sec
  sbc #240
  bcc .big
  inc tmp2
.big
  iny
  iny
  iny
  iny
  bne .four
.few
  inc tmp2
.sec
  cmp #60
  bcs .take
  dec tmp2
  bmi .rest
  sec
.take
  sbc #60
  iny
  bne .sec
.rest
  sty esec,x
  tay
  lda Hund,y
  sta ehun,x
  dex
  bpl .s
  jsr Places
  sta down
  sta down+1
  lda #S_REVEAL
  jmp SetState

Places
  FARJ PPlaces,6,R

; ------------------------------------------------------------ the bars grow
DoReveal SUBROUTINE
  lda t
  cmp #30
  bcs .run
  rts
.run
  and #3
  beq .grow
  rts
.grow
  lda target            ; one dot of bar is 2 frames for each second asked for, so the time is at dot 30
  asl
  sta tmp
  ldy #0
  ldx #1
.p
  lda held,x
  sec
  sbc tmp
  sta tmp2
  lda held+2,x
  sbc #0
  bcc .full
  sta held+2,x
  lda tmp2
  sta held,x
  iny
  lda len,x
  cmp #40
  bcs .n
  inc len,x
  bcc .n
.full
  lda #1
  sta down,x            ; this bar has stopped: show how far off
.n
  dex
  bpl .p
  tya
  beq .stopped
  lda #40
  sta t
  ldx tune
  bne .q
  ldx #T_BLIP
  jmp Play
.q
  rts
.stopped
  lda t
  cmp #200
  bcs .go
  jsr AnyHit
  beq .q
.go
  lda #S_PODIUM
  jmp Podium

; ------------------------------------------------------------ How many?
HowRound SUBROUTINE
  ldx tmp2              ; more of them, and faster, each time
  cpx #3
  bcc .lev
  ldx #2
.lev
  txa
  clc
  adc level
  tax
  lda HowRows,x
  sta rows
  lda HowSpeed,x
  sta speed
  lda #%1110
  sta shown
  lda #0
  sta kind
  sta frac
  sta count
  lda #M_HowQ
  sta msg1
  lda #M_Watch
  sta msg2
  lda #S_SOON
  jmp SetState
HowRows
  .byte 8,10,12,14,20   ; easy is the first three, normal the middle three, hard the last three
HowSpeed
  .byte 2,2,2,3,4       ; half lines a frame

DoSoon SUBROUTINE
  lda answer
  bne .chosen
  jsr Random            ; choose the shape to ask about and where to start in Mix
  jsr Random
  jsr Random
  and #3
  beq .rts
  sta shape
  jsr Random
  jsr Random
  sta seed
  tax
  lda rows
  asl
  tay
.c                      ; how many will there be?
  lda MixR,x
  and #3
  cmp shape
  bne .no
  inc answer
.no
  inx
  dey
  bne .c
  lda answer
  cmp #3
  bcc .bad
  cmp #16
  bcc .rts
.bad
  sty answer            ; too few or too many: choose again next frame
.rts
  rts
.chosen
  lda t
  cmp #120
  bcc .rts
  ldx #T_GO
  jsr Play
  lda #S_FALL
  jmp SetState

Advance SUBROUTINE                 ; the shapes move down; not zero each time they pass another 16 lines
  lda pos
  and #$F0
  sta tmp
  lda speed
  clc
  adc frac
  lsr
  tax
  lda #0
  rol
  sta frac
  txa
  clc
  adc pos
  sta pos
  bcc .c
  inc pos+1
.c
  and #$F0
  eor tmp
  rts

Sixteens SUBROUTINE                ; A = how many 16 lines have gone by
  lda pos
  lsr
  lsr
  lsr
  lsr
  sta tmp
  lda pos+1
  asl
  asl
  asl
  asl
  ora tmp
  rts

DoFall SUBROUTINE
  jsr Advance
  jsr Sixteens
  sec
  sbc #10               ; the last row has to cross ten of them
  bcc .rts
  lsr
  cmp rows
  bcc .rts
  lda four
  beq .ask
  lda pass
  bne .round
  FARJ Ask4,7,R
.round
  FARJ PassAsk,8,R
.ask
  lda #20               ; time to answer: 20 steps of 24 frames
  sta len
  lda #24
  sta beat
  ldx shape
  lda AskMsg,x
  sta msg2
  lda #M_How
  sta msg1
  jsr Random
  and #63
  ora #64
  sta howgo
  ldx #T_JOIN
  jsr Play
  lda #S_ASK
  jmp SetState
.rts
  rts
AskMsg
  .byte 0,M_AskStar,M_AskBall,M_AskSquare

DoAsk SUBROUTINE
  ldx #1
.p
  lda cpu,x
  beq .human
  lda t
  cmp howgo
  bne .next
  jsr Random
  and #7
  tay
  lda CpuOff,y
  clc
  adc answer
  bne .guess
.human
  lda hit,x
  beq .next
  lda guess,x
  cmp #99
  bcs .next
  adc #1
.guess
  sta guess,x
  lda #3                ; the one steady mark: a step up
  sta ty,x
  sta hl,x
.next
  dex
  bpl .p
  dec beat
  bne .rts
  lda #24
  sta beat
  dec len
  beq .over
  ldy #M_How            ; HOW MANY and TAP FIRE take turns
  ldx len
  dex
  txa
  and #4
  beq .set
  ldy #M_Tap
.set
  sty msg1
.rts
  rts
.over
  ldx #1
.e
  lda guess,x
  sec
  sbc answer
  bcs .plus
  eor #$FF
  adc #1
.plus
  sta err,x
  lda #0
  sta err+2,x
  dex
  bpl .e
  jsr Places
  sta pos
  sta pos+1
  sta frac
  sta count
  lda #4
  sta speed
  ldx shape
  lda ShapeBit,x
  sta shown
  lda #S_COUNT
  jmp SetState
CpuOff
  .byte 0,1,-1,0,2,-2,1,-1
ShapeBit
  .byte 1,2,4,8

DoCount SUBROUTINE
  lda t                 ; a moment to read the guesses
  cmp #50
  bcc .rts
  jsr Sixteens
  sec
  sbc #4
  bcc .run
  lsr
  cmp rows
  bcc .run
  lda t                 ; all counted
  cmp #220
  bcs .go
  jsr AnyHit
  beq .rts
.go
  lda #S_PODIUM
  jmp Podium
.run
  lda #60
  sta t
  jsr Advance
  beq .rts
  jsr Sixteens          ; the next one lands: is it one of them?
  sec
  sbc #5
  bcc .rts
  clc
  adc seed
  tax
  lda MixR,x
  and #3
  cmp shape
  bne .rts
  inc count
  ldx #T_BLIP
  jmp Play
.rts
  rts

; ------------------------------------------------------------ Hot potato
HotRound SUBROUTINE
  lda #0
  sta kind
  sta tickt
  jsr Random
  and #1                ; anybody may start
  sta holder
  lda #M_Hot
  sta msg1
  lda #M_Pass
  sta msg2
  jsr Potato
  lda #S_HOT
  jmp SetState

DoHot SUBROUTINE
  jsr Where
  lda t
  cmp #120
  bcs NewPotato
  rts

NewPotato SUBROUTINE               ; the holder has a new one
  jsr Potato
  ldx #T_GO
  jsr Play
  lda #M_Hot
  sta msg1
  lda #M_Bangs
  sta msg2
  lda #S_PASS
  jmp SetState

Potato SUBROUTINE
  jsr Random
  jsr Random
  and #63
  ldx level
  clc
  adc FuseFrom,x
  sta fuse
  lda #4
  sta fsub
  lda HoldOn,x
  sta wait
  lda #30
  sta tickt
  lda #0
  sta fly
  jsr Think
Where SUBROUTINE                   ; work out where the potato is
  ldx holder
  ldy fly
  bne .air
  lda y,x               ; on somebody's head
  clc
  adc #17
  sta by
  lda HeadX,x
  sta bx
  rts
.air
  lda Arc-1,y
  clc
  adc #17
  sta by
  tya                   ; six dots a frame
  asl
  sta tmp
  asl
  adc tmp
  cpx #0
  bne .right
  adc HeadX             ; coming to the left
  sta bx
  rts
.right
  eor #$FF
  sec
  adc HeadX+1
  sta bx
  rts
HeadX
  .byte 27,123
Arc
  .byte 2,4,6,7,8,9,10,10,10,10,9,8,7,6,4,2
FuseFrom                ; the shortest fuse, 4, 3 and 2 seconds; up to 4 more
  .byte 60,45,30
HoldOn                  ; how long before it can be passed on
  .byte 15,30,45
TickMask                ; how uneven the ticking is
  .byte 3,15,31
ThinkMask               ; how long the computer dithers
  .byte 63,31,15

Think SUBROUTINE
  jsr Random
  ldx level
  and ThinkMask,x
  clc
  adc #3
  sta think
  rts

DoPass SUBROUTINE
  dec fsub
  bne .burning
  lda #4
  sta fsub
  dec fuse
  bne .burning
  jmp Bang
.burning
  dec tickt             ; faster and faster, but never evenly
  bne .notick
  lda fuse
  lsr
  lsr
  adc #7
  sta tmp
  jsr Random
  ldx level
  and TickMask,x
  clc
  adc tmp
  sta tickt
  lda #2
  sta beatt
  lda #8
  sta AUDC1
  lda #4
  sta AUDF1
.notick
  ldx holder
  lda fly
  beq .held
  dec fly
  bne .where
  lda #3                ; caught: a little hop
  sta ty,x
  ldy level             ; a moment before it can go again
  lda HoldOn,y
  sta wait
  jsr Think
  jmp .where
.held
  lda y,x
  cmp #3
  bne .down
  lda #0
  sta ty,x
.down
  lda wait
  beq .can
  dec wait
  jmp .where
.can
  lda cpu,x
  beq .human
  dec think
  bne .where
  beq .throw
.human
  lda hit,x
  beq .where
.throw
  lda #0
  sta ty,x
  txa
  eor #1
  sta holder
  lda #16
  sta fly
  ldx #T_THROW
  jsr Play
.where
  jmp Where

Bang SUBROUTINE
  ldx holder
  inc bangs,x
  lda #0
  sta ty
  sta ty+1
  sta tune
  sta AUDV0
  lda #8
  sta ty,x              ; up in the air
  sta AUDC1
  lda #40
  sta beatt
  lda #M_Bang
  sta msg1
  lda #S_BANG
  jmp SetState

DoBang SUBROUTINE
  lda t                 ; the noise gets lower
  lsr
  adc #6
  cmp #32
  bcs .quiet
  sta AUDF1
.quiet
  lda t
  cmp #12
  bne .up
  ldx holder
  lda #0
  sta ty,x
.up
  lda t
  cmp #100
  bcs .on
  rts
.on
  lda bangs
  clc
  adc bangs+1
  cmp #BANGS
  bcs .done
  jmp NewPotato
.done                   ; fewest bangs wins
  ldx #1
.e
  lda bangs,x
  sta err,x
  lda #0
  sta err+2,x
  dex
  bpl .e
  jsr Places
  lda #S_PODIUM
  jmp Podium

; ------------------------------------------------------------ Shoot-out
ShootRound SUBROUTINE
  lda #0
  sta kind
  lda #80               ; no potato, but it is put somewhere
  sta bx
  lda #M_Shoot
  sta msg1
  lda #M_Wait
  sta msg2
  lda #S_SHOOT
  jmp SetState

DoShoot SUBROUTINE
  lda t
  cmp #120
  bcs NewDraw
  rts

NewDraw SUBROUTINE
  lda #0
  sta early
  sta early+1
  sta y
  sta y+1
  sta ty
  sta ty+1
  sta clunk
  jsr Random
  jsr Random
  and #127              ; two to six seconds
  adc #60
  sta bell
  lda #2
  sta half
  jsr Random
  ldx level
  cmp ClunkOdds,x
  bcs .true
  jsr Random            ; a false bell, a half to a second and a half before the real one
  and #31
  clc
  adc #15
  sta clunk
.true
  jsr Random
  and #7
  clc
  ldx level
  adc ReactFrom,x
  sec
  sbc draws             ; a little quicker each draw
  sbc draws
  sta react
  lda #M_Shoot
  sta msg1
  lda #M_Wins
  sta msg2
  lda #S_WAIT
  jmp SetState
ClunkOdds               ; how often there is a false bell, out of 256
  .byte 30,80,140
ReactFrom               ; how fast the computer is, in sixtieths
  .byte 34,26,20

DoWait SUBROUTINE
  lda t                 ; a finger still coming down from the last draw
  cmp #10
  bcc .count
  ldx #1
.p
  lda hit,x
  beq .n
  lda early,x
  bne .n
  jsr Topple
.n
  dex
  bpl .p
  lda early
  and early+1
  beq .count
  ldx #M_Early          ; both of them: nobody has it
  jmp Drawn
.count
  dec half
  bne .rts
  lda #2
  sta half
  dec bell
  beq .ring
  lda bell
  cmp clunk
  bne .rts
  ldx #T_CLUNK
  jmp Play
.ring
  ldx #T_BELL
  jsr Play
  lda #M_Now
  sta msg1
  lda #S_BELL
  jmp SetState
.rts
  rts

Topple SUBROUTINE                  ; player X is out of this draw: down through the floor to the shoulders
  inc early,x
  lda #250
  sta y,x
  sta ty,x
  txa
  pha
  ldx #T_DROP
  jsr Play
  pla
  tax
  rts

DoBell SUBROUTINE
  lda #0
  sta tmp2              ; who pressed, a bit each
  ldx #1
.p
  lda early,x
  bne .no
  lda cpu,x
  beq .human
  lda react
  cmp t
  beq .yes
  bne .no
.human
  lda hit,x
  beq .no
.yes
  lda tmp2
  ora Side,x
  sta tmp2
  inc wins,x
  lda #8                ; hooray
  sta ty,x
.no
  dex
  bpl .p
  ldy tmp2
  bne .won
  lda t
  cmp #120              ; nobody wanted it
  bcc .rts
.won
  ldx #1
.lose
  tya
  and Side,x
  bne .stay
  lda early,x
  bne .stay
  sty tmp2
  jsr Topple
  ldy tmp2
.stay
  dex
  bpl .lose
  sty tmp
  lda pairn
  asl
  asl
  adc tmp
  tay
  ldx ShotMsg,y
  jmp Drawn
.rts
  rts
Side
  .byte 1,2
ShotMsg
  .byte M_Nobody,M_LWins,M_TWins,M_Tie,M_Nobody,M_JWins,M_AWins,M_Tie

Drawn SUBROUTINE                   ; X = what to say
  stx msg1
  inc draws
  lda #S_SHOT
  jmp SetState

DoShot SUBROUTINE
  ldx #1
.p
  lda y,x               ; the winner comes down again
  cmp #8
  bne .n
  lda #0
  sta ty,x
.n
  dex
  bpl .p
  lda t
  cmp #100
  bcs .on
  rts
.on
  lda draws
  cmp #DRAWS
  bcs .done
  jmp NewDraw
.done                   ; most draws wins
  ldx #1
.e
  lda #DRAWS
  sec
  sbc wins,x
  sta err,x
  lda #0
  sta err+2,x
  dex
  bpl .e
  jsr Places
  lda #S_PODIUM
  jmp Podium

; ------------------------------------------------------------ Duck shoot and the games after it (the rest of each is in the other banks)
MoreRound SUBROUTINE
  ldx game
  lda #0
  sta kind
  lda #80
  sta bx
  lda Name-G_DUCK,x
  sta msg1
  lda Hint-G_DUCK,x
  sta msg2
  lda #S_READYM
  jmp SetState
Name
  .byte M_Duck,M_Sack,M_Catch,M_Stack,M_Copy,M_Doors,M_Jars,M_Outbid
Hint
  .byte M_Colour,M_Kick,M_Dodge,M_Drop,M_Push,M_Pick,M_Pour,M_Over

DoReadyM SUBROUTINE
  lda t
  cmp #140
  bcs .go
  rts
.go
  ldx #T_GO
  jsr Play
  lda #S_MORE
  jsr SetState          ; t is 0: the game sets itself up
DoMore
  jmp ToRMore
MoreBack
  bcs .done
  rts
.done
  jsr Places
  lda #S_PODIUM
  jmp Podium

; ------------------------------------------------------------ the podium
PodFinal
  lda #S_FINAL
  bne Podium2
Podium SUBROUTINE                  ; place[] says who stands where
  ldx four
  beq Podium2
  FARJ PPodium,6,R
Podium2 SUBROUTINE
  jsr SetState
  sta y
  sta y+1
  sta ty
  sta ty+1
  sta hl
  sta hr
  ldx #M_Nobody
  lda place
  bne .notl
  ldx #M_LWins
  lda place+1
  bne .m
  ldx #M_Tie
  bne .m
.notl
  lda place+1
  bne .m
  ldx #M_TWins
.m
  stx msg1
  lda #M_Blank
  sta msg2
  rts

DoFinal SUBROUTINE
  jsr Podiums
  FARJ EndPage,11,R

DoPodium SUBROUTINE
  jsr Podiums
  lda t
  cmp #250
  bcs .go
  jsr AnyHit
  beq .stay2
.go
  lda #S_TABLE
  jmp SetState
.stay2
  rts

Podiums SUBROUTINE
  lda four
  beq .two
  FARJ PRise,6,R
.two
  lda t
  and #3
  bne .risen
  ldx #1                ; the steps rise and carry the sweets up
.p
  ldy place,x
  lda hl,x
  cmp StepTop,y
  bcs .top
  inc hl,x
  inc y,x
  inc ty,x
.top
  dex
  bpl .p
.risen
  lda t
  cmp #56
  bne .notyet
  ldx #T_WIN
  lda place
  beq .play
  lda place+1
  beq .play
  ldx #T_SAD
.play
  jmp Play
.notyet
  bcc .q
  ldx #1                ; the winner jumps for joy
.j
  lda place,x
  bne .nj
  lda t
  cmp #252
  bcs .nj
  and #15
  tay
  lda Hop,y
  clc
  adc hl,x
  sta y,x
  sta ty,x
.nj
  dex
  bpl .j
.q
  rts
StepTop
  .byte 12,6,0
Hop
  .byte 0,1,2,3,3,4,4,4,4,4,3,3,2,1,0,0

; ------------------------------------------------------------ the medal table
DoTable SUBROUTINE
  lda t
  cmp #250
  bcs .go
  jsr AnyHit
  bne .go
  rts
.go
  FARJ PTable,6,R

RULESEND = .
  include "rules.inc"
  ECHO "Rules: bytes free", [$FFA0 - .]d

  ORG $4FA0
  RORG $FFA0
  SWAPS R
  ORG $4FFC
  RORG $FFFC
  .word RBoot
  .word RBoot

; ============================================================ the words
  ORG $5000
  RORG $7000
  ds 256                ; the extra memory is here
Words SUBROUTINE
  lda MsgLo,x
  sta tmp
  lda MsgHi,x
  sta tmp2
  ldy #11
.c2
  lda (tmp),y
  sta chr,y
  dey
  bpl .c2
  jmp ToWSaid

  include "words.inc"
  ECHO "Words: bytes free", [$7FA0 - .]d
  ORG $5FA0
  RORG $7FA0
  SWAPS W
  ORG $5FFC
  RORG $7FFC
  .word WBoot
  .word WBoot

; ============================================================ the party's pictures: all four side by side
  ORG $6000
  RORG $5000
  ds 256                ; the extra memory is here
PlaceC SUBROUTINE                  ; the same as PlaceX, for this bank
  sta WSYNC
  sec
.d
  sbc #15
  bcs .d
  eor #7
  asl
  asl
  asl
  asl
  sta HMP0,x
  sta RESP0,x
  sta WSYNC
  rts

; Each sprite is drawn twice on a line, 64 dots apart, and changes its picture and colour in between.
fp        = chr         ; four pointers
fc        = chr+8       ; four colours
Place4 SUBROUTINE                  ; nine lines
  lda #0
  sta VDELP0
  sta VDELP1
  sta VDELBL
  sta CTRLPF
  lda #4
  sta NUSIZ0
  sta NUSIZ1
  lda #25
  ldx #0
  jsr PlaceC
  lda #58
  inx
  jsr PlaceC
  sta WSYNC
  sta HMOVE
  ldx #3
  ldy #6
.p
  lda #72
  sec
  sbc feet,x
  sta fp,y
  txa
  clc
  adc tmp2              ; which set of pictures
  sta fp+1,y
  dey
  dey
  dex
  bpl .p
  sta WSYNC
  sta HMCLR
  rts

  ALIGN 128
Draw4 SUBROUTINE                   ; Y+1 lines
.l
  sta WSYNC
  lda (fp),y
  sta GRP0
  lda fc
  sta COLUP0
  lda (fp+2),y
  sta GRP1
  lda fc+1
  sta COLUP1
  lda (fp+4),y
  ldx fc+2
  sta GRP0
  stx COLUP0
  lda (fp+6),y
  ldx fc+3
  sta GRP1
  stx COLUP1
  dey
  bpl .l
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0
  rts

KnobX SUBROUTINE                   ; as Knob2
  bit INPT0
  bmi .a
  inc potA
  inc potA
.a
  bit INPT1
  bmi .b
  inc potB
  inc potB
.b
  rts
FootTitle SUBROUTINE               ; the four seats, grey until somebody has them
  jsr KnobX
  lda #>Small0
  sta tmp2
  jsr Place4
  sta WSYNC
  lda #SKY              ; at the start of a line, so the pink has a straight edge
  sta COLUBK
  jsr KnobX
  ldx #3
.c
  lda Colour4,x
  ldy joined,x
  bne .in
  lda #GREY
.in
  sta fc,x
  dex
  bpl .c
  ldy #TITLETALL-1
  jsr Draw4
  jsr KnobX
  lda INPT0             ; which lines have gone high?
  sta e0
  lda INPT1
  sta e1
  lda INPT2
  sta e2
  lda INPT3
  sta e3
  FARJ TitleEnd,0,X
Colour4
  .byte RED,BLUE,GREEN,YELLOW

FootStage SUBROUTINE               ; the podium: each on a step of their own colour
  lda #>Step0
  sta tmp2
  jsr Place4
  lda #8                ; the winner's shine takes longer to work out: always wait the same
  sta TIM64T
  ldx #3
.c
  lda Colour4,x
  sta fc,x
  ldy rank,x            ; the winner shines
  bne .dull
  lda t
  cmp #56
  bcc .dull
  lsr
  lsr
  and #6
  tay
  lda fc,x
  and #$F0
  ora Shine,y
  sta fc,x
.dull
  dex
  bpl .c
.w
  lda INTIM
  bne .w
  ldx #SKIP_PODIUM
.g
  sta WSYNC
  dex
  bne .g
  lda #SKY
  ldy state
  cpy #S_FINAL
  bne .sky
  lda t                 ; the sky changes colour for the champion
  asl
  and #$F0
  ora #$0C
.sky
  sta WSYNC
  sta COLUBK
  ldy #95
  jsr Draw4
  jmp ToXGround
Shine
  .byte $06,0,$08,0,$0A,0,$08
SKIP_PODIUM = 1
TITLETALL = 59
; ---- a game that all four play at once: a number over each, a bar, and the sweets below it
np        = buf         ; four pointers to the numbers
fb        = buf+8       ; and one to the potato, or to the sky
  MAC LINE4                        ; one line of four pictures, from these pointers
  lda ({1}),y
  sta GRP0
  lda fc
  sta COLUP0
  lda ({1}+2),y
  sta GRP1
  lda fc+1
  sta COLUP1
  lda ({1}+4),y
  ldx fc+2
  sta GRP0
  stx COLUP0
  lda ({1}+6),y
  ldx fc+3
  sta GRP1
  stx COLUP1
  ENDM
FootFour SUBROUTINE
  lda look
  and #$18
  beq .here
  and #8
  bne .board
  FARJ Scene,7,X        ; the ones with something over the sweets
.board
  FARJ BScene,9,X
.here
  lda #0                ; Hot potato: has the knob's line gone high yet? Asked twice
  sta buf+20
  jsr Aimed
  lda bx4
  ldx #4
  jsr PlaceC
  ldx #>Small0
  lda look
  and #$60
  beq .small
  ldx #>Step0
.small
  stx tmp2
  jsr Place4
  lda #11
  sta TIM64T
  ldx #3
.c
  lda Colour4,x
  ldy dim,x
  beq .lit
  lda #GREY
.lit
  sta fc,x
  dex
  bpl .c
  jsr NumSet
  lda #<Line4
  ldy #>Line4
  bit look
  bvs .fb
  lda #90               ; no potato
  ldy by4
  cpy #100
  bcs .none
  lda #72
  sbc by4               ; carry is clear: one lower
.none
  ldy #>Ball4
.fb
  sta fb
  sty fb+1
.w
  lda INTIM
  bne .w
  lda sky4
  sta WSYNC
  sta COLUBK
  sta WSYNC
  jsr Num4
  ldx barl
  lda #$31
  sta CTRLPF
  lda #WHITE
  sta COLUPF
  sta WSYNC
  lda Mid0,x
  sta PF0
  lda Mid1,x
  sta PF1
  lda Mid2,x
  sta PF2
  sta WSYNC
  sta WSYNC
  ldx #POTATO
  lda beatt             ; it glows with each tick
  beq .dull
  ldx #GOLD
.dull
  sta WSYNC
  lda #0
  sta PF0
  sta PF1
  sta PF2
  stx COLUPF
  ldy #69
  bit look
  bvs .line
  jsr DrawBall
  jsr Aimed             ; the second time, under the sweets, so the middle is wide enough to find by hand
  jmp ToXGround
.line
  jsr DrawLine
  jmp ToXGround

Aimed SUBROUTINE
  ldx potx
  lda INPT0,x
  bmi .r
  inc buf+20
.r
  rts
NumSet SUBROUTINE                  ; where each number is
  ldx #3
  ldy #6
.n
  lda #100
  bit look
  bpl .blank
  lda num,x
.blank
  pha
  and #15
  sta tmp
  asl
  asl
  adc tmp
  adc #168
  sta np,y
  pla
  lsr
  lsr
  lsr
  lsr
  clc
  adc #>Small0
  sta np+1,y
  dey
  dey
  dex
  bpl .n
  rts

FootCount SUBROUTINE               ; How many?: what each has guessed, under the recount
  lda #>Small0
  sta tmp2
  jsr Place4
  lda #7
  sta TIM64T
  jsr NumSet
  ldx #3
.c
  lda count             ; a guess lights up when the count gets there
  cmp num,x
  lda Dim4,x
  bcc .dim
  lda Lit4,x
.dim
  sta fc,x
  dex
  bpl .c
.w
  lda INTIM
  bne .w
  jsr Num4
  ldx #COUNTGAP
.g
  sta WSYNC
  dex
  bne .g
  ldy #24
  jsr Draw4
  ldx #4
.e
  sta WSYNC
  dex
  bne .e
  jmp ToXRules
Dim4
  .byte $42,$82,$C2,$14
Lit4
  .byte $4A,$8C,$CA,$1E
COUNTGAP = 8

  ALIGN 256
Num4 SUBROUTINE                    ; seventeen lines
  ldy #4
.l
  REPEAT 3
  sta WSYNC
  LINE4 np
  REPEND
  dey
  bpl .l
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0
  sta WSYNC
  rts
DrawBall SUBROUTINE                ; Y+1 lines
.l
  sta WSYNC
  lda (fb),y
  sta ENABL
  LINE4 fp
  dey
  bpl .l
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0
  sta ENABL
  rts
DrawLine SUBROUTINE
.l
  sta WSYNC
  lda (fb),y
  sta COLUBK
  LINE4 fp
  dey
  bpl .l
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0
  rts

FootTable SUBROUTINE               ; one player's medals: a thin row of squares for each kind
  lda #0
  sta CTRLPF
  sta bar
  sta bar+1
  sta bar+5
  ldy #0
.kind
  sty row
  lda MedalCol,y
  sta COLUPF
  tya
  asl
  asl
  ora g1
  tax
  ldy golds,x
  cpy #10
  bcc .fit
  ldy #9
.fit
  lda Row2,y
  sta bar+2
  lda Row3,y
  sta bar+3
  lda Row4,y
  sta bar+4
  ldx #3
  jsr BandC
  ldy row
  iny
  cpy #3
  bne .kind
  FARJ TableBack,0,X
MedalCol
  .byte GOLD,SILVER,BRONZE
Row2                    ; up to nine squares, from under the first letter
  .byte $00,$04,$14,$54,$54,$54,$54,$54,$54,$54
Row3
  .byte $00,$00,$00,$00,$10,$50,$50,$50,$50,$50
Row4
  .byte $00,$00,$00,$00,$00,$00,$80,$A0,$A8,$AA

BandC SUBROUTINE                    ; X lines of bar[], six playfield bytes, on their own
.b
  sta WSYNC
  lda bar
  sta PF0
  lda bar+1
  sta PF1
  lda bar+2
  sta PF2
  nop
  nop
  nop
  nop
  lda bar+3
  sta PF0
  nop
  nop
  lda bar+4
  sta PF1
  nop
  nop
  lda bar+5
  sta PF2
  dex
  bne .b
  sta WSYNC
  lda #0
  sta PF0
  sta PF1
  sta PF2
  rts

  include "small.inc"
  ECHO "Party pictures: bytes free", [$5FA0 - .]d
  ORG $6FA0
  RORG $5FA0
  SWAPS X
  ORG $6FFC
  RORG $5FFC
  .word XBoot
  .word XBoot

; ============================================================ the party's rules: the title, joining in, YOUR MIX, the medals, and Outbid
  ORG $7000
  RORG $3000
  ds 256                ; the extra memory is here
YSay SUBROUTINE                    ; Y = tune - 2: it starts with the next frame. X stays
  sty tune
  lda #1
  sta tunet
  rts
YBack SUBROUTINE                   ; everything here that the first rules call ends with this
  ldx #3
  jmp YFar

LoadPair SUBROUTINE                ; the two who are playing: their sweets, colours and names
  FARJ LoadK,8,Y

; ---- the title
PGoTitle
  jsr GoTitleY
  jmp YBack
GoTitleY SUBROUTINE
  lda #0
  sta state
  sta t
  ldx #[heat-golds]     ; the medals, who has joined, and the pairs
.c
  sta golds-WR,x
  dex
  bpl .c
  ldx #3
.f
  sta hop,x
  sta feet,x
  dex
  bpl .f
  sta round
  sta menu
  sta played
  sta played+1
  sta y
  sta y+1
  sta ty
  sta ty+1
  sta hl
  sta hr
  sta tune
  sta AUDV0
  sta AUDV1
  sta beatt
  sta anyin
  sta clock
  sta pass-WR
  sta sq-WR
  sta pa-WR
  lda #$FF
  sta lastk
  sta lastk+1
  lda #1
  sta pb-WR
  lda #20
  sta len
  jmp LoadPair

YPad
  FARJ PadY,10,Y
PTitle SUBROUTINE
  jsr Choose
  lda len
  beq .count            ; the seats are taken
  jsr YPad
  ldx #3
.j
  lda hit,x
  beq .no
  lda joined,x
  bne .no
  cpx stick             ; one joystick: only the left one joins
  bcc .left
  lda stick
  bne .no
.left
  lda bag
  cmp #YOURS
  bne .join
  lda anyin             ; the first press on YOUR MIX opens it
  bne .join
  jmp GoMix
.join
  cpx #2
  bcc .in
  lda ownm              ; the third or fourth stick of a Quadtari
  ora Nib-2,x
  sta ownm-WR
.in
  jsr Join
.no
  dex
  bpl .j
.count
  ldx #3                ; everyone who has just joined hops
.h
  lda hop,x
  beq .z
  sec
  sbc #1
  sta hop,x
.z
  tay
  lda HopL,y
  sta feet,x
  dex
  bpl .h
  lda anyin
  beq .done
  lda len
  beq .start
  lda t                 ; the bar shrinks, then the computer takes the empty seats
  cmp #14
  bcc .done
  lda #0
  sta t
  dec len
  bne .done
  jsr Seats
.done
  jmp YBack
.start
  lda t
  cmp #45
  bcc .done
  lda mode
  bne .board
  FARJ NewRound,3,Y
.board
  FARJ BStart,9,Y
HopL
  .byte 0,3,6,9,11,12,12,11,9,6,3
Nib
  .byte $F0,$0F
UpBit
  .byte $10,$01
DownBit
  .byte $20,$02

Join SUBROUTINE                    ; seat X is taken
  lda #1
  sta joined-WR,x
  sta anyin
  lda #10
  sta hop,x
  ldy #T_JOIN-2
  jsr YSay
  lda #0
  sta t
  ldy #20               ; how long to wait for the others
  lda joined
  and joined+1
  beq .set
  ldy #8                ; both sticks are in: a moment for a friend
  lda joined+2
  and joined+3
  beq .set
  ldy #2                ; full
.set
  sty len
  rts

Seats SUBROUTINE                   ; two play, or four
  lda #45
  sta t
  lda stick
  and joined+1          ; one stick between two people or more: it goes round, with the computer in the other seats
  sta pass-WR
  ldx #1
  ora joined+2
  ora joined+3
  ora mode              ; the board has all four
  beq .s
  sta four-WR
  ldx #3
.s
  lda joined,x
  bne .n
  lda #1
  sta joined-WR,x
  sta cpus-WR,x
  lda #10
  sta hop,x
  lda #0
  sta t
  ldy #T_JOIN-2
  jsr YSay
.n
  dex
  bpl .s
  jmp LoadPair

Pushed SUBROUTINE                  ; A = the levers newly pushed. SELECT is a push to the right, and leaves carry clear
  lda SWCHB
  lsr
  lsr
  lda sticks
  eor #$FF
  bcs .nosel
  ora #$80
.nosel
  tay
  eor beat
  sty beat
  and beat
  rts

Choose SUBROUTINE                  ; the lever, or SELECT, changes which games are played
  jsr Pushed
  bne .new
  jmp .words
.new
  sta tmp
  and #$33
  bne .updown
  bcs .side
  lda #0
  sta menu              ; SELECT is always the next bag
.side
  ldx menu
  ldy Most,x
  lda bag,x
  tax
  lda tmp
  and #$88              ; right goes on, left goes back
  jsr Turn
  txa
  ldx menu
  sta bag,x
  jmp .show
.updown
  lda anyin
  beq .menu
  lda len
  bne .open
  jmp .words
.open
  lda stick
  beq .two
  jmp .one
.two
  ldx #1                ; once you are in, up is a friend on the same stick, and down is without
.fr
  lda joined,x
  beq .nf
  lda tmp
  and UpBit,x
  beq .down
  lda joined+2,x
  bne .nf
  lda Nib,x
  eor #$FF
  and ownm
  sta ownm-WR
  inx
  inx
  jsr Join
  dex
  dex
  bpl .nf
.down
  lda tmp
  and DownBit,x
  beq .nf
  lda ownm              ; not somebody with a stick of their own
  and Nib,x
  bne .nf
  sta joined+2-WR,x
.nf
  dex
  bpl .fr
  bmi .words
.one                    ; one joystick: up is another friend, down is one fewer
  ldx #1
  lda tmp
  and #$10
  beq .fewer
.free
  lda joined,x
  beq .seat
  inx
  cpx #4
  bne .free
  beq .words
.seat
  jsr Join
  jmp .words
.fewer
  lda tmp
  and #$20
  beq .words
  ldx #3
.last
  lda joined,x
  bne .out
  dex
  bne .last
  beq .words
.out
  lda #0
  sta joined-WR,x
  beq .words
.menu
  ldy #5
  ldx menu
  lda tmp
  and #$22              ; down is the next setting, up the one before
  jsr Turn
  stx menu
.show
  lda #128              ; show it for two seconds
  sta clock
  ldy #T_BLIP-2
  jsr YSay
.words                  ; the first line is PRESS FIRE or the bag, the second how many or the level
  inc clock
  bmi .fresh
  lda clock
  and #64
  beq .press
.bag
  ldy bag
  ldx BagMsg,y
  bne .first
.fresh                  ; somebody is choosing: show what they are changing
  lda menu
  beq .bag
.press
  ldx #M_Press
  lda anyin
  beq .first
  lda joined+2
  and joined+3
  bne .first
  lda pads              ; nobody shares a paddle
  bmi .first
  ldx #M_Share
.first
  stx msg1
  lda clock
  bpl .turns
  ldx menu
  dex
  bpl .second
.turns
  asl
  asl
  rol
  and #1                ; they take turns
  tax
.second                 ; X = 0 how many, 1 the level
  txa
  beq .many
  cpx #2
  bcc .level
  bne .mode
  ldy stick
  ldx StickMsg,y
  bne .set
.mode
  ldy mode
  ldx ModeMsg,y
  bne .set
.level
  ldy level
  ldx LevelMsg,y
  bne .set
.many
  ldy many
  lda HowMany,y
  ldx mode
  beq .party
  lda TurnsOf,y
  inx                   ; M_Turns is the one after M_Games
.party
  sta target
  txa
  clc
  adc #M_Games
  tax
  cpx #M_Games
  beq .set
  dex
.set
  stx msg2
  rts
Most
  .byte BAGS+GAMES,4,3,2,2
ModeMsg
  .byte M_Party,M_Board
HowMany
  .byte 3,5,10,15
TurnsOf
  .byte 3,4,6,8
StickMsg
  .byte M_OwnJoy,M_OneJoy
; ------------------------------------------------------------ filling YOUR MIX
GoMix SUBROUTINE
  lda #0
  sta y
  sta ty
  sta t
  lda #200              ; the toffee is not in this picture
  sta y+1
  sta ty+1
  ldx #GAMES            ; start at DONE when there is something in it from before
  lda mix
  ora mix+1
  bne .cur
  tax
.cur
  stx cur
  lda #$FF
  sta lastk
  lda #S_MIX
  sta state
  jsr MixWords
  jmp YBack

PMix SUBROUTINE
  jsr Pushed
  and #$CC
  beq .fire
  ldy #GAMES+1
  ldx cur
  and #$88
  jsr Turn
  stx cur
  ldy #T_BLIP-2
  jsr YSay
.fire
  lda y
  cmp #4
  bne .stay
  lda #0
  sta ty
.stay
  ldx #3
.who
  lda hit,x
  bne .pressed
  dex
  bpl .who
  bmi .words
.pressed
  ldy cur
  cpy #GAMES
  beq .done
  lda #4                ; hop
  sta ty
  ldx #0
  cpy #8
  bcc .low
  inx
.low
  lda mix,x             ; in or out
  eor YBit,y
  sta mix,x
  and YBit,y
  ldy #T_HIT-2
  cmp #1
  bcs .play
  ldy #T_THROW-2
.play
  jsr YSay
.words
  jsr MixWords
  jsr YPad
  jmp YBack
.done
  lda inbag
  bne .go
  sta cur               ; nothing in it: back to the first game
  ldy #T_CLUNK-2
  jsr YSay
  jmp .words
.go
  txa                   ; whoever said DONE has joined in
  pha
  jsr GoTitleY
  pla
  tax
  cpx #2
  bcc .main
  lda ownm
  ora Nib-2,x
  sta ownm-WR
.main
  jsr Join
  jsr Choose
  jmp YBack
MixWords SUBROUTINE
  lda #M_Fill
  sta msg1
  lda #0
  sta inbag
  ldx #1
.byte
  lda mix,x
.bit
  lsr
  bcc .zero
  inc inbag
.zero
  bne .bit
  dex
  bpl .byte
  ldx cur
  lda BagMsg+BAGS,x
  sta msg2
  lda YBit,x
  cpx #GAMES
  bcc .game
  lda inbag             ; DONE is lit when there is something in the bag
  bcs .lit
.game
  cpx #8
  bcs .high
  and mix
  bcc .lit
.high
  and mix+1
.lit
  sta ticked
  rts

Turn SUBROUTINE                    ; X = one of Y choices, round and round: on when A is not zero, back when it is
  sty tmp2
  cmp #0
  bne .on
  dex
  bpl .ok
  ldx tmp2
  dex
  rts
.on
  inx
  cpx tmp2
  bcc .ok
  ldx #0
.ok
  rts
LevelMsg
  .byte M_Easy,M_Normal,M_Hard
BagMsg
  .byte M_All,M_OneB,M_Heads,M_Hands,M_Mix,M_HoldIt,M_HowQ,M_Hot,M_Shoot,M_Duck,M_Sack,M_Catch,M_Stack,M_Copy,M_Doors,M_Jars,M_Outbid,M_Done
YBit
  .byte 1,2,4,8,16,32,64,128,1,2,4,8

; ------------------------------------------------------------ who won: the smaller err is better
PPlaces SUBROUTINE                 ; ends with A = 0. With four playing the first pair's results wait for the second's
  ldy #0
  ldx pa
.s
  cpx #4                ; nobody
  bcs .in
  lda err,y
  sta errl-WR,x
  lda err+2,y
  sta errh-WR,x
  lda kind
  cmp #K_OVER
  bne .in
  lda over,y            ; going over is out
  beq .in
  lda #$FF
  sta errh-WR,x
.in
  ldx pb
  iny
  cpy #2
  bne .s
  lda four
  bne .back             ; there is no time left for four in this frame: the podium does it
  jsr Rank
  jsr Award
  lda rank
  sta place
  lda rank+1
  sta place+1
.back
  lda #0
  jmp YBack
Award SUBROUTINE                   ; medals and points for the cnt who play
  ldx cnt
  dex
.award
  ldy rank,x
  lda cnt
  cmp #2
  bne .all
  cpy #2                ; of two, one who is out has nothing
  bne .all
  iny
.all
  cpy #3
  beq .none
  lda points,x
  clc
  adc Worth,y
  sta points-WR,x
  stx tmp
  tya
  asl
  asl
  adc tmp
  tay
  lda golds,y           ; gold, silver and bronze, four of each
  adc #1
  sta golds-WR,y
.none
  dex
  bpl .award
  rts
Worth
  .byte 3,2,1

Rank SUBROUTINE                    ; rank[] = how many did better; $FF is out. cnt = how many play
  ldx #2
  lda four
  beq .two
  ldx #4
.two
  stx cnt
  dex
.i
  lda #0
  sta tmp2
  ldy cnt
  dey
.j
  lda errl,y
  cmp errl,x
  lda errh,y
  sbc errh,x
  bcs .no
  inc tmp2
.no
  dey
  bpl .j
  lda errh,x
  cmp #$FF
  bne .ok
  lda cnt
  lsr
  adc #1                ; the last place: 2 of two, 3 of four
  sta tmp2
.ok
  lda tmp2
  sta rank-WR,x
  dex
  bpl .i
  rts

; ------------------------------------------------------------ four players: after a game, the other pair's go, or the podium
PPodium SUBROUTINE
  lda sq                ; the board: a game for one or two
  beq .every
  FARJ BDone,9,Y
.every
  lda heat
  cmp #15               ; everybody has been
  beq Medalled
  FARJ Heats,8,Y
Medalled SUBROUTINE
  lda #S_PODIUM
  sta state
  lda #0
  sta t
  ldx #3
.f
  sta feet,x
  dex
  bpl .f
  lda #M_Blank
  sta msg1
  sta msg2
  jmp YBack
ToPodium SUBROUTINE                ; A = the state. rank[] says who stands where
  sta state
  lda #0
  sta t
  ldx #3
  ldy #M_Nobody
.f
  sta feet,x
  lda rank,x
  bne .n
  cpy #M_Nobody
  beq .first
  ldy #M_Tie
  bne .n
.first
  ldy WinMsg,x
.n
  lda #0
  dex
  bpl .f
  sty msg1
  lda #M_Blank
  sta msg2
  rts
WinMsg
  .byte M_LWins,M_TWins,M_JWins,M_AWins

PNext SUBROUTINE                   ; the next pair press when they are ready
  lda t
  cmp #1
  bne .on
  jsr LoadPair
  ldx #1
.c
  lda cpu,x             ; 1 to wait for them, 0 for the computer or nobody
  cmp #1
  lda #0
  rol
  eor #1
  sta down,x
  dex
  bpl .c
  jmp YBack
.on
  ldx #1
.p
  lda y,x
  cmp #4
  bne .stay
  lda #0
  sta ty,x
.stay
  lda down,x
  beq .n
  lda t                 ; not the last press of the game before
  cmp #20
  bcc .n
  lda hit,x
  beq .n
  lda #0
  sta down,x
  lda #4
  sta ty,x
  ldy #T_JOIN-2
  jsr YSay
.n
  dex
  bpl .p
  lda down
  ora down+1
  bne .wait
  inc wait              ; both are ready
  lda wait
  cmp #45
  bcc .rts
  FARJ StartGame,3,Y
.wait
  lda #0
  sta wait
.rts
  jmp YBack

PRise SUBROUTINE                   ; the four steps rise
  lda state
  cmp #S_PODIUM
  bne .up
  lda t                 ; but first, who did best?
  cmp #2
  beq .medals
  bcs .up
  jsr Rank
  jmp YBack
.medals
  lda #4
  sta cnt
  jsr Award
  lda #S_PODIUM
  ldy t
  sty tmp2
  jsr ToPodium
  lda tmp2
  sta t
  jmp YBack
.up
  ldx #3
.p
  ldy rank,x
  lda feet,x
  cmp Rise,y
  bcs .top
  inc feet,x
.top
  dex
  bpl .p
  lda t
  cmp #56
  bne .notyet
  ldy #T_SAD-2
  ldx #3
.w
  lda rank,x
  bne .nw
  ldy #T_WIN-2
.nw
  dex
  bpl .w
  jsr YSay
.notyet
  jmp YBack
Rise
  .byte 44,29,14,0

PTable SUBROUTINE                  ; after the medals: another game, or the champion
  ldx many
  lda mode
  beq .party
  lda bround
  cmp TurnsOf,x
  bcs Champ
  FARJ BNext,9,Y
.party
  lda round
  cmp Rounds,x
  bcs Champ
  jmp More6
Champ SUBROUTINE
  ldx #3                ; who is ahead: points, then golds
.e
  lda #99
  sec
  sbc points,x
  sta errh-WR,x
  lda #99
  sec
  sbc golds,x
  sta errl-WR,x
  dex
  bpl .e
  jsr Rank
  ldx cnt
  dex
  ldy #0
.c
  lda rank,x
  bne .n
  iny
.n
  dex
  bpl .c
  dey
  bne More6             ; level: play another
  lda four
  bne .four
  lda rank
  sta place
  lda rank+1
  sta place+1
  FARJ PodFinal,3,Y
.four
  lda #S_FINAL
  jsr ToPodium
  jmp YBack
More6
  lda mode
  beq .go
  lda #S_FOUR           ; on the board it is one for everybody
  sta state
  lda #$18
  sta look-WR
  lda #B_ALL
  sta part4
  jmp YBack
.go
  FARJ NewRound,3,Y
Rounds
  .byte 3,5,10,15


; ------------------------------------------------------------ what Outbid needs from the other games
YRnd SUBROUTINE
  lda rnd
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  rts
YNods SUBROUTINE
  ldx #1
.n
  lda nod,x
  beq .nn
  dec nod,x
.nn
  dex
  bpl .n
  rts
YBarStep SUBROUTINE                ; A = frames to each step of the bar. Carry set when time is up
  dec usub
  bne .no
  sta usub
  dec units
  bne .no
  sec
  rts
.no
  clc
  rts
YClean SUBROUTINE                  ; the first frame
  lda #0
  sta hits
  sta hits+1
  sta tnum
  sta nod
  sta nod+1
  rts
YTick SUBROUTINE
  lda #2
  sta beatt
  lda #4
  sta AUDC1
  lda #6
  sta AUDF1
  rts
YHome
  .byte 10,134

; ---- Outbid. A jar is shown; each guesses in turn, and can see the guess before. Closest without going over. Two jars.
Outbid SUBROUTINE
  lda t
  bne .on
  jsr YClean
  sta lots
  sta lots+1
  sta miss
  sta miss+1
  jsr NewLot
.on
  jsr YNods
  lda part
  cmp #P_ASK
  beq .ask
  cmp #P_TELL
  beq .tell
  dec ptime
  bne .rts
  lda #0
  sta jshown
  sta second
  lda #P_ASK
  sta part
  jsr Turns
.rts
  clc
  jmp ToYBack
.tell
  lda jshown            ; the recount, a row at a time
  cmp jrows
  beq .counted
  dec ptime
  bne .rts
  clc
  adc jseed
  tax
  lda seen
  clc
  adc Pops,x
  adc Pops+32,x
  sta seen
  inc jshown
  jsr YTick
  lda #10
  sta ptime
  lda jshown
  cmp jrows
  bne .rts
  jsr Closest
  jmp .rts
.counted
  dec ptime
  bne .rts
  inc tnum
  lda tnum
  cmp #2
  beq .end
  jsr NewLot
  jmp .rts
.end                    ; most jars; if level, the least far out
  ldx #1
.e
  lda miss,x
  sta err,x
  lda #99
  sec
  sbc lots,x
  sta err+2,x
  dex
  bpl .e
  sec
  jmp ToYBack
.ask
  ldy level
  lda GuessT,y
  jsr YBarStep
  bcs .fix
  ldx who
  lda cpu,x
  beq .human
  lda usub              ; the computer turns it to its number
  and #3
  bne .rts
  lda hits,x
  cmp plan
  beq .fix
  lda #1
  bcc .step
  lda #$FF
.step
  jsr Count
  jmp .rts
.human
  lda hit,x
  bne .fix
  ldy hits,x
  jsr YPad              ; a knob says where to go
  ldx who
  tay
  beq .rts2
  cmp #$80
  bne .step
  lda sticks
  eor #$FF
  cpx #0
  bne .r
  lsr
  lsr
  lsr
  lsr
.r
  and #3
  cmp lastp             ; held: a pause, then quicker
  beq .same
  sta lastp
  ldy #20
  bne .go
.same
  dec rep
  bne .rts2
  ldy #4
.go
  sty rep
  tay
  lda UpDown,y
  bne .step
.rts2
  jmp .rts
.fix
  ldx who
  lda #12
  sta nod,x
  stx tmp
  ldy #T_BLIP-2
  jsr YSay
  lda second
  bne .both
  inc second
  lda who
  eor #1
  sta who
  jsr Turns
  jmp .rts
.both
  lda #P_TELL
  sta part
  lda #0
  sta seen
  sta jshown
  lda #40
  sta ptime
  jmp .rts

NewLot SUBROUTINE
  lda #P_PLAY
  sta part
  sta hits
  sta hits+1
  lda tnum              ; the other one goes first
  and #1
  sta who
  jsr YRnd
  and #31
  sta jseed
  jsr YRnd
  jsr YRnd
  jsr YRnd
  ldy level
  and Rows3,y
  clc
  adc Rows1,y
  sta jrows
  sta jshown
  clc
  adc jseed
  tax
  lda #0
.sum
  dex
  clc
  adc Pops,x
  adc Pops+32,x
  cpx jseed
  bne .sum
  sta jcount
  lda Look,y
  sta ptime
  ldx #1
.p
  lda Own,x
  sta pcol,x
  lda YHome,x
  sta ppx,x
  dex
  bpl .p
  rts

Turns SUBROUTINE                   ; the next one to guess
  lda #20
  sta units
  sta usub
  sta rep
  lda #$FF
  sta lastp
  ldx who
  lda Own,x
  sta pcol,x
  txa
  eor #1
  tay
  lda #GREY
  sta pcol,y
  lda second
  beq .first
  lda hits,y            ; start one above the other
  cmp #99
  bcc .above
  lda #97
.above
  adc #1
  bne .set
.first
  lda #20
.set
  sta hits,x
  sty tmp2              ; what the computer thinks: a little under, more or less
  jsr YRnd
  ldy level
  and Vague,y
  clc
  adc jcount
  sec
  sbc Under,y
  bcc .one
  bne .some
.one
  lda #1
.some
  ldy second
  beq .plan
  ldy tmp2
  cmp hits,y
  beq .less
  bcc .plan
  lda hits,y            ; more than the other guess: go one above it
  adc #0                ; carry is set
  bne .plan
.less
  sec
  sbc #1
  bne .plan
  lda #2
.plan
  sta plan
  rts

Count SUBROUTINE                   ; move player X's guess by A, 1 to 99, and never the same as the other's
  sta tmp
  jsr .one
  lda second
  beq .ok
  txa
  eor #1
  tay
  lda hits,x
  cmp hits,y
  bne .ok
  jsr .one
  lda hits,x
  cmp hits,y
  bne .ok
  lda tmp               ; at the end: back again
  eor #$FF
  clc
  adc #1
  sta tmp
  jsr .one
.ok
  jmp YTick
.one
  lda hits,x
  clc
  adc tmp
  beq .stop
  cmp #100
  bcs .stop
  sta hits,x
.stop
  rts

Closest SUBROUTINE
  ldx #1
.d
  lda jcount
  sec
  sbc hits,x
  bcs .under
  lda miss,x            ; over
  adc #40
  sta miss,x
  lda #$FF
  bne .far
.under
  pha
  clc
  adc miss,x
  sta miss,x
  pla
.far
  sta cwait,x
  lda #GREY
  sta pcol,x
  dex
  bpl .d
  lda #160
  sta ptime
  ldx #0
  lda cwait
  cmp cwait+1
  bcc .won
  inx
  lda cwait+1
  cmp #$FF
  beq .nobody
.won
  inc lots,x
  lda Own,x
  sta pcol,x
  lda #90
  sta nod,x
  lda jcount            ; cwait and seen share a byte
  sta seen
  ldy #T_HIT-2
  jmp YSay
.nobody
  lda jcount
  sta seen
  ldy #T_CLUNK-2
  jmp YSay
UpDown
  .byte 0,1,$FF,0
GuessT                  ; frames to each step of the bar
  .byte 20,15,10
Look                    ; how long the jar shows
  .byte 200,160,120
Rows1                   ; how many rows of sweets: at least, and a random part
  .byte 3,5,7
Rows3
  .byte 3,3,7
Vague                   ; how far out the computer is
  .byte 31,15,7
Under
  .byte 17,10,5
; ============================================================ Secret doors and Outbid for all four at once. Their pictures are in the next bank
YPhase SUBROUTINE                  ; A = what happens next
  sta part4
  lda #0
  sta t
  rts
Six4 SUBROUTINE
  lda part4
  cmp #L_READY
  bcs .lots
  cmp #D_ASK
  bcc .shut
  beq .ask
  jmp DTell
.ask
  jmp DAsk
.shut
  ldx t                 ; 1 the first time
  dex
  cpx #4
  bcs .planned
  jsr Plan4
.planned
  lda dgo               ; the doors are shut: the first time there is something to read
  ldy #30
  cmp #0
  bne .short
  ldy #110
.short
  cpy t
  bcs .rts
  lda #D_ASK
  jsr YPhase
.rts
  jmp YBack
.lots
  jmp Lots4

DGo SUBROUTINE
  lda #$90
  sta look-WR
  lda #M_Doors
  sta msg1
  lda #0
  sta dgo
Shut4
  lda #20
  sta barl
  lda #1
  sta beat
  lda #M_Pick
  sta msg2
  ldx #4
  lda #DOOR
.d
  sta doorc,x
  dex
  bpl .d
  ldx #3
.p
  lda #0
  sta flag,x
  sta aim,x
  lda #1
  sta dim-WR,x
  dex
  bpl .p
  lda #D_SHUT
  jsr YPhase
  jmp YBack
Plan4 SUBROUTINE                   ; one computer a frame, while the doors are shut: all four at once is too long for one
  jsr YRnd              ; the computer makes up its mind
  and #63
  adc #5
  sta planl-WR,x
  jsr YRnd
  jsr YRnd
  jsr YRnd
  sta tmp
  lda level
  asl
  asl
  tay
  lda #1
  sta tmp2
.w
  lda tmp
  cmp Upto,y
  bcc .got
  iny
  inc tmp2
  lda tmp2
  cmp #5
  bne .w
.got
  lda tmp2
  sta planh-WR,x
  rts
Upto                    ; how often it picks up to door 1, 2, 3 and 4, out of 256, at each level
  .byte 51,102,154,205
  .byte 25,66,121,185
  .byte 0,30,89,166

DTell SUBROUTINE
  lda t
  cmp #110
  bcc .rts
  lda pass
  beq .own
  FARJ DoorsDone,8,Y
.own
  inc dgo
  lda dgo
  cmp #5
  bcs .most
  jmp Shut4
.most
  jmp MostWins
.rts
  jmp YBack

DAsk SUBROUTINE
  dec beat
  bne .time
  ldy level
  lda DoorT4,y
  sta beat
  dec barl
  beq .open
.time
  ldx #3
.p
  lda cpus,x
  beq .human
  lda t
  cmp planl,x
  bne .np
  lda planh,x
  bne .set
.human
  lda hit,x
  beq .np
  ldy flag,x
  iny
  cpy #6
  bcc .ok
  ldy #1
.ok
  tya
.set
  sta flag,x
  lda #0                ; in colour, and a step up: this one has begun
  sta dim-WR,x
  lda #4
  sta aim,x
.np
  dex
  bpl .p
  jmp YBack
.open
  ldx #4
  lda #0                ; dark inside
.d
  sta doorc,x
  dex
  bpl .d
  lda #T_CLUNK-2
  sta tmp
  ldx #3
.o
  lda #0
  sta aim,x
  lda flag,x
  beq .out
  ldy #3
.same
  sty tmp2
  cpx tmp2
  beq .self
  cmp flag,y
  beq .clash
.self
  dey
  bpl .same
  tay                   ; alone: the door in their colour, and what it is worth
  clc
  adc num,x
  sta num,x
  lda YColour,x
  sta doorc-1,y
  lda #10
  sta aim,x
  lda #T_HIT-2
  sta tmp
  bne .next
.clash
  tay
  lda #GREY
  sta doorc-1,y
.out
  lda #1
  sta dim-WR,x
.next
  dex
  bpl .o
  lda #M_Draw4
  sta msg2
  ldy tmp
  jsr YSay
  lda #D_TELL
  jsr YPhase
  jmp YBack
DoorT4
  .byte 11,8,5
YColour
  .byte RED,BLUE,GREEN,YELLOW

MostWins SUBROUTINE                ; the biggest number is the best
  ldx #3
.e
  lda #99
  sec
  sbc num,x
  sta errl-WR,x
  lda #0
  sta errh-WR,x
  dex
  bpl .e
EndFour
  lda #15               ; there is no second pair to wait for
  sta heat-WR
  jmp PPodium

; ---- All together: a new game and a new jar. The rest is in the next bank
JGo SUBROUTINE
  lda #$90
  sta look-WR
  lda #0
  sta jgo
  lda #M_Jars
  sta msg1
NewJar4
  ldx #[bx4-goal]
  lda #0
.z
  sta goal,x
  dex
  bpl .z
  sta jt4
  lda #64
  sta jarx4
  lda #M_Pour
  sta msg2
  jsr YRnd
  eor jgo
  and #63
  ldy level
  clc
  adc Steady4,y
  sta jlimit
  ldx #3
.p
  lda #0
  sta got,x
  sta flag,x
  sta aim,x
  sta dim-WR,x
  jsr YRnd
  jsr YRnd
  jsr YRnd
  pha
  and #31
  adc #5
  sta planh-WR,x
  pla
  and Brave4,y
  clc
  adc Steady4,y
  sta planl-WR,x
  dex
  bpl .p
  lda #J_FULL
  jsr YPhase
  jmp YBack
Steady4                 ; no jar tips before this much tilt
  .byte 70,50,35
Brave4                  ; how far past that the computer dares to go
  .byte 63,31,15

; ---- Outbid: each guesses in turn. Two jars, and the order is turned round for the second
LGo SUBROUTINE
  lda #$90
  sta look-WR
  jsr YRnd
  and #3
  sta lstart
  lda #0
  sta lturn
  sta lshown
  ldx #3
.z
  sta miss4,x
  dex
  bpl .z
  jsr Blank4
  lda #M_Outbid
  sta msg1
  lda #M_Over
  sta msg2
  lda #L_READY
  jsr YPhase
  jmp YBack
Blank4                             ; nobody has guessed
  ldx #3
.b
  lda #100
  sta num,x
  lda #0
  sta aim,x
  sta dim-WR,x
  dex
  bpl .b
  rts

Lots4 SUBROUTINE
  beq .ready
  cmp #L_TURN
  beq LTurn
  bcs .count
  ldy level             ; looking
  lda t
  cmp Look,y
  bcc .rts
  lda #0
  sta lshown
  jmp NextTurn
.ready
  lda t
  cmp #90
  bcc .rts
  jmp NewLot4
.rts
  jmp YBack
.count
  jmp LCount

LTurn SUBROUTINE
  lda pass              ; one stick: the time starts when it is touched
  beq .run
  ldx lwho
  lda cpus,x
  bne .run
  lda llast
  bpl .run
  lda sticks
  and #$F0
  eor #$F0
  ora hit
  beq .rts
  lda #0
  sta llast
  jmp YBack
.run
  dec beat
  bne .time
  ldy level
  lda GuessT4,y
  sta beat
  dec barl
  bne .time
  jmp .fix
.time
  ldx lwho
  lda cpus,x
  beq .human
  lda beat              ; the computer turns it to its number
  lsr
  bcs .rts
  lda num,x
  cmp lplan
  beq .fix
  lda #1
  bcc .step
  lda #$FF
.step
  jsr Step4
.rts
  jmp YBack
.rts3
  jmp YBack
.human                  ; a stick of their own, or the one they share
  txa
  and #1
  ldy pass
  beq .side
  lda #0
.side
  tay
  sty tmp
  cpx #2
  bcc .first
  lda ownm
  and Side4,y
  beq .first
  ldy lwho
  lda sticksb
  jmp .read
.first
  lda sticks
.read
  sta tmp2
  lda hit,y
  bne .fix
  ldy num,x
  jsr YPad
  ldx lwho
  tay
  beq .rts3
  cmp #$80
  bne .step
  lda tmp2
  eor #$FF
  ldy tmp
  bne .r
  lsr
  lsr
  lsr
  lsr
.r
  and #3
  cmp llast             ; held: a pause, then quicker
  beq .same
  sta llast
  ldy #20
  bne .go
.same
  dec lrep
  bne .rts
  ldy #3
.go
  sty lrep
  tay
  lda UpDown,y
  bne .step
  beq .rts
.fix
  ldy #T_BLIP-2
  jsr YSay
  inc lturn
  lda lturn
  and #3
  beq .count
  jmp NextTurn
.count
  ldx #3
  lda #0
.a
  sta aim,x
  dex
  bpl .a
  sta barl
  sta target
  sta lshown
  lda #M_Swt4
  sta msg1
  lda #M_Blank
  sta msg2
  lda #L_COUNT
  jsr YPhase
  lda #40
  sta lrep
  jmp YBack
Side4
  .byte $F0,$0F
GuessT4                 ; frames to each step of the bar
  .byte 15,13,12

Taken4 SUBROUTINE                  ; carry set when somebody else has X's number
  lda num,x
  ldy #3
.y
  sty tmp2
  cpx tmp2
  beq .me
  cmp num,y
  beq .yes
.me
  dey
  bpl .y
  clc
.yes
  rts

Step4 SUBROUTINE                   ; move X's guess by A, 1 to 99, past the ones that have gone
  sta tmp
.on
  lda num,x
  clc
  adc tmp
  beq .turn
  cmp #100
  bcs .turn
  sta num,x
  jsr Taken4
  bcs .on
  jmp YTick
.turn                   ; at the end: back to the last free one
  lda tmp
  eor #$FF
  clc
  adc #1
  sta tmp
  jsr Taken4
  bcs .on
  rts

NextTurn SUBROUTINE
  lda lturn
  cmp #4
  bcc .order
  eor #3                ; the second jar: the other way round
.order
  clc
  adc lstart
  and #3
  ldy lwho
  sta lwho
  tax
  lda lturn
  and #3
  beq .first
  lda num,y             ; start one above the guess before
  bne .from
.first
  lda #19
.from
  sta num,x
  lda #1
  jsr Step4
  lda lturn             ; what the computer thinks: a little under, more or less
  sta tmp2
  jsr YRnd
  ldy level
  and Vague,y
  clc
  adc lcount
  sec
  sbc Under,y
  bcc .one
  bne .some
.one
  lda #1
.some
  sta lplan
  lda lturn             ; the last to guess goes one above the best guess under its own
  and #3
  cmp #3
  bne .free
  ldy #3
  lda #0
  sta tmp
.best
  cpy lwho
  beq .no
  lda num,y
  cmp lplan
  bcs .no
  cmp tmp
  bcc .no
  sta tmp
.no
  dey
  bpl .best
  lda tmp
  beq .free
  sta lplan
  inc lplan
.free                   ; and nobody's number twice
  lda num,x
  pha
  lda lplan
  sta num,x
  jsr Taken4
  bcc .mine
  lda #$FF
  jsr Step4
.mine
  lda num,x
  sta lplan
  pla
  sta num,x
  ldx #3
.p
  lda #0
  sta aim,x
  lda num,x
  cmp #100
  lda #0                ; grey until they guess
  rol
  sta dim-WR,x
  dex
  bpl .p
  ldx lwho
  lda #5
  sta aim,x
  txa
  clc
  adc #M_GLolly
  sta msg2
  lda #20
  sta barl
  ldy level
  lda GuessT4,y
  sta beat
  sta lrep
  lda #$FF
  sta llast
  lda #L_TURN
  jsr YPhase
  jmp YBack

NewLot4 SUBROUTINE
  jsr Blank4
  lda #M_Outbid
  sta msg1
  lda #M_Over
  sta msg2
  jsr YRnd
  and #31
  sta lseed
  jsr YRnd
  jsr YRnd
  jsr YRnd
  ldy level
  and Rows3,y
  clc
  adc Rows1,y
  sta lrows
  sta lshown
  clc
  adc lseed
  tax
  lda #0
.sum
  dex
  clc
  adc Pops,x
  adc Pops+32,x
  cpx lseed
  bne .sum
  sta lcount
  lda #L_LOOK
  jsr YPhase
  jmp YBack

LCount SUBROUTINE
  cmp #L_TOLD
  beq .told
  dec lrep              ; the recount, a row at a time
  bne .rts
  lda lshown
  clc
  adc lseed
  tax
  lda target
  clc
  adc Pops,x
  adc Pops+32,x
  sta target
  inc lshown
  jsr YTick
  lda #9
  sta lrep
  lda lshown
  cmp lrows
  beq .closest
.rts
  jmp YBack
.told
  lda t
  cmp #140
  bcc .rts
  lda lturn
  cmp #8
  bcs .end
  jmp NewLot4
.end                    ; most jars; if level, the least far out
  ldx #3
.e
  lda miss4,x
  sta errl-WR,x
  lda #99
  sec
  sbc flag,x
  sta errh-WR,x
  dex
  bpl .e
  jmp EndFour
.closest
  lda #$FF
  sta tmp               ; how far out the best one is
  sta tmp2              ; and who
  ldx #3
.d
  lda #1
  sta dim-WR,x
  lda lcount
  sec
  sbc num,x
  bcc .over
  cmp tmp
  bcs .add
  sta tmp
  stx tmp2
.add
  clc
  adc miss4,x
  bcc .set
.over
  lda miss4,x           ; carry is clear
  adc #40
.set
  sta miss4,x
  dex
  bpl .d
  ldy #T_CLUNK-2
  ldx tmp2
  bmi .nobody
  inc flag,x
  lda #0
  sta dim-WR,x
  lda #10
  sta aim,x
  ldy #T_HIT-2
.nobody
  jsr YSay
  lda #L_TOLD
  jsr YPhase
  jmp YBack

  include "lots.inc"

  ECHO "Party rules: bytes free", [$3FA0 - .]d
  ORG $7FA0
  RORG $3FA0
  SWAPS Y
  ORG $7FFC
  RORG $3FFC
  .word YBoot
  .word YBoot

; ============================================================ the games all four play at once: Hold it, the answers of How many?, Hot potato and Shoot-out
  ORG $8000
  RORG $1000
  ds 256                ; the extra memory is here
  include "scene.inc"       ; two whole pages
; ============================================================ the games with something to look at over the four sweets: Secret doors, All together, Outbid
nb        = buf         ; twenty: the four numbers, five rows each
sp4       = buf+20      ; four pointers to the sweets
nrow      = chr
nat       = chr+1
q7        = chr+2       ; two pointers, for the jar
full      = chr+6       ; rows of the jar that are full
SceneLow SUBROUTINE                ; the numbers, the time left and the four sweets
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta PF0
  sta PF1
  sta PF2
  tax
  sta WSYNC
  lda #4
  sta NUSIZ0
  sta NUSIZ1
  lda #25
  jsr PlaceZ
  lda #58
  inx
  jsr PlaceZ
  sta WSYNC
  sta HMOVE
  ldx barl
  lda #WHITE
  sta COLUPF
  ldy #4
LowLoop
.n
  REPEAT 2
  sta WSYNC
  lda nb,y
  sta GRP0
  lda fc
  sta COLUP0
  lda nb+5,y
  sta GRP1
  lda fc+1
  sta COLUP1
  lda nb+10,y
  ldx fc+2
  sta GRP0
  stx COLUP0
  lda nb+15,y
  ldx fc+3
  sta GRP1
  stx COLUP1
  REPEND
  dey
  bpl .n
  sta WSYNC
  iny
  sty GRP0
  sty GRP1
  sta HMCLR
  ldx barl
  sta WSYNC
  sta WSYNC
  lda ZMid0,x
  sta PF0
  lda ZMid1,x
  sta PF1
  lda ZMid2,x
  sta PF2
  sta WSYNC
  sta WSYNC
  sta WSYNC
  sty PF0
  sty PF1
  sty PF2
  ldy #SWEETTALL
.s
  sta WSYNC
  LINE4 sp4
  dey
  bpl .s
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  sta GRP0
LowEnd
  jmp ToZGround
SCENE_T = 21
SKIP_DOORS4 = 3
DOORTALL = 22
SWEETTALL = 33

JarLook
  .byte <ZJarUp,<ZJarOver,<ZJarIn,<ZJarSpilt
PlaceZ SUBROUTINE                  ; the same as PlaceX, for this bank. Y stays
  sta WSYNC
  sec
.d
  sbc #15
  bcs .d
  eor #7
  asl
  asl
  asl
  asl
  sta HMP0,x
  sta RESP0,x
  sta WSYNC
  rts
SweetAt
  .byte <[ZSweets+12],<[ZSweets+62],<[ZSweets+112],<[ZSweets+162]
ZColour
  .byte RED,BLUE,GREEN,YELLOW
ZSize                   ; doors, jar, dots
  .byte 6,7,7
ZSize1
  .byte 2,7,7
ZCol0
  .byte WHITE,WHITE,RED+2
ZCol1
  .byte WHITE,GREEN,RED+2
ZX0
  .byte 9,0,44
ZX1
  .byte 105,0,76

SceneJar SUBROUTINE
  lda jtilt             ; what is left in it
  lsr
  lsr
  lsr
  lsr
  eor #$FF
  sec
  adc #10
  sta full
  lda #>ZJarUp
  sta q7+1
  sta q7+3
  ldx jtipped           ; the same time either way
  lda JarLook,x
  sta q7
  lda JarLook+2,x
  sta q7+2
  ldy #13
.row
  lda #0
  cpy full
  bcs .empty
  lda (q7+2),y
.empty
  tax
  lda (q7),y
  sta WSYNC
  sta GRP0
  stx GRP1
  sta WSYNC
  cpy #10               ; the lid is a little flatter
  bcs .two
  sta WSYNC
.two
  dey
  bpl .row
  jmp SceneLow

SceneDoors SUBROUTINE
  ldx #SKIP_DOORS4
.g
  sta WSYNC
  dex
  bne .g
  ldy #9
DoorLoop
.digit                  ; five numbers: three of one sprite, two of the other, changed as the beam goes by
  sta WSYNC
  lda DoorDig,y
  sta GRP0
  lda DoorDig+30,y
  sta GRP1
  ldx DoorDig+20,y
  lda DoorDig+10,y
  nop
  nop
  nop
  nop
  sta GRP0
  nop
  nop
  nop
  stx GRP0
  lda DoorDig+40,y
  nop
  nop
  nop
  nop
  nop
  nop
  sta GRP1
  dey
  bpl .digit
  sta WSYNC
  iny
  sty GRP0
  sty GRP1
  sta WSYNC
  lda #SKY
  sta COLUPF
  lda #$C0
  sta PF0
  lda #$C3
  sta PF1
  sta PF2
  lda #DOORTALL
  sta tmp
.door                   ; and the doors, a colour each
  sta WSYNC
  lda doorc
  sta COLUPF
  ldx doorc+1
  ldy doorc+2
  nop
  nop
  nop
  nop
  nop
  nop
  nop
  nop
  nop
  stx COLUPF
  nop
  nop
  nop
  nop
  sty COLUPF
  lda doorc+3
  nop
  nop
  sta COLUPF
  lda doorc+4
  nop
  nop
  sta COLUPF
  dec tmp
  bne .door
DoorEnd
  sta WSYNC
  lda #0
  sta PF0
  sta PF1
  sta PF2
  jmp SceneLow

  IF [>LowLoop] != [>LowEnd]
  ECHO "A timed loop crosses a page: SceneLow"
  ERR
  ENDIF
  IF [>DoorLoop] != [>DoorEnd]
  ECHO "A timed loop crosses a page: SceneDoors", DoorLoop
  ERR
  ENDIF
Scene SUBROUTINE
  lda #0
  sta VDELP0
  sta VDELP1
  sta VDELBL
  lda #1
  sta CTRLPF
  lda #SCENE_T
  sta TIM64T
  ldx #3
  ldy #6
.p
  lda SweetAt,x
  sec
  sbc feet,x
  sta sp4,y
  lda #>ZSweets
  sta sp4+1,y
  lda dim,x
  beq .lit
  lda #GREY
  bne .c
.lit
  lda ZColour,x
.c
  sta fc,x
  dey
  dey
  dex
  bpl .p
  tsx                   ; the numbers are put in place through the stack: nothing else is quick enough
  stx nat
  ldx #nb+19
  txs
  ldx #3
.num
  stx nrow
  lda num,x
  ldy #50
  ldx #50
  cmp #100
  bcs .rows
  ldy #0
  sec
.ten
  sbc #10
  bcc .tens
  iny
  bcs .ten
.tens
  adc #10
  sta tmp
  asl
  asl
  adc tmp
  pha                   ; five rows to each digit
  tya
  beq .rows1
  sta tmp
  asl
  asl
  adc tmp
  tax
.rows1
  pla
  tay
.rows
  lda ZDig+4,x
  and #$F0
  sta tmp
  lda ZDig+4,y
  and #$0F
  ora tmp
  pha
  lda ZDig+3,x
  and #$F0
  sta tmp
  lda ZDig+3,y
  and #$0F
  ora tmp
  pha
  lda ZDig+2,x
  and #$F0
  sta tmp
  lda ZDig+2,y
  and #$0F
  ora tmp
  pha
  lda ZDig+1,x
  and #$F0
  sta tmp
  lda ZDig+1,y
  and #$0F
  ora tmp
  pha
  lda ZDig+0,x
  and #$F0
  sta tmp
  lda ZDig+0,y
  and #$0F
  ora tmp
  pha
  cpx #50               ; one digit goes in the middle
  bne .placed
  tsx
  ldy #5
.mid
  asl 1,x
  asl 1,x
  inx
  dey
  bne .mid
.placed
  ldx nrow
  dex
  bmi .all
  jmp .num
.all
  ldx nat
  txs
.w
  lda INTIM
  bne .w
  ldy game
  lda ZSize-G_DOORS,y
  sta NUSIZ0
  lda ZSize1-G_DOORS,y
  sta NUSIZ1
  lda ZCol0-G_DOORS,y
  sta COLUP0
  lda ZCol1-G_DOORS,y
  sta COLUP1
  lda ZX0-G_DOORS,y
  bne .x0
  lda jarx4
.x0
  ldx #0
  jsr PlaceZ
  lda ZX1-G_DOORS,y
  bne .x1
  lda jarx4
.x1
  inx
  jsr PlaceZ
  sta WSYNC
  sta HMOVE
  lda #SKY
  ldx #10
.hm
  dex
  bne .hm
  sta HMCLR
  sta WSYNC
  sta COLUBK
  cpy #G_JARS
  beq .jar
  bcs .lot
  jmp SceneDoors
.jar
  jmp SceneJar
.lot                    ; ---- Outbid: its jar is drawn by the paddles' bank, which times a knob on the way down
  lda #WHITE            ; the sides of the jar
  sta COLUPF
  FARJ LotJar,10,Z

ZRnd SUBROUTINE
  lda rnd
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  rts
ZSay SUBROUTINE                    ; Y = tune - 2: it starts with the next frame. X stays
  sty tune
  lda #1
  sta tunet
  rts
ZTick SUBROUTINE
  lda #2
  sta beatt
  lda #8
  sta AUDC1
  lda #4
  sta AUDF1
  rts
ZBack SUBROUTINE
  ldx #3
  jmp ZFar
Finish4                            ; errl and errh are done: the podium
  lda #15               ; there is no second pair to wait for
  sta heat-WR
  FARJ PPodium,6,Z

Four SUBROUTINE
  ldx part4
  lda FourHi,x
  pha
  lda FourLo,x
  pha
  rts
FourLo
  .byte <[HReady-1],<[HHold-1],<[HShow-1],<[SReady-1],<[SWait-1],<[SBell-1],<[SShot-1],<[PReady-1],<[PPass-1],<[PBang-1],<[Asking-1]
  .byte <[Six-1],<[Six-1],<[Six-1],<[JFull-1],<[JPour-1],<[JTold-1],<[Six-1],<[Six-1],<[Six-1],<[Six-1],<[Six-1]
FourHi
  .byte >[HReady-1],>[HHold-1],>[HShow-1],>[SReady-1],>[SWait-1],>[SBell-1],>[SShot-1],>[PReady-1],>[PPass-1],>[PBang-1],>[Asking-1]
  .byte >[Six-1],>[Six-1],>[Six-1],>[JFull-1],>[JPour-1],>[JTold-1],>[Six-1],>[Six-1],>[Six-1],>[Six-1],>[Six-1]
H_READY = 0
H_HOLD = 1
H_SHOW = 2
F_READY = 3
F_WAIT = 4
F_BELL = 5
F_SHOT = 6
F_HOT = 7
F_PASS = 8
F_BANG = 9
F_ASK = 10
D_SHUT = 11             ; Secret doors
D_ASK = 12
D_TELL = 13
J_FULL = 14             ; All together
J_POUR = 15
J_TOLD = 16
L_READY = 17            ; Outbid
L_LOOK = 18
L_TURN = 19
L_COUNT = 20
L_TOLD = 21
HANG4 = 46
SUNK = <-12
ARRIVE = 26             ; the potato, on somebody's head

Phase SUBROUTINE                   ; A = what happens next
  sta part4
  lda #0
  sta t
  rts

Ease SUBROUTINE                    ; every sweet goes towards where it is going, two lines a frame
  ldx #3
.p
  lda aim,x
  sec
  sbc feet,x
  beq .n
  bmi .down
  inc feet,x
  lsr
  beq .n
  inc feet,x
  bne .n
.down
  dec feet,x
  cmp #$FF
  beq .n
  dec feet,x
.n
  dex
  bpl .p
  rts

Clear4 SUBROUTINE                  ; a clean screen for all four
  lda #0
  ldx #3
.c
  sta aim,x
  sta feet,x
  sta flag,x
  sta num,x
  sta dim-WR,x
  dex
  bpl .c
  sta barl
  sta t
  lda #SKY
  sta sky4-WR
  lda #100
  sta by4
  lda #80
  sta bx4
  lda #S_FOUR
  sta state
  rts

Go4 SUBROUTINE                     ; the game begins
  jsr Clear4
  ldx game
  beq .hold
  cpx #G_JARS
  bcc .doors
  bne .lots
  FARJ JGo,6,Z
.lots
  FARJ LGo,6,Z
.doors
  cpx #G_DOORS
  bne .plain
  FARJ DGo,6,Z
.plain
  lda #$80
  sta look-WR
  dex
  dex
  beq .hot
  lda #0
  sta draws4
  lda #M_Shoot
  sta msg1
  lda #M_Wait
  sta msg2
  lda #F_READY
  bne .set
.hold
  lda #20               ; the bar they hang from
  sta barl
  lda #0
  sta look-WR
  lda #H_READY
  beq .set
.hot
  jsr ZRnd
  and #3                ; anybody may start
  sta holder4
  lda #M_Hot
  sta msg1
  lda #M_Pass
  sta msg2
  lda #F_HOT
.set
  sta part4
  jmp ZBack

; ---- Hold it
HReady SUBROUTINE
  jsr Ease
  lda t                 ; HOLD FIRE takes turns with the name of the round
  and #32
  bne .name
  lda #M_Fire
  bne .set
.name
  ldx kind
  lda KindMsg4,x
.set
  sta msg2
  ldx #3
.p
  lda cpus,x
  beq .human
  lda t
  cmp #40
  lda #0
  rol                   ; the computer takes hold after a moment
  bpl .on
.human
  lda now,x
  beq .on
  lda flag,x            ; a button still down from before does not count
  ora hit,x
.on
  sta flag,x
  tay
  beq .floor
  ldy #HANG4
.floor
  sty aim,x
  dex
  bpl .p
  lda flag
  and flag+1
  and flag+2
  and flag+3
  bne .start
  lda t                 ; keep the words taking turns
  cmp #255
  bne .rts
  lda #64
  sta t
.rts
  jmp ZBack
.start                  ; everyone is holding: the clock starts
  lda #0
  sta clk
  sta clk+1
  sta goal
  sta goal+1
  ldx #3
.f
  sta flag,x
  dex
  bpl .f
  ldx target            ; the time in frames
.g
  lda goal
  clc
  adc #60
  sta goal
  bcc .h
  inc goal+1
.h
  dex
  bne .g
  ldx #3
.plan                   ; the computer aims at the time, give or take
  jsr ZRnd
  jsr ZRnd
  jsr ZRnd
  and #127
  sec
  sbc #64               ; about a second either way
  ldy kind
  cpy #K_OVER
  bne .any
  sbc #30               ; and careful when it must not go over
.any
  ldy #0
  cmp #0
  bpl .plus
  dey
.plus
  clc
  adc goal
  sta planl-WR,x
  tya
  adc goal+1
  sta planh-WR,x
  dex
  bpl .plan
  lda #M_Holding
  sta msg2
  lda #60
  sta beat
  ldy #T_GO-2
  jsr ZSay
  lda #H_HOLD
  jsr Phase
  jmp ZBack
KindMsg4
  .byte M_Fire,M_Hidden,M_Over

HHold SUBROUTINE
  jsr Ease
  inc clk
  bne .c
  inc clk+1
.c
  dec beat              ; a beat that is never quite a second
  bne .nobeat
  jsr ZRnd
  and #31
  clc
  adc #44
  sta beat
  jsr ZTick
.nobeat
  ldx #3
.p
  lda flag,x
  bne .next
  lda clk+1             ; nobody can hold for ever: 68 seconds
  cmp #16
  bcs .drop
  lda cpus,x
  beq .human
  lda clk
  cmp planl,x
  lda clk+1
  sbc planh,x
  bcc .next
  bcs .drop
.human
  lda now,x
  bne .next
.drop
  lda clk
  sta timel-WR,x
  lda clk+1
  sta timeh-WR,x
  inc flag,x
  lda kind
  cmp #K_HIDDEN
  beq .next             ; in a hidden round nothing shows and nothing sounds
  lda #0
  sta aim,x
  ldy #T_DROP-2
  jsr ZSay
.next
  dex
  bpl .p
  lda flag
  and flag+1
  and flag+2
  and flag+3
  bne .all
  sta t
.wait
  jmp ZBack
.all
  ldx #3
  lda #0
.down
  sta aim,x
  dex
  bpl .down
  lda t
  cmp #50
  bcc .wait
  ldx #3                ; how far off is each?
.j
  lda timel,x
  sec
  sbc goal
  sta errl-WR,x
  lda timeh,x
  sbc goal+1
  sta errh-WR,x
  bcs .over
  lda #0
  sec
  sbc errl,x
  sta errl-WR,x
  lda #0
  sbc errh,x
  sta errh-WR,x
  jmp .nj
.over
  ora errl,x
  beq .nj               ; exactly right
  lda kind
  cmp #K_OVER
  bne .nj
  lda #$FF              ; out
  sta errh-WR,x
.nj
  lda #0
  sta flag,x
  sta feet,x
  dex
  bpl .j
  lda #$40              ; columns, and a line at the true time
  sta look-WR
  lda #0
  sta barl
  lda #M_Blank
  sta msg2
  lda #2
  sta beat
  lda #H_SHOW
  jsr Phase
  jmp ZBack

HShow SUBROUTINE                   ; the columns climb, and each stops where that player let go. The line is 30 up
  lda t
  cmp #30
  bcc .rts
  dec beat
  bne .rts
  lda #3
  sta beat
  lda target            ; one line is 2 frames for each second asked for
  asl
  sta tmp
  ldy #0
  ldx #3
.p
  lda flag,x
  bne .n
  lda timel,x
  sec
  sbc tmp
  sta tmp2
  lda timeh,x
  sbc #0
  bcc .stop
  sta timeh-WR,x
  lda tmp2
  sta timel-WR,x
  iny
  lda feet,x
  cmp #45
  bcs .n
  inc feet,x
  bne .n
.stop
  inc flag,x
  lda errh,x            ; out: grey
  cmp #$FF
  bne .n
  lda #1
  sta dim-WR,x
.n
  dex
  bpl .p
  tya
  beq .stopped
  lda #40
  sta t
  lda tune
  bne .rts
  ldy #T_BLIP-2
  jsr ZSay
.rts
  jmp ZBack
.stopped
  lda t
  cmp #200
  bcs .go
  cmp #70
  bcc .rts
  lda hit
  ora hit+1
  ora hit+2
  ora hit+3
  beq .rts2
.go
  jmp Finish4
.rts2
  lda #1                ; look for a press every frame
  sta beat
  jmp ZBack

; ---- Shoot-out: three points for the first, two and one for the next
draws4    = bx4
bell4     = goal
half4     = goal+1
clunk4    = clk
SReady SUBROUTINE
  lda t
  cmp #120
  bcs NewDraw4
  jmp ZBack
NewDraw4 SUBROUTINE
  lda #0
  sta clunk4
  ldx #3
.c
  sta aim,x
  sta flag,x
  sta dim-WR,x
  dex
  bpl .c
  jsr ZRnd
  jsr ZRnd
  and #127              ; two to six seconds
  clc
  adc #60
  sta bell4
  lda #2
  sta half4
  jsr ZRnd
  ldx level
  cmp Odds4,x
  bcs .true
  jsr ZRnd              ; a false bell, a half to a second and a half before the real one
  and #31
  clc
  adc #15
  sta clunk4
.true
  ldx #3
.r
  jsr ZRnd              ; how soon the computer will press
  jsr ZRnd
  jsr ZRnd
  and #15
  clc
  ldy level
  adc React4,y
  sec
  sbc draws4            ; a little quicker each draw
  sbc draws4
  sta planl-WR,x
  dex
  bpl .r
  lda #M_Shoot
  sta msg1
  lda #M_Draw4
  sta msg2
  lda #F_WAIT
  jsr Phase
  jmp ZBack
Odds4                   ; how often there is a false bell, out of 256
  .byte 30,80,140
React4                  ; how fast the computer is, in sixtieths
  .byte 32,24,18

SWait SUBROUTINE
  jsr Ease
  lda t                 ; a finger still coming down from the last draw
  cmp #10
  bcc .count
  ldx #3
.p
  lda flag,x
  ora cpus,x
  bne .n
  lda hit,x
  beq .n
  lda #2                ; too early: down through the floor
  sta flag,x
  sta dim-WR,x
  lda #SUNK
  sta aim,x
  ldy #T_DROP-2
  jsr ZSay
.n
  dex
  bpl .p
  lda flag
  and flag+1
  and flag+2
  and flag+3
  beq .count
  lda #M_Early          ; all of them: nobody has it
  sta msg1
  jmp Shot4
.count
  dec half4
  bne .rts
  lda #2
  sta half4
  dec bell4
  beq .ring
  lda bell4
  cmp clunk4
  bne .rts
  ldy #T_CLUNK-2
  jsr ZSay
.rts
  jmp ZBack
.ring
  ldy #T_BELL-2
  jsr ZSay
  lda #M_Now
  sta msg1
  lda #WHITE            ; the bell is a flash too
  sta sky4-WR
  lda #F_BELL
  jsr Phase
  jmp ZBack

SBell SUBROUTINE
  jsr Ease
  lda t
  cmp #10
  bne .flash
  lda #SKY
  sta sky4-WR
.flash
  ldx #3
.p
  lda flag,x
  bne .n
  lda cpus,x
  beq .human
  lda planl,x
  cmp t
  beq .yes
  bne .n
.human
  lda hit,x
  beq .n
.yes
  lda t
  sta timel-WR,x
  lda #1
  sta flag,x
  lda #10               ; hooray
  sta aim,x
.n
  dex
  bpl .p
  lda flag
  beq .wait
  lda flag+1
  beq .wait
  lda flag+2
  beq .wait
  lda flag+3
  bne .over
.wait
  lda t
  cmp #90               ; long enough
  bcs .over
  jmp ZBack
.over
  lda #SKY
  sta sky4-WR
  lda #M_Nobody
  sta msg1
  ldx #3
.s
  lda flag,x
  cmp #2                ; the early ones stay down
  beq .ns
  lda #0
  sta aim,x
  lda flag,x
  beq .ns
  lda #3                ; less one for everybody who was quicker
  sta tmp
  ldy #3
.o
  lda flag,y
  cmp #1
  bne .no
  lda timel,y
  cmp timel,x
  bcs .no
  dec tmp
.no
  dey
  bpl .o
  lda num,x
  clc
  adc tmp
  sta num,x
  lda tmp
  cmp #3
  bne .ns
  lda #12               ; the first of them hops
  sta aim,x
  ldy #M_Tie
  lda msg1
  cmp #M_Nobody
  bne .msg
  ldy Win4,x
.msg
  sty msg1
.ns
  dex
  bpl .s
Shot4
  inc draws4
  lda #F_SHOT
  jsr Phase
  jmp ZBack
Win4
  .byte M_LWins,M_TWins,M_JWins,M_AWins

SShot SUBROUTINE
  jsr Ease
  lda t
  cmp #14
  bne .on
  ldx #3                ; down again, but not the ones who were early
.p
  lda aim,x
  bmi .n
  lda #0
  sta aim,x
.n
  dex
  bpl .p
.on
  lda t
  cmp #100
  bcs .go
  jmp ZBack
.go
  lda draws4
  cmp #DRAWS
  bcs .done
  jmp NewDraw4
.done                   ; most points wins
  ldx #3
.e
  lda #99
  sec
  sbc num,x
  sta errh-WR,x
  lda #0
  sta errl-WR,x
  dex
  bpl .e
  jmp Finish4

; ---- Hot potato
fuse4     = goal
fsub4     = goal+1
tick4     = clk
step4     = clk+1       ; dots a frame across, and which way
last4     = target      ; how the holder's lever was
PReady SUBROUTINE
  jsr OnHead
  lda t
  cmp #120
  bcs NewPot4
  jmp ZBack
NewPot4 SUBROUTINE
  jsr ZRnd
  jsr ZRnd
  and #63
  ldx level
  clc
  adc Fuse4,x
  sta fuse4
  lda #4
  sta fsub4
  lda #30
  sta tick4
  lda #0
  sta fly4
  ldx #3
.c
  sta aim,x
  sta dim-WR,x
  dex
  bpl .c
  jsr Caught
  ldy #T_GO-2
  jsr ZSay
  lda #M_Hot
  sta msg1
  lda #M_Bangs4
  sta msg2
  lda #F_PASS
  jsr Phase
  jmp ZBack
Caught SUBROUTINE                  ; the holder has it: a moment before it can go again
  ldx level
  lda Keep4,x
  sta wait4
  jsr ZRnd
  and Think4,x
  clc
  adc #3
  sta think4
  lda #$FF              ; a lever held from before does not count
  sta last4
OnHead SUBROUTINE
  ldx holder4
  lda feet,x
  clc
  adc #ARRIVE
  sta by4
  lda SeatX,x
  sta bx4
  rts
SeatX
  .byte 27,59,91,123
Fuse4                   ; the shortest fuse, 4, 3 and 2 seconds; up to 4 more
  .byte 60,45,30
Keep4                   ; how long before it can be passed on
  .byte 15,30,45
Uneven4                 ; how uneven the ticking is
  .byte 3,15,31
Think4                  ; how long the computer dithers
  .byte 63,31,15
Arc4
  .byte 3,8,12,15,18,20,22,23,23,22,20,18,15,12,8,3

PPass SUBROUTINE
  jsr Ease
  dec fsub4
  bne .burning
  lda #4
  sta fsub4
  dec fuse4
  bne .burning
  jmp Bang4
.burning
  dec tick4             ; faster and faster, but never evenly
  bne .notick
  lda fuse4
  lsr
  lsr
  adc #7
  sta tmp
  jsr ZRnd
  ldx level
  and Uneven4,x
  clc
  adc tmp
  sta tick4
  jsr ZTick
.notick
  ldx holder4
  ldy fly4
  beq .held
  lda bx4               ; in the air
  clc
  adc step4
  sta bx4
  lda Arc4-1,y
  adc #ARRIVE
  sta by4
  dec fly4
  bne .rts
  lda #4                ; caught: a little hop
  sta aim,x
  jsr Caught
  jmp ZBack
.held
  lda feet,x
  cmp #4
  bne .down
  lda #0
  sta aim,x
.down
  jsr OnHead
  jsr Want4
  lda wait4
  beq .can
  dec wait4
  jmp ZBack
.can
  lda cpus,x
  beq .human
  dec think4
  bne .rts
  jsr ZRnd              ; the computer picks anybody
  and #3
  cmp #3
  bcc .third
  lda #1
.third
  sec                   ; one, two or three along
  bcs .along
.human
  tya
  bmi .rts
  clc
.along
  stx tmp
  adc tmp
  and #3
  tay
  lda #0
  sta aim,x
  sty holder4
  tya                   ; 32 dots for each place, in 16 frames
  sec
  sbc tmp
  asl
  sta step4
  lda #16
  sta fly4
  ldy #T_THROW-2
  jsr ZSay
.rts
  jmp ZBack

Want4 SUBROUTINE                   ; Y = how many places along player X throws it, minus for not yet. X stays
  ldy #1                ; the button: the next one along
  lda hit,x
  bne .rts
  lda ownm              ; with a stick of your own, push: left, right, or up or down for the one opposite
  cpx #2
  bcs .far
  and Mine4,x
  bne .own              ; the friend has a stick
  lda joined+2,x
  bne .no               ; two to a stick
.own
  lda sticks
  jmp .lever
.far
  and Mine4,x
  beq .no
  lda sticksb
.lever
  eor #$FF
  cpx #1
  beq .low
  cpx #3
  beq .low
  lsr
  lsr
  lsr
  lsr
.low
  and #15
  pha
  eor last4
  sta tmp
  pla
  sta last4
  and tmp               ; newly pushed
  tay
  lda Places4,y
  tay
.rts
  rts
.no
  ldy #$FF
  rts
Mine4
  .byte $F0,$0F,$F0,$0F
Places4                 ; up and down are the one opposite, left the one before, right the next
  .byte $FF,2,2,2,3,3,3,3,1,1,1,1,1,1,1,1

Bang4 SUBROUTINE
  ldx holder4
  inc num,x
  lda #1                ; covered in soot
  sta dim-WR,x
  lda #GOLD             ; one flash
  sta sky4-WR
  lda #100
  sta by4
  lda #0
  sta tune
  sta AUDV0
  ldx #3
.a
  sta aim,x
  dex
  bpl .a
  ldx holder4
  lda #24               ; up in the air
  sta aim,x
  lda #8
  sta AUDC1
  lda #40
  sta beatt
  lda #M_Bang
  sta msg1
  lda #F_BANG
  jsr Phase
  jmp ZBack

PBang SUBROUTINE
  jsr Ease
  lda t                 ; the noise gets lower
  lsr
  adc #6
  cmp #32
  bcs .quiet
  sta AUDF1
.quiet
  lda t
  cmp #8
  bne .dark
  lda #SKY
  sta sky4-WR
.dark
  cmp #14
  bne .up
  ldx holder4
  lda #0
  sta aim,x
.up
  lda t
  cmp #100
  bcs .on
  jmp ZBack
.on
  lda num
  clc
  adc num+1
  adc num+2
  adc num+3
  cmp #BANGS
  bcs .done
  jmp NewPot4
.done                   ; fewest bangs wins
  ldx #3
.e
  lda num,x
  sta errl-WR,x
  lda #0
  sta errh-WR,x
  dex
  bpl .e
  jmp Finish4

; ---- How many?: the answers
Ask4 SUBROUTINE
  jsr Clear4
  lda #$20
  sta look-WR
  lda #20               ; time to answer: 20 steps of 24 frames
  sta barl
  lda #24
  sta beat
  ldx shape
  lda AskMsg4,x
  sta msg2
  lda #M_How
  sta msg1
  ldx #3
.p
  jsr ZRnd
  jsr ZRnd
  jsr ZRnd
  and #63
  ora #64
  sta planl-WR,x
  dex
  bpl .p
  ldy #T_JOIN-2
  jsr ZSay
  lda #F_ASK
  sta part4
  jmp ZBack
AskMsg4
  .byte 0,M_AskStar,M_AskBall,M_AskSquare

Asking SUBROUTINE
  jsr Ease
  ldx #3
.p
  lda cpus,x
  beq .human
  lda t
  cmp planl,x
  bne .next
  jsr ZRnd
  jsr ZRnd
  and #7
  tay
  lda CpuOff4,y
  clc
  adc answer
  bne .guess
.human
  lda hit,x
  beq .next
  lda flag,x
  cmp #99
  bcs .next
  adc #1
.guess
  sta flag,x
  lda #6                ; the one steady mark: a step up
  sta aim,x
.next
  dex
  bpl .p
  dec beat
  bne .rts
  lda #24
  sta beat
  dec barl
  beq .over
  ldy #M_How            ; HOW MANY and TAP FIRE take turns
  ldx barl
  dex
  txa
  and #4
  beq .set
  ldy #M_Tap
.set
  sty msg1
.rts
  jmp ZBack
.over
  ldx #3
.e
  lda flag,x
  sta num,x
  sec
  sbc answer
  bcs .plus
  eor #$FF
  adc #1
.plus
  sta errl-WR,x
  lda #0
  sta errh-WR,x
  sta feet,x
  dex
  bpl .e
  sta pos
  sta pos+1
  sta frac
  sta count
  sta t
  lda #15               ; there is no second pair to wait for
  sta heat-WR
  lda #$80
  sta look-WR
  lda #4
  sta speed
  ldx shape
  lda ShapeBit4,x
  sta shown
  lda #S_COUNT
  sta state
  jmp ZBack
CpuOff4
  .byte 0,1,-1,0,2,-2,1,-1
ShapeBit4
  .byte 1,2,4,8

; ---- All together, for four. Everyone who holds has a sweet every sixteen frames, and the jar tilts faster the more of them there are
Six                                ; the other two are in the bank before
  jsr Ease
  FARJ Six4,6,Z
JFull SUBROUTINE
  jsr Ease
  ldy #30
  lda jgo
  bne .short
  ldy #110              ; the first time there is something to read
.short
  cpy t
  bcs .rts
  lda #J_POUR
  jsr Phase
.rts
  jmp ZBack
JPour SUBROUTINE
  jsr Ease
  inc jt4
  lda #0
  sta cnt               ; how many hold
  sta tmp               ; how many are not done
  ldx #3
.p
  ldy cpus,x
  lda flag,x
  bne .begun
  inc tmp
  tya
  bne .cpu
  lda hit,x
  bne .take
  beq .next
.cpu
  lda t
  cmp planh,x
  bne .next
.take
  lda #1
  sta flag,x
  bne .holding
.begun
  cmp #1
  bne .next
  tya
  bne .plan
  lda now,x
  bne .holding
  beq .let
.plan
  lda jtilt
  cmp planl,x
  bcc .holding
.let
  lda #2
  sta flag,x
  lda #0
  sta aim,x
  beq .next
.holding
  inc cnt
  inc tmp
  lda jt4
  and #15
  bne .high
  lda num,x
  cmp #99
  bcs .high
  inc num,x
  inc got,x
.high
  lda got,x             ; up they go
  lsr
  clc
  adc #3
  cmp #10
  bcc .ok
  lda #10
.ok
  sta aim,x
.next
  dex
  bpl .p
  lda tmp
  beq .safe
  ldx cnt
  bne .tilts
  dec jidle             ; nobody holds: four seconds, no more
  bne .shake
.safe
  jmp Safe4
.tilts
  lda jfrac
  clc
  adc Rate4-1,x
  sta jfrac
  bcc .shake
  inc jtilt
  lda jtilt
  cmp jlimit
  bcc .shake
  jmp Tip4
.shake
  lda jlimit            ; it wobbles more, the closer it gets
  sec
  sbc jtilt
  ldy level
  ldx #0
.amp
  cmp Warn4,y
  bcs .got
  inx
  asl
  cpx #4
  bne .amp
.got
  stx tmp
  lda jt4
  and #7
  bne .quiet
  cpx #2
  bcc .quiet
  jsr ZTick
.quiet
  lda jt4
  and #4
  beq .left
  lda tmp
  clc
  adc #64
  bne .x
.left
  lda #64
  sec
  sbc tmp
.x
  sta jarx4
  jmp ZBack
Tip4 SUBROUTINE
  inc jtipped
  ldx #3
.t
  lda num,x
  sec
  sbc got,x
  sta num,x
  lda #1
  sta dim-WR,x
  lda #0
  sta aim,x
  dex
  bpl .t
  lda #M_Tip
  ldy #T_CLUNK-2
  bne Told4
Safe4 SUBROUTINE
  ldx #3
.s
  lda got,x
  beq .none
  lda #8
.none
  sta aim,x
  dex
  bpl .s
  lda #M_Sweets
  ldy #T_HIT-2
Told4
  sta msg2
  jsr ZSay
  lda #J_TOLD
  jsr Phase
  jmp ZBack
JTold SUBROUTINE
  jsr Ease
  lda t
  cmp #100
  bcc .rts
  lda pass
  bne .turns
  inc jgo
  lda jgo
  cmp #5
  bcs .end
  FARJ NewJar4,6,Z
.turns
  FARJ JarDone,8,Z
.rts
  jmp ZBack
.end
  FARJ MostWins,6,Z
Warn4
  .byte 48,36,22
Rate4                   ; for one, two, three and four
  .byte 64,88,108,128

  ECHO "Four at once: bytes free", [$1FA0 - .]d
  ORG $8FA0
  RORG $1FA0
  SWAPS Z
  ORG $8FFC
  RORG $1FFC
  .word ZBoot
  .word ZBoot

; ============================================================ part 9 of 16
  ORG $9000
  RORG $1000
  ds 256                ; the extra memory is here
  .byte "QUADTARI"      ; Stella looks for this, and plugs one in
  .byte $AD,$E0,$1F     ; and other emulators for this, the mark of a 64K cartridge of this type

; ============================================================ who plays next, and one joystick handed round
K_CALL = 22             ; whose turn it is: they press when they have the stick
K_HOLD = 23             ; Hold it
K_TAP = 24              ; How many?
K_WAIT = 25             ; Shoot-out: wait for the bell
K_BELL = 26
K_PICK = 27             ; Secret doors
K_REST = 28             ; a moment before the next one
K_LAST = 29             ; Shoot-out: everybody's time
kgo       = over+1      ; times round
kreal     = timeh         ; four: who is really the computer, while others are borrowed for All together
total     = timel       ; four: All together, the sweets from every jar
KBack SUBROUTINE
  ldx #3
  jmp KFar
KRnd SUBROUTINE
  lda rnd
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  rts
KSay SUBROUTINE                    ; Y = tune - 2
  sty tune
  lda #1
  sta tunet
  rts
KPhase SUBROUTINE
  sta part4
  lda #0
  sta t
  rts
KEase SUBROUTINE                   ; every sweet goes towards where it is going, two lines a frame
  ldx #3
.p
  lda aim,x
  sec
  sbc feet,x
  beq .n
  bmi .down
  inc feet,x
  lsr
  beq .n
  inc feet,x
  bne .n
.down
  dec feet,x
  cmp #$FF
  beq .n
  dec feet,x
.n
  dex
  bpl .p
  rts

; ---- the two who are playing: pa on the left, pb on the right, 4 for nobody
LoadK SUBROUTINE
  jsr LoadIt
  ldx #6
  jmp KFar
LoadL SUBROUTINE
  jsr LoadIt
  ldx #9
  jmp KFar
LoadIt SUBROUTINE
  lda pa
  jsr .from
  ldy #15
.a
  lda (tmp),y
  sta LollyG-WR,y
  dey
  bpl .a
  ldy #16
  lda (tmp),y
  sta Own-WR
  iny
  lda (tmp),y
  sta StripG-WR
  iny
  lda (tmp),y
  sta RedS-WR
  iny
  lda (tmp),y
  sta RedS+1-WR
  iny
  lda (tmp),y
  sta NameMsg-WR
  iny
  lda (tmp),y
  sta DimCol-WR
  iny
  lda (tmp),y
  sta LitCol-WR
  lda pb
  jsr .from
  ldy #15
.b
  lda (tmp),y
  sta ToffeeG-WR,y
  dey
  bpl .b
  ldy #16
  lda (tmp),y
  sta Own+1-WR
  iny
  lda (tmp),y
  sta StripG+1-WR
  iny
  lda (tmp),y
  sta BlueS-WR
  iny
  lda (tmp),y
  sta BlueS+1-WR
  iny
  lda (tmp),y
  sta NameMsg+1-WR
  iny
  lda (tmp),y
  sta DimCol+1-WR
  iny
  lda (tmp),y
  sta LitCol+1-WR
  ldx pa
  lda cpus,x
  sta cpu
  ldy #2                ; nobody there
  ldx pb
  cpx #4
  bcs .none
  ldy cpus,x
.none
  sty cpu+1
  lda pa                ; whose sticks: the second pair's, but not when one goes round
  lsr
  ldy pass
  beq .own
  lda #0
.own
  sta pairn-WR
  rts
.from
  tax
  lda PlayLo,x
  sta tmp
  lda PlayHi,x
  sta tmp2
  rts
PlayLo
  .byte <Play0,<Play1,<Play2,<Play3,<Play4
PlayHi
  .byte >Play0,>Play1,>Play2,>Play3,>Play4

; ---- games for two strips: after a go, the next two, or the podium
Heats SUBROUTINE
  ldx pa
  lda heat
  ora KBit,x
  ldx pb
  ora KBit,x
  sta heat-WR
  and #15
  cmp #15
  bne NextHeat
  FARJ Medalled,6,K
KBit
  .byte 1,2,4,8,0
FirstHeat                          ; one stick: the first go waits to be handed over as well
  lda #0
  sta heat-WR
NextHeat SUBROUTINE
  lda pass
  bne .pass
  lda pa                ; the other pair
  eor #2
  and #2
  sta pa-WR
  tax
  inx
  txa
  sta pb-WR
  lda cpus,x
  and cpus-1,x
  beq .wait
  jsr .guess            ; two computers: they do about as well as the one before them, and nobody has to watch
  dex
  jsr .guess
  FARJ Medalled,6,K
.guess
  jsr KRnd
  jsr KRnd
  jsr KRnd
  and #7
  clc
  adc errh+1
  sec
  sbc #3
  bcs .plus
  lda #0
.plus
  sta errh-WR,x
  lda errl+1
  sta errl-WR,x
  rts
.wait
  lda #M_Next
  bne .set
.pass
  ldy #4
  ldx #0                ; somebody who has not been
.h
  lda KBit,x
  and heat
  bne .nh
  lda cpus,x
  beq .human
.nh
  inx
  cpx #4
  bne .h
  ldx #0                ; there is always somebody: Heats has looked
.human
  txa
  sta pa-WR
  ldx #0
.second                 ; and a computer that has not, if there is one
  jsr .cpu
  txa
  sta pb-WR
  lda pa
  clc
  adc #M_GLolly
.set
  sta msg1
  lda #M_Press
  sta msg2
  lda #0
  sta t
  sta y
  sta y+1
  sta ty
  sta ty+1
  sta hl
  sta hr
  lda #80
  sta bx
  lda #1                ; grey until they have the stick
  sta down
  sta down+1
  lda #S_NEXT
  sta state
  jmp KBack
.cpu                    ; X = the next computer who has not been, from X, or 4
  cpx #4
  bcs .no
  lda KBit,x
  and heat
  bne .on
  lda cpus,x
  bne .got
.on
  inx
  bne .cpu
.no
  ldx #4
.got
  rts

; ============================================================ the games for four, with one stick
PassGo SUBROUTINE
  ldx game
  cpx #2                ; Hot potato and Outbid go round as they are
  beq .asis
  cpx #G_OUTBID
  bne .turns
.asis
  FARJ Go4,7,K
.turns
  lda #0
  ldx #3
.c
  sta aim,x
  sta feet,x
  sta flag,x
  sta num,x
  sta dim-WR,x
  sta total-WR,x
  sta errl-WR,x
  sta errh-WR,x
  dex
  bpl .c
  sta kgo
  sta barl
  lda #SKY
  sta sky4-WR
  lda #100
  sta by4
  lda #80
  sta bx4
  lda #S_FOUR
  sta state
  lda game
  cmp #3
  bne KRound
  ldx #3                ; Shoot-out: no times yet
  lda #100
.t
  sta num,x
  dex
  bpl .t
KRound                             ; once round everybody
  ldx game
  lda KLook,x
  sta look-WR
  lda #$FF
  sta turnp-WR
  cpx #G_JARS
  beq KStand
  cpx #G_DOORS
  bne .next
  ldx #4                ; shut the doors
  lda #DOOR
.d
  sta doorc,x
  dex
  bpl .d
  ldx #3
.f
  lda #0
  sta flag,x
  dex
  bpl .f
.next
  jmp KNext
KLook
  .byte $00,$20,$80,$80,0,0,0,0,0,$90,$90,$90
KStand                             ; the jar stands up again
  jsr Upright
  jmp KNext
Upright SUBROUTINE
  ldx #[bx4-goal]
  lda #0
.z
  sta goal,x
  dex
  bpl .z
  lda #64
  sta jarx4
  rts
PassAsk                            ; How many?: the shapes have fallen
  jmp PassGo

KNext SUBROUTINE                   ; whose turn is it now?
  lda game
  cmp #G_JARS
  bne .who
  jsr Upright
.who
  ldx turnp
.x
  inx
  cpx #4
  beq .all
  lda cpus,x
  bne .x
  txa
  sta turnp-WR
  ldy #3                ; the others are grey
.d
  lda #1
  cpy turnp
  bne .grey
  lda #0
.grey
  sta dim-WR,y
  lda #0
  sta aim,y
  dey
  bpl .d
  sta barl
  lda #K_CALL
  jsr KPhase
  jsr CallWords
  jmp KBack
.all
  jmp KAll

CallWords SUBROUTINE               ; the name, and what to do
  lda turnp
  clc
  adc #M_GLolly
  sta msg1
  ldy #M_Press
  lda game
  bne .set
  lda msg1              ; Hold it: the time stays, and the name takes turns with HOLD FIRE
  tay
  lda #M_Seconds
  sta msg1
  lda t
  and #64
  beq .set
  ldy #M_Fire
.set
  sty msg2
  rts

Pass4 SUBROUTINE                   ; one frame
  jsr KEase
  lda part4
  sec
  sbc #K_CALL
  tax
  lda KHi,x
  pha
  lda KLo,x
  pha
  rts
KLo
  .byte <[KCall-1],<[KHold-1],<[KTap-1],<[KWait-1],<[KBell-1],<[KPick-1],<[KRest-1],<[KLast-1]
KHi
  .byte >[KCall-1],>[KHold-1],>[KTap-1],>[KWait-1],>[KBell-1],>[KPick-1],>[KRest-1],>[KLast-1]

KRest SUBROUTINE
  lda t
  cmp #45
  bcs .go
  jmp KBack
.go
  jmp KNext

KDone SUBROUTINE                   ; this one has had their go
  lda #K_REST
  jsr KPhase
  ldx turnp
  lda #0
  sta aim,x
  sta barl
  jmp KBack

KCall SUBROUTINE
  jsr CallWords
  lda t
  cmp #255              ; keep the words taking turns
  bne .t
  lda #128
  sta t
.t
  cmp #20
  bcc .rts
  ldx turnp
  lda hit,x
  bne .go
.rts
  jmp KBack
.go
  ldy #T_JOIN-2
  jsr KSay
  ldx turnp
  lda game
  beq .hold
  cmp #1
  beq .many
  cmp #G_DOORS
  beq .doors
  bcs .jar
  jsr KBellSet          ; Shoot-out
  lda #K_WAIT
  jsr KPhase
  jmp KBack
.jar
  jmp KJar
.hold                   ; the press is the start of it
  lda #0
  sta clk
  sta clk+1
  lda #20               ; hanging from the bar
  sta barl
  lda #HANG4
  sta aim,x
  lda #60
  sta beat
  lda #K_HOLD
  jsr KPhase
  jmp KBack
.many
  lda #20
  sta barl
  lda #K_MANY
  sta beat
  lda #0
  sta flag,x
  lda #K_TAP
  jsr KPhase
  ldy shape
  lda KAskMsg,y
  sta msg2
  jmp KBack
.doors
  lda #20
  sta barl
  ldy level
  lda KDoorT,y
  sta beat
  lda #K_PICK
  jsr KPhase
  lda #M_Pick
  sta msg2
  jmp KBack
K_MANY = 17             ; frames to each step of the bar in How many?
KAskMsg
  .byte 0,M_AskStar,M_AskBall,M_AskSquare
KDoorT
  .byte 12,9,6

KHold SUBROUTINE
  inc clk
  bne .c
  inc clk+1
.c
  lda #M_Holding
  sta msg2
  dec beat              ; a beat that is never quite a second
  bne .nobeat
  jsr KRnd
  and #31
  clc
  adc #44
  sta beat
  lda #2
  sta beatt
  lda #8
  sta AUDC1
  lda #4
  sta AUDF1
.nobeat
  ldx turnp
  lda clk+1
  cmp #16
  bcs .drop
  lda now,x
  bne .rts
.drop
  lda clk
  sta timel-WR,x
  lda clk+1
  sta timeh-WR,x
  ldy #T_DROP-2
  jsr KSay
  jmp KDone
.rts
  jmp KBack

KTap SUBROUTINE
  ldx turnp
  lda hit,x
  beq .no
  lda flag,x
  cmp #99
  bcs .no
  adc #1
  sta flag,x
  lda #6                ; the one steady mark: a step up
  sta aim,x
.no
  dec beat
  bne .rts
  lda #K_MANY
  sta beat
  dec barl
  bne .rts
  jmp KDone
.rts
  jmp KBack

KPick SUBROUTINE
  ldx turnp
  lda hit,x
  beq .no
  ldy flag,x
  iny
  cpy #6
  bcc .ok
  ldy #1
.ok
  sty flag,x
  lda #4
  sta aim,x
.no
  dec beat
  bne .rts
  ldy level
  lda KDoorT,y
  sta beat
  dec barl
  bne .rts
  jmp KDone
.rts
  jmp KBack

; Shoot-out against the bell: how long each took, twice over
KBellSet SUBROUTINE
  jsr KRnd
  jsr KRnd
  and #63               ; one to three seconds
  clc
  adc #40
  sta bell4
  lda #2
  sta half4
  lda #0
  sta clunk4
  jsr KRnd
  ldy level
  cmp KOdds,y
  bcs .true
  lda #20               ; a false bell first
  sta clunk4
.true
  lda #M_Wait
  sta msg2
  rts
KOdds
  .byte 30,80,140
KWait SUBROUTINE
  ldx turnp
  lda t
  cmp #10
  bcc .count
  lda hit,x
  beq .count
  lda #SUNK             ; too early: as slow as can be
  sta aim,x
  lda #M_Early
  sta msg2
  lda #1
  sta dim-WR,x
  lda #99
  jmp KTook
.count
  dec half4
  bne .rts
  lda #2
  sta half4
  dec bell4
  beq .ring
  lda bell4
  cmp clunk4
  bne .rts
  ldy #T_CLUNK-2
  jsr KSay
.rts
  jmp KBack
.ring
  ldy #T_BELL-2
  jsr KSay
  lda #M_Now
  sta msg2
  lda #WHITE
  sta sky4-WR
  lda #K_BELL
  jsr KPhase
  jmp KBack
KBell SUBROUTINE
  lda t
  cmp #10
  bne .flash
  lda #SKY
  sta sky4-WR
.flash
  ldx turnp
  lda t
  cmp #59
  bcs .slow
  lda hit,x
  beq .rts
  lda #10
  sta aim,x
  lda t                 ; sixtieths to hundredths, near enough
  lsr
  sta tmp
  lsr
  lsr
  clc
  adc tmp
  adc t
  cmp #99
  bcc KTook
.slow
  lda #99
KTook                              ; A = how long player X took
  sta num,x
  clc
  adc errl,x
  sta errl-WR,x
  lda #SKY
  sta sky4-WR
  lda #K_REST
  jsr KPhase
.rts
  jmp KBack

KLast SUBROUTINE
  lda t
  cmp #130
  bcs .go
  jmp KBack
.go
  lda #15               ; nobody else to wait for
  sta heat-WR
  FARJ PPodium,6,K

; All together: the computer's sweets pour alongside whoever has the stick
KJar SUBROUTINE
  ldx #3
.s
  lda cpus,x
  sta kreal-WR,x
  lda #1
  cpx turnp
  bne .c
  lda #0
.c
  sta cpus-WR,x
  lda #0
  sta num,x
  dex
  bpl .s
  lda #1                ; no long wait to read
  sta jgo
  FARJ NewJar4,6,K
JarDone SUBROUTINE                 ; that jar is over
  ldx #3
.s
  lda kreal,x
  sta cpus-WR,x
  beq .human
  lda kgo               ; the computer's own sweets are the ones it had in the first jar of each round
  lsr
  bcs .n
  bcc .add
.human
  cpx turnp
  bne .n
.add
  lda total,x
  clc
  adc num,x
  cmp #99
  bcc .ok
  lda #99
.ok
  sta total-WR,x
.n
  lda total,x
  sta num,x
  dex
  bpl .s
  lda kgo               ; odd: the first jar of the round has gone
  ora #1
  sta kgo
  jmp KNext

KAll SUBROUTINE                    ; everybody has been
  lda game
  bne .nhold
  jmp KJudge
.nhold
  cmp #1
  bne .nmany
  jmp .many
.nmany
  cmp #G_DOORS
  bcc .shoot
  bne .jars
  jmp .doors
.shoot
  ldx #3                ; Shoot-out: and the computer, a little slower or quicker
.s
  lda cpus,x
  beq .ns
  jsr KRnd
  jsr KRnd
  jsr KRnd
  and #31
  ldy level
  clc
  adc KReact,y
  sta num,x
  clc
  adc errl,x
  sta errl-WR,x
.ns
  dex
  bpl .s
  inc kgo
  lda kgo
  cmp #2
  bcs .finish
  jmp KRound
.finish                 ; each one's time is halfway between the two
  ldx #3
.half
  lda errl,x
  lsr
  sta num,x
  lda #0
  sta dim-WR,x
  dex
  bpl .half
  lda #M_Shoot
  sta msg1
  lda #M_Blank
  sta msg2
  lda #K_LAST
  jsr KPhase
  jmp KBack
.jars
  lda kgo               ; two jars each
  cmp #3
  bcs .most
  inc kgo
  jmp KRound
.most
  FARJ MostWins,6,K
.many
  ldx #3
.g
  lda cpus,x
  beq .ng
  jsr KRnd
  jsr KRnd
  and #7
  tay
  lda KOff,y
  clc
  adc answer
  sta flag,x
.ng
  lda #0
  sta dim-WR,x
  sta planl-WR,x
  lda #1
  sta now,x
  dex
  bpl .g
  lda #1                ; time is up in the next frame, and the recount begins
  sta beat
  sta barl
  lda #F_ASK
  jsr KPhase
  lda #254
  sta t
  jmp KBack
.doors
  ldx #3
.d
  lda cpus,x
  beq .nd
  jsr KRnd              ; anything from 2 to 5
  jsr KRnd
  jsr KRnd
  and #3
  clc
  adc #2
  sta flag,x
.nd
  lda #0
  sta dim-WR,x
  sta planl-WR,x
  lda #1
  sta now,x
  dex
  bpl .d
  lda #1                ; and the doors open
  sta beat
  sta barl
  lda #M_Doors
  sta msg1
  lda #D_ASK
  jsr KPhase
  lda #254
  sta t
  jmp KBack
KOff
  .byte 0,1,-1,0,2,-2,1,-1
KReact
  .byte 48,36,26
DoorsDone SUBROUTINE               ; three goes
  inc kgo
  lda kgo
  cmp #3
  bcs .most
  jmp KRound
.most
  FARJ MostWins,6,K

KJudge SUBROUTINE                  ; Hold it: the time in frames, and what the computer makes of it. Then the columns
  lda #0
  sta goal
  sta goal+1
  ldx target
.g
  lda goal
  clc
  adc #60
  sta goal
  bcc .h
  inc goal+1
.h
  dex
  bne .g
  ldx #3
.p
  lda cpus,x
  beq .n
  jsr KRnd
  jsr KRnd
  jsr KRnd
  and #127
  sec
  sbc #64
  ldy kind              ; and careful when it must not go over
  cpy #K_OVER
  bne .any
  sbc #30
.any
  ldy #0
  cmp #0
  bpl .plus
  dey
.plus
  clc
  adc goal
  sta timel-WR,x
  tya
  adc goal+1
  sta timeh-WR,x
.n
  lda #1
  sta flag,x
  lda #0
  sta dim-WR,x
  dex
  bpl .p
  lda #M_Blank
  sta msg2
  lda #200
  sta beat
  lda #H_HOLD
  jsr KPhase
  jmp KBack

  include "players.inc"
  ECHO "Turns: bytes free", [$1FA0 - .]d
  ORG $9FA0
  RORG $1FA0
  SWAPS K
  ORG $9FFC
  RORG $1FFC
  .word KBoot
  .word KBoot

; ============================================================ part 10 of 16
  ORG $A000
  RORG $3000
  ds 256                ; the extra memory is here

; ============================================================ the board
B_FIRST = 32
B_TURN = 32             ; the die is rolling: press to stop it
B_WALK = 33
B_LAND = 34             ; what kind of square?
B_RIVAL = 35            ; a duel: with whom?
B_GOAL = 36             ; alone: what there is to beat
B_TELL = 37             ; who has the points
B_GO = 38               ; the game begins
B_ALL = 39              ; one more for everybody
SQUARES = 10
SQ_ALONE = 1
SQ_DUEL = 2
SQ_FIRST = 3            ; a duel with one stick between two: a turn each
SQ_SECOND = 4
bdie      = held
bwait     = held+1      ; frames until the computer does something
walkx     = held+2
steps     = held+3
bcount    = clock       ; counts frames
bn        = chr+4       ; for the drawing, four each: the numbers at the ends,
bxs       = chr+8       ; and where everybody stands
LBack SUBROUTINE
  ldx #3
  jmp LFar
LRnd SUBROUTINE
  lda rnd
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  rts
LSay SUBROUTINE
  sty tune
  lda #1
  sta tunet
  rts
LPhase SUBROUTINE
  sta part4
  lda #0
  sta t
  rts
LoadTwo SUBROUTINE                 ; pa and pb are on
  FARJ LoadL,8,L

; ---- whose stick is whose, for the two who are playing. tmp and tmp2 have the second pair of sticks, cnt the first pair's buttons
BSticks SUBROUTINE
  ldx pa
  jsr .one
  lda row
  asl
  asl
  asl
  asl
  sta sticks
  lda pr
  beq .down
  lda #$80
.down
  sta g1
  ldx pb
  jsr .one
  lda row
  ora sticks
  sta sticks
  lda pr
  beq .down2
  lda #1
.down2
  ora g1
  sta g1
  jmp LBack
.one                    ; row = player X's lever, in the low four bits, and pr = 0 when the button is down
  lda pass
  bne .left
  txa
  and #1
  tay
  cpx #2
  bcc .near
  cpx #4
  bcs .left
  lda ownm
  and Port,y
  beq .near
  lda tmp2
  sta pr
  lda tmp
  jmp .port
.left
  ldy #0
.near
  lda cnt
  sta pr
  lda SWCHA
.port
  cpy #0
  bne .low
  lsr
  lsr
  lsr
  lsr
.low
  and #15
  sta row
  lda pr
  and Button,y
  sta pr
  rts
Port
  .byte $F0,$0F
Button
  .byte $80,1

; ---- the turns
BStart SUBROUTINE
  lda #0
  ldx #3
.p
  sta spot-WR,x
  dex
  bpl .p
  sta bturn-WR
  sta bround-WR
NewTurn
  lda #0
  sta sq-WR
  jsr Show
  lda bturn
  sta pa-WR
  tax
  lda #4
  sta pb-WR
  ldy spot,x
  lda BAt,y
  sta walkx
  lda #0
  sta bcount
  lda #1
  sta bdie
  jsr LRnd
  and #63
  adc #40
  sta bwait
  jsr LoadTwo
  jsr Whose
  lda #M_Press
  ldy cpu
  beq .human
  lda #M_Blank
.human
  sta msg2
  lda #B_TURN
  jsr LPhase
  jmp LBack
Whose SUBROUTINE
  lda bturn
  clc
  adc #M_GLolly
  sta msg1
  rts
Show SUBROUTINE                    ; the board is on the screen
  lda #S_FOUR
  sta state
  lda #$18
  sta look-WR
  lda #0
  sta barl
  lda #80               ; the words are drawn after this has been put in place
  sta bx
  rts
BNext SUBROUTINE                   ; the next one's turn
  ldx bturn
  inx
  txa
  and #3
  sta bturn-WR
  bne NewTurn
  ldx bround
  inx
  txa
  sta bround-WR
  ldy many
  cmp LRounds,y
  bcc NewTurn
  FARJ Champ,6,L
LRounds
  .byte 3,4,6,8

Board SUBROUTINE                   ; one frame
  lda part4
  sec
  sbc #B_FIRST
  tax
  lda BHi,x
  pha
  lda BLo,x
  pha
  rts
BLo
  .byte <[BTurn-1],<[BWalk-1],<[BLand-1],<[BRival-1],<[BGoal-1],<[BTell-1],<[BGo-1],<[Every-1]
BHi
  .byte >[BTurn-1],>[BWalk-1],>[BLand-1],>[BRival-1],>[BGoal-1],>[BTell-1],>[BGo-1],>[Every-1]

BTurn SUBROUTINE
  inc bcount
  lda bcount
  and #3
  bne .still
  jsr LRnd              ; a new face, and never the one before
  and #7
  cmp #6
  bcs .still
  adc #1
  cmp bdie
  beq .still
  sta bdie
.still
  lda t
  cmp #20
  bcc .rts
  lda cpu
  bne .cpu
  lda hit
  bne .stop
.rts
  jmp LBack
.cpu
  lda t
  cmp bwait
  bcc .rts
.stop
  lda bdie
  sta steps
  lda #12
  sta bcount
  lda #M_Blank
  sta msg2
  ldy #T_HIT-2
  jsr LSay
  lda #B_WALK
  jsr LPhase
  jmp LBack

BWalk SUBROUTINE
  lda t
  cmp #40               ; time to see the number
  bcc .rts
  inc walkx
  dec bcount
  bne .rts
  lda #12
  sta bcount
  lda #2                ; a tick for each square
  sta beatt
  lda #4
  sta AUDC1
  lda #8
  sta AUDF1
  ldx bturn
  ldy spot,x
  iny
  cpy #SQUARES
  bcc .on
  ldy #0                ; round again
.on
  tya
  sta spot-WR,x
  lda BAt,y
  sta walkx
  dec steps
  bne .rts
  lda Squares,y
  sta sq-WR
  tay
  lda SquareMsg,y
  sta msg2
  ldy #T_JOIN-2
  jsr LSay
  lda #B_LAND
  jsr LPhase
.rts
  jmp LBack
SquareMsg
  .byte M_Every,M_Alone,M_Duel

BLand SUBROUTINE
  lda t
  cmp #80
  bcs .go
  jmp LBack
.go
  lda sq
  beq .every
  jsr PickGame
  lda sq
  cmp #SQ_DUEL
  beq .duel
  lda cpu               ; alone. The computer's own turns are over at once
  beq .human
  jsr LRnd
  ldy level
  cmp Chance,y
  lda #0
  bcs .none
  ldx bturn
  jsr Three
  lda #M_Pts3
  bne .told
.none
  lda #M_Pts0
.told
  jmp Tell
.human
  jsr ToBeat
  sta target
  lda #M_ToWin
  sta msg1
  ldx game
  lda LName-4,x
  sta msg2
  lda #B_GOAL
  jsr LPhase
  jmp LBack
.every
Every                              ; everybody: just as in the party
  lda #1
  sta pb-WR
  lda #0
  sta pa-WR
  sta sq-WR
  jmp OnSquare
.duel
  ldx bturn
  jsr NextRival
  lda #40
  sta bwait
  lda #M_Rival
  sta msg1
  lda #B_RIVAL
  jsr LPhase
  lda cpu
  beq .choose
  ldy #3                ; the computer takes on whoever has the most points
  lda #0
  sta tmp
.best
  cpy bturn
  beq .nb
  lda points,y
  cmp tmp
  bcc .nb
  sta tmp
  tya
  sta rival-WR
.nb
  dey
  bpl .best
  jsr RivalName
.choose
  jmp LBack
Chance                  ; how often the computer beats its target, out of 256
  .byte 90,130,170
LName
  .byte M_Duck,M_Sack,M_Catch,M_Stack,M_Copy

PickGame SUBROUTINE                ; one of the five that one or two can play, and not the last game played
  jsr LRnd
  and #7
  cmp #5
  bcs PickGame
  adc #G_DUCK
  cmp game
  beq PickGame
  cmp #G_COPY           ; not with paddles
  bne .ok
  ldx pads
  bne PickGame
.ok
  sta game
  rts
ToBeat SUBROUTINE                    ; A = what it takes to win game on this level
  lda game
  sec
  sbc #G_DUCK
  sta tmp
  asl
  adc tmp
  adc level
  tay
  lda Goals,y
  rts
NextRival SUBROUTINE               ; the one after X, but never the one whose turn it is
  inx
  txa
  and #3
  cmp bturn
  bne .r
  tax
  bpl NextRival
.r
  sta rival-WR
RivalName
  lda rival
  clc
  adc #M_GLolly
  sta msg2
  rts
Three SUBROUTINE                   ; three points for player X
  lda #3
More1                              ; or A points
  clc
  adc points,x
  cmp #99
  bcc .ok
  lda #99
.ok
  sta points-WR,x
  rts

BRival SUBROUTINE
  lda cpu
  bne .cpu
  lda sticks
  and #$F0
  tay
  eor #$F0
  beq .fire             ; not pushed
  lda bwait
  bne .held
  lda #1
  sta bwait
  tya
  and #$50              ; up or left: back. The other two: on
  cmp #$50
  bne .back
  ldx rival
  jsr NextRival
  jmp .blip
.back
  ldx rival
.less
  dex
  txa
  and #3
  tax
  cmp bturn
  beq .less
  sta rival-WR
  jsr RivalName
.blip
  ldy #T_BLIP-2
  jsr LSay
  jmp LBack
.fire
  lda #0
  sta bwait
.held
  lda t
  cmp #20
  bcc .rts
  lda hit
  bne .go
.rts
  jmp LBack
.cpu
  lda t
  cmp #90
  bcc .rts
.go
  ldy rival
  lda cpu
  beq .play
  lda cpus,y
  beq .play
  jsr LRnd              ; two computers: over at once
  bmi .other
  ldy bturn
.other
  tya
  tax
  jsr Three
  ldy WinIs,x
  lda #M_Pts3
  jmp Tell2
.play
  lda rival
  sta pb-WR
  lda #SQ_DUEL
  sta sq-WR
  lda cpu
  ora cpus,y
  bne OnSquare
  lda pass
  bne .turns
  ldx bturn             ; have the two of them the same stick?
  jsr StickOf
  sta tmp
  ldx rival
  jsr StickOf
  cmp tmp
  bne OnSquare
.turns
  lda #SQ_FIRST
  sta sq-WR
Alone1
  lda #4
  sta pb-WR
OnSquare                              ; the game starts as one for two does in the party
  jsr LoadTwo
  lda #B_GO             ; the rest in the next picture: there is only so much time in one
  jsr LPhase
  jmp LBack
BGo SUBROUTINE
  lda #S_NEXT
  sta state
  lda sq
  beq .every
  FARJ StartGame,3,L
.every
  FARJ NewRound,3,L
StickOf SUBROUTINE                 ; A = the stick player X has: 0 left, 1 right, 2 and 3 the second ones on a Quadtari
  txa
  cpx #2
  bcc .r
  lda ownm
  and Port-2,x
  beq .share
  txa
  rts
.share
  txa
  and #1
.r
  rts
WinIs
  .byte M_LWins,M_TWins,M_JWins,M_AWins

BGoal SUBROUTINE
  lda t
  cmp #150
  bcs .go
  cmp #30
  bcc .rts
  lda hit
  bne .go
.rts
  jmp LBack
.go
  jmp Alone1

BDone SUBROUTINE                   ; a game on a square is over
  lda sq
  cmp #SQ_ALONE
  bne .duel
  jsr ToBeat
  sta tmp
  jsr Whose
  lda hits
  cmp tmp
  lda #M_Pts0
  bcc Tell
  ldx bturn
  jsr Three
  lda #M_Pts3
  bne Tell
.duel
  cmp #SQ_FIRST
  bne .both
  lda #SQ_SECOND        ; and now the rival, with the same stick
  sta sq-WR
  lda rival
  sta pa-WR
  clc
  adc #M_GLolly
  sta msg1
  lda #M_Press
  sta msg2
  ldx #5
  lda #0
.z
  sta y,x               ; y, ty, hl and hr
  dex
  bpl .z
  sta t
  lda #80
  sta bx
  lda #1
  sta down
  lda #S_NEXT
  sta state
  jmp LBack
.both                   ; less is better
  ldx bturn
  ldy rival
  lda errh,x
  cmp errh,y
  bne .differ
  lda errl,x
  cmp errl,y
  beq .level
.differ
  bcc .first
  ldx rival
.first
  jsr Three
  ldy WinIs,x
  lda #M_Pts3
  bne Tell2
.level
  lda #1
  jsr More1
  ldx rival
  lda #1
  jsr More1
  ldy #M_Tie
  lda #M_Pts1
Tell2
  sty msg1
Tell                               ; A = the second line
  sta msg2
  pha
  jsr Show
  ldx bturn
  ldy spot,x
  lda BAt,y
  sta walkx
  pla
  ldy #T_WIN-2
  cmp #M_Pts0
  bne .won
  ldy #T_SAD-2
.won
  jsr LSay
  lda #B_TELL
  jsr LPhase
  jmp LBack

BTell SUBROUTINE
  lda t
  cmp #130
  bcs .go
  jmp LBack
.go
  jmp BNext

; ---- the board, drawn: three rows of squares, one colour for each kind, and a shelf for everybody to walk along
SKIP_BOARD = 3
BScene SUBROUTINE
  lda #6
  sta TIM64T
  lda #0
  sta NUSIZ0
  sta NUSIZ1
  sta VDELP0
  sta VDELP1
  sta CTRLPF
  sta GRP0
  sta GRP1
  ldx #3
.p
  ldy spot,x
  lda BAt,y
  ldy points,x
  cpx bturn
  bne .set
  lda part4
  cmp #B_LAND
  bcs .stands
  ldy bdie
.stands
  lda walkx
.set
  sta bxs,x
  sty bn,x
  dex
  bpl .p
  lda #0
  sta buf+20
  jsr .aimed            ; a duel: is the knob to the right,
  lda #>BSweet0
  sta q0+1
.w
  lda INTIM
  bne .w
  sta WSYNC             ; the numbers stand at the right-hand end
  sta HMCLR
  ldx #10
.d
  dex
  bne .d
  nop
  nop
  nop
  nop
  sta RESP0+1
  sta WSYNC
  lda #SKY
  sta COLUBK
  ldx #SKIP_BOARD
.g
  sta WSYNC
  dex
  bne .g
  ldy #5                ; a row, a gap, a row
.row
  ldx SqLen,y
SquareLoop
.sq
  sta WSYNC
  lda SqCol,y
  sta COLUPF
  lda Sq0,y
  sta PF0
  lda Sq1,y
  sta PF1
  lda Sq2,y
  sta PF2
  lda Sq3,y
  sta PF0
  nop
  lda Sq4,y
  sta PF1
  nop
  nop
  lda Sq5,y
  sta PF2
  dex
  bne .sq
SquareEnd
  dey
  bpl .row
  sta WSYNC
  lda #0
  sta PF0
  sta PF1
  sta PF2
  sta row
.lane
  sta WSYNC
  ldx row
  lda BSwe,x
  sta q0
  lda BCol,x
  sta COLUP0
  sta COLUP1
  ldy bn,x
  lda NumLo,y
  sta q1
  lda NumHi,y
  sta q1+1
  ldy #SKY
  cpx bturn             ; whose turn it is: a lighter shelf
  beq .mine
  cpx rival
  bne .dull
  lda part4
  cmp #B_RIVAL
  bne .dull
  ldy #LIGHT
  bne .dull
.mine
  ldy #LIGHT
  lda part4             ; the die is white
  cmp #B_LAND
  bcs .dull
  lda #WHITE
  sta COLUP1
.dull
  sty cnt
  lda bxs,x
  sec
  sta WSYNC
.x
  sbc #15
  bcs .x
  eor #7
  asl
  asl
  asl
  asl
  sta HMP0
  sta RESP0
  sta WSYNC
  sta HMOVE
  lda cnt
  sta COLUBK
  ldy #15
LaneLoop
.y
  sta WSYNC
  lda (q0),y
  sta GRP0
  lda (q1),y
  sta GRP1
  dey
  bpl .y
LaneEnd
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  lda #FLOOR
  sta COLUBK
  inc row
  lda row
  cmp #2
  bne .e
  jsr .aimed            ; or to the left? Half way down, so the middle is wide enough to find by hand
.e
  lda row
  cmp #4
  beq .last
  jmp .lane
.last
  jmp ToLGround
.aimed
  ldx potx
  lda INPT0,x
  bmi .r
  inc buf+20
.r
  rts
LIGHT = $5C
BCol
  .byte RED,BLUE,GREEN,YELLOW
BSwe
  .byte <BSweet0,<[BSweet0+16],<[BSweet0+32],<[BSweet0+48]

  include "board.inc"
  ECHO "Board: bytes free", [$3FA0 - .]d
  ORG $AFA0
  RORG $3FA0
  SWAPS L
  ORG $AFFC
  RORG $3FFC
  .word LBoot
  .word LBoot

; ============================================================ part 11 of 16
  ORG $B000
  RORG $5000
  ds 256                ; the extra memory is here

; ============================================================ paddles
; A pair of paddles is two knobs and two buttons in one port. The buttons are where a joystick has right and left.
; A knob is a wait: its line goes high some time after bit 7 of VBLANK is let go, sooner the further it is turned to the right. The pictures
; count how long, and everything that is done about it is here.
; In the left port they are Lolly and Toffee, and whatever is in the right port is Jelly and Allsort. In the right port only, they are Toffee and Allsort.
MBackY                             ; A comes back too
  ldx #6
  jmp MFar
MSay SUBROUTINE
  sty tune
  lda #1
  sta tunet
  rts

; ---- the buttons, once there are paddles. g1 has the first of each port, tmp and tmp2 the second pair of sticks. It leaves g1, pl, sticks and
; sticksb as if everybody had a stick of their own, the left hands of them in the top half
PadBtn SUBROUTINE
  lda pads
  bpl .right
  lda sticks
  and #$80
  sta row
  bit sticks
  bvc .p1
  inc row
.p1
  lda pads
  and #$0F
  bne .both
  lda sticks            ; the right port has a stick, or a Quadtari
  asl
  asl
  asl
  asl
  sta pr
  lda g1
  lsr
  lda #0
  ror
  sta pl
  lda quad
  and #$0F
  beq .one
  lda tmp
  and #$0F
  ora pr
  sta pr
  lda tmp2
  and #1
  ora pl
  sta pl
  jmp .l
.one
  lda pr
  ora #$0F
  sta pr
  inc pl
  bne .l
.both
  lda sticks
  asl
  asl
  asl
  asl
  tay
  and #$80
  sta pl
  tya
  asl
  bpl .p3
  inc pl
.p3
  lda #$FF
  sta pr
.l
  lda #$FF
  bne .put
.right                  ; the right port only
  lda g1
  and #$80
  sta row
  lda sticks
  and #$08
  beq .p2
  inc row
.p2
  ldy #$FF
  lda quad
  bpl .alone
  lda tmp
  ora #$0F
  tay
  lda tmp2
  and #$80
  jmp .second
.alone
  ldx state             ; two to a stick, as ever: any push of the lever is the friend's
  cpx #S_FOUR
  bne .up
  lda ownm
  bmi .up
  lda sticks
  ora #$0F
  cmp #$FF
  beq .up
  lda #0
  beq .second
.up
  lda #$80
.second
  sty pr
  sta pl
  lda sticks
  and #$04
  beq .p4
  inc pl
.p4
  lda sticks
  ora #$0F
.put
  sta sticks
  lda pr
  sta sticksb-WR
  lda row
  sta g1

  ldx state             ; now what this screen does with them
  beq .title
  cpx #S_READYM
  bcc .done
  cpx #S_MIX
  beq .done
  cpx #S_FOUR
  bne .two
  lda part4
  cmp #B_FIRST
  bcs .two
  jmp Four4
.title                  ; one paddle going round: the other button seats a friend, as a push up does on a stick
  lda stick
  beq .done
  lda anyin
  beq .done
  lda pads
  bpl .done
  lda g1
  lsr
  bcs .done
  inc g1
  lda #$EF
  sta sticks
.done
  jmp MBack
.two                    ; a game for two: whose is whose
  ldx pa
  jsr Whose1
  sty potx-WR
  lda row
  and #$F0
  sta tcol
  lda pr
  beq .d1
  lda #$80
.d1
  sta cnt
  ldx pb
  jsr Whose1
  lda state
  cmp #S_MORE
  bne .both2
  lda game
  cmp #G_OUTBID
  bne .both2
  lda who               ; Outbid has one knob at a time, and keeps its first half in the other's place
  beq .kept
  sty potx-WR
  bne .kept
.both2
  sty potx+1-WR
.kept
  lda row
  lsr
  lsr
  lsr
  lsr
  ora tcol
  sta sticks
  lda pr
  beq .d2
  lda #1
.d2
  ora cnt
  sta g1
  lda state
  cmp #S_FOUR
  bne .bid
  lda part4
  cmp #B_RIVAL
  bne .done
  jmp Rival4
.bid
  lda game
  cmp #G_OUTBID
  bne .done
  jmp Phase2

; row = player X's lever in the top half, pr = 0 when the button is down, Y = where to read the knob, or minus
Whose1 SUBROUTINE
  lda pass
  bne .first
  cpx #4
  bcc .in
.first
  ldx #0
.in
  lda sticks
  cpx #2
  bcc .lev
  lda sticksb
.lev
  sta row
  lda g1
  cpx #2
  bcc .but
  bne .own
  ldy pads              ; a friend on the same stick
  bmi .own
  bit ownm
  bmi .own
  ldy sticks
  sty row
  bne .but
.own
  lda pl
.but
  and Side1,x
  sta pr
  txa
  lsr
  bcc KnobOf
  lda row
  asl
  asl
  asl
  asl
  sta row
KnobOf                             ; Y = where player X's knob is, or minus
  lda pads
  bpl .r
  ldy KnobL,x
  cpx #2
  bcc .rts
  and #$0F
  bne .rts
  beq .none
.r
  ldy KnobR,x
  rts
.none
  ldy #$FF
.rts
  rts
Side1
  .byte $80,1,$80,1
KnobL
  .byte 0,1,2,3
KnobR
  .byte $FF,2,$FF,3

; ---- the games for four that want more than a button
Four4 SUBROUTINE
  cmp #F_PASS
  beq .pot
  cmp #L_TURN
  bne .done
  ldx lwho
  jsr Passed
  sty potx-WR
  lda pass              ; one paddle: two seconds to hand it over, then the time runs
  beq Phase2
  tya
  bmi Phase2
  lda t
  cmp #120
  bcc Phase2
  lda llast
  bpl Phase2
  lda #0
  sta llast
Phase2                             ; Outbid: every second picture is timed from the top of the picture, not from the top of the frame,
  lda padph            ; so between them they see twice as much of the knob
  eor #$80
  sta padph-WR
  bpl .done
  lda #$82
  sta VBLANK
.done
  jmp MBack
.pot                    ; Hot potato: the knob aims, and the one it is meant for stands up
  ldx holder4
  jsr Passed
  ldx holder4
  tya
  sta potx-WR
  bmi .done
  lda fly4
  bne .done
  lda cpus,x
  bne .done
  stx tmp
  jsr Zone
  lda Along,y
  clc
  adc tmp
  and #3
  sta tmp2
  sty tcol
  ldx #3
.a
  lda #0
  cpx tmp2
  bne .low
  lda #4
.low
  cpx tmp
  beq .self
  sta aim,x
.self
  dex
  bpl .a
  ldx tmp
  lda pass
  beq .mine
  ldx #0
.mine
  cpx #2                ; the button is a push of the lever that way
  lda g1
  bcc .g
  lda pl
.g
  and Side1,x
  bne .no
  cpx #2
  bcs .far
  lda g1
  ora Side1,x
  sta g1
  jmp .way
.far
  lda pl
  ora Side1,x
  sta pl
.way
  ldy tcol
  lda Levers,y
  jmp .push
.no
  lda #$FF
.push
  sta sticks            ; both halves the same: only the holder is asked
  sta sticksb-WR
  jmp MBack
Passed                             ; Y = the knob, but one paddle going round is always the first
  lda pass
  beq KnobOf2
  ldx #0
KnobOf2
  jmp KnobOf
Along                   ; turned right the next one, in the middle the one opposite, left the one before
  .byte 1,2,3
Levers
  .byte $77,$EE,$BB
Zone                    ; Y = 0 right, 1 middle, 2 left
  ldy buf+20
  cpy #3
  bcc .z
  ldy #2
.z
  rts

Rival4 SUBROUTINE                  ; a duel: the knob goes along the other three
  lda potx
  bmi .done
  lda cpu
  bne .done
  jsr Zone
  sty tmp
  lda #2
  sec
  sbc tmp
  tay
  ldx #$FF
.n
  inx
  cpx bturn
  beq .n
  dey
  bpl .n
  cpx rival
  beq .done
  txa
  sta rival-WR
  clc
  adc #M_GLolly
  sta msg2
  ldy #T_BLIP-2
  jsr MSay
.done
  jmp MBack
MBack SUBROUTINE
  ldx #3
  jmp MFar

; ---- after the picture, for the title, YOUR MIX and Outbid
PadY SUBROUTINE
  lda state
  bne .notitle
  jmp PadTitle
.notitle
  cmp #S_MIX
  beq .mix
  jmp PadNum
.mix
  jmp PadMix

; Outbid: Y = the number as it is. A = what to add to it, or $80 when this one has no knob
PadNum SUBROUTINE
  lda pads
  beq .stick
  lda potx
  bpl .knob
.stick
  lda #$80
  jmp MBackY
.knob
  lda chr+7
  bit padph
  bmi .second
  sta potx+1-WR         ; the first half
.stay
  lda #0
  jmp MBackY
.second
  clc
  adc potx+1
  sta row
  ldx level
  lda NumTop,x
  sec
  sbc row
  beq .low
  bcs .ok
.low
  lda #1
.ok
  sta tmp
  sty row
  lda state
  cmp #S_FOUR
  bne .free
  cpy tmp
  beq .stay
.walk                   ; go from the number it has towards the knob's. If they have all gone, stop here
  cpy tmp
  bcc .up
  dey
  bne .look
.up
  iny
.look
  tya
  ldx #3
.t
  cmp num,x
  beq .gone
  dex
  bpl .t
  bmi .free
.gone
  cpy tmp
  bne .walk
  beq .stay
.free
  lda tmp
  sec
  sbc row
  beq .stay
  bmi .less
  cmp #2                ; one out is near enough, so it never flickers. Turn a little more to go past
  bcc .stay
  cmp #6                ; and four at a time while it is far off
  lda #1
  bcc .back
  lda #4
  bne .back
.less
  cmp #$FF
  bcs .stay
  cmp #<-5
  lda #$FF
  bcs .back
  lda #<-4
.back
  jmp MBackY
NumTop                  ; the highest number on each level
  .byte 72,82,94

; The title. Paddles are found by a line that was low at the top of the picture and high at the bottom.
; A button or an up or down there is a joystick
PadTitle SUBROUTINE
  ldx #0
  lda e0
  bpl .e1
  lda potA
  bne .left
.e1
  lda e1
  bpl .noleft
  lda potB
  beq .noleft
.left
  ldx #$F0
.noleft
  stx tmp
  lda r2
  eor #$80
  and e2
  sta tmp2
  lda r3
  eor #$80
  and e3
  ora tmp2
  bpl .noright
  lda #$0F
  ora tmp
  sta tmp
.noright
  lda pads
  ora tmp
  tax
  bit INPT4             ; a stick's own button: the paddles have no such line
  bpl .sl
  lda SWCHA
  and #$30
  cmp #$30
  beq .nsl
.sl
  txa
  and #$0F
  tax
.nsl
  jmp PadTitle2
PadTitle2 SUBROUTINE
  lda SWCHA
  and #$03
  cmp #$03
  beq .nsr
  txa
  and #$F0
  tax
.nsr
  cpx pads
  beq .same
  txa
  sta pads-WR
  lda #0
  sta ownm-WR
  lda #$FF              ; where the knobs are now is where they start
  sta lastk
  sta lastk+1
  jmp MBackY
.same
  txa
  bne .are
  jmp MBackY
.are
  bpl .r
  lda #$FF
.r
  ora ownm
  sta ownm-WR
  txa
  bpl .words
  lda anyin             ; the knobs work the settings until somebody is in
  bne .words
  lda #33
  sec
  sbc potB
  ldx #1
  jsr Turned
  bcc .a
  ldy #0                ; the second one goes down the settings
.d5
  sbc #7
  bcc .is
  iny
  cpy #4
  bcc .d5
.is
  cpy menu
  beq .a
  sty menu
  jsr .blip
.a
  lda #33
  sec
  sbc potA
  ldx #0
  jsr Turned
  bcc .words
  ldx menu              ; and the first one through what there is
  ldy #$FF
.dv
  iny
  sec
  sbc Wide,x
  bcs .dv
  tya
  cmp Last,x
  bcc .in
  lda Last,x
.in
  cmp bag,x
  beq .words
  sta bag,x
  jsr .blip
.words
  lda bag
  cmp #BAGS+G_COPY
  bne .rts
  lda #M_Sticks         ; Copy me needs four ways to push
  sta msg2
  lda hit
  ora hit+1
  ora hit+2
  ora hit+3
  beq .rts
  lda #0
  sta hit
  sta hit+1
  sta hit+2
  sta hit+3
  ldy #T_CLUNK-2
  jsr MSay
.rts
  jmp MBackY
.blip
  lda #128
  sta clock
  ldy #T_BLIP-2
  jmp MSay
Wide                    ; how far each choice goes: bag, how many, level, joysticks, party or board
  .byte 2,9,12,17,17
Last
  .byte BAGS+GAMES-1,3,2,1,1

Turned SUBROUTINE                  ; A = where knob X is. Carry set, and A the same, when it has been turned since the last time
  cmp lastk,x
  beq .no
  ldy lastk,x
  cpy #$FF
  beq .first
  sta tmp
  sec
  sbc lastk,x
  bcs .pos
  eor #$FF
  adc #1
.pos
  cmp #2
  bcc .no
  lda tmp
  sta lastk,x
  sec
  rts
.first
  sta lastk,x
.no
  clc
  rts

PadMix SUBROUTINE
  lda pads
  bpl .copy
  lda #24
  sec
  sbc potA
  ldx #0
  jsr Turned
  bcc .copy
  lsr
  cmp #GAMES+1
  bcc .in
  lda #GAMES
.in
  cmp cur
  beq .copy
  sta cur
  ldy #T_BLIP-2
  jsr MSay
.copy
  lda pads
  beq .rts
  lda mix+1             ; Copy me stays out
  and #$FE
  sta mix+1
  lda cur
  cmp #G_COPY
  bne .rts
  lda #0
  sta ticked
  lda now
  ora now+1
  ora now+2
  ora now+3
  beq .rts
  lda #M_Sticks
  sta msg2
  lda hit
  ora hit+1
  ora hit+2
  ora hit+3
  beq .rts
  ldy #T_CLUNK-2
  jsr MSay
.rts
  jmp MBackY

; ---- Outbid for four: the jar full of dots, 14 rows of 16 places. The knob is timed on every line of it
LotJar SUBROUTINE
  lda #0
  sta chr+7
  ldy #13
  sty tmp
  sta WSYNC
.row
  ldy tmp
  cpy lshown
  lda #0
  tax
  bcs .empty
  tya
  clc
  adc lseed
  tay
  ldx MDots+32,y
  lda MDots,y
.empty
  sta WSYNC
  sta GRP0
  stx GRP1
  lda #1
  sta PF1
  ldx potx
  lda INPT0,x
  bmi .k1
  inc chr+7
.k1
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
  lda INPT0,x
  bmi .k2
  inc chr+7
.k2
  lda tmp
  lsr
  bcc .two
  sta WSYNC
  lda INPT0,x
  bmi .two
  inc chr+7
.two
  dec tmp
  bpl .row
  sta WSYNC
  lda #$FF              ; and the bottom
  sta PF2
  sta WSYNC
  FARJ SceneLow,7,M

ShelfDots SUBROUTINE               ; YOUR MIX: which dots of the shelf to light
  lda #0
  sta CTRLPF
  ldx #5
.clear
  sta bar,x
  dex
  bpl .clear
  ldy #GAMES-1
.game
  lda ShelfBit,y
  cpy #8
  bcs .high
  and mix
  jmp .is
.high
  and mix+1
.is
  beq .not
  ldx ShelfAt,y
  lda bar,x
  ora ShelfA,y
  sta bar,x
  lda bar+1,x
  ora ShelfB,y
  sta bar+1,x
.not
  dey
  bpl .game
  bit INPT0
  bmi .k
  inc potA
  inc potA
.k
  FARJ MixShelf,0,M
ShelfBit
  .byte 1,2,4,8,16,32,64,128,1,2,4,8
  include "dots.inc"
  ECHO "Paddles: bytes free", [$5FA0 - .]d
  ORG $BFA0
  RORG $5FA0
  SWAPS M
  ORG $BFFC
  RORG $5FFC
  .word MBoot
  .word MBoot

; ============================================================ the last page of a party, and its code
  ORG $C000
  RORG $7000
  ds 256                ; the extra memory is here
  include "end.inc"
  ECHO "Last page: bytes free", [$7FA0 - .]d
  ORG $CFA0
  RORG $7FA0
  SWAPS N
  ORG $CFFC
  RORG $7FFC
  .word NBoot
  .word NBoot

; ============================================================ the QR code
  ORG $D000
  RORG $9000
  ds 256                ; the extra memory is here
  include "endcode.inc"
  ECHO "Code: bytes free", [$9FA0 - .]d
  ORG $DFA0
  RORG $9FA0
  SWAPS O
  ORG $DFFC
  RORG $9FFC
  .word OBoot
  .word OBoot

; ============================================================ empty: part 14 of 16
  ORG $E000
  RORG $B000
  ds 256                ; the extra memory is here
  ORG $EFA0
  RORG $BFA0
  SWAPS T
  ORG $EFFC
  RORG $BFFC
  .word TBoot
  .word TBoot

; ============================================================ empty: part 15 of 16
  ORG $F000
  RORG $D000
  ds 256                ; the extra memory is here
  ORG $FFA0
  RORG $DFA0
  SWAPS U
  ORG $FFFC
  RORG $DFFC
  .word UBoot
  .word UBoot

; ============================================================ empty: part 16 of 16
  ORG $10000
  RORG $F000
  ds 256                ; the extra memory is here
  ORG $10FA0
  RORG $FFA0
  SWAPS V
  ORG $10FF8
  RORG $FFF8
  .byte "EFSC"          ; Stella and the flash cartridges look for this
  .word VBoot
  .word VBoot
