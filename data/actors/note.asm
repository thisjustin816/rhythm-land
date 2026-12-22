INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/seagull-serenade.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Seagull Serenade Note Actor Animation Data", ROMX

xActorNoteAnimation::
    animation Note, NOTE

    set_tiles 16
.quarter
    REPT NOTE_TIME / (NOTE_CEL_TIME * 2)
    cel quarter1, NOTE_CEL_TIME
    cel quarter2, NOTE_CEL_TIME
    ENDR
    DB ANIMATION_KILL_ACTOR, 0

.eighth
    REPT NOTE_TIME / (NOTE_CEL_TIME * 2)
    cel eighth1, NOTE_CEL_TIME
    cel eighth2, NOTE_CEL_TIME
    ENDR
    DB ANIMATION_KILL_ACTOR, 0

.beamed
    REPT NOTE_TIME / (NOTE_CEL_TIME * 2)
    cel beamed1, NOTE_CEL_TIME
    cel beamed2, NOTE_CEL_TIME
    ENDR
    DB ANIMATION_KILL_ACTOR, 0

.half
    REPT NOTE_TIME / (NOTE_CEL_TIME * 2)
    cel half1, NOTE_CEL_TIME
    cel half2, NOTE_CEL_TIME
    ENDR
    DB ANIMATION_KILL_ACTOR, 0

    ; Cel constant definitions
    def_cel .quarter, QUARTER
    def_cel .eighth, EIGHTH
    def_cel .beamed, BEAMED
    def_cel .half, HALF

xActorNoteTiles:
    INCBIN "res/seagull-serenade/music-notes.obj.2bpp"
    ASSERT @ - xActorNoteTiles == 16 * 16

SECTION "Seagull Serenade Note Actor Meta-Sprite Data", ROMX

xActorNoteMetasprites::
    metasprite .quarter1
    metasprite .quarter2
    metasprite .eighth1
    metasprite .eighth2
    metasprite .beamed1
    metasprite .beamed2
    metasprite .half1
    metasprite .half2

.quarter1
    obj 0, 0, $00, 0
    DB METASPRITE_END
.quarter2
    obj 0, 0, $02, 0
    DB METASPRITE_END
.eighth1
    obj 0, 0, $04, 0
    DB METASPRITE_END
.eighth2
    obj 0, 0, $06, 0
    DB METASPRITE_END
.beamed1
    obj 0, 0, $08, 0
    DB METASPRITE_END
.beamed2
    obj 0, 0, $0A, 0
    DB METASPRITE_END
.half1
    obj 0, 0, $0C, 0
    DB METASPRITE_END
.half2
    obj 0, 0, $0E, 0
    DB METASPRITE_END
