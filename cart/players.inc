; made by tools/cart_data.py; change it there
Play0 ; feet first, then the colours, the sweet in a strip and the name
  .byte $66,$24,$24,$18,$7E,$DB,$18,$3C,$7E,$C3,$BD,$FF,$DB,$DB,$7E,$3C
  .byte RED,<StripL,RED,RED+4,M_Lolly,$42,$4A
Play1 ; feet first, then the colours, the sweet in a strip and the name
  .byte $66,$24,$24,$24,$81,$C3,$FF,$66,$5A,$7E,$5A,$5A,$FF,$C3,$81,$00
  .byte BLUE,<StripT,BLUE,BLUE+4,M_Toffee,$82,$8C
Play2 ; feet first, then the colours, the sweet in a strip and the name
  .byte $66,$24,$24,$3C,$3C,$BD,$BD,$FF,$7E,$3C,$66,$5A,$7E,$5A,$7E,$3C
  .byte GREEN,<StripJ,GREEN,GREEN+4,M_Jelly,$C2,$CA
Play3 ; feet first, then the colours, the sweet in a strip and the name
  .byte $66,$24,$24,$24,$FF,$FF,$00,$FF,$C3,$BD,$FF,$BD,$BD,$FF,$FF,$00
  .byte YELLOW,<StripA,YELLOW,YELLOW+4,M_Allsort,$14,$1E
Play4 ; nobody
  .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
  .byte SKY,<StripL+16,SKY,SKY,M_Blank,SKY,SKY
