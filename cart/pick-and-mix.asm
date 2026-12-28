; Pick & Mix, a party game for the Atari 2600
; Twelve mini-games for two players on two joysticks
; 32K, eight banks: two for the pictures, two for the rules, one for the words and three empty. They swap during every frame.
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
INPT4 = $3C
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
now       ds 2          ; is each button down?
hit       ds 2          ; was it pressed this frame?
joined    ds 2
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
golds     ds 2
silvers   ds 2
points    ds 2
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
menu      = kind        ; on the title: which setting left and right change, 0 the bag, 1 how many, 2 the level
; filling YOUR MIX
cur       = place       ; the game the lolly stands under, 12 for DONE
inbag     = place+1     ; how many are in it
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

; Every bank has the same bytes here, so a swap can happen in the middle of them.
; Banks: 0 pictures, 1 more pictures, 2 more rules, 3 rules, 4 words, 5 to 7 empty.
  MAC SWAPS
To{1}Pictures
  sta $1FF4
  jmp Pictures
To{1}Rules
  sta $1FF7
  jmp FrameBack
To{1}Sky
  sta $1FF5
  jmp MoreSky
To{1}Ground
  sta $1FF4
  jmp Ground
To{1}More
  sta $1FF6
  jmp More
To{1}Back
  sta $1FF7
  jmp MoreBack
To{1}Words
  sta $1FF8
  jmp Words
To{1}Said
  sta $1FF4
  jmp Said
{1}Boot
  sta $1FF7
  jmp Reset
  ENDM

; ============================================================ the pictures
  SEG code
  ORG $1000
  RORG $D000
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
  bne .nt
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
  ldx #TOPGAP
  jsr Skip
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
  bne .ln
  dey
  bpl .row
  sta WSYNC
  jsr PfOff
  lda #T_GAP
  sta TIM64T
  ldx #0
  jsr Tint
  jsr TextShow
  lda #T_LINES+1
  sta TIM64T
  lda joined            ; the second line: how many games, or the level, or the time left to join
  eor joined+1
  beq .words
  lda clock
  bmi .words
  lda #1
  sta CTRLPF
  lda #GOLD
  sta COLUPF
  lda len
  jsr FillMirror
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
  lda msg2
  cmp #M_Games
  bne .nogames
  ldy many
  lda HowMany,y
  ldx #2
  jsr TwoDigits
.nogames
  ldx #1
  jsr Tint
  jsr TextDraw
.placed
  jsr StagePlace
  sta WSYNC
  sta HMCLR
  ldx #1
.col
  lda Colour,x
  ldy joined,x
  bne .in
  lda #GREY
.in
  sta COLUP0,x
  dex
  bpl .col
  sta WSYNC
  lda #SKY
  sta COLUBK
  ldx #20
  jsr Stage
  jsr FloorDraw
  ldx #1
  jsr Skip
  jmp FrameEnd
Colour
  .byte RED,BLUE
HowMany
  .byte 3,5,10,15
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
  ldx #MIXTOP
  jsr Skip
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #T_LINES
  sta TIM64T
  ldx msg1
  jsr ShowMsg
  lda inbag
  ldx #10
  jsr TwoDigits
  lda #WHITE
  sta tcol
  jsr TextDraw
  lda #T_LINES
  sta TIM64T
  ldx msg2
  jsr ShowMsg
  ldx #GREY
  lda ticked
  beq .out
  ldx #GOLD
.out
  stx tcol
  jsr TextDraw
  lda #MIXTIME          ; which dots of the shelf to light
  sta TIM64T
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
  lda #GOLD
  sta COLUPF
.wait
  lda INTIM
  bne .wait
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
  jsr FloorDraw
  ldx #1
  jsr Skip
  jmp FrameEnd
StandAt
  .byte 0,12,24,36,48,60,72,84,96,108,120,132,138
ShelfBit
  .byte 1,2,4,8,16,32,64,128,1,2,4,8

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
  jsr StagePlace
  sta WSYNC
  sta HMCLR
  lda #5                ; always the same time, whatever the colours and the bar
  sta TIM64T
  lda #RED
  sta COLUP0
  lda #BLUE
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
  lda Colour,x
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
  lda Colour,x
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
NameMsg
  .byte M_Lolly,M_Toffee
