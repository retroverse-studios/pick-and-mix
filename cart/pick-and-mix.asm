; Pick & Mix, a party game for the Atari 2600
; First test: Hold it, for two players on two joysticks
; Copyright (c) 2026 Michael Borck. MIT licence.
; Build: sh tools/cart.sh

  processor 6502

VSYNC = $00
VBLANK = $01
WSYNC = $02
NUSIZ0 = $04
NUSIZ1 = $05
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
HMP0 = $20
VDELP0 = $25
VDELP1 = $26
HMOVE = $2A
HMCLR = $2B
INPT4 = $3C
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

HANG = 16               ; feet of a sweet hanging from the bar
ROUNDS = 5

; what is happening
S_TITLE = 0
S_READY = 1
S_HOLD = 2
S_REVEAL = 3
S_PODIUM = 4
S_TABLE = 5
S_FINAL = 6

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
tmp       ds 1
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
bar       = chr         ; six playfield bytes, once the text is drawn

  SEG code
  ORG $F000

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
  sta TIM64T
  jsr Sound
  jsr Buttons
.vb
  lda INTIM
  bne .vb
  sta WSYNC
  sta VBLANK
  ldx state
  lda ShowHi,x
  pha
  lda ShowLo,x
  pha
  rts                   ; draw this state's screen

FrameEnd SUBROUTINE                ; every screen comes back here
  lda #2
  sta WSYNC
  sta VBLANK
  lda #35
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

ShowLo
  .byte <[ShowTitle-1],<[ShowStage-1],<[ShowStage-1],<[ShowReveal-1],<[ShowStage-1],<[ShowTable-1],<[ShowStage-1]
ShowHi
  .byte >[ShowTitle-1],>[ShowStage-1],>[ShowStage-1],>[ShowReveal-1],>[ShowStage-1],>[ShowTable-1],>[ShowStage-1]
DoLo
  .byte <[DoTitle-1],<[DoReady-1],<[DoHold-1],<[DoReveal-1],<[DoPodium-1],<[DoTable-1],<[DoFinal-1]
DoHi
  .byte >[DoTitle-1],>[DoReady-1],>[DoHold-1],>[DoReveal-1],>[DoPodium-1],>[DoTable-1],>[DoFinal-1]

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
  lda #M_Press
  sta msg1
  lda #20
  sta len
  rts

DoTitle SUBROUTINE
  ldx #1
.j
  lda hit,x
  beq .no
  lda joined,x
  bne .no
  inc joined,x
  lda #1
  sta t
  lda #5
  sta ty,x              ; hop
  txa
  pha
  ldx #T_JOIN
  jsr Play
  pla
  tax
.no
  lda y,x
  cmp #5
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
  lda #5
  sta ty,x
  ldx #T_JOIN
  jmp Play
.done
  rts

; ------------------------------------------------------------ Hold it
NewRound SUBROUTINE
  inc round
  lda round
  sec
.k                      ; the kinds of round take turns
  sbc #5
  beq .k0
  bcs .k
.k0
  clc
  adc #4
  tax
  lda Kinds,x
  sta kind
  tax
  lda KindMsg,x
  sta msg2
.pick                   ; 5 to 30 seconds, not the same twice
  jsr Random
  and #31
  cmp #26
  bcs .pick
  adc #5
  cmp target
  beq .pick
  sta target
  lda #M_Seconds
  sta msg1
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
  lda #S_READY
  jmp SetState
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
  lda #1                ; places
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
  lda #0
  sta down,x
  dex
  bpl .award
  lda #S_REVEAL
  jmp SetState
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
  lda round
  cmp #ROUNDS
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

; ------------------------------------------------------------ drawing
  ALIGN 256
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
TextDraw SUBROUTINE
  tsx
  stx tmp
  ldx #buf+29           ; the letters are packed into buf by pushing them
  txs
  ldx #10
.c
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
  bpl .c
  ldx tmp
  txs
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

ShowMsg SUBROUTINE                 ; X = message: copy it to chr
  ldy #0
.c2
  lda Msgs,x
  sta chr,y
  inx
  iny
  cpy #12
  bne .c2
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
  nop
  nop
  nop
  nop
  nop
  nop
  nop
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
  lda #1
  sta CTRLPF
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
  ldx #16
  jsr Skip
  lda #0
  sta CTRLPF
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
  jsr TextPlace
  sta WSYNC
  sta HMCLR
  lda #T_LINES
  sta TIM64T
  jsr HeadLine
  lda #WHITE
  sta tcol
  jsr TextDraw
  lda #1                ; the bar: time left to join
  sta CTRLPF
  lda #GOLD
  sta COLUPF
  lda joined
  eor joined+1
  beq .nobar
  lda len
.nobar
  jsr FillMirror
  ldx #6
  jsr Band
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
  ldx #21
  jsr Stage
  jsr FloorDraw
  ldx #1
  jsr Skip
  jmp FrameEnd
Colour
  .byte RED,BLUE
LogoCol
  .byte $42,$44,$44,$46,$46,$48,$48,0,$84,$86,$86,$88,$88,$8A,$8A

; ---- the stage with two lines of words over it
ShowStage SUBROUTINE
  ldx #3
  jsr Skip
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
  lda #GOLD
  sta tcol
  jsr TextDraw
  jsr StagePlace
  sta WSYNC
  sta HMCLR
  lda #RED
  sta COLUP0
  lda #BLUE
  sta COLUP1
  lda #WHITE
  sta COLUPF
  lda #SKY
  ldy state
  cpy #S_FINAL
  bne .sky
  lda t                 ; the sky changes colour for the champion
  asl
  and #$F0
  ora #$0C
.sky
  sta tmp2
  lda #0
  cpy #S_PODIUM         ; the bar they hang from
  bcs .none
  lda #$FF
.none
  ldx #4
.hb
  sta WSYNC
  sta PF0
  sta PF1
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
  ldx #1
  jsr Skip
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

T_LINES = 19
CODEEND = .
  include "data.inc"
  ECHO "Code ends at", CODEEND, "data ends at", ., "bytes free:", [$FFFC - .]d

  ORG $FFFC
  .word Reset
  .word Reset
