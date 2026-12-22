INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/pancake.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Steam Actor Animation Data", ROMX

xActorSteamAnimation::
    animation Steam

    set_tiles 4
    cel steam1, PANCAKE_WARNING_TIME / 4
    cel steam2, PANCAKE_WARNING_TIME / 4
    cel steam1, PANCAKE_WARNING_TIME / 4
    cel steam2, PANCAKE_WARNING_TIME / 4
    DB ANIMATION_KILL_ACTOR

xActorSteamTiles::
    INCBIN "res/pancake/steam.obj.2bpp"

SECTION "Steam Actor Meta-Sprite Data", ROMX

xActorSteamMetasprites::
    metasprite .steam1
    metasprite .steam2

; Three wisps that wave in turn
.steam1
    obj 0, 0, $00, 0
    obj 0, 8, $02, 0
    obj 0, 16, $00, 0
    DB METASPRITE_END
.steam2
    obj 0, 0, $02, 0
    obj 0, 8, $00, 0
    obj 0, 16, $02, 0
    DB METASPRITE_END
