; The last page of a party, and behind it a QR code that opens the winner's certificate on a phone.
; It has a loop of its own, with taller pictures than the rest, because the code needs white round it.
; tools/report.py says what the code holds, and makes the words and the tables.
SCR       = $1080       ; the extra memory, read here
SCW       = $1000       ; and written here: the squares of the code, four strips of 29
P_SUM     = 0           ; the pages: the medals,
P_CODE    = 1           ; the code,
P_LEAVE   = 2           ; back to the title,
P_START   = 3           ; and the black one before the first
ABOVE     = 42          ; the timer over the picture, which starts level with the title, and under it
BELOW     = 18
QUIET     = 15          ; white lines above and below the code
SQUARE    = 6           ; how tall one of its squares is
NEED      = 45          ; what is left on the timer when there is no time for another piece

  SEG.U report
  ORG now
vPage     ds 1
vTick     ds 1
vPrev     ds 1          ; what was pressed in the last picture: $80 right, $40 left, 1 a button
vSeen     ds 1
vFire     ds 1
vPads     ds 1
vCount    ds 1          ; two or four playing
vOrder    ds 4          ; who is first, second, and so on
vAt       ds 1
vCmp      ds 1
qStage    ds 1
rPtr      ds 12         ; the six pictures of a row
rLast     ds 1
rLine     ds 1
rRow      ds 1
  ORG rPtr
qEc       ds QR_EC      ; the correction bytes
qPtr      ds 2
qAt       ds 1
qBits     ds 1
qCheck    ds 1
qByte     ds 1
qFirst    ds 1
qLow      ds 1
qHigh     ds 1
qLetter   ds 1
qValue    ds 1
qLast     ds 1
qCount    ds 1
  IF . > bag            ; the settings of the title stay as they are
  ERR
  ENDIF
  ORG chr
vSave     ds 36         ; the report: see KEPT in tools/report.py
vGolds    = vSave
vSilvers  = vSave+4
vBronzes  = vSave+8
vPoints   = vSave+12
vSeats    = vSave+16
vBoard    = vSave+20
vMixHi    = vSave+25
vMixLo    = vSave+26
vGames    = vSave+27
vPlug     = vSave+29
vChance   = vSave+30
  SEG code
  include "endwords.inc"

; ---- CHAMPION: the words, and what a push or a button does. It ends as the rules' own do
EndPage SUBROUTINE
  ldx #M_Champ
  lda t                 ; by turns: who it is, and what to do
  cmp #156
  bcc .say
  ldx #M_Right
  lda pads
  beq .say
  ldx #M_Press          ; a knob cannot be pushed
.say
  stx msg2
  lda t
  cmp #20
  bcc .stay
  lda hit
  ora hit+1
  ora hit+2
  ora hit+3
  beq .lever
  lda pads
  bne .open
  FARJ GoTitle,3,N
.lever
  lda sticks
  and sticksb
  and #$88
  cmp #$88
  bne .open
.stay
  lda t                 ; go on jumping
  cmp #252
  bne .on
  lda #60
  sta t
.on
  ldx #3
  jmp NFar
.open
  lda round             ; before its byte is used for something else
  sta vGames
  lda pads
  sta vPads
  lda t
  sta vChance
  ldx #P_START
  stx vPage
  ldx #$FF
  stx vPrev             ; a push that is still held does not count again
  txs
  jsr EClean            ; the sound too
.os
  lda INTIM
  bne .os
  sta WSYNC

; ---- one picture: 262 lines, as ever
EndLoop SUBROUTINE
  lda SWCHA             ; the second pair of sticks on a Quadtari
  sta vSeen
  lda INPT4
  and INPT5
  sta vFire
  lda #2
  sta VBLANK
  sta WSYNC
  sta VSYNC
  sta WSYNC
  sta WSYNC
  lda #0
  sta WSYNC
  sta VSYNC
  lda #ABOVE
  sta TIM64T
  inc vTick
  jsr EPushed
  lda vPage
  bne .v
  jsr Order
.v
  lda INTIM
  bne .v
  sta WSYNC
  ldx vPage
  beq .sum
  dex
  beq .code
  dex
  beq .leave
  jmp Starting
.sum
  jmp Summary
.code
  FARJ Code,12,N
.leave
  jmp Leaving
EndDone                            ; every page comes back here
  sta WSYNC
  lda #$82
  sta VBLANK
  lda #0
  sta COLUBK            ; the next one may be black
  lda #BELOW
  sta TIM64T
.u
  lda INTIM
  bne .u
  sta WSYNC
  jmp EndLoop

EPushed SUBROUTINE                  ; what is newly pushed, and what it does
  lda INPT4
  and INPT5
  and vFire
  asl                   ; carry: no button
  lda SWCHA
  and vSeen
  eor #$FF
  sta vSeen             ; a bit for each way that is pushed. With paddles some of them are buttons
  lda #0
  rol
  eor #1
  sta vFire
  lda vSeen
  and vPads
  and #$CC
  beq .none
  lda #1
  sta vFire
