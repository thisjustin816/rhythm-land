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

MACRO soul_tiles
    FOR half, 0, 2
        INCBIN "res/whack-a-soul/soul.obj.2bpp", (\1 * 2 + half) * 32 + SOUL_PAD * 2, 32 - SOUL_PAD * 2
        DS SOUL_PAD * 2, 0
    ENDR
ENDM

xActorSoulTiles::
.celPeek1
    soul_tiles 0
.celUp2
    soul_tiles 1
.celWhacked1
    soul_tiles 2
.celWhacked4
    soul_tiles 3
.celPeek2
    soul_tiles 4
.celUp1
    soul_tiles 5
.celWhacked2
    soul_tiles 6
.celWhacked3
    soul_tiles 7

SECTION "Soul Actor Meta-Sprite Data", ROMX

xActorSoulMetasprites::
    metasprite .soul

.soul
    obj SOUL_PAD, 0, $00, OAMF_PAL1
    obj SOUL_PAD, 8, $02, OAMF_PAL1
    DB METASPRITE_END
