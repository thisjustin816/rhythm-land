INCLUDE "constants/hardware.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/games/battleship.inc"
INCLUDE "macros/actors.inc"

SECTION "Battleship Peeking Boat Actor Animation Data", ROMX

xActorBoatPeekAnimation::
    animation BoatPeek

    ; Gone when the real boat comes in at the same place
    cel peek1, BOAT_PEEK_TIME / 2
    cel peek2, BOAT_PEEK_TIME / 2
    DB ANIMATION_KILL_ACTOR

SECTION "Battleship Peeking Boat Actor Meta-Sprite Data", ROMX

xActorBoatPeekMetasprites::
    metasprite .peek1
    metasprite .peek2

; The bottom halves of the boat's entering cels, since the top halves are
; still above the screen
.peek1
    obj 24, 8, $3A, OAMF_PAL1
    obj 24, 16, $3C, OAMF_PAL1
    DB METASPRITE_END
.peek2
    obj 24, 8, $42, OAMF_PAL1
    obj 24, 16, $44, OAMF_PAL1
    DB METASPRITE_END
