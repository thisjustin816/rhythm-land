INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/whack-a-soul.inc"
INCLUDE "constants/hits.inc"
INCLUDE "macros/hits.inc"

DEF MUSIC_SPEED EQU MUSIC_WHACK_A_SOUL_SPEED

; Hits on the same side have to be at least 2 beats apart, since a soul
; takes that long to come out of its hole

SECTION "Whack-a-Soul Game Hit Table", ROMX

xHitTableWhackASoul::
    ; Game's hit keys
    ; Any direction works for the far side, all combined into Left
    DB PADF_LEFT | PADF_A

    ; Section A
    hit 40, PADF_A
    hit 16, PADF_LEFT
    hit 16, PADF_A
    hit 16, PADF_LEFT
    hit 16, PADF_A
    hit 4, PADF_LEFT
    hit 12, PADF_LEFT
    hit 16, PADF_A
    hit 4, PADF_LEFT
    hit 12, PADF_LEFT
    hit 4, PADF_A
    ; Section B
    hit 12, PADF_A
    hit 2, PADF_LEFT
    hit 14, PADF_LEFT
    hit 16, PADF_LEFT
    hit 2, PADF_A
    hit 14, PADF_A
    hit 16, PADF_A
    hit 2, PADF_LEFT
    hit 14, PADF_LEFT
    hit 2, PADF_A
    hit 14, PADF_A
    hit 4, PADF_LEFT
    hit 12, PADF_A
    hit 2, PADF_LEFT
    ; Section A again
    hit 14, PADF_A
    hit 8, PADF_LEFT
    hit 8, PADF_A
    hit 8, PADF_LEFT
    hit 8, PADF_A
    hit 8, PADF_LEFT
    hit 8, PADF_A
    hit 2, PADF_LEFT
    hit 14, PADF_LEFT
    hit 2, PADF_A
    hit 14, PADF_A
    hit 4, PADF_LEFT
    hit 12, PADF_LEFT
    hit 4, PADF_A
    hit 12, PADF_A
    hit 2, PADF_LEFT
    ; Section B again
    hit 14, PADF_A
    hit 4, PADF_LEFT
    hit 4, PADF_A
    hit 4, PADF_LEFT
    hit 4, PADF_A
    hit 16, PADF_LEFT
    hit 2, PADF_A
    hit 14, PADF_A
    hit 2, PADF_LEFT
    hit 14, PADF_A
    hit 4, PADF_LEFT
    hit 4, PADF_A
    hit 4, PADF_LEFT
    hit 4, PADF_A
    hit 16, PADF_LEFT
    hit 2, PADF_A
    hit 14, PADF_A
    hit 2, PADF_LEFT
    ; Ending
    hit 14, PADF_A

    DB HITS_END

; The first section and the ending
xHitTableWhackASoulPractice::
    DB PADF_LEFT | PADF_A

    REDEF FIRST_HIT = 1
    ; Section A
    hit 40, PADF_A
    hit 16, PADF_LEFT
    hit 16, PADF_A
    hit 16, PADF_LEFT
    hit 16, PADF_A
    hit 4, PADF_LEFT
    hit 12, PADF_LEFT
    hit 16, PADF_A
    hit 4, PADF_LEFT
    hit 12, PADF_LEFT
    hit 4, PADF_A
    ; Ending
    hit 12, PADF_A

    DB HITS_END