OffMsg
  .byte M_Under,M_OverBy,M_Outside

; ---- the medal table
ShowTable SUBROUTINE
  ldx #4
  jsr Skip
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #0
  sta g1
.who
  lda #T_LINES
  sta TIM64T
  ldx g1
  lda Colour,x
  sta tcol
  lda NameMsg,x
  tax
  jsr ShowMsg
  ldx g1
  lda points,x
  ldx #10
  jsr TwoDigits
  jsr TextDraw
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
  bne .who
  jmp FrameEnd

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
DimCol
  .byte $42,$82
LitCol
  .byte $4A,$8C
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
  lda hits+1
  ldx #10
  jsr TwoDigits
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
ShowLo
  .byte <[ShowTitle-1],<[ShowStage-1],<[ShowStage-1],<[ShowReveal-1],<[ShowStage-1],<[ShowTable-1],<[ShowStage-1]
  .byte <[ShowStage-1],<[ShowFall-1],<[ShowStage-1],<[ShowCount-1],<[ShowStage-1],<[ShowStage-1],<[ShowStage-1]
  .byte <[ShowStage-1],<[ShowStage-1],<[ShowStage-1],<[ShowStage-1],<[ShowStage-1],<[ShowMore-1],<[ShowMix-1]
ShowHi
  .byte >[ShowTitle-1],>[ShowStage-1],>[ShowStage-1],>[ShowReveal-1],>[ShowStage-1],>[ShowTable-1],>[ShowStage-1]
  .byte >[ShowStage-1],>[ShowFall-1],>[ShowStage-1],>[ShowCount-1],>[ShowStage-1],>[ShowStage-1],>[ShowStage-1]
  .byte >[ShowStage-1],>[ShowStage-1],>[ShowStage-1],>[ShowStage-1],>[ShowStage-1],>[ShowMore-1],>[ShowMix-1]

T_LINES = 19
T_EARLY = 14
T_GAP = 12
TOPSKIP = 3
TOPGAP = 12
MIXTOP = 9
MIXTIME = 14
SKIP_FALL = 8
SKIP_COUNT = 2
  include "data.inc"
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
  lda #RED
  sta COLUP0
  lda #BLUE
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
  lda LollyB,y
  sta GRP0
  lda ToffeeB,y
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
SackSky SUBROUTINE
  lda #0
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
  lda StripCol,x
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
  ldx strip
  lda sackx,x
  ldx #1
  jsr PlaceB
  ldx strip
  lda sackx+2,x
  ldx #3
  jsr PlaceB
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
StripCol
  .byte RED,BLUE
StripG
  .byte <StripL,<StripT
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
  lda #RED
  sta COLUP0
  lda #BLUE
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
RedS
  .byte RED,RED+4
BlueS
  .byte BLUE,BLUE+4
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
  ldx #RED
  lda part              ; grey for a wrong tune
  cmp #P_TELL
  bne .red
  ldy fine
  bne .red
  ldx #GREY
.red
  stx COLUP0
  ldx #BLUE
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
  sta WSYNC
  sta WSYNC
  lda #0
  sta GRP0
  sta GRP1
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
  .byte <[Ducks-1],<[Sacks-1],<[Catch-1],<[Stack-1],<[CopyMe-1],<[Doors-1],<[Jars-1],<[Outbid-1]
MoreHi
  .byte >[Ducks-1],>[Sacks-1],>[Catch-1],>[Stack-1],>[CopyMe-1],>[Doors-1],>[Jars-1],>[Outbid-1]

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
.d
  jsr Which
  lda duck,x
  cmp #GONE
  bne .fly
  lda whi               ; is it time for this one?
  bne .next
  lda wlo
  cmp Delays,y
  bne .next
  jsr Left
  lda #0
  bcc .set
  lda #DUCKEND
  bne .set
.fly
  jsr Speed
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
  lda shot              ; and both shots have landed
  ora shot+1
  bne .rts
  inc wave
  lda wave
  cmp #WAVES
  bcs .over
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
  jsr Rnd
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
  lda #NOSACK
