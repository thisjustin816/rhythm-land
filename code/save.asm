INCLUDE "constants/hardware.inc"
INCLUDE "constants/rating.inc"
INCLUDE "constants/screens.inc"

SECTION "Save Data", ROM0

; Erase the save data if its check value is wrong, which it is when the
; cartridge has never been played
; @return   de  16-bit check value of save data
InitSave::
    ld      a, CART_SRAM_ENABLE
    ld      [rRAMG], a
    
    call    CalcSaveCheck
    ld      hl, sCheck
    ld      a, e
    cp      a, [hl]
    jr      nz, .badSave
    ASSERT HIGH(sCheck.high) == HIGH(sCheck.low)
    inc     l
    ld      a, d
    cp      a, [hl]
    jr      z, DisableSRAM
    
.badSave
    ld      hl, sSaveData
    ld      c, sSaveDataEnd - sSaveData
    ASSERT BEST_RATING_NONE == 0
    xor     a, a
    rst     MemsetSmall
    
    ; Fall-through

; @return   de  16-bit check value of save data
UpdateSaveCheck:
    call    CalcSaveCheck
    ld      hl, sCheck
    ld      a, e
    ld      [hli], a
    ld      [hl], d
    
    ; Fall-through

DisableSRAM:
    ASSERT CART_SRAM_DISABLE == 0
    xor     a, a
    ld      [rRAMG], a
    ret

; Save a game's rating if it's better than the best one so far
; @param    a   Game ID
; @param    b   Rating type ID
SaveRating::
    add     a, LOW(sBestRatingTable)
    ld      l, a
    ASSERT HIGH(sBestRatingTable.end - 1) == HIGH(sBestRatingTable)
    ld      h, HIGH(sBestRatingTable)
    
    ld      a, CART_SRAM_ENABLE
    ld      [rRAMG], a
    
    ASSERT BEST_RATING_BAD == RATING_BAD + 1
    ld      a, b
    inc     a
    cp      a, [hl]
    jr      c, DisableSRAM
    jr      z, DisableSRAM
    ld      [hl], a
    jr      UpdateSaveCheck

; @param    a   Game ID
; @return   a   Best rating ID
GetBestRating::
    add     a, LOW(sBestRatingTable)
    ld      l, a
    ASSERT HIGH(sBestRatingTable.end - 1) == HIGH(sBestRatingTable)
    ld      h, HIGH(sBestRatingTable)
    
    ld      a, CART_SRAM_ENABLE
    ld      [rRAMG], a
    ld      l, [hl]
    ASSERT CART_SRAM_DISABLE == 0
    xor     a, a
    ld      [rRAMG], a
    ld      a, l
    ret

; @return   de  16-bit check value of save data
CalcSaveCheck:
    ld      hl, sSaveData
    ld      de, 0
    ld      c, sSaveDataEnd - sSaveData
.loop
    ; Add [hl] to de << 1
    ld      a, e
    ; de <<= 1
    add     a, a
    rl      d
    ; de += [hl]
    add     a, [hl]
    ASSERT HIGH(sSaveDataEnd - 1) == HIGH(sSaveData)
    inc     l
    ld      e, a
    adc     a, d
    sub     a, e
    ; Introduce some sort of address dependancy (this is why it's not a
    ; "checksum")
    xor     a, l
    ld      d, a
    
    dec     c
    jr      nz, .loop
    ret

SECTION "Save Data Check Value", SRAM[_SRAM]

sCheck:
.low
    DS 1
.high
    DS 1

SECTION "Saved Ratings", SRAM[_SRAM + 2]

sSaveData:

; Best rating of each game, a BEST_RATING_* value
sBestRatingTable:
    DS GAME_COUNT
.end

sSaveDataEnd:
