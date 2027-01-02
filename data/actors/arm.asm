INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/whack-a-soul.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Whack-a-Soul Arm Actor Animation Data", ROMX

xActorArmAnimation::
    animation Arm, ARM

.idle
    set_tiles idle, 12
    cel idle, ANIMATION_DURATION_FOREVER

    ; Before and after the game
.stand
    set_tiles stand, 10
    cel stand, ANIMATION_DURATION_FOREVER
.raise
    set_tiles near7, 12
    cel near7, 6
    override_end .idle

    ; The hammer lands WHACK_SWING_TIME frames after the swing starts
.near
    set_tiles near2, 14
    cel near2, 1
    set_tiles near3, 14
    cel near3, WHACK_SWING_TIME - 1
    set_tiles near4, 14
    cel near4, 8
    set_tiles near5, 14
    cel near5, 4
    set_tiles near6, 14
    cel near6, 4
    set_tiles near7, 12
    cel near7, 4
    override_end .idle
.far
    set_tiles far1, 14
    cel far1, 1
    set_tiles far2, 14
    cel far2, 1
    set_tiles far3, 16
    cel far3, WHACK_SWING_TIME - 2
    set_tiles far4, 14
    cel far4, 8
    set_tiles far5, 14
    cel far5, 4
    set_tiles far6, 14
    cel far6, 4
    set_tiles far7, 14
    cel far7, 4
    override_end .idle

    def_cel .stand, STAND
    def_cel .raise, RAISE
    def_cel .near, NEAR
    def_cel .far, FAR

; One row of 8 objects for each cel
; Each argument after the pose number shifts one object's transparent
; padding. Move the object origin by the same amount below. This opens
; rows for the previous soul during its late window without moving ink.
MACRO swing_tiles
    DEF swing_offset = \1 * 256
    SHIFT
    REPT _NARG
        IF (\1) < 0
            DS -(\1) * 2, 0
            INCBIN "res/whack-a-soul/arm.obj.2bpp", swing_offset, 32 + (\1) * 2
        ELSE
            INCBIN "res/whack-a-soul/arm.obj.2bpp", swing_offset + (\1) * 2, 32 - (\1) * 2
            DS (\1) * 2, 0
        ENDC
        REDEF swing_offset = swing_offset + 32
        SHIFT
    ENDR
    PURGE swing_offset
ENDM

xActorArmTiles::
.stand
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 0 * 16 * 16, 10 * 16
.idle
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 1 * 16 * 16, 12 * 16
.near1
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 2 * 16 * 16, 14 * 16
.near2
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 3 * 16 * 16, 14 * 16
.near3
    swing_tiles 4, 0, -4, 7, 0, -4, 0, 7
.near4
    swing_tiles 5, 0, -4, 0, -6, 0, 6, 6
.near5
    swing_tiles 6, 0, 0, 7, 5, 5, 0, 6
.near6
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 7 * 16 * 16, 14 * 16
.near7
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 8 * 16 * 16, 12 * 16
.far1
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 9 * 16 * 16, 14 * 16
.far2
    swing_tiles 10, 0, 0, 0, 0, 0, 0, -4
.far3
    swing_tiles 11, 0, 0, 0, 0, -5, 0, 0, 0
.far4
    swing_tiles 12, 0, -4, 6, -6, 0, 0, 6
.far5
    swing_tiles 13, 0, -4, 7, -5, 0, 0, 6
.far6
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 14 * 16 * 16, 14 * 16
.far7
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 15 * 16 * 16, 14 * 16
.far8
    INCBIN "res/whack-a-soul/arm.obj.2bpp", 16 * 16 * 16, 12 * 16

SECTION "Whack-a-Soul Arm Actor Meta-Sprite Data", ROMX

; The artist's positions, which are on the screen instead of relative to
; anything, with some moved by a pixel to match the animation in
; "Whack a soul background.aseprite"
xActorArmMetasprites::
    metasprite .stand
    metasprite .idle
    metasprite .near1
    metasprite .near2
    metasprite .near3
    metasprite .near4
    metasprite .near5
    metasprite .near6
    metasprite .near7
    metasprite .far1
    metasprite .far2
    metasprite .far3
    metasprite .far4
    metasprite .far5
    metasprite .far6
    metasprite .far7
    metasprite .far8

.stand
    obj 57, 75, 0, 0
    obj 69, 75, 2, 0
    obj 77, 67, 4, 0
    obj 77, 75, 6, 0
    obj 78, 76, 8, 0
    DB METASPRITE_END
.idle
    obj 56, 73, 0, 0
    obj 57, 65, 2, 0
    obj 57, 73, 4, 0
    obj 44, 65, 6, 0
    obj 45, 73, 8, 0
    obj 49, 64, 10, 0
    DB METASPRITE_END
