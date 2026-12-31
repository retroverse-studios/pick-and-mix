; made by tools/cart_data.py; change it there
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
M_Jelly = 11
  .byte $64,$4B,$6E,$6E,$AF,$00,$00,$00,$00,$00,$00,$00 ; JELLY
M_Allsort = 12
  .byte $37,$6E,$6E,$91,$7D,$8C,$96,$00,$00,$00,$00,$00 ; ALLSORT
M_JWins = 13
  .byte $00,$64,$4B,$6E,$6E,$AF,$00,$A5,$5F,$78,$91,$00 ;  JELLY WINS
M_AWins = 14
  .byte $37,$6E,$6E,$91,$7D,$8C,$96,$00,$A5,$5F,$78,$91 ; ALLSORT WINS
M_Share = 15
  .byte $9B,$82,$00,$96,$7D,$00,$91,$5A,$37,$8C,$4B,$00 ; UP TO SHARE
M_OwnJoy = 16
  .byte $7D,$A5,$78,$00,$64,$7D,$AF,$91,$96,$5F,$41,$69 ; OWN JOYSTICK
M_OneJoy = 17
  .byte $7D,$78,$4B,$00,$64,$7D,$AF,$91,$96,$5F,$41,$69 ; ONE JOYSTICK
M_Party = 18
  .byte $00,$00,$00,$00,$82,$37,$8C,$96,$AF,$00,$00,$00 ;     PARTY
M_Board = 19
  .byte $00,$00,$00,$00,$3C,$7D,$37,$8C,$46,$00,$00,$00 ;     BOARD
M_Alone = 20
  .byte $00,$00,$00,$37,$6E,$7D,$78,$4B,$00,$00,$00,$00 ;    ALONE
M_Duel = 21
  .byte $00,$00,$00,$00,$46,$9B,$4B,$6E,$00,$00,$00,$00 ;     DUEL
M_Every = 22
  .byte $00,$00,$4B,$A0,$4B,$8C,$AF,$7D,$78,$4B,$00,$00 ;   EVERYONE
M_Rival = 23
  .byte $82,$5F,$41,$69,$00,$37,$00,$8C,$5F,$A0,$37,$6E ; PICK A RIVAL
M_Pts3 = 24
  .byte $00,$00,$14,$00,$82,$7D,$5F,$78,$96,$91,$00,$00 ;   3 POINTS
M_Pts0 = 25
  .byte $00,$78,$7D,$00,$82,$7D,$5F,$78,$96,$91,$00,$00 ;  NO POINTS
M_Pts1 = 26
  .byte $37,$00,$82,$7D,$5F,$78,$96,$00,$4B,$37,$41,$5A ; A POINT EACH
M_Next = 27
  .byte $00,$78,$4B,$AA,$96,$00,$82,$37,$5F,$8C,$00,$00 ;  NEXT PAIR
M_Bangs4 = 28
  .byte $00,$00,$00,$3C,$37,$78,$55,$91,$00,$00,$00,$00 ;    BANGS
M_Draw4 = 29
  .byte $00,$00,$00,$82,$7D,$5F,$78,$96,$91,$00,$00,$00 ;    POINTS
M_Tie = 30
  .byte $00,$00,$00,$37,$00,$96,$5F,$4B,$00,$00,$00,$00 ;    A TIE
M_Nobody = 31
  .byte $00,$00,$00,$78,$7D,$3C,$7D,$46,$AF,$00,$00,$00 ;    NOBODY
M_Champ = 32
  .byte $00,$00,$41,$5A,$37,$73,$82,$5F,$7D,$78,$00,$00 ;   CHAMPION
M_Right = 33
  .byte $00,$82,$9B,$91,$5A,$00,$8C,$5F,$55,$5A,$96,$00 ;  PUSH RIGHT
M_Under = 34
  .byte $00,$00,$B4,$00,$00,$00,$9B,$78,$46,$4B,$8C,$00 ;   .   UNDER
M_OverBy = 35
  .byte $00,$00,$B4,$00,$00,$00,$7D,$A0,$4B,$8C,$00,$00 ;   .   OVER
M_Exact = 36
  .byte $00,$00,$4B,$AA,$37,$41,$96,$6E,$AF,$B9,$00,$00 ;   EXACTLY!