.none
  sta sackp,x
  dex
  bpl .none
  lda #76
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
  lda whi
  cmp #7
  bcc .play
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
  lda lucky
  and #63
  clc
  adc #44
  sta sackx,x
  lda #SACKTOP
  sta sackp,x
  lda #0
  sta sackv,x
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
  lda SWCHA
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
  lda #NOSACK
.none
  sta sackp,x
  dex
  bpl .none
  lda #76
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
  lda whi
  cmp #7
  bcc .moves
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
  lda whi
  cmp #9
  bcs .over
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
  eor SWCHA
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
  lda tnum
  cmp #TUNES
  bcc .next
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
  lda SWCHA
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
Own
  .byte RED,BLUE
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

; ---- Outbid. A jar is shown; each guesses in turn, and can see the guess before. Closest without going over. Two jars.
Outbid SUBROUTINE
  lda t
  bne .on
  jsr Clean
  sta lots
  sta lots+1
  sta miss
  sta miss+1
  jsr NewLot
.on
  jsr Nods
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
  jmp ToDBack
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
  jsr Tick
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
  jmp ToDBack
.ask
  ldy level
  lda GuessT,y
  jsr BarStep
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
  lda SWCHA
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
  ldx #T_BLIP-2
  jsr Say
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
  jsr Rnd
  and #31
  sta jseed
  jsr Rnd
  jsr Rnd
  jsr Rnd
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
  lda Home,x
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
  jsr Rnd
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
  jmp Tick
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
  ldx #T_HIT-2
  jmp Say
.nobody
  lda jcount
  sta seen
  ldx #T_CLUNK-2
  jmp Say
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
  include "lots.inc"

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
  lda #2
  sta many              ; ten games
  lda #$FF
  sta game              ; none played yet
  jsr GoTitle

; ------------------------------------------------------------ one TV frame
Frame SUBROUTINE
  lda #2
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
  sta TIM64T
  jsr Sound
  jsr Buttons
.vb
  lda INTIM
  bne .vb
  sta WSYNC
  ldx state
  beq .title            ; the title turns the picture on for itself
  sta VBLANK
.title
  jmp ToRPictures        ; draw this state's screen

FrameBack SUBROUTINE               ; every screen comes back here
  lda #2
  sta WSYNC
  sta VBLANK
  lda #35
  ldx state
  bne .long
  lda #30               ; the title has five more lines of picture
.long
  sta TIM64T
  jsr Random
  inc t
  bne .t
  dec t
.t
  lda SWCHB             ; the RESET switch
  lsr
  bcs .noreset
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
  .byte <[DoShoot-1],<[DoWait-1],<[DoBell-1],<[DoShot-1],<[DoReadyM-1],<[DoMore-1],<[DoMix-1]
DoHi
  .byte >[DoTitle-1],>[DoReady-1],>[DoHold-1],>[DoReveal-1],>[DoPodium-1],>[DoTable-1],>[DoFinal-1]
  .byte >[DoSoon-1],>[DoFall-1],>[DoAsk-1],>[DoCount-1],>[DoHot-1],>[DoPass-1],>[DoBang-1]
  .byte >[DoShoot-1],>[DoWait-1],>[DoBell-1],>[DoShot-1],>[DoReadyM-1],>[DoMore-1],>[DoMix-1]

; ------------------------------------------------------------ small helpers
Random SUBROUTINE
  lda rnd
  lsr
  bcc .r
  eor #$B4
.r
  sta rnd
  rts

Buttons SUBROUTINE                 ; now = down, hit = newly down
  ldx #1
.b
  lda INPT4,x
  asl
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

AnyHit SUBROUTINE                  ; not zero when somebody pressed, but not in the first third of a second
  lda t
  cmp #20
  bcc .none
  lda hit
  ora hit+1
  rts
.none
  lda #0
  rts

Move SUBROUTINE                    ; sweets move one step a frame towards where they are going
  lda state
  cmp #S_MORE           ; these games use the bytes for something else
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

; ------------------------------------------------------------ the title and joining in
GoTitle SUBROUTINE
  lda #S_TITLE
  jsr SetState
  ldx #[cpu+1-joined]   ; joined and cpu