.none
  lda vPads
  eor #$FF
  and vSeen
  sta vSeen
  asl
  asl
  asl
  asl
  ora vSeen
  and #$C0
  ora vFire
  tay
  eor vPrev
  sty vPrev
  and vPrev
  sta vSeen
  lda SWCHB             ; RESET
  lsr
  bcc .leave
  lda vPage
  cmp #P_LEAVE
  bcs .rts
  lda vSeen
  lsr
  bcs .fire
  asl
  bmi .right
  asl
  bpl .rts
  lda #P_SUM            ; left: the medals again
  beq .to
.right
  lda vPage
  bne .rts
.code
  lda #0
  sta qStage
  lda #P_CODE
  bne .to
.fire
  lda vPads             ; with paddles a button turns the page
  beq .leave
  lda vPage
  beq .code
.leave
  lda #P_LEAVE
.to
  sta vPage
.rts
  rts

Order SUBROUTINE                   ; most points, then most golds
  ldx vCount
  dex
.i
  lda #0
  sta vAt
  stx vCmp
  ldy vCount
  dey
.j
  cpy vCmp
  beq .next
  lda vPoints,y
  cmp vPoints,x
  bcc .next
  bne .better
  lda vGolds,y
  cmp vGolds,x
  bcc .next
  bne .better
  cpy vCmp
  bcs .next
.better
  inc vAt
.next
  dey
  bpl .j
  ldy vAt
  stx vOrder,y
  dex
  bpl .i
  rts

; ---- the black picture before the first: the figures of the party go into the console's own memory
Starting SUBROUTINE
  lda #0
  sta WSYNC
  sta VBLANK            ; a black picture, but a picture, so that it starts on the same line as the others
  lda #242
  sta TIM64T
  ldx #15               ; medals and points
.m
  lda golds,x
  cpx #12
  bcs .p
  cmp #31
  bcc .fits
  lda #31
.p
  cmp #99
  bcc .fits
  lda #99
.fits
  sta vSave,x
  dex
  bpl .m
  ldx #3                ; who sat there
.s
  lda joined,x
  beq .nobody
  lda cpus,x
  beq .person
  lda #1
.person
  clc
  adc #1
.nobody
  sta vSeats,x
  dex
  bpl .s
  ldx #4
  lda four
  bne .four
  ldx #2
.four
  stx vCount
  lda mode
  sta vBoard
  lda bag
  sta vBoard+1
  lda many
  sta vBoard+2
  lda level
  sta vBoard+3
  lda pass
  beq .own
  lda #1
.own
  sta vBoard+4
  lda #0
  sta vMixHi
  sta vMixLo
  ldx bag
  cpx #YOURS
  bne .mixed
  lda mix               ; the first game is the highest bit
  sta rLast
  lda mix+1
  sta rLine
  ora mix
  bne .some
  lda #$FF              ; nothing in it: that is all of them
  sta rLast
  sta rLine
.some
  ldx #12
.b
  lsr rLine
  ror rLast
  rol vMixLo
  rol vMixHi
  dex
  bne .b
.mixed
  lda game
  sta vGames+1
  ldx #0
  stx vPlug
  lda ownm
  jsr .two
  lda quad
  jsr .two
  lda pads
  jsr .two
  lda rnd
  sta vChance+1
  lda #EDITION
  sta vChance+2
  lda #0
  sta vChance+3
  sta vChance+4
  sta vChance+5
  sta vPage             ; P_SUM
  jmp BlackDone
.two                    ; the left port and the right
  tax
  asl
  rol vPlug
  txa
  lsr
  rol vPlug
  rts

EClean SUBROUTINE                   ; nothing on the screen
  lda #0
  ldx #$2C-$04
.c
  sta NUSIZ0,x
  dex
  bpl .c
  rts

; ---- the black picture after the last: the extra memory is as it is when the console is switched on
Leaving SUBROUTINE
  lda #0
  sta WSYNC
  sta VBLANK
  lda #231
  sta TIM64T
  jsr EClean
  ldx #127
.x
  sta SCW,x
  dex
  bpl .x
  lda vPads             ; but the title must know at once which buttons are a paddle's, or one that is held down is a new press
  sta pads-WR
.w
  lda INTIM
  bne .w
  ldx #5
.g
  sta WSYNC
  dex
  bne .g
  lda #$82
  sta VBLANK
  lda #29
  sta TIM64T
  lda #1                ; whatever is held down now is not a new press on the title
  ldx #3
.n
  sta now,x
  dex
  bpl .n
  txs
  FARJ EndHome,3,N

; ---- the medals: ten rows of six pictures, 8 dots each. Each line of dots takes two lines of the screen
  MAC DRAW_LINE                    ; line {1} of a row's two
  sta WSYNC
  lda (rPtr+2),y
  sta GRP1              ; 8
  lda (rPtr+4),y
  sta GRP0              ; 16
  lda (rPtr+10),y
  sta rLast             ; 24
  lda (rPtr+8),y
  tax
  lda (rPtr+6),y
  ldy rLast             ; 39
  IF {1} == 1
  nop
  nop
  ELSE
  dec rLine
  ENDIF
  sta GRP1              ; 46 or 47: shows the third
  stx GRP0
  sty GRP1
  sta GRP0              ; 55 or 56
  ldy rLine
  ENDM