M_Decide = 37
  .byte $00,$00,$46,$4B,$41,$5F,$46,$4B,$8C,$00,$00,$00 ;   DECIDER
M_Outside = 38
  .byte $00,$00,$B4,$00,$00,$00,$7D,$9B,$96,$B9,$00,$00 ;   .   OUT!
M_All = 39
  .byte $00,$00,$37,$91,$91,$7D,$8C,$96,$4B,$46,$00,$00 ;   ASSORTED
M_OneB = 40
  .byte $00,$7D,$78,$4B,$00,$3C,$9B,$96,$96,$7D,$78,$00 ;  ONE BUTTON
M_Heads = 41
  .byte $00,$00,$00,$5A,$4B,$37,$46,$91,$00,$00,$00,$00 ;    HEADS
M_Hands = 42
  .byte $00,$00,$00,$5A,$37,$78,$46,$91,$00,$00,$00,$00 ;    HANDS
M_Games = 43
  .byte $00,$00,$00,$00,$00,$55,$37,$73,$4B,$91,$00,$00 ;      GAMES
M_Turns = 44
  .byte $00,$00,$00,$00,$00,$96,$9B,$8C,$78,$91,$00,$00 ;      TURNS
M_Mix = 45
  .byte $00,$00,$AF,$7D,$9B,$8C,$00,$73,$5F,$AA,$00,$00 ;   YOUR MIX
M_Fill = 46
  .byte $AF,$7D,$9B,$8C,$00,$73,$5F,$AA,$00,$00,$00,$00 ; YOUR MIX
M_Done = 47
  .byte $00,$00,$00,$00,$46,$7D,$78,$4B,$00,$00,$00,$00 ;     DONE
M_HoldIt = 48
  .byte $00,$00,$5A,$7D,$6E,$46,$00,$5F,$96,$00,$00,$00 ;   HOLD IT
M_HowQ = 49
  .byte $00,$5A,$7D,$A5,$00,$73,$37,$78,$AF,$BE,$00,$00 ;  HOW MANY?
M_How = 50
  .byte $00,$00,$5A,$7D,$A5,$00,$73,$37,$78,$AF,$00,$00 ;   HOW MANY
M_Watch = 51
  .byte $00,$A5,$37,$96,$41,$5A,$00,$96,$5A,$4B,$73,$00 ;  WATCH THEM
M_Tap = 52
  .byte $00,$00,$96,$37,$82,$00,$50,$5F,$8C,$4B,$00,$00 ;   TAP FIRE
M_AskStar = 53
  .byte $00,$00,$00,$91,$96,$37,$8C,$91,$BE,$00,$00,$00 ;    STARS?
M_AskBall = 54
  .byte $00,$00,$00,$3C,$37,$6E,$6E,$91,$BE,$00,$00,$00 ;    BALLS?
M_AskSquare = 55
  .byte $00,$00,$91,$87,$9B,$37,$8C,$4B,$91,$BE,$00,$00 ;   SQUARES?
M_Easy = 56
  .byte $00,$00,$00,$00,$4B,$37,$91,$AF,$00,$00,$00,$00 ;     EASY
M_Normal = 57
  .byte $00,$00,$00,$78,$7D,$8C,$73,$37,$6E,$00,$00,$00 ;    NORMAL
M_Hard = 58
  .byte $00,$00,$00,$00,$5A,$37,$8C,$46,$00,$00,$00,$00 ;     HARD
M_Hot = 59
  .byte $00,$5A,$7D,$96,$00,$82,$7D,$96,$37,$96,$7D,$00 ;  HOT POTATO
M_Pass = 60
  .byte $50,$5F,$8C,$4B,$00,$96,$7D,$00,$82,$37,$91,$91 ; FIRE TO PASS
M_Bang = 61
  .byte $00,$00,$00,$3C,$37,$78,$55,$B9,$00,$00,$00,$00 ;    BANG!
M_CStar = 62
  .byte $00,$00,$00,$91,$96,$37,$8C,$91,$00,$00,$00,$00 ;    STARS
M_CBall = 63
  .byte $00,$00,$00,$3C,$37,$6E,$6E,$91,$00,$00,$00,$00 ;    BALLS
M_CSquare = 64
  .byte $00,$00,$00,$91,$87,$9B,$37,$8C,$4B,$91,$00,$00 ;    SQUARES
