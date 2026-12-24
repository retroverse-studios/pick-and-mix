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
  .byte $44,$AA,$AA,$EE,$66 ; Q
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
C_MEDAL = 195
  ALIGN 256
  .byte 0
Shapes ; last line first, with gaps between so a shape can sit higher or lower in its row
  .byte $00,$00,$00,$00,$00,$00,$82,$82,$C6,$C6,$6C,$7C,$7C,$38,$38,$7C,$7C,$FE,$FE,$38,$38,$10,$10,$10
  .byte $00,$00,$00,$00,$00,$00,$30,$30,$78,$78,$FC,$FC,$FC,$FC,$FC,$FC,$BC,$BC,$DC,$FC,$78,$78,$30,$30
  .byte $00,$00,$00,$00,$00,$00,$FE,$FE,$FE,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$FE,$FE,$FE
  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
ShapeLo ; a gap, star, ball, square
  .byte <[Shapes-1+72],<[Shapes-1+0],<[Shapes-1+24],<[Shapes-1+48]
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
Msgs
M_Blank = 0
  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 
M_Press = 1
  .byte $00,$82,$8C,$4B,$91,$91,$00,$50,$5F,$8C,$4B,$00 ;  PRESS FIRE
M_Fire = 2
  .byte $00,$5A,$7D,$6E,$46,$00,$50,$5F,$8C,$4B,$00,$00 ;  HOLD FIRE
M_Hidden = 3
  .byte $5A,$5F,$46,$46,$4B,$78,$00,$8C,$7D,$9B,$78,$46 ; HIDDEN ROUND
M_Over = 4
  .byte $46,$7D,$78,$96,$00,$55,$7D,$00,$7D,$A0,$4B,$8C ; DONT GO OVER
M_Holding = 5
  .byte $69,$4B,$4B,$82,$00,$5A,$7D,$6E,$46,$5F,$78,$55 ; KEEP HOLDING
M_Seconds = 6
  .byte $00,$00,$00,$00,$91,$4B,$41,$7D,$78,$46,$91,$00 ;     SECONDS
M_Lolly = 7
  .byte $6E,$7D,$6E,$6E,$AF,$00,$00,$00,$00,$00,$00,$00 ; LOLLY
M_Toffee = 8
  .byte $96,$7D,$50,$50,$4B,$4B,$00,$00,$00,$00,$00,$00 ; TOFFEE
M_LWins = 9
  .byte $00,$6E,$7D,$6E,$6E,$AF,$00,$A5,$5F,$78,$91,$00 ;  LOLLY WINS
M_TWins = 10
  .byte $96,$7D,$50,$50,$4B,$4B,$00,$A5,$5F,$78,$91,$00 ; TOFFEE WINS
M_Tie = 11
  .byte $00,$00,$00,$37,$00,$96,$5F,$4B,$00,$00,$00,$00 ;    A TIE
M_Nobody = 12
  .byte $00,$00,$00,$78,$7D,$3C,$7D,$46,$AF,$00,$00,$00 ;    NOBODY
M_Champ = 13
  .byte $00,$00,$41,$5A,$37,$73,$82,$5F,$7D,$78,$00,$00 ;   CHAMPION
M_Under = 14
  .byte $00,$00,$B4,$00,$00,$00,$9B,$78,$46,$4B,$8C,$00 ;   .   UNDER
M_OverBy = 15
  .byte $00,$00,$B4,$00,$00,$00,$7D,$A0,$4B,$8C,$00,$00 ;   .   OVER
M_Exact = 16
  .byte $00,$00,$4B,$AA,$37,$41,$96,$6E,$AF,$B9,$00,$00 ;   EXACTLY!
M_Decide = 17
  .byte $00,$00,$46,$4B,$41,$5F,$46,$4B,$8C,$00,$00,$00 ;   DECIDER
M_Outside = 18
  .byte $00,$00,$B4,$00,$00,$00,$7D,$9B,$96,$B9,$00,$00 ;   .   OUT!
M_All = 19
  .byte $00,$37,$6E,$6E,$00,$55,$37,$73,$4B,$91,$00,$00 ;  ALL GAMES
