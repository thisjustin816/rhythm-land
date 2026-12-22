; Background palette
DEF GAME_SELECT_BGP EQU %11_10_01_00
; Object palettes
DEF GAME_SELECT_OBP0 EQU %11_01_00_00   ; Black, Light gray, White
DEF GAME_SELECT_OBP1 EQU %11_10_01_00   ; Black, Dark gray, Light gray

; Medals

; Actor indexes, from the order they're created in
DEF LARGE_MEDAL_ACTOR EQU 1
DEF FIRST_SMALL_MEDAL_ACTOR EQU 2

; Small medal position relative to the game's cursor position
DEF SMALL_MEDAL_X EQU 36
DEF SMALL_MEDAL_Y EQU 26

; First tile of each set of medals
DEF LARGE_MEDAL_TILES_START EQU $82
DEF SMALL_MEDAL_TILES_START EQU LARGE_MEDAL_TILES_START + 5 * 4

; Number of frames per tick in the theme
DEF MUSIC_GAME_SELECT_SPEED EQU 10

; Game descriptions

; Where to draw the descriptions
DEF vDescText EQU _SCRN0

DEF DESC_TEXT_LINE_LENGTH EQU 8
DEF DESC_TEXT_LINE_COUNT EQU 10
; Pixels between the edge of the screen and the text
DEF DESC_TEXT_MARGIN EQU 3

DEF vDescTextTiles EQU $8A00
DEF DESC_TEXT_TILES_START EQU LOW(vDescTextTiles / 16)
DEF DESC_TEXT_LAST_TILE EQU DESC_TEXT_TILES_START + DESC_TEXT_LINE_LENGTH * DESC_TEXT_LINE_COUNT - 1

; The background's last tiles, after the ones for the text
DEF EXTRA_TILES_START EQU DESC_TEXT_LAST_TILE + 1

DEF DESC_TEXT_BLANK_TILE EQU 0

DEF DESC_TEXT_SPEED EQU 1

; Switch tiles mid-frame because there aren't enough in one block!
DEF GAME_SELECT_LYC EQU DESC_TEXT_LINE_COUNT * 8 - 1
