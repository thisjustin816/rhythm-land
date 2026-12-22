; Music sync data values
DEF SYNC_TITLE_STARS EQU 0
DEF SYNC_TITLE_BEAT EQU 1
DEF SYNC_TITLE_FLASH EQU 2

; Palettes
DEF TITLE_BGP EQU %11_10_01_00
DEF TITLE_OBP0 EQU %10_01_00_00 ; Dark gray, Light gray, White

; Height of "press start" text in tiles
DEF MAP_TITLE_PRESS_START_HEIGHT EQU 2

; Number of frames the title scroll lasts (1 beat, but the tempo is
; increasing at the beginning)
DEF TITLE_SCROLL_DURATION EQU 10 + 10 + 10 + 9

; SCY value at the beginning and end of the scroll
DEF TITLE_SCROLL_START_POS EQU LOW(-SCRN_Y)
DEF TITLE_SCROLL_END_POS EQU 0

; The island bounces on its chain to the beat. Scanlines after the first of
; these are moved down, which stretches the chain, up to the second, which is in
; the empty space above "press start".
DEF TITLE_BOUNCE_TOP_LYC EQU 31
DEF TITLE_BOUNCE_BOTTOM_LYC EQU 109

; Number of frames a flash lasts
DEF TITLE_FLASH_DURATION EQU 5
