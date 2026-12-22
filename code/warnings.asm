INCLUDE "constants/hardware.inc"
INCLUDE "constants/hits.inc"

SECTION "Hit Warning Variables", HRAM

; Bank number of the hit table, or 0 if there are no more hits to warn the
; player about
hWarningBank:
    DS 1
; Position in the hit table of the next hit to warn the player about
hWarningPointer:
.low
    DS 1
.high
    DS 1
; Number of frames until that warning
hWarningDelay:
.low
    DS 1
.high
    DS 1

SECTION "Hit Warnings", ROM0

; Prepare to warn the player before every hit of a game
; @param    a   Number of frames before a hit that its warning comes
; @param    c   Bank number of hit table
; @param    hl  Pointer to hit table
WarningInit::
    ld      b, a
    ld      a, c
    ldh     [hWarningBank], a
    ld      [rROMB0], a
    inc     hl      ; Skip the game's hit keys
    call    ReadHitDelay
    ; Every warning comes this much earlier than its hit
    ld      a, e
    sub     a, b
    ldh     [hWarningDelay.low], a
    ld      a, d
    sbc     a, 0
    ldh     [hWarningDelay.high], a
    ; Restore the game's bank
    ldh     a, [hCurrentBank]
    ld      [rROMB0], a
    ret

; Count down to the next warning, in the same way as the engine does for
; hits. Must be called once per frame, after EngineUpdate.
; @return   a   Keys of the hit to warn the player about now, or 0
; @return   zf  Set if there is nothing to warn the player about
WarningUpdate::
    ldh     a, [hWarningBank]
    and     a, a
    ret     z
    ld      c, a
    
    ld      hl, hWarningDelay.low
    ld      a, [hl]
    dec     [hl]
    and     a, a
    jr      nz, .none
    ASSERT hWarningDelay.high == hWarningDelay.low + 1
    inc     l
    ld      a, [hl]
    dec     [hl]
    and     a, a
    jr      nz, .none
    
    ld      a, c
    ld      [rROMB0], a
    ld      hl, hWarningPointer
    ld      a, [hli]
    ld      h, [hl]
    ld      l, a
    ; Skip this hit's delay, which is already over
    inc     hl
    inc     hl
    ld      a, [hli]
    ld      b, a    ; Save hit keys
    call    ReadHitDelay
    ; Restore the game's bank
    ldh     a, [hCurrentBank]
    ld      [rROMB0], a
    ld      a, b
    and     a, a
    ret
.none
    xor     a, a
    ret

; @param    hl  Pointer to an entry in the hit table
; @return   de  Number of frames between the last hit and that one
ReadHitDelay:
    ld      a, l
    ldh     [hWarningPointer.low], a
    ld      a, h
    ldh     [hWarningPointer.high], a
    ld      a, [hli]
    ld      e, a
    ldh     [hWarningDelay.low], a
    ld      d, [hl]
    ld      a, d
    ldh     [hWarningDelay.high], a
    ASSERT HITS_END == 0
    ld      a, e
    and     a, a
    ret     nz
    ldh     [hWarningBank], a
    ret