M_Shoot = 65
  .byte $00,$91,$5A,$7D,$7D,$96,$00,$7D,$9B,$96,$00,$00 ;  SHOOT OUT
M_Wait = 66
  .byte $A5,$37,$5F,$96,$00,$50,$7D,$8C,$00,$5F,$96,$00 ; WAIT FOR IT
M_Now = 67
  .byte $00,$00,$00,$50,$5F,$8C,$4B,$B9,$00,$00,$00,$00 ;    FIRE!
M_Early = 68
  .byte $00,$96,$7D,$7D,$00,$4B,$37,$8C,$6E,$AF,$00,$00 ;  TOO EARLY
M_Duck = 69
  .byte $00,$46,$9B,$41,$69,$00,$91,$5A,$7D,$7D,$96,$00 ;  DUCK SHOOT
M_Colour = 70
  .byte $AF,$7D,$9B,$8C,$00,$41,$7D,$6E,$7D,$9B,$8C,$00 ; YOUR COLOUR
M_Sack = 71
  .byte $00,$5A,$37,$41,$69,$AF,$00,$91,$37,$41,$69,$00 ;  HACKY SACK
M_Kick = 72
  .byte $50,$5F,$8C,$4B,$00,$96,$7D,$00,$69,$5F,$41,$69 ; FIRE TO KICK
M_Catch = 73
  .byte $00,$00,$00,$41,$37,$96,$41,$5A,$00,$00,$00,$00 ;    CATCH
M_Dodge = 74
  .byte $46,$7D,$46,$55,$4B,$00,$3C,$8C,$5F,$41,$69,$91 ; DODGE BRICKS
M_Sweets = 75
  .byte $00,$00,$00,$91,$A5,$4B,$4B,$96,$91,$00,$00,$00 ;    SWEETS
M_Stack = 76
  .byte $00,$00,$00,$91,$96,$37,$41,$69,$00,$00,$00,$00 ;    STACK
M_Drop = 77
  .byte $50,$5F,$8C,$4B,$00,$96,$7D,$00,$46,$8C,$7D,$82 ; FIRE TO DROP
M_Blocks = 78
  .byte $00,$00,$00,$3C,$6E,$7D,$41,$69,$91,$00,$00,$00 ;    BLOCKS
M_Copy = 79
  .byte $00,$00,$41,$7D,$82,$AF,$00,$73,$4B,$00,$00,$00 ;   COPY ME
M_Push = 80
  .byte $82,$9B,$91,$5A,$00,$96,$7D,$00,$41,$7D,$82,$AF ; PUSH TO COPY
M_Tunes = 81
  .byte $00,$00,$00,$00,$96,$9B,$78,$4B,$91,$00,$00,$00 ;     TUNES
M_Doors = 82
  .byte $91,$4B,$41,$8C,$4B,$96,$00,$46,$7D,$7D,$8C,$91 ; SECRET DOORS
M_Pick = 83
  .byte $00,$96,$37,$82,$00,$96,$7D,$00,$82,$5F,$41,$69 ;  TAP TO PICK
M_Points = 84
  .byte $00,$00,$00,$82,$7D,$5F,$78,$96,$91,$00,$00,$00 ;    POINTS
M_Jars = 85
  .byte $37,$6E,$6E,$00,$96,$7D,$55,$4B,$96,$5A,$4B,$8C ; ALL TOGETHER
M_Pour = 86
  .byte $5A,$7D,$6E,$46,$00,$96,$7D,$00,$82,$7D,$9B,$8C ; HOLD TO POUR
M_Outbid = 87
  .byte $00,$00,$00,$7D,$9B,$96,$3C,$5F,$46,$00,$00,$00 ;    OUTBID
M_Tip = 88
  .byte $00,$5F,$96,$00,$96,$5F,$82,$82,$4B,$46,$B9,$00 ;  IT TIPPED!
M_Swt4 = 89
  .byte $00,$00,$00,$00,$91,$A5,$4B,$4B,$96,$91,$00,$00 ;     SWEETS
M_ToWin = 90
  .byte $00,$00,$00,$00,$96,$7D,$00,$A5,$5F,$78,$00,$00 ;     TO WIN
M_Sticks = 91
  .byte $00,$91,$96,$5F,$41,$69,$91,$00,$7D,$78,$6E,$AF ;  STICKS ONLY