M_HoldIt = 20
  .byte $00,$00,$5A,$7D,$6E,$46,$00,$5F,$96,$00,$00,$00 ;   HOLD IT
M_HowQ = 21
  .byte $00,$5A,$7D,$A5,$00,$73,$37,$78,$AF,$BE,$00,$00 ;  HOW MANY?
M_How = 22
  .byte $00,$00,$5A,$7D,$A5,$00,$73,$37,$78,$AF,$00,$00 ;   HOW MANY
M_Watch = 23
  .byte $00,$A5,$37,$96,$41,$5A,$00,$96,$5A,$4B,$73,$00 ;  WATCH THEM
M_Tap = 24
  .byte $00,$00,$96,$37,$82,$00,$50,$5F,$8C,$4B,$00,$00 ;   TAP FIRE
M_AskStar = 25
  .byte $00,$00,$00,$91,$96,$37,$8C,$91,$BE,$00,$00,$00 ;    STARS?
M_AskBall = 26
  .byte $00,$00,$00,$3C,$37,$6E,$6E,$91,$BE,$00,$00,$00 ;    BALLS?
M_AskSquare = 27
  .byte $00,$00,$91,$87,$9B,$37,$8C,$4B,$91,$BE,$00,$00 ;   SQUARES?
M_Easy = 28
  .byte $00,$00,$00,$00,$4B,$37,$91,$AF,$00,$00,$00,$00 ;     EASY
M_Normal = 29
  .byte $00,$00,$00,$78,$7D,$8C,$73,$37,$6E,$00,$00,$00 ;    NORMAL
M_Hard = 30
  .byte $00,$00,$00,$00,$5A,$37,$8C,$46,$00,$00,$00,$00 ;     HARD
M_Hot = 31
  .byte $00,$5A,$7D,$96,$00,$82,$7D,$96,$37,$96,$7D,$00 ;  HOT POTATO
M_Pass = 32
  .byte $50,$5F,$8C,$4B,$00,$96,$7D,$00,$82,$37,$91,$91 ; FIRE TO PASS
M_Bang = 33
  .byte $00,$00,$00,$3C,$37,$78,$55,$B9,$00,$00,$00,$00 ;    BANG!
M_CStar = 34
  .byte $00,$00,$00,$91,$96,$37,$8C,$91,$00,$00,$00,$00 ;    STARS
M_CBall = 35
  .byte $00,$00,$00,$3C,$37,$6E,$6E,$91,$00,$00,$00,$00 ;    BALLS
M_CSquare = 36
  .byte $00,$00,$00,$91,$87,$9B,$37,$8C,$4B,$91,$00,$00 ;    SQUARES
M_Shoot = 37
  .byte $00,$91,$5A,$7D,$7D,$96,$00,$7D,$9B,$96,$00,$00 ;  SHOOT OUT
M_Wait = 38
  .byte $A5,$37,$5F,$96,$00,$50,$7D,$8C,$00,$5F,$96,$00 ; WAIT FOR IT
M_Now = 39
  .byte $00,$00,$00,$50,$5F,$8C,$4B,$B9,$00,$00,$00,$00 ;    FIRE!
M_Early = 40
  .byte $00,$96,$7D,$7D,$00,$4B,$37,$8C,$6E,$AF,$00,$00 ;  TOO EARLY
M_Duck = 41
  .byte $00,$46,$9B,$41,$69,$00,$91,$5A,$7D,$7D,$96,$00 ;  DUCK SHOOT
M_Colour = 42
  .byte $AF,$7D,$9B,$8C,$00,$41,$7D,$6E,$7D,$9B,$8C,$00 ; YOUR COLOUR
M_Sack = 43
  .byte $00,$5A,$37,$41,$69,$AF,$00,$91,$37,$41,$69,$00 ;  HACKY SACK
M_Kick = 44
  .byte $50,$5F,$8C,$4B,$00,$96,$7D,$00,$69,$5F,$41,$69 ; FIRE TO KICK
M_Catch = 45
  .byte $00,$00,$00,$41,$37,$96,$41,$5A,$00,$00,$00,$00 ;    CATCH
