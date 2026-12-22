; Created with Stephane Hockenhull's Game Boy Tracker

SECTION "Sound Effect Data", ROMX

SFX_Table::
    DW SFX1_CHNL0, 0, 0, SFX1_CHNL3
    DW SFX2_CHNL0, 0, 0, 0
    DW SFX3_CHNL0, 0, 0, 0
    DW 0, SFX4_CHNL1, 0, 0
    DW 0, 0, SFX5_CHNL2, 0
    DW 0, SFX6_CHNL1, 0, 0
    DW 0, SFX7_CHNL1, 0, 0
    DW SFX8_CHNL0, 0, 0, 0
    DW SFX9_CHNL0, 0, 0, 0
    DW 0, 0, 0, SFX10_CHNL3
    DW SFX11_CHNL0, 0, 0, 0
    DW SFX12_CHNL0, 0, 0, 0
    DW SFX13_CHNL0, 0, 0, 0
    DW SFX14_CHNL0, 0, 0, 0
    DW SFX15_CHNL0, 0, 0, 0
    DW 0, 0, 0, SFX16_CHNL3
    DW SFX17_CHNL0, 0, 0, 0
    DW SFX18_CHNL0, 0, 0, 0
    DW SFX19_CHNL0, 0, 0, 0
    DW SFX20_CHNL0, 0, 0, 0
    DW SFX21_CHNL0, 0, 0, SFX21_CHNL3
    DW 0, 0, 0, SFX22_CHNL3
    DW 0, 0, 0, SFX23_CHNL3

SFX1_CHNL0:
    DB $07, $0B, $1F
    DB $0A, $00, $05, $F3
    DB $04, $7E, $84, $00
    DB $01, $0A, $40, $00
    DB $01, $0A, $80, $00
    DB $01, $0A, $C0, $00
    DB $01, $0A, $80, $00
    DB $01, $0A, $40, $00
    DB $01, $0A, $00, $00
    DB $01, $0A, $40, $00
    DB $01, $0A, $80, $00
    DB $01, $0A, $C0, $00
    DB $01, $0A, $40, $00
    DB $01, $0A, $80, $00
    DB $01, $0A, $C0, $05
    DB $C0, $04, $FC, $80
    DB $00, $01, $0A, $80
    DB $00, $01, $0A, $40
    DB $00, $01, $0A, $00
    DB $00, $01, $0A, $40
    DB $00, $01, $05, $00
    DB $01, $80, $02
SFX1_CHNL3:
    DB $07, $0A, $5C
    DB $05, $F2, $01, $80
    DB $00, $01, $0A, $04
    DB $01, $80, $00, $01
    DB $0A, $32, $01, $80
    DB $00, $01, $0A, $4E
    DB $01, $80, $00, $01
    DB $0A, $34, $05, $F1
    DB $01, $80, $00, $01
    DB $05, $00, $00, $01
    DB $0A, $11, $05, $80
    DB $01, $80, $00, $01
    DB $05, $00, $01, $80
    DB $02
SFX2_CHNL0:
    DB $07, $0B, $17
    DB $0A, $00, $05, $F0
    DB $04, $3F, $86, $00
    DB $04, $0B, $08, $04
    DB $9C, $87, $00, $02
    DB $04, $1F, $87, $00
    DB $03, $0B, $1F, $04
    DB $2C, $87, $00, $0C
    DB $0B, $1D, $04, $B0
    DB $86, $00, $06, $05
    DB $00, $01, $80, $02
SFX3_CHNL0:
    DB $07, $0B, $17
    DB $0A, $00, $05, $F0
    DB $04, $1F, $87, $00
    DB $04, $0B, $08, $04
    DB $90, $87, $00, $14
    DB $0B, $1F, $04, $90
    DB $87, $00, $08, $0B
    DB $1C, $04, $1F, $87
    DB $00, $08, $05, $00
    DB $01, $80, $02
SFX4_CHNL1:
    DB $07, $0A, $40
    DB $05, $80, $04, $43
    DB $87, $00, $01, $05
    DB $00, $01, $80, $02