.near1
    obj 55, 67, 0, 0
    obj 55, 75, 2, 0
    obj 56, 61, 4, 0
    obj 56, 69, 6, 0
    obj 45, 57, 8, 0
    obj 45, 65, 10, 0
    obj 50, 57, 12, 0
    DB METASPRITE_END
.near2
    obj 57, 71, 0, 0
    obj 52, 75, 2, 0
    obj 61, 60, 4, 0
    obj 61, 68, 6, 0
    obj 49, 52, 8, 0
    obj 49, 60, 10, 0
    obj 56, 55, 12, 0
    DB METASPRITE_END
.near3
    obj 56, 68, 0, 0
    obj 56 - 4, 76, 2, 0
    obj 63 + 7, 57, 4, 0
    obj 63, 65, 6, 0
    obj 59 - 4, 45, 8, 0
    obj 59, 53, 10, 0
    obj 63 + 7, 53, 12, 0
    DB METASPRITE_END
.near4
    obj 55, 67, 0, 0
    obj 55 - 4, 75, 2, 0
    obj 64, 56, 4, 0
    obj 64 - 6, 64, 6, 0
    obj 66, 43, 8, 0
    obj 66 + 6, 50, 10, 0
    obj 68 + 6, 52, 12, 0
    DB METASPRITE_END
.near5
    obj 57, 71, 0, 0
    obj 52, 75, 2, 0
    obj 65 + 7, 60, 4, 0
    obj 65 + 5, 68, 6, 0
    obj 65 + 5, 46, 8, 0
    obj 65, 54, 10, 0
    obj 68 + 6, 55, 12, 0
    DB METASPRITE_END
.near6
    obj 57, 73, 0, 0
    obj 49, 74, 2, 0
    obj 59, 62, 4, 0
    obj 59, 70, 6, 0
    obj 48, 55, 8, 0
    obj 48, 63, 10, 0
    obj 54, 58, 12, 0
    DB METASPRITE_END
.near7
    obj 56, 74, 0, 0
    obj 57, 71, 2, 0
    obj 49, 70, 4, 0
    obj 42, 68, 6, 0
    obj 43, 76, 8, 0
    obj 45, 69, 10, 0
    DB METASPRITE_END
.far1
    obj 56, 68, 0, 0
    obj 56, 76, 2, 0
    obj 57, 64, 4, 0
    obj 57, 56, 6, 0
    obj 43, 48, 8, 0
    obj 43, 56, 10, 0
    obj 50, 51, 12, 0
    DB METASPRITE_END
.far2
    obj 54, 65, 0, 0
    obj 54, 73, 2, 0
    obj 59, 46, 4, 0
    obj 59, 54, 6, 0
    obj 50, 29, 8, 0
    obj 50, 37, 10, 0
    obj 55 - 4, 37, 12, 0
    DB METASPRITE_END
.far3
    obj 53, 59, 0, 0
    obj 53, 67, 2, 0
    obj 53, 75, 4, 0
    obj 59, 44, 6, 0
    obj 59 - 5, 52, 8, 0
    obj 59, 26, 10, 0
    obj 59, 34, 12, 0
    obj 62, 35, 14, 0
    DB METASPRITE_END
.far4
    obj 54, 65, 0, 0
    obj 54 - 4, 73, 2, 0
    obj 64 + 6, 49, 4, 0
    obj 64 - 6, 57, 6, 0
    obj 65, 31, 8, 0
    obj 65, 39, 10, 0
    obj 69 + 6, 40, 12, 0
    DB METASPRITE_END
.far5
    obj 55, 67, 0, 0
    obj 55 - 4, 75, 2, 0
    obj 64 + 7, 49, 4, 0
    obj 64 - 5, 57, 6, 0
    obj 63, 31, 8, 0
    obj 63, 39, 10, 0
    obj 67 + 6, 40, 12, 0
    DB METASPRITE_END
.far6
    obj 56, 68, 0, 0
    obj 56, 76, 2, 0
    obj 58, 50, 4, 0
    obj 58, 58, 6, 0
    obj 45, 35, 8, 0
    obj 46, 43, 10, 0
    obj 50, 42, 12, 0
    DB METASPRITE_END
.far7
    obj 56, 73, 0, 0
    obj 65, 72, 2, 0
    obj 58, 59, 4, 0
    obj 58, 67, 6, 0
    obj 45, 52, 8, 0
    obj 45, 60, 10, 0
    obj 51, 54, 12, 0
    DB METASPRITE_END
.far8
    obj 57, 75, 0, 0
    obj 57, 68, 2, 0
    obj 57, 76, 4, 0
    obj 48, 68, 6, 0
    obj 44, 68, 8, 0
    obj 45, 76, 10, 0
    DB METASPRITE_END
