; The QR code of a party: the other half of cart/end.inc, in a bank of its own.
; ---- the code. It is made while the screen is black, in three pictures or so. The code of an empty message is copied
; first. Then each byte of the message goes in, and each 1 in it turns one square over.
Code SUBROUTINE
  lda qStage
  bmi ShowCode
  sta WSYNC
  lda #0
  sta VBLANK
  lda #242
  sta TIM64T
.more
  lda INTIM
  cmp #NEED
  bcc CodeWait
  lda qStage
  bmi CodeWait
  jsr Piece
  jmp .more
CodeWait
  lda INTIM
  bne CodeWait
  ldx #3
.rest
  sta WSYNC
  dex
  bne .rest
  jmp CodeDone

ShowCode SUBROUTINE
  ldx #QUIET
  lda #WHITE
  sta WSYNC
  sta COLUBK
  lda #0
  sta VBLANK
  sta CTRLPF
  sta COLUPF
.above
  sta WSYNC
  dex
  bne .above
  ldy #QR_N-1
.square
  ldx #SQUARE
.line
  sta WSYNC
  lda #0
  sta PF0               ; 5: nothing at the left
  lda SCR,y
  sta PF1               ; 12
  lda SCR+29,y
  sta PF2               ; 19
  lda SCR+99,y
  nop
  nop
  nop
  sta PF0               ; 32: after the left side's has gone by
  lda SCR+58,y
  bit vTick
  sta PF1               ; 42
  lda SCR+99,y
  and #1
  sta PF2               ; 51
  dex
  bne .line             ; 56
  IF >.line != >*
  ECHO "the code's loop crosses a page"
  ERR
  ENDIF
  dey
  bpl .square
  sta WSYNC
  lda #0
  sta PF0
  sta PF1
  sta PF2
  ldx #QUIET+1
.below
  sta WSYNC
  dex
  bne .below
  jmp CodeDone

; One piece of the work: 0 gets things ready, 1 to 18 are two letters each, 19 is the last letter, and then the
; correction bytes, one at a time.
Piece SUBROUTINE
  ldx qStage
  inc qStage
  dex
  bpl .letters
  ldx #86
.copy
  lda QrBase,x
  sta SCW,x
  dex
  bpl .copy
  ldx #28
.copy2
  lda QrBase+87,x
  sta SCW+99,x
  dex
  bpl .copy2
  ldx #QR_EC-1
.start
  lda QrStart,x
  sta qEc,x
  dex
  bpl .start
  lda #0
  sta qAt
  sta qBits
  sta qCheck
  lda #QR_HEAD          ; what is in the byte so far, after a 1
  sta qByte
  lda #<QrPath
  sta qPtr
  lda #>QrPath
  sta qPtr+1
  rts
.letters
  cpx #18
  beq .last
  bcs .correct
  lda #QR_GAME          ; the first of them says which game it is
  cpx #0
  beq .game
  jsr Letter
.game
  sta qFirst
  jsr Letter
  ldx qFirst            ; 45 times the first, and the second: 11 bits
  clc
  adc QrTimesLo,x
  sta qLow
  lda QrTimesHi,x
  adc #0
  ldx #5
.up
  asl qLow
  rol
  dex
  bne .up
  sta qHigh
  ldy #11
  bne Emit
.last
  lda qCheck            ; alone: 6 bits. Then three noughts to end with
  asl
  asl
  sta qHigh
  lda #0
  sta qLow
  ldy #9
  bne Emit
.correct
  cpx #18+QR_EC         ; the last of them?
  bne .on
  lda #$80
  sta qStage
.on
  lda qEc-19,x
  jmp ETurn

Letter SUBROUTINE                  ; the next five bits of the report
  lda #0
  sta qLetter
  ldx #5
.bit
  lda qBits
  bne .have
  ldy qAt
  inc qAt
  lda.wy vSave,y
  sta qValue
  lda #8
  sec
  sbc QrBits,y
  sta qLast
  lda QrBits,y
  sta qBits
  ldy qLast
  beq .have
.left
  asl qValue
  dey
  bne .left
.have
  asl qValue
  rol qLetter
  dec qBits
  dex
  bne .bit
  lda qCheck
  asl
  asl
  adc qCheck            ; the carry is clear: under 32 each time
  clc
  adc qLetter
  and #31
  sta qCheck
  lda qLetter
  rts

Emit SUBROUTINE                    ; Y bits, from the top of qHigh and qLow
.bit
  asl qLow
  rol qHigh
  rol qByte             ; the 1 that was put in first comes out after eight
  bcc .on
  sty qCount
  lda qByte
  jsr CodeByte
  lda #1
  sta qByte
  ldy qCount
.on
  dey
  bne .bit
  rts

; A byte of the message: into the correction bytes, and then its squares. The correction bytes go down one, and what
; fell off is added times the generator.
CodeByte SUBROUTINE
  pha
  eor qEc
  beq .nothing
  tax
  lda QrLog,x
  sta qLast
  ldx #0
.r
  lda QrGen,x
  clc
  adc qLast
  adc #0                ; less 255, if it is over
  tay
  lda QrExp,y
  cpx #QR_EC-1
  beq .top
  eor qEc+1,x
  sta qEc,x
  inx
  bne .r
.nothing
  ldx #0
.z
  lda qEc+1,x
  sta qEc,x
  inx
  cpx #QR_EC-1
  bne .z
  lda #0
.top
  sta qEc+QR_EC-1
  pla
ETurn                               ; the squares of the byte in A
  sta qLast
  ldy #0
.t
  asl qLast
  bcc .no
  lda (qPtr),y
  tax
  iny
  lda (qPtr),y
  eor SCR,x
  sta SCW,x
  dey
.no
  iny
  iny
  cpy #16
  bne .t
  tya
  clc
  adc qPtr
  sta qPtr
  bcc .same
  inc qPtr+1
.same
  rts

CodeDone
  FARJ EndDone,11,O

  include "code.inc"