SFX5_CHNL2:
    DB $07, $05, $20
    DB $0A, $FF, $8A, $CF
    DB $FF, $FC, $A8, $88
    DB $88, $88, $86, $42
    DB $00, $02, $24, $68
    DB $AC, $CF, $01, $80
    DB $00, $01, $0A, $FF
    DB $79, $99, $97, $75
    DB $77, $77, $99, $99
    DB $99, $77, $77, $77
    DB $77, $75, $31, $01
    DB $01, $80, $00, $01
    DB $0A, $FF, $15, $79
    DB $B9, $75, $31, $11
    DB $37, $9B, $DD, $B9
    DB $75, $33, $35, $79
    DB $9B, $97, $01, $80
    DB $00, $01, $0A, $FF
    DB $75, $33, $35, $55
    DB $33, $11, $13, $57
    DB $9B, $BB, $97, $55
    DB $55, $57, $9D, $DF
    DB $01, $80, $00, $01
    DB $01, $80, $00, $0E
    DB $05, $40, $00, $09
    DB $05, $60, $00, $03
    DB $02
SFX6_CHNL1:
    DB $07, $0A, $80
    DB $05, $A1, $04, $AC
    DB $87, $00, $01, $0A
    DB $40, $00, $01, $05
    DB $00, $01, $80, $02
SFX7_CHNL1:
    DB $07, $0A, $80
    DB $05, $A7, $04, $58
    DB $87, $00, $02, $04
    DB $7A, $87, $00, $02
    DB $04, $90, $87, $00
    DB $02, $05, $97, $04
    DB $AC, $87, $00, $02
    DB $04, $BD, $87, $00
    DB $02, $04, $C8, $87
    DB $00, $02, $05, $87
    DB $04, $D6, $87, $00
    DB $02, $04, $58, $87
    DB $00, $02, $04, $7A
    DB $87, $00, $02, $05
    DB $77, $04, $90, $87
    DB $00, $02, $04, $AC
    DB $87, $00, $02, $04
    DB $BD, $87, $00, $02
    DB $05, $67, $04, $C8
    DB $87, $00, $02, $04
    DB $D6, $87, $00, $02
    DB $04, $58, $87, $00
    DB $02, $05, $57, $04
    DB $7A, $87, $00, $02
    DB $04, $90, $87, $00
    DB $02, $04, $AC, $87
    DB $00, $02, $05, $47
    DB $04, $BD, $87, $00
    DB $02, $04, $C8, $87
    DB $00, $02, $04, $D6
    DB $87, $00, $02, $05
    DB $37, $04, $58, $87
    DB $00, $02, $04, $7A
    DB $87, $00, $02, $04
    DB $90, $87, $00, $02
    DB $05, $27, $04, $AC
    DB $87, $00, $02, $04
    DB $BD, $87, $00, $02
    DB $04, $C8, $87, $00
    DB $02, $05, $17, $04
    DB $D6, $87, $02
SFX8_CHNL0:
    DB $07, $0B, $08
    DB $0A, $80, $05, $F1
    DB $04, $C2, $86, $00
    DB $01, $04, $04, $87
    DB $00, $01, $04, $2C
    DB $87, $00, $01, $04
    DB $61, $87, $00, $01
    DB $05, $00, $01, $80
    DB $02
SFX9_CHNL0:
    DB $07, $0B, $08
    DB $0A, $80, $05, $F1
    DB $04, $C2, $86, $00
    DB $01, $04, $04, $87
    DB $00, $01, $04, $2C
    DB $87, $00, $01, $04
    DB $61, $87, $00, $01
    DB $04, $82, $87, $00
    DB $01, $04, $96, $87
    DB $00, $01, $04, $B1
    DB $87, $00, $0C, $02
SFX10_CHNL3:
    DB $07, $0A, $5C
    DB $05, $F0, $01, $80
    DB $00, $01, $0A, $3F
    DB $01, $80, $00, $01
    DB $0A, $07, $01, $80
    DB $00, $01, $0A, $33
    DB $05, $E2, $01, $80
    DB $00, $12, $02

; Not made with the tracker: two short notes that say which side a boat is
; coming from by their pitch, and by where they are in stereo
; Left: C6, C6
SFX11_CHNL0:
    DB $09, $0B, $08, $0A
    DB $40, $05, $C1, $04
    DB $83, $87, $00, $04
    DB $05, $C1, $04, $83
    DB $87, $00, $04, $00
    DB $04, $05, $00, $01
    DB $80, $02
