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
ShelfAt
  .byte $00,$01,$01,$01,$02,$02,$03,$03,$04,$04,$05,$05
ShelfA
  .byte $C0,$60,$0C,$01,$0C,$60,$30,$80,$30,$06,$03,$18
ShelfB
  .byte $00,$00,$00,$01,$00,$00,$00,$80,$00,$00,$00,$00
Shelf
  .byte $C0,$6D,$6D,$B0,$B6,$1B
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
MixP
  .byte $67,$DD,$4D,$34,$9A,$C8,$08,$65,$FE,$15,$EA,$75,$0C,$73,$D8,$36,$0D,$4A,$38,$C9,$90,$0B,$1B,$61,$B9,$15,$39,$2E,$13,$B9,$4D,$6C
  .byte $B3,$EF,$CB,$21,$15,$43,$9B,$29,$72,$7A,$EF,$95,$D3,$BF,$5F,$BD,$C5,$BD,$9A,$47,$61,$CD,$C9,$F5,$B7,$FA,$4A,$34,$B8,$42,$FE,$DD
  .byte $03,$0C,$23,$FF,$48,$09,$22,$BD,$66,$12,$12,$23,$96,$98,$09,$FC,$27,$25,$05,$2F,$31,$E5,$CC,$DA,$69,$D7,$16,$DB,$73,$7D,$61,$62
  .byte $CE,$A5,$B9,$CE,$BB,$45,$43,$75,$64,$10,$14,$14,$D9,$E3,$7E,$67,$A3,$3D,$EA,$8F,$DB,$9D,$3C,$B7,$86,$62,$A6,$01,$72,$F5,$CD,$43
  .byte $44,$34,$BA,$21,$7E,$C9,$1F,$DE,$29,$3D,$C4,$2E,$AF,$12,$0F,$DF,$8D,$71,$3C,$1D,$31,$52,$CE,$F6,$07,$59,$4A,$8A,$7F,$3A,$6E,$06
  .byte $68,$66,$C4,$2E,$6C,$FD,$9D,$4F,$31,$0A,$46,$6F,$1A,$E3,$47,$0E,$93,$91,$A0,$EB,$07,$09,$C2,$8B,$BB,$BC,$02,$D0,$CE,$62,$FB,$83
  .byte $A2,$32,$E0,$E7,$5E,$C5,$4B,$52,$5F,$B7,$20,$C8,$3B,$22,$9F,$21,$B3,$D1,$5F,$01,$82,$AA,$33,$37,$A5,$32,$1E,$8A,$48,$DF,$8E,$BB
  .byte $D6,$D3,$14,$CE,$7B,$45,$63,$03,$0D,$54,$5E,$F9,$0D,$12,$3A,$FD,$7D,$7B,$DB,$7A,$C9,$CB,$34,$EE,$56,$88,$D4,$F5,$9F,$06,$3C,$1F