M_Dodge = 46
  .byte $46,$7D,$46,$55,$4B,$00,$3C,$8C,$5F,$41,$69,$91 ; DODGE BRICKS
M_Sweets = 47
  .byte $00,$00,$00,$91,$A5,$4B,$4B,$96,$91,$00,$00,$00 ;    SWEETS
M_Stack = 48
  .byte $00,$00,$00,$91,$96,$37,$41,$69,$00,$00,$00,$00 ;    STACK
M_Drop = 49
  .byte $50,$5F,$8C,$4B,$00,$96,$7D,$00,$46,$8C,$7D,$82 ; FIRE TO DROP
M_Blocks = 50
  .byte $00,$00,$00,$3C,$6E,$7D,$41,$69,$91,$00,$00,$00 ;    BLOCKS
M_Copy = 51
  .byte $00,$00,$41,$7D,$82,$AF,$00,$73,$4B,$00,$00,$00 ;   COPY ME
M_Push = 52
  .byte $82,$9B,$91,$5A,$00,$96,$7D,$00,$41,$7D,$82,$AF ; PUSH TO COPY
M_Tunes = 53
  .byte $00,$00,$00,$00,$96,$9B,$78,$4B,$91,$00,$00,$00 ;     TUNES
M_Ducks = 54
  .byte $00,$00,$00,$00,$46,$9B,$41,$69,$91,$00,$00,$00 ;     DUCKS
M_Kicks = 55
  .byte $00,$00,$00,$00,$69,$5F,$41,$69,$91,$00,$00,$00 ;     KICKS
M_Bangs = 56
  .byte $05,$00,$00,$3C,$37,$78,$55,$91,$00,$00,$05,$00 ; 0  BANGS  0
M_Wins = 57
  .byte $05,$00,$00,$00,$A5,$5F,$78,$91,$00,$00,$05,$00 ; 0   WINS  0
MsgLo
  .byte <[Msgs+0]
  .byte <[Msgs+12]
  .byte <[Msgs+24]
  .byte <[Msgs+36]
  .byte <[Msgs+48]
  .byte <[Msgs+60]
  .byte <[Msgs+72]
  .byte <[Msgs+84]
  .byte <[Msgs+96]
  .byte <[Msgs+108]
  .byte <[Msgs+120]
  .byte <[Msgs+132]
  .byte <[Msgs+144]
  .byte <[Msgs+156]
  .byte <[Msgs+168]
  .byte <[Msgs+180]
  .byte <[Msgs+192]
  .byte <[Msgs+204]
  .byte <[Msgs+216]
  .byte <[Msgs+228]
  .byte <[Msgs+240]
  .byte <[Msgs+252]
  .byte <[Msgs+264]
  .byte <[Msgs+276]
  .byte <[Msgs+288]
  .byte <[Msgs+300]
  .byte <[Msgs+312]
  .byte <[Msgs+324]
  .byte <[Msgs+336]
  .byte <[Msgs+348]
  .byte <[Msgs+360]
  .byte <[Msgs+372]
  .byte <[Msgs+384]
  .byte <[Msgs+396]
  .byte <[Msgs+408]
  .byte <[Msgs+420]
  .byte <[Msgs+432]
  .byte <[Msgs+444]
  .byte <[Msgs+456]
  .byte <[Msgs+468]
  .byte <[Msgs+480]
  .byte <[Msgs+492]
  .byte <[Msgs+504]
  .byte <[Msgs+516]
  .byte <[Msgs+528]
  .byte <[Msgs+540]
  .byte <[Msgs+552]
  .byte <[Msgs+564]
  .byte <[Msgs+576]
  .byte <[Msgs+588]
  .byte <[Msgs+600]
  .byte <[Msgs+612]
  .byte <[Msgs+624]
  .byte <[Msgs+636]
  .byte <[Msgs+648]
  .byte <[Msgs+660]
  .byte <[Msgs+672]
  .byte <[Msgs+684]