Summary SUBROUTINE
  lda #0
  sta WSYNC
  sta VBLANK
  sta COLUBK
  sta REFP0
  sta GRP0
  sta GRP1
  sta PF0
  sta PF1
  sta PF2
  sta CTRLPF
  sta HMCLR
  sta rRow
  lda #3
  sta NUSIZ0
  sta NUSIZ1
  lda #1
  sta WSYNC
  sta VDELP0
  sta VDELP1            ; 6
  lda #$F0              ; one to the right
  sta HMP0
  lda #0
  sta HMP0+1            ; 16
  ldx #4
.wait
  dex
  bne .wait             ; 37
  sta.w RESP0           ; 41
  sta RESP0+1
  sta WSYNC
  sta HMOVE
.row
  sta WSYNC
  ldy rRow
  lda RowGap,y
  sta TIM64T
  tya
  beq .head
  cmp #9
  beq .foot
  sec
  sbc #1
  lsr                   ; 0 to 3. No carry: the row with the name, or else the medals
  tax
  jmp .player
.head
  lda #WHITE
  sta COLUP0
  sta COLUP1
  ldy #R_Games
  ldx vGames
  lda vBoard
  beq .party
  ldy #R_Turns
  ldx vBoard+2
  lda LTurns,x
  tax
.party
  stx vAt
  jsr SetText
  lda vAt
  ldx #2
  jsr Number
  jmp .words
.foot
  lda #INK              ; what to do now
  sta COLUP0
  sta COLUP1
  ldy #R_Code
  lda vPads
  bne .say
  ldy #R_Right
  bit vTick
  bpl .say
  ldy #R_Title
.say
  jsr SetText
  jmp .words
.none
  ldy #R_None
  jsr SetText
  jmp .words
.player                 ; X = 0 to 3. When two play they are in the middle
  lda vCount
  cmp #4
  beq .all
  dex
  bmi .none
  cpx #2
  bcs .none
.all
  lda vOrder,x
  sta vAt
  tax
  lda EndInk,x
  sta COLUP1
  tay
  lda rRow
  lsr
  bcc .medals           ; an even row
  sty COLUP0
  txa
  clc
  adc #R_Lolly
  tay
  jsr SetText
  ldx vAt
  lda vPoints,x
  ldx #10
  jsr Number
  jmp .words
.medals
  lda #SILVER
  sta COLUP0
  ldy #R_Medals
  lda vCount
  cmp #4
  beq .three
  ldy #R_Two
.three
  jsr SetText
  ldx vAt
  lda vGolds,x
  ldx #2
  jsr Number
  ldx vAt
  lda vSilvers,x
  ldx #6
  jsr Number
  lda vCount
  cmp #4
  bne .words
  ldx vAt
  lda vBronzes,x
  ldx #10
  jsr Number
.words
  ldy #4
  sty rLine
.gap
  lda INTIM
  bne .gap
  lda (rPtr),y
  sta GRP0
  jmp .draw

  ALIGN 64
.draw
  DRAW_LINE 1
  lda (rPtr),y
  sta GRP0              ; 66
  DRAW_LINE 2
  bmi .drawn
  lda (rPtr),y
  sta GRP0
  jmp .draw
.drawn
  lda #0                ; it is off the picture by now
  sta GRP0
  sta GRP1
  sta GRP0
  inc rRow
  ldx rRow
  cpx #10
  beq .last
  jmp .row
.last
  lda #0
  sta VDELP0
  sta VDELP1
  ldx #SUM_END
.below
  sta WSYNC
  dex
  bne .below
  jmp EndDone
SUM_END = 8
RowGap                  ; in turns of the timer, 64 cycles each
  .byte 8,13,7,13,7,13,7,13,7,13
LTurns
  .byte 3,4,6,8
EndInk
  .byte RED,BLUE,GREEN,YELLOW

SetText SUBROUTINE                 ; Y = a line of words: six pictures one after another, never over the end of a page
  clc
  lda TextLo,y
  sta rPtr
  adc #5
  sta rPtr+2
  adc #5
  sta rPtr+4
  adc #5
  sta rPtr+6
  adc #5
  sta rPtr+8
  adc #5
  sta rPtr+10
  lda TextHi,y
  sta rPtr+1
  sta rPtr+3
  sta rPtr+5
  sta rPtr+7
  sta rPtr+9
  sta rPtr+11
  rts

Number SUBROUTINE                  ; A = 0 to 99, X = twice which picture
  ldy #>EndNum0
  cmp #50
  bcc .low
  ldy #>EndNum50
  sbc #50
.low
  sty rPtr+1,x
  sta rLast
  asl
  asl
  adc rLast
  sta rPtr,x
  rts

BlackDone SUBROUTINE               ; the end of a black picture
  lda INTIM
  bne BlackDone
  sta WSYNC
  sta WSYNC
  sta WSYNC
  jmp EndDone
