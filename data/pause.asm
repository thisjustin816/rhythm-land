INCLUDE "constants/hardware.inc"
INCLUDE "constants/pause.inc"
INCLUDE "constants/screens.inc"
INCLUDE "constants/games/skater-dude.inc"

; Tiles that each game never uses, for the pause panel
; @param    \1  LCDC flag for the panel's tiles: LCDCF_BG8000 or LCDCF_BG8800
; @param    \2+ First and last tile IDs of each run
MACRO pause_tiles
    DB \1
    SHIFT
    DEF PAUSE_TILES = 0
    REPT _NARG / 2
        FOR TILE, \1, \2 + 1
            DB TILE
            DEF PAUSE_TILES = PAUSE_TILES + 1
        ENDR
        SHIFT 2
    ENDR
    ASSERT PAUSE_TILES == PAUSE_PANEL_TILE_COUNT
ENDM

SECTION FRAGMENT "Pause Panel", ROMX

xPauseTiles::
    ASSERT @ - xPauseTiles == GAME_SKATER_DUDE * (PAUSE_PANEL_TILE_COUNT + 1)
    pause_tiles LCDCF_BG8800, $6F, $7F, $F6, $FC
    ASSERT @ - xPauseTiles == GAME_PANCAKE * (PAUSE_PANEL_TILE_COUNT + 1)
    pause_tiles LCDCF_BG8000, $68, $7F
    ASSERT @ - xPauseTiles == GAME_BATTLESHIP * (PAUSE_PANEL_TILE_COUNT + 1)
    pause_tiles LCDCF_BG8800, $48, $5F
    ASSERT @ - xPauseTiles == GAME_SEAGULL_SERENADE * (PAUSE_PANEL_TILE_COUNT + 1)
    pause_tiles LCDCF_BG8000, $58, $6F
    ASSERT @ - xPauseTiles == GAME_WHACK_A_SOUL * (PAUSE_PANEL_TILE_COUNT + 1)
    pause_tiles LCDCF_BG8000, $68, $7F
.end::

xPausePanelTiles::
    INCBIN "res/pause/panel.bg.2bpp"
.end::
    ASSERT .end - xPausePanelTiles == PAUSE_PANEL_TILE_COUNT * 16

xPausePanelMap::
    INCBIN "res/pause/panel.bg.tilemap"
.end::
    ASSERT .end - xPausePanelMap == PAUSE_PANEL_ROWS * SCRN_X_B