; Right: G6, G6
SFX12_CHNL0:
    DB $08, $0B, $08, $0A
    DB $40, $05, $C1, $04
    DB $AC, $87, $00, $04
    DB $05, $C1, $04, $AC
    DB $87, $00, $04, $00
    DB $04, $05, $00, $01
    DB $80, $02
; Both: C6, G6
SFX13_CHNL0:
    DB $07, $0B, $08, $0A
    DB $40, $05, $C1, $04
    DB $83, $87, $00, $04
    DB $05, $C1, $04, $AC
    DB $87, $00, $04, $00
    DB $04, $05, $00, $01
    DB $80, $02

; An OK flip: the first half of the Perfect flip's rise, without its ring
SFX14_CHNL0:
    DB $07, $0B, $08, $0A
    DB $80, $05, $F1, $04
    DB $C2, $86, $00, $02
    DB $04, $04, $87, $00
    DB $04, $05, $00, $01
    DB $80, $02
; A Bad flip: a low fall instead of a rise
SFX15_CHNL0:
    DB $07, $0B, $08, $0A
    DB $80, $05, $F2, $04
    DB $C2, $86, $00, $02
    DB $04, $0B, $86, $00
    DB $02, $04, $D7, $84
    DB $00, $02, $04, $63
    DB $83, $00, $0A, $05
    DB $00, $01, $80, $02
; A kitchen timer's ring before each flip. The noise channel's short pattern
; makes a pitch, here going between about C7 and C8, which stands out from the
; sizzling that the music plays on that channel all the time.
SFX16_CHNL3:
    DB $07, $0A, $09, $05
    DB $A3, $01, $80, $00
    DB $02, $0A, $08, $05
    DB $A3, $01, $80, $00
    DB $02, $0A, $09, $05
    DB $A3, $01, $80, $00
    DB $02, $0A, $08, $05
    DB $A3, $01, $80, $00
    DB $02, $0A, $09, $05
    DB $92, $01, $80, $00
    DB $06, $05, $00, $01
    DB $80, $02

; A soul's two notes, one when it peeks out of its hole and one an octave
; higher when it comes up. Like the boats' notes, the pitch and the place in
; stereo say which side it's on.
; Far: A5, A6
SFX17_CHNL0:
    DB $09, $0B, $08, $0A, $80
    DB $05, $A1, $04, $6B, $87, $00, 8
    DB $05, $00, $01, $80, $02
SFX19_CHNL0:
    DB $09, $0B, $08, $0A, $80
    DB $05, $C1, $04, $B6, $87, $00, 8
    DB $05, $00, $01, $80, $02
; Near: E6, E7
SFX18_CHNL0:
    DB $08, $0B, $08, $0A, $80
    DB $05, $A1, $04, $9D, $87, $00, 8
    DB $05, $00, $01, $80, $02
SFX20_CHNL0:
    DB $08, $0B, $08, $0A, $80
    DB $05, $C1, $04, $CE, $87, $00, 8
    DB $05, $00, $01, $80, $02

; A Perfect whack: the hammer's thud, and a ring over it
SFX21_CHNL0:
    DB $07, $0B, $08, $0A, $80
    DB $05, $E1, $04, $06, $87, $00, 2
    DB $05, $E1, $04, $39, $87, $00, 2
    DB $05, $E1, $04, $6B, $87, $00, 2
    DB $05, $E1, $04, $B6, $87, $00, 8
    DB $05, $00, $01, $80, $02
SFX21_CHNL3:
    DB $07, $0A, $5C, $05, $F1, $01, $80, $00, 2
    DB $0A, $44, $05, $C1, $01, $80, $00, 8
    DB $05, $00, $01, $80, $02
; An OK whack: only a duller thud
SFX22_CHNL3:
    DB $07, $0A, $64, $05, $C1, $01, $80, $00, 8
    DB $05, $00, $01, $80, $02
; A swing at nothing
SFX23_CHNL3:
    DB $07, $0A, $24, $05, $61, $01, $80, $00, 2
    DB $0A, $14, $05, $51, $01, $80, $00, 4
    DB $05, $00, $01, $80, $02