.c
  sta joined,x
  dex
  bpl .c
  sta round
  sta menu
  sta played
  sta played+1
  sta golds
  sta golds+1
  sta silvers
  sta silvers+1
  sta points
  sta points+1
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
  lda #0
  sta clock
  lda #20
  sta len
  rts

DoTitle SUBROUTINE
  jsr Choose
  ldx #1
.j
  lda hit,x
  beq .no
  lda joined,x
  bne .no
  lda bag
  cmp #YOURS
  bne .join
  lda joined            ; the first press on YOUR MIX opens it
  ora joined+1
  bne .join
  jmp GoMix
.join
  inc joined,x
  lda #1
  sta t
  lda #4
  sta ty,x              ; hop
  txa
  pha
  ldx #T_JOIN
  jsr Play
  pla
  tax
.no
  lda y,x
  cmp #4
  bne .stay
  lda #0
  sta ty,x
.stay
  dex
  bpl .j
  lda joined
  and joined+1
  beq .wait
  lda t                 ; both are in
  cmp #45
  bcc .done
  jmp NewRound
.wait
  lda joined
  ora joined+1
  beq .done
  lda t                 ; one is in: the bar shrinks, then the computer takes the other seat
  cmp #14
  bcc .done
  lda #0
  sta t
  dec len
  bne .done
  ldx #0
  lda joined
  beq .seat
  inx
.seat
  inc joined,x
  inc cpu,x
  lda #4
  sta ty,x
  ldx #T_JOIN
  jmp Play
.done
  rts

Pushed SUBROUTINE                  ; A = the levers newly pushed. SELECT is a push to the right, and leaves carry clear
  lda SWCHB
  lsr
  lsr
  lda SWCHA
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
  beq .words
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
  ldy #3
  ldx menu
  lda tmp
  and #$22              ; down is the next setting, up the one before
  jsr Turn
  stx menu
.show
  lda #128              ; show it for two seconds
  sta clock
  ldx #T_BLIP
  jsr Play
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
  ldy level
  ldx LevelMsg,y
  bne .set
.many
  ldx #M_Games
.set
  stx msg2
  rts
Most
  .byte BAGS+GAMES,4,3
; ------------------------------------------------------------ filling YOUR MIX
GoMix SUBROUTINE
  lda #0
  sta y
  sta ty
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
  lda #S_MIX
  jsr SetState
  jmp MixWords

DoMix SUBROUTINE
  jsr Pushed
  and #$CC
  beq .fire
  ldy #GAMES+1
  ldx cur
  and #$88
  jsr Turn
  stx cur
  ldx #T_BLIP
  jsr Play
.fire
  lda y
  cmp #4
  bne .stay
  lda #0
  sta ty
.stay
  ldx #1
  lda hit+1
  bne .pressed
  dex
  lda hit
  beq MixWords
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
  eor Bit,y
  sta mix,x
  and Bit,y
  ldx #T_HIT
  cmp #1
  bcs .play
  ldx #T_THROW
.play
  jsr Play
  jmp MixWords
.done
  lda inbag
  bne .go
  sta cur               ; nothing in it: back to the first game
  ldx #T_CLUNK
  jsr Play
  jmp MixWords
.go
  txa                   ; whoever said DONE has joined in
  pha
  jsr GoTitle
  pla
  tax
  inc joined,x
  inc t
  lda #4
  sta ty,x
  ldx #T_JOIN
  jsr Play
  jmp Choose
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
  lda Bit,x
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

; ------------------------------------------------------------ the next round
NewRound SUBROUTINE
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
  cpx #YOURS
  bne .full
  lda mix
  beq .late
  ldy mix+1
  bne .full
  beq .single
.late
  lda mix+1
  bne .single
  tax                   ; nothing in YOUR MIX: ASSORTED
  beq .full
.single                 ; is there only one game in it? Then it may come out every time
  sta tmp
  sec
  sbc #1
  and tmp
  bne .full
  sta played
  sta played+1
  lda #$FF
  sta game
.full
  jsr Random
  sta tmp2              ; start anywhere
  lsr
  lsr
  lsr
  ora #1
  sta tmp               ; an odd step goes past all sixteen numbers
.again
  lda #16
  sta cnt