M_GLolly = 92
  .byte $00,$00,$00,$6E,$7D,$6E,$6E,$AF,$00,$00,$00,$00 ;    LOLLY
M_GToffee = 93
  .byte $00,$00,$00,$96,$7D,$50,$50,$4B,$4B,$00,$00,$00 ;    TOFFEE
M_GJelly = 94
  .byte $00,$00,$00,$64,$4B,$6E,$6E,$AF,$00,$00,$00,$00 ;    JELLY
M_GAllsort = 95
  .byte $00,$00,$37,$6E,$6E,$91,$7D,$8C,$96,$00,$00,$00 ;   ALLSORT
M_Bids = 96
  .byte $00,$00,$00,$00,$00,$BE,$00,$00,$00,$00,$00,$00 ;      ?      
M_Ducks = 97
  .byte $00,$00,$00,$00,$46,$9B,$41,$69,$91,$00,$00,$00 ;     DUCKS
M_Kicks = 98
  .byte $00,$00,$00,$00,$69,$5F,$41,$69,$91,$00,$00,$00 ;     KICKS
M_Bangs = 99
  .byte $05,$00,$00,$3C,$37,$78,$55,$91,$00,$00,$05,$00 ; 0  BANGS  0
M_Wins = 100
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
  .byte <[Msgs+696]
  .byte <[Msgs+708]
  .byte <[Msgs+720]
  .byte <[Msgs+732]
  .byte <[Msgs+744]
  .byte <[Msgs+756]
  .byte <[Msgs+768]
  .byte <[Msgs+780]
  .byte <[Msgs+792]
  .byte <[Msgs+804]
  .byte <[Msgs+816]
  .byte <[Msgs+828]
  .byte <[Msgs+840]
  .byte <[Msgs+852]
  .byte <[Msgs+864]
  .byte <[Msgs+876]
  .byte <[Msgs+888]
  .byte <[Msgs+900]
  .byte <[Msgs+912]
  .byte <[Msgs+924]
  .byte <[Msgs+936]
  .byte <[Msgs+948]
  .byte <[Msgs+960]
  .byte <[Msgs+972]
  .byte <[Msgs+984]
  .byte <[Msgs+996]
  .byte <[Msgs+1008]
  .byte <[Msgs+1020]
  .byte <[Msgs+1032]
  .byte <[Msgs+1044]
  .byte <[Msgs+1056]
  .byte <[Msgs+1068]
  .byte <[Msgs+1080]
  .byte <[Msgs+1092]
  .byte <[Msgs+1104]
  .byte <[Msgs+1116]
  .byte <[Msgs+1128]
  .byte <[Msgs+1140]
  .byte <[Msgs+1152]
  .byte <[Msgs+1164]
  .byte <[Msgs+1176]
  .byte <[Msgs+1188]
  .byte <[Msgs+1200]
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
  .byte >[Msgs+696]
  .byte >[Msgs+708]
  .byte >[Msgs+720]
  .byte >[Msgs+732]
  .byte >[Msgs+744]
  .byte >[Msgs+756]
  .byte >[Msgs+768]
  .byte >[Msgs+780]
  .byte >[Msgs+792]
  .byte >[Msgs+804]
  .byte >[Msgs+816]
  .byte >[Msgs+828]
  .byte >[Msgs+840]
  .byte >[Msgs+852]
  .byte >[Msgs+864]
  .byte >[Msgs+876]
  .byte >[Msgs+888]
  .byte >[Msgs+900]
  .byte >[Msgs+912]
  .byte >[Msgs+924]
  .byte >[Msgs+936]
  .byte >[Msgs+948]
  .byte >[Msgs+960]
  .byte >[Msgs+972]
  .byte >[Msgs+984]
  .byte >[Msgs+996]
  .byte >[Msgs+1008]
  .byte >[Msgs+1020]
  .byte >[Msgs+1032]
  .byte >[Msgs+1044]
  .byte >[Msgs+1056]
  .byte >[Msgs+1068]
  .byte >[Msgs+1080]
  .byte >[Msgs+1092]
  .byte >[Msgs+1104]
  .byte >[Msgs+1116]
  .byte >[Msgs+1128]
  .byte >[Msgs+1140]
  .byte >[Msgs+1152]
  .byte >[Msgs+1164]
  .byte >[Msgs+1176]
  .byte >[Msgs+1188]
  .byte >[Msgs+1200]
