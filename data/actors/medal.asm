INCLUDE "constants/hardware.inc"
INCLUDE "constants/game-select.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/rating.inc"
INCLUDE "macros/actors.inc"

SECTION "Game Select Medal Actor Animation Data", ROMX

; Both sizes of medal have these cels, so a cel number is a best rating ID
xActorMedalAnimation::
    animation Medal, MEDAL
    REDEF METASPRITE_TABLE EQUS "xActorLargeMedalMetasprites"

.start
    cel new, ANIMATION_DURATION_FOREVER
    cel bad, ANIMATION_DURATION_FOREVER
    cel ok, ANIMATION_DURATION_FOREVER
    cel great, ANIMATION_DURATION_FOREVER
    cel perfect, ANIMATION_DURATION_FOREVER
    ASSERT (@ - .start) / 2 == BEST_RATING_COUNT
.hidden
    cel hidden, ANIMATION_DURATION_FOREVER

    ; Cel constant definitions
    def_cel .hidden, HIDDEN

SECTION "Game Select Large Medal Actor Meta-Sprite Data", ROMX

xActorLargeMedalMetasprites::
    metasprite .new
    metasprite .bad
    metasprite .ok
    metasprite .great
    metasprite .perfect
    metasprite .hidden

.new
    obj 0, 0, LARGE_MEDAL_TILES_START, OAMF_PAL1
    obj 0, 8, LARGE_MEDAL_TILES_START + 2, OAMF_PAL1
    DB METASPRITE_END
.bad
    obj 0, 0, LARGE_MEDAL_TILES_START + 4, OAMF_PAL1
    obj 0, 8, LARGE_MEDAL_TILES_START + 6, OAMF_PAL1
    DB METASPRITE_END
.ok
    obj 0, 0, LARGE_MEDAL_TILES_START + 8, OAMF_PAL1
    obj 0, 8, LARGE_MEDAL_TILES_START + 10, OAMF_PAL1
    DB METASPRITE_END
.great
    obj 0, 0, LARGE_MEDAL_TILES_START + 12, OAMF_PAL1
    obj 0, 8, LARGE_MEDAL_TILES_START + 14, OAMF_PAL1
    DB METASPRITE_END
.perfect
    obj 0, 0, LARGE_MEDAL_TILES_START + 16, 0
    obj 0, 8, LARGE_MEDAL_TILES_START + 18, 0
.hidden
    DB METASPRITE_END

SECTION "Game Select Small Medal Actor Meta-Sprite Data", ROMX

xActorSmallMedalMetasprites::
    ; In the same order as the large medals
    DW .new
    DW .bad
    DW .ok
    DW .great
    DW .perfect

.new
    obj -8, 0, SMALL_MEDAL_TILES_START, 0
    DB METASPRITE_END
.ok
    obj -8, 0, SMALL_MEDAL_TILES_START + 2, OAMF_PAL1
    DB METASPRITE_END
.great
    obj -8, 0, SMALL_MEDAL_TILES_START + 4, OAMF_PAL1
    DB METASPRITE_END
.perfect
    obj -8, 0, SMALL_MEDAL_TILES_START + 6, 0
; A best rating of Bad doesn't get a medal
.bad
    DB METASPRITE_END
