; made by tools/cart_data.py; change it there
  ALIGN 256
Font
  .byte $00,$00,$00,$00,$00 ;  
  .byte $EE,$AA,$AA,$AA,$EE ; 0
  .byte $44,$CC,$44,$44,$EE ; 1
  .byte $EE,$22,$EE,$88,$EE ; 2
  .byte $EE,$22,$66,$22,$EE ; 3
  .byte $AA,$AA,$EE,$22,$22 ; 4
  .byte $EE,$88,$EE,$22,$EE ; 5
  .byte $EE,$88,$EE,$AA,$EE ; 6
  .byte $EE,$22,$22,$44,$44 ; 7
  .byte $EE,$AA,$EE,$AA,$EE ; 8
  .byte $EE,$AA,$EE,$22,$EE ; 9
  .byte $44,$AA,$EE,$AA,$AA ; A
  .byte $CC,$AA,$CC,$AA,$CC ; B
  .byte $66,$88,$88,$88,$66 ; C
  .byte $CC,$AA,$AA,$AA,$CC ; D
  .byte $EE,$88,$CC,$88,$EE ; E
  .byte $EE,$88,$CC,$88,$88 ; F
  .byte $66,$88,$AA,$AA,$66 ; G
  .byte $AA,$AA,$EE,$AA,$AA ; H
  .byte $EE,$44,$44,$44,$EE ; I
  .byte $22,$22,$22,$AA,$44 ; J
  .byte $AA,$AA,$CC,$AA,$AA ; K
  .byte $88,$88,$88,$88,$EE ; L
  .byte $AA,$EE,$EE,$AA,$AA ; M
  .byte $CC,$AA,$AA,$AA,$AA ; N
  .byte $44,$AA,$AA,$AA,$44 ; O
  .byte $CC,$AA,$CC,$88,$88 ; P
  .byte $CC,$AA,$CC,$AA,$AA ; R
  .byte $66,$88,$44,$22,$CC ; S
  .byte $EE,$44,$44,$44,$44 ; T
  .byte $AA,$AA,$AA,$AA,$EE ; U
  .byte $AA,$AA,$AA,$AA,$44 ; V
  .byte $AA,$AA,$EE,$EE,$AA ; W
  .byte $AA,$AA,$44,$AA,$AA ; X
  .byte $AA,$AA,$44,$44,$44 ; Y
  .byte $00,$00,$00,$00,$44 ; .
  .byte $44,$44,$44,$00,$44 ; !
  .byte $CC,$22,$44,$00,$44 ; ?
  .byte $33,$77,$77,$77,$33 ; *
  .byte $CC,$EE,$EE,$EE,$CC ; +
C_SPACE = 0
C_0 = 5
C_MEDAL = 190
  ALIGN 256
Msgs
M_Blank = 0
  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 
M_Press = 12
  .byte $00,$82,$87,$4B,$8C,$8C,$00,$50,$5F,$87,$4B,$00 ;  PRESS FIRE
M_Fire = 24
  .byte $00,$5A,$7D,$6E,$46,$00,$50,$5F,$87,$4B,$00,$00 ;  HOLD FIRE
M_Hidden = 36
  .byte $5A,$5F,$46,$46,$4B,$78,$00,$87,$7D,$96,$78,$46 ; HIDDEN ROUND
M_Over = 48
  .byte $46,$7D,$78,$91,$00,$55,$7D,$00,$7D,$9B,$4B,$87 ; DONT GO OVER
M_Holding = 60
  .byte $69,$4B,$4B,$82,$00,$5A,$7D,$6E,$46,$5F,$78,$55 ; KEEP HOLDING
M_Seconds = 72
  .byte $00,$00,$00,$00,$8C,$4B,$41,$7D,$78,$46,$8C,$00 ;     SECONDS
M_Lolly = 84
  .byte $6E,$7D,$6E,$6E,$AA,$00,$00,$00,$00,$00,$00,$00 ; LOLLY
M_Toffee = 96
  .byte $91,$7D,$50,$50,$4B,$4B,$00,$00,$00,$00,$00,$00 ; TOFFEE
M_LWins = 108
  .byte $00,$6E,$7D,$6E,$6E,$AA,$00,$A0,$5F,$78,$8C,$00 ;  LOLLY WINS
M_TWins = 120
  .byte $91,$7D,$50,$50,$4B,$4B,$00,$A0,$5F,$78,$8C,$00 ; TOFFEE WINS
M_Tie = 132
  .byte $00,$00,$00,$37,$00,$91,$5F,$4B,$00,$00,$00,$00 ;    A TIE
M_Nobody = 144
  .byte $00,$00,$00,$78,$7D,$3C,$7D,$46,$AA,$00,$00,$00 ;    NOBODY
M_Champ = 156
  .byte $00,$00,$41,$5A,$37,$73,$82,$5F,$7D,$78,$00,$00 ;   CHAMPION
M_Under = 168
  .byte $00,$00,$AF,$00,$00,$00,$96,$78,$46,$4B,$87,$00 ;   .   UNDER
M_OverBy = 180
  .byte $00,$00,$AF,$00,$00,$00,$7D,$9B,$4B,$87,$00,$00 ;   .   OVER
M_Exact = 192
  .byte $00,$00,$4B,$A5,$37,$41,$91,$6E,$AA,$B4,$00,$00 ;   EXACTLY!
M_Decide = 204
  .byte $00,$00,$46,$4B,$41,$5F,$46,$4B,$87,$00,$00,$00 ;   DECIDER
M_Outside = 216
  .byte $00,$00,$AF,$00,$00,$00,$7D,$96,$91,$B4,$00,$00 ;   .   OUT!
  ALIGN 256
LollyG ; feet first
  .byte $66,$24,$24,$18,$7E,$DB,$18,$3C,$7E,$C3,$BD,$FF,$DB,$DB,$7E,$3C
ToffeeG ; feet first
  .byte $66,$24,$24,$24,$81,$C3,$FF,$66,$5A,$7E,$5A,$5A,$FF,$C3,$81,$00
Logo0 ; last row first
  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
Logo1 ; last row first
  .byte $06,$09,$0A,$04,$0A,$09,$06,$00,$01,$01,$01,$01,$01,$01,$01
Logo2 ; last row first
  .byte $31,$30,$31,$B0,$F0,$70,$30,$00,$31,$B1,$B1,$B7,$B5,$B5,$37
Logo3 ; last row first
  .byte $60,$60,$60,$60,$70,$70,$60,$00,$70,$10,$10,$10,$10,$10,$70
Logo4 ; last row first
  .byte $DB,$DB,$CE,$C4,$CE,$DB,$DB,$00,$C8,$D0,$E0,$C0,$E0,$D0,$C8
Logo5 ; last row first
  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
LOGOROWS = 15
Hund ; sixtieths of a second to hundredths, as two digits
  .byte $00,$02,$03,$05,$07,$08,$10,$12,$13,$15,$17,$18,$20,$22,$23,$25,$27,$28,$30,$32,$33,$35,$37,$38,$40,$42,$43,$45,$47,$48,$50,$52,$53,$55,$57,$58,$60,$62,$63,$65,$67,$68,$70,$72,$73,$75,$77,$78,$80,$82,$83,$85,$87,$88,$90,$92,$93,$95,$97,$98
