INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/battleship.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Battleship Ship Back Actor Animation Data", ROMX

; Has to have the same timing as the front of the ship
xActorShipBackAnimation::
    animation ShipBack

.loop
    cel forward1, MUSIC_BATTLESHIP_SPEED
    cel forward2, MUSIC_BATTLESHIP_SPEED
    goto_cel .loop

SECTION "Battleship Ship Back Actor Meta-Sprite Data", ROMX

xActorShipBackMetasprites::
    metasprite .forward1
    metasprite .forward2

.forward1
    obj 0, 4, SHIP_BACK_TILES_START + $0C, OAMF_PAL1
    obj 0, 36, SHIP_BACK_TILES_START + $0E, OAMF_PAL1
    obj 0, 16, SHIP_BACK_TILES_START + $10, OAMF_PAL1
    obj 0, 24, SHIP_BACK_TILES_START + $12, OAMF_PAL1
    obj 0, 8, SHIP_BACK_TILES_START + $00, 0
    obj 0, 16, SHIP_BACK_TILES_START + $02, 0
    obj 0, 24, SHIP_BACK_TILES_START + $04, 0
    obj 0, 32, SHIP_BACK_TILES_START + $06, 0
    obj 16, 4, SHIP_BACK_TILES_START + $14, OAMF_PAL1
    obj 16, 36, SHIP_BACK_TILES_START + $16, OAMF_PAL1
    obj 16, 16, SHIP_BACK_TILES_START + $18, OAMF_PAL1
    obj 16, 24, SHIP_BACK_TILES_START + $1A, OAMF_PAL1
    obj 16, 8, SHIP_BACK_TILES_START + $00, 0
    obj 16, 16, SHIP_BACK_TILES_START + $08, 0
    obj 16, 24, SHIP_BACK_TILES_START + $0A, 0
    obj 16, 32, SHIP_BACK_TILES_START + $06, 0
    obj 32, 8, SHIP_BACK_TILES_START + $1C, OAMF_PAL1
    obj 32, 16, SHIP_BACK_TILES_START + $1E, OAMF_PAL1
    obj 32, 24, SHIP_BACK_TILES_START + $20, OAMF_PAL1
    obj 32, 32, SHIP_BACK_TILES_START + $22, OAMF_PAL1
    DB METASPRITE_END
.forward2
    obj 0, 4, SHIP_BACK_TILES_START + $24, OAMF_PAL1
    obj 0, 36, SHIP_BACK_TILES_START + $26, OAMF_PAL1
    obj 0, 16, SHIP_BACK_TILES_START + $10, OAMF_PAL1
    obj 0, 24, SHIP_BACK_TILES_START + $12, OAMF_PAL1
    obj 0, 8, SHIP_BACK_TILES_START + $00, 0
    obj 0, 16, SHIP_BACK_TILES_START + $02, 0
    obj 0, 24, SHIP_BACK_TILES_START + $04, 0
    obj 0, 32, SHIP_BACK_TILES_START + $06, 0
    obj 16, 4, SHIP_BACK_TILES_START + $28, OAMF_PAL1
    obj 16, 36, SHIP_BACK_TILES_START + $2A, OAMF_PAL1
    obj 16, 16, SHIP_BACK_TILES_START + $18, OAMF_PAL1
    obj 16, 24, SHIP_BACK_TILES_START + $1A, OAMF_PAL1
    obj 16, 8, SHIP_BACK_TILES_START + $00, 0
    obj 16, 16, SHIP_BACK_TILES_START + $08, 0
    obj 16, 24, SHIP_BACK_TILES_START + $0A, 0
    obj 16, 32, SHIP_BACK_TILES_START + $06, 0
    obj 32, 8, SHIP_BACK_TILES_START + $1C, OAMF_PAL1
    obj 32, 16, SHIP_BACK_TILES_START + $1E, OAMF_PAL1
    obj 32, 24, SHIP_BACK_TILES_START + $20, OAMF_PAL1
    obj 32, 32, SHIP_BACK_TILES_START + $22, OAMF_PAL1
    DB METASPRITE_END
