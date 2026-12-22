INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/whack-a-soul.inc"
INCLUDE "constants/engine.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Soul Actor Animation Data", ROMX

xActorSoulAnimation::
    animation Soul, SOUL

    ; Shaking for a beat before coming up
    ASSERT WHACK_A_SOUL_BEAT % 4 == 0
    REPT WHACK_A_SOUL_BEAT / 4 / 2
    set_tiles celPeek1, 4
    cel soul, 4
    set_tiles celPeek2, 4
    cel soul, 4
    ENDR
    IF WHACK_A_SOUL_BEAT / 4 % 2 != 0
    set_tiles celPeek1, 4
    cel soul, 4
    ENDC
.up
    set_tiles celUp1, 4
    cel soul, SOUL_UP_TIME
.whole
    set_tiles celUp2, 4
    cel soul, WHACK_A_SOUL_BEAT + HIT_MISS_DELAY - SOUL_UP_TIME

    ; Got away
.down
    set_tiles celUp1, 4
    cel soul, 3
    set_tiles celPeek1, 4
    cel soul, 4
    DB ANIMATION_KILL_ACTOR
    DS 1    ; Cels are 2 bytes, so keep the next one aligned

    ; Whacked, from when the hammer lands
.whacked
    cel soul, WHACK_SWING_TIME - 1
    set_tiles celWhacked1, 4
    cel soul, 2
    set_tiles celWhacked2, 4
    cel soul, 5
    set_tiles celWhacked3, 4
    cel soul, 4
    set_tiles celWhacked4, 4
    cel soul, 4
    DB ANIMATION_KILL_ACTOR

    ASSERT (.whacked - xActorSoulAnimation) % 2 == 0
    def_cel .up, UP
    def_cel .whole, WHOLE
    def_cel .down, DOWN
    def_cel .whacked, WHACKED

xActorSoulTiles::
.celPeek1
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 0 * 4 * 16, 4 * 16
.celUp2
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 1 * 4 * 16, 4 * 16
.celWhacked1
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 2 * 4 * 16, 4 * 16
.celWhacked4
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 3 * 4 * 16, 4 * 16
.celPeek2
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 4 * 4 * 16, 4 * 16
.celUp1
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 5 * 4 * 16, 4 * 16
.celWhacked2
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 6 * 4 * 16, 4 * 16
.celWhacked3
    INCBIN "res/whack-a-soul/soul.obj.2bpp", 7 * 4 * 16, 4 * 16

SECTION "Soul Actor Meta-Sprite Data", ROMX

xActorSoulMetasprites::
    metasprite .soul

.soul
    obj 0, 0, $00, OAMF_PAL1
    obj 0, 8, $02, OAMF_PAL1
    DB METASPRITE_END
