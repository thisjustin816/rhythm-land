INCLUDE "constants/hardware.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/games/battleship.inc"
INCLUDE "macros/actors.inc"

; Meta-sprite IDs, which are the same for every explosion
FOR CEL, 1, 7 + 1
    DEF METASPRITE_cel{d:CEL} EQU CEL - 1
ENDR

SECTION "Battleship Large Explosion Actor Animation Data", ROMX

xActorLargeExplosionAnimation::
    animation LargeExplosion

    set_tiles cel1, 6
    cel cel1, 2
    set_tiles cel2, 8
    cel cel2, 2
    set_tiles cel3, 14
    cel cel3, 3
    set_tiles cel4, 14
    cel cel4, 3
    set_tiles cel5, 16
    cel cel5, 3
    set_tiles cel6, 16
    cel cel6, 4
    set_tiles cel7, 16
    cel cel7, 4
    DB ANIMATION_KILL_ACTOR

xActorLargeExplosionTiles:
.cel1
    INCBIN "res/battleship/large-explosion.obj.2bpp", 0 * 16, 6 * 16
.cel2
    INCBIN "res/battleship/large-explosion.obj.2bpp", 6 * 16, 8 * 16
.cel3
    INCBIN "res/battleship/large-explosion.obj.2bpp", 14 * 16, 14 * 16
.cel4
    INCBIN "res/battleship/large-explosion.obj.2bpp", 28 * 16, 14 * 16
.cel5
    INCBIN "res/battleship/large-explosion.obj.2bpp", 42 * 16, 16 * 16
.cel6
    INCBIN "res/battleship/large-explosion.obj.2bpp", 58 * 16, 16 * 16
.cel7
    INCBIN "res/battleship/large-explosion.obj.2bpp", 74 * 16, 16 * 16

SECTION "Battleship Large Explosion Actor Meta-Sprite Data", ROMX

; Each explosion streams its tiles to its own place in VRAM
; @param    1   Explosion number
; @param    2   First tile number
MACRO large_explosion_metasprites
xActorLargeExplosion\1Metasprites::
    DW .cel1
    DW .cel2
    DW .cel3
    DW .cel4
    DW .cel5
    DW .cel6
    DW .cel7

.cel1
    obj 10, 0, (\2) + $00, OAMF_PAL1
    obj 10, 8, (\2) + $02, OAMF_PAL1
    obj 10, 16, (\2) + $04, OAMF_PAL1
    DB METASPRITE_END

.cel2
    obj 9, 3, (\2) + $00, 0
    obj 9, 11, (\2) + $02, 0
    obj 9, 19, (\2) + $04, 0
    obj 25, 11, (\2) + $06, 0
    DB METASPRITE_END

.cel3
    obj -1, 0, (\2) + $00, 0
    obj -1, 8, (\2) + $02, 0
    obj -1, 16, (\2) + $04, 0
    obj 15, 0, (\2) + $06, 0
    obj 15, 8, (\2) + $08, 0
    obj 15, 16, (\2) + $0A, 0
    obj 15, 24, (\2) + $0C, 0
    DB METASPRITE_END

.cel4
    obj 0, 0, (\2) + $00, 0
    obj 0, 8, (\2) + $02, 0
    obj 0, 16, (\2) + $04, 0
    obj 16, 0, (\2) + $06, 0
    obj 16, 8, (\2) + $08, 0
    obj 16, 16, (\2) + $0A, 0
    obj 16, 24, (\2) + $0C, 0
    DB METASPRITE_END

.cel5
    obj 0, 0, (\2) + $00, 0
    obj 0, 8, (\2) + $02, 0
    obj 0, 16, (\2) + $04, 0
    obj 0, 24, (\2) + $06, 0
    obj 16, 0, (\2) + $08, 0
    obj 16, 8, (\2) + $0A, 0
    obj 16, 16, (\2) + $0C, 0
    obj 16, 24, (\2) + $0E, 0
    DB METASPRITE_END

.cel6
    obj 0, 0, (\2) + $00, 0
    obj 0, 8, (\2) + $02, 0
    obj 0, 16, (\2) + $04, 0
    obj 0, 24, (\2) + $06, 0
    obj 16, 0, (\2) + $08, 0
    obj 16, 8, (\2) + $0A, 0
    obj 16, 16, (\2) + $0C, 0
    obj 16, 24, (\2) + $0E, 0
    DB METASPRITE_END

.cel7
    obj 0, 0, (\2) + $00, 0
    obj 0, 8, (\2) + $02, 0
    obj 0, 16, (\2) + $04, 0
    obj 0, 24, (\2) + $06, 0
    obj 16, 0, (\2) + $08, 0
    obj 16, 8, (\2) + $0A, 0
    obj 16, 16, (\2) + $0C, 0
    obj 16, 24, (\2) + $0E, 0
    DB METASPRITE_END
ENDM

    large_explosion_metasprites 1, LARGE_EXPLOSION_TILES_START + 0 * ACTOR_RESERVED_TILE_COUNT
    large_explosion_metasprites 2, LARGE_EXPLOSION_TILES_START + 1 * ACTOR_RESERVED_TILE_COUNT
    large_explosion_metasprites 3, LARGE_EXPLOSION_TILES_START + 2 * ACTOR_RESERVED_TILE_COUNT
