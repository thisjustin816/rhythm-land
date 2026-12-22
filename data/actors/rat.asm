INCLUDE "constants/hardware.inc"
INCLUDE "constants/games/pancake.inc"
INCLUDE "constants/actors.inc"
INCLUDE "macros/actors.inc"

SECTION "Rat Actor Animation Data", ROMX

xActorRatAnimation::
    animation Rat, RAT

.idle
    cel idle, MUSIC_PANCAKE_SPEED * 7
    cel blink, MUSIC_PANCAKE_SPEED
    goto_cel .idle

    ; A Perfect flip
.cheer
    cel jump, MUSIC_PANCAKE_SPEED
    cel cheer1, MUSIC_PANCAKE_SPEED
    cel cheer2, MUSIC_PANCAKE_SPEED
    cel cheer1, MUSIC_PANCAKE_SPEED
    cel cheer2, MUSIC_PANCAKE_SPEED
    override_end

    ; A Bad flip or none at all
.slump
    cel slump1, MUSIC_PANCAKE_SPEED / 2
    cel slump2, MUSIC_PANCAKE_SPEED * 4
    cel slump1, MUSIC_PANCAKE_SPEED / 2
    override_end

    def_cel .cheer, CHEER
    def_cel .slump, SLUMP

SECTION "Rat Actor Meta-Sprite Data", ROMX

; The rat is always the first actor and has its own tiles instead of streaming
; them, since it often changes at the same time as a pancake: an ID below 16 is
; in the first actor's reserved tiles, and the rest come after RAT_TILES_2
MACRO rat_obj
    IF \3 < ACTOR_RESERVED_TILE_COUNT
        obj \1, \2, \3, \4
    ELSE
        obj \1, \2, \3 - ACTOR_RESERVED_TILE_COUNT + RAT_TILES_2, \4
    ENDC
ENDM

xActorRatMetasprites::
    metasprite .idle
    metasprite .blink
    metasprite .jump
    metasprite .slump1
    metasprite .slump2
    metasprite .cheer1
    metasprite .cheer2

.idle
    rat_obj 5, 4, 0, 0
    rat_obj 5, 12, 2, 0
    rat_obj 5, 20, 4, 0
    rat_obj 21, 4, 6, 0
    rat_obj 21, 12, 8, 0
    rat_obj 21, 20, 6, OAMF_XFLIP
    DB METASPRITE_END

.blink
    rat_obj 5, 4, 10, 0
    rat_obj 5, 12, 12, 0
    rat_obj 5, 20, 14, 0
    rat_obj 21, 4, 6, 0
    rat_obj 21, 12, 8, 0
    rat_obj 21, 20, 6, OAMF_XFLIP
    DB METASPRITE_END

.jump
    rat_obj 5, -4, 16, 0
    rat_obj 5, 4, 18, 0
    rat_obj 5, 12, 20, 0
    rat_obj 5, 20, 22, 0
    rat_obj 5, 28, 16, OAMF_XFLIP
    rat_obj 21, 4, 24, 0
    rat_obj 21, 12, 26, 0
    rat_obj 21, 20, 24, OAMF_XFLIP
    DB METASPRITE_END

.slump1
    rat_obj 5, 4, 28, 0
    rat_obj 5, 12, 30, 0
    rat_obj 5, 20, 28, OAMF_XFLIP
    rat_obj 21, 4, 32, 0
    rat_obj 21, 12, 8, 0
    rat_obj 21, 20, 32, OAMF_XFLIP
    DB METASPRITE_END

.slump2
    rat_obj 5, 4, 34, 0
    rat_obj 5, 12, 36, 0
    rat_obj 5, 20, 34, OAMF_XFLIP
    rat_obj 21, 4, 38, 0
    rat_obj 21, 12, 40, 0
    rat_obj 21, 20, 38, OAMF_XFLIP
    DB METASPRITE_END

.cheer1
    rat_obj 5, -4, 42, 0
    rat_obj 5, 4, 44, 0
    rat_obj 5, 12, 46, 0
    rat_obj 5, 20, 48, 0
    rat_obj 5, 28, 42, OAMF_XFLIP
    rat_obj 21, 4, 24, 0
    rat_obj 21, 12, 26, 0
    rat_obj 21, 20, 24, OAMF_XFLIP
    DB METASPRITE_END

.cheer2
    rat_obj 5, -4, 42, 0
    rat_obj 5, 4, 44, 0
    rat_obj 5, 12, 46, 0
    rat_obj 5, 20, 48, 0
    rat_obj 5, 28, 42, OAMF_XFLIP
    rat_obj 21, 4, 50, 0
    rat_obj 21, 12, 52, 0
    rat_obj 21, 20, 54, 0
    DB METASPRITE_END
