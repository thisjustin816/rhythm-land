INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/seagull-serenade.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Seagull Serenade Anger Actor Animation Data", ROMX

xActorAngerAnimation::
    animation Anger

    set_tiles 10
    REPT ANGER_TIME / (ANGER_CEL_TIME * 6)
    cel anger1, ANGER_CEL_TIME
    cel anger2, ANGER_CEL_TIME
    cel anger3, ANGER_CEL_TIME
    cel anger4, ANGER_CEL_TIME
    cel anger5, ANGER_CEL_TIME
    cel anger6, ANGER_CEL_TIME
    ENDR
    DB ANIMATION_KILL_ACTOR

xActorAngerTiles:
    INCBIN "res/seagull-serenade/angry.obj.2bpp"
    ASSERT @ - xActorAngerTiles == 10 * 16

SECTION "Seagull Serenade Anger Actor Meta-Sprite Data", ROMX

; Anger over the heads of seagulls 1 and 2, and sweat beside the player's
; This is all one actor because there are only enough reserved tiles for 8
xActorAngerMetasprites::
    metasprite .anger1
    metasprite .anger2
    metasprite .anger3
    metasprite .anger4
    metasprite .anger5
    metasprite .anger6

.anger1
    obj ANGER_1_Y, ANGER_1_X, $00, 0
    obj ANGER_2_Y, ANGER_2_X, $00, 0
    obj SWEAT_Y, SWEAT_X, $06, 0
    DB METASPRITE_END
.anger2
    obj ANGER_1_Y, ANGER_1_X, $02, 0
    obj ANGER_2_Y, ANGER_2_X, $02, 0
    obj SWEAT_Y, SWEAT_X, $08, 0
    DB METASPRITE_END
.anger3
    obj ANGER_1_Y, ANGER_1_X, $04, 0
    obj ANGER_2_Y, ANGER_2_X, $04, 0
    obj SWEAT_Y, SWEAT_X, $06, 0
    DB METASPRITE_END
.anger4
    obj ANGER_1_Y, ANGER_1_X, $00, 0
    obj ANGER_2_Y, ANGER_2_X, $00, 0
    obj SWEAT_Y, SWEAT_X, $08, 0
    DB METASPRITE_END
.anger5
    obj ANGER_1_Y, ANGER_1_X, $02, 0
    obj ANGER_2_Y, ANGER_2_X, $02, 0
    obj SWEAT_Y, SWEAT_X, $06, 0
    DB METASPRITE_END
.anger6
    obj ANGER_1_Y, ANGER_1_X, $04, 0
    obj ANGER_2_Y, ANGER_2_X, $04, 0
    obj SWEAT_Y, SWEAT_X, $08, 0
    DB METASPRITE_END
