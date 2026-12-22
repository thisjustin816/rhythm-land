INCLUDE "constants/hardware.inc"
INCLUDE "constants/screens.inc"
INCLUDE "constants/how-to.inc"

SECTION "Practice Variables", HRAM

; Whether the current game is only practice, or how it went
; See constants/how-to.inc for possible values
hPracticeState::
    DS 1
; Game that the How To Play screen is about
hHowToGame::
    DS 1

SECTION "Select Practice Data", ROM0

; Choose between the data for the whole game and for only practice
; @param    hl  Pointer to the data for the whole game
; @param    de  Pointer to the data for practice, in the same bank
; @return   hl  Pointer to the one to use
; @return   de  Same as hl
; a and bc are preserved
SelectPracticeData::
    push    af
    ldh     a, [hPracticeState]
    ASSERT PRACTICE_ON == 1
    dec     a
    jr      nz, .whole
    ld      h, d
    ld      l, e
.whole
    ld      d, h
    ld      e, l
    pop     af
    ret

SECTION "Game Over", ROM0

; Leave a game that has ended, for the rating screen or, after practice,
; for the How To Play screen
GameOver::
    ldh     a, [hPracticeState]
    ASSERT PRACTICE_ON == 1
    dec     a
    ld      a, SCREEN_RATING
    jp      nz, TransitionStart
    
    ; Missed or Bad = Total - Perfects - OKs
    ldh     a, [hHitPerfectCount]
    ld      b, a
    ldh     a, [hHitOKCount]
    add     a, b
    ld      b, a
    ldh     a, [hHitKeyTotal]
    sub     a, b
    cp      a, PRACTICE_MAX_MISSES
    ld      a, PRACTICE_PASSED
    jr      c, .passed
    ASSERT PRACTICE_FAILED == PRACTICE_PASSED + 1
    inc     a
.passed
    ldh     [hPracticeState], a
    ld      a, SCREEN_HOW_TO
    jp      TransitionStart

SECTION "Quit Practice", ROM0

; Go back to the How To Play screen if this is only practice
QuitPractice::
    ldh     a, [hPracticeState]
    ASSERT PRACTICE_ON == 1
    dec     a
    ret     nz
    ASSERT PRACTICE_OFF == 0
    ldh     [hPracticeState], a
    call    Music_Pause
    call    SFX_Stop
    ld      a, SCREEN_HOW_TO
    jp      Pause.quitTo