.try
  lda tmp2
  clc
  adc tmp
  and #15
  sta tmp2
  cmp game
  beq .not
  tay
  cpy #GAMES
  bcs .not
  cpx #YOURS
  beq .own
  lda BagsOf,y
  and Bit,x
  jmp .in
.own
  lda Bit,y
  cpy #8
  bcs .own2
  and mix
  bcc .in
.own2
  and mix+1
.in
  beq .not
  lda Bit,y
  cpy #8
  bcs .high
  bit played
  bne .not
  ora played
  sta played
  bcc .out
.high
  bit played+1
  bne .not
  ora played+1
  sta played+1
  bcs .out
.not
  dec cnt
  bne .try
  lda #0                ; the bag is empty: put them all back
  sta played
  sta played+1
  beq .again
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
; which bags each game is in: 1 ASSORTED, 2 ONE BUTTON, 4 HEADS, 8 HANDS
BagsOf
  .byte 1+2+4           ; Hold it
  .byte 1+2+4           ; How many?
  .byte 1+2             ; Hot potato
  .byte 1+2             ; Shoot-out
  .byte 1+2+8           ; Duck shoot
  .byte 1+8             ; Hacky sack
  .byte 1+8             ; Catch
  .byte 1+2+8           ; Stack
  .byte 1+4             ; Copy me
  .byte 1+2+4           ; Secret doors
  .byte 1+2             ; All together
  .byte 1+4             ; Outbid
Rounds
  .byte 3,5,10,15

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

Places SUBROUTINE                  ; the smaller err wins; hands out the points, ends with A = 0
  lda #1
  sta place
  sta place+1
  lda err
  cmp err+1
  lda err+2
  sbc err+3
  bcs .notleft
  dec place             ; the left is closer
  bcc .placed
.notleft
  dec place+1
  lda err
  cmp err+1
  bne .placed
  lda err+2
  cmp err+3
  bne .placed
  dec place             ; the same
.placed
  lda kind
  cmp #K_OVER
  bne .fine
  ldx #1                ; going over is out
.o
  lda over,x
  beq .in
  lda #2
  sta place,x
.in
  dex
  bpl .o
  lda place             ; the only one left in wins
  eor place+1
  cmp #3                ; one is second and the other is out
  bne .fine
  lda place
  lsr
  eor #1                ; 1 when the left is second, 0 when it is out
  tax
  lda #0
  cpx #1
  bne .right
  sta place
  beq .fine
.right
  sta place+1
.fine
  ldx #1
.award
  ldy place,x
  lda points,x
  clc
  adc Worth,y
  sta points,x
  cpy #1
  bcs .notgold
  inc golds,x
.notgold
  bne .notsilver
  inc silvers,x
.notsilver
  dex
  bpl .award
  lda #0
  rts
Worth
  .byte 3,2,0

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
  ldx ShotMsg,y
  jmp Drawn
.rts
  rts
Side
  .byte 1,2
ShotMsg
  .byte M_Nobody,M_LWins,M_TWins,M_Tie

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
Podium SUBROUTINE                  ; place[] says who stands where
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
  lda #M_Champ
  sta msg2
  jsr AnyHit
  beq .stay
  jmp GoTitle
.stay
  lda t                 ; go on jumping
  cmp #252
  bne .on
  lda #60
  sta t
.on
  rts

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
  ldx many
  lda round
  cmp Rounds,x
  bcc .more
  ldx #0                ; who is ahead: points, then golds
  lda points
  cmp points+1
  bne .ahead
  lda golds
  cmp golds+1
  beq .more             ; level: play another
.ahead
  lda #0
  rol
  sta place+1           ; carry set: the left is ahead
  eor #1
  sta place
  lda #S_FINAL
  jmp Podium
.more
  jmp NewRound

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

; ============================================================ three empty banks, for the board
  MAC EMPTY                        ; name, where it is in the file, where the console sees it
  ORG {2}
  RORG {3}
  .byte 0
  ORG {2}+$FA0
  RORG {3}+$FA0
  SWAPS {1}
  ORG {2}+$FFC
  RORG {3}+$FFC
  .word {1}Boot
  .word {1}Boot
  ENDM
  EMPTY X,$6000,$5000
  EMPTY Y,$7000,$3000
  EMPTY Z,$8000,$1000