MsgHi
  .byte >[Msgs+0]
  .byte >[Msgs+12]
  .byte >[Msgs+24]
  .byte >[Msgs+36]
  .byte >[Msgs+48]
  .byte >[Msgs+60]
  .byte >[Msgs+72]
  .byte >[Msgs+84]
  .byte >[Msgs+96]
  .byte >[Msgs+108]
  .byte >[Msgs+120]
  .byte >[Msgs+132]
  .byte >[Msgs+144]
  .byte >[Msgs+156]
  .byte >[Msgs+168]
  .byte >[Msgs+180]
  .byte >[Msgs+192]
  .byte >[Msgs+204]
  .byte >[Msgs+216]
  .byte >[Msgs+228]
  .byte >[Msgs+240]
  .byte >[Msgs+252]
  .byte >[Msgs+264]
  .byte >[Msgs+276]
  .byte >[Msgs+288]
  .byte >[Msgs+300]
  .byte >[Msgs+312]
  .byte >[Msgs+324]
  .byte >[Msgs+336]
  .byte >[Msgs+348]
  .byte >[Msgs+360]
  .byte >[Msgs+372]
  .byte >[Msgs+384]
  .byte >[Msgs+396]
  .byte >[Msgs+408]
  .byte >[Msgs+420]
  .byte >[Msgs+432]
  .byte >[Msgs+444]
  .byte >[Msgs+456]
  .byte >[Msgs+468]
  .byte >[Msgs+480]
  .byte >[Msgs+492]
  .byte >[Msgs+504]
  .byte >[Msgs+516]
  .byte >[Msgs+528]
  .byte >[Msgs+540]
  .byte >[Msgs+552]
  .byte >[Msgs+564]
  .byte >[Msgs+576]
  .byte >[Msgs+588]
  .byte >[Msgs+600]
  .byte >[Msgs+612]
  .byte >[Msgs+624]
  .byte >[Msgs+636]
  .byte >[Msgs+648]
  .byte >[Msgs+660]
  .byte >[Msgs+672]
  .byte >[Msgs+684]
MixP
  .byte $67,$DD,$4D,$34,$9A,$C8,$08,$65,$FE,$15,$EA,$75,$0C,$73,$D8,$36,$0D,$4A,$38,$C9,$90,$0B,$1B,$61,$B9,$15,$39,$2E,$13,$B9,$4D,$6C
  .byte $B3,$EF,$CB,$21,$15,$43,$9B,$29,$72,$7A,$EF,$95,$D3,$BF,$5F,$BD,$C5,$BD,$9A,$47,$61,$CD,$C9,$F5,$B7,$FA,$4A,$34,$B8,$42,$FE,$DD
  .byte $03,$0C,$23,$FF,$48,$09,$22,$BD,$66,$12,$12,$23,$96,$98,$09,$FC,$27,$25,$05,$2F,$31,$E5,$CC,$DA,$69,$D7,$16,$DB,$73,$7D,$61,$62
  .byte $CE,$A5,$B9,$CE,$BB,$45,$43,$75,$64,$10,$14,$14,$D9,$E3,$7E,$67,$A3,$3D,$EA,$8F,$DB,$9D,$3C,$B7,$86,$62,$A6,$01,$72,$F5,$CD,$43
  .byte $44,$34,$BA,$21,$7E,$C9,$1F,$DE,$29,$3D,$C4,$2E,$AF,$12,$0F,$DF,$8D,$71,$3C,$1D,$31,$52,$CE,$F6,$07,$59,$4A,$8A,$7F,$3A,$6E,$06
  .byte $68,$66,$C4,$2E,$6C,$FD,$9D,$4F,$31,$0A,$46,$6F,$1A,$E3,$47,$0E,$93,$91,$A0,$EB,$07,$09,$C2,$8B,$BB,$BC,$02,$D0,$CE,$62,$FB,$83
  .byte $A2,$32,$E0,$E7,$5E,$C5,$4B,$52,$5F,$B7,$20,$C8,$3B,$22,$9F,$21,$B3,$D1,$5F,$01,$82,$AA,$33,$37,$A5,$32,$1E,$8A,$48,$DF,$8E,$BB
  .byte $D6,$D3,$14,$CE,$7B,$45,$63,$03,$0D,$54,$5E,$F9,$0D,$12,$3A,$FD,$7D,$7B,$DB,$7A,$C9,$CB,$34,$EE,$56,$88,$D4,$F5,$9F,$06,$3C,$1F
