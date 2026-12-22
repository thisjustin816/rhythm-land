INCLUDE "constants/hardware.inc"
INCLUDE "constants/interrupts.inc"
INCLUDE "constants/games/skater-dude.inc"
INCLUDE "constants/game-select.inc"
INCLUDE "constants/games/seagull-serenade.inc"
INCLUDE "constants/title.inc"

SECTION "LYC Value Table", ROM0, ALIGN[8]

LYCTable::
.skaterDude::
    FOR SCANLINE, 0, BUILDING_BOTTOM, 2
        IF SCANLINE - 1 >= 0 && SCANLINE + 1 < MAP_SKATER_DUDE_SIDEWALK_Y * 8 - 1
            DB SCANLINE - 1
        ENDC
    ENDR
    DB MAP_SKATER_DUDE_SIDEWALK_Y * 8 - 1
    DB MAP_SKATER_DUDE_ROAD_Y * 8 - 1
    DB MAP_SKATER_DUDE_GRASS_Y * 8 - 1
    DB LYC_FRAME_END
.gameSelect::
    DB GAME_SELECT_LYC
    DB LYC_FRAME_END
.seagullSerenade::
    DB CLOUD_LYC
    DB LYC_FRAME_END
.title::
    DB TITLE_BOUNCE_TOP_LYC
    DB TITLE_BOUNCE_BOTTOM_LYC
    DB LYC_FRAME_END
.end::
