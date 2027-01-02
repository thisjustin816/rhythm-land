INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/whack-a-soul.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Speed Lines Actor Animation Data", ROMX

xActorSpeedLinesAnimation::
    animation SpeedLines

    ; Stream the first picture while still hidden, before the hammer
    ; lands and the soul and arm can both need new tiles in one frame.
    cel none, WHACK_SWING_TIME - 1
    set_tiles cel1, 4
    cel none, 1
    cel lines, 3
    FOR CEL, 2, 4 + 1
    set_tiles cel{d:CEL}, 4
    cel lines, 3
    ENDR
    DB ANIMATION_KILL_ACTOR

xActorSpeedLinesTiles::
    FOR CEL, 1, 4 + 1
.cel{d:CEL}
    INCBIN "res/whack-a-soul/speed-lines.obj.2bpp", (CEL - 1) * 4 * 16, 4 * 16
    ENDR

SECTION "Speed Lines Actor Meta-Sprite Data", ROMX

xActorSpeedLinesMetasprites::
    metasprite .lines
    metasprite .none

.lines
    obj 0, 0, $00, OAMF_PAL1
    obj 0, 8, $02, OAMF_PAL1
.none
    DB METASPRITE_END
