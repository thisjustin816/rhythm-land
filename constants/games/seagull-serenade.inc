INCLUDE "constants/other-hardware.inc"

; Number of frames per tick in the theme
DEF MUSIC_SEAGULL_SERENADE_SPEED EQU 13

; Music sync data values
DEF SYNC_SEAGULL_SERENADE_GROOVE EQU $10

; Game palettes
DEF SEAGULL_SERENADE_BGP EQU %11_10_01_00
DEF SEAGULL_SERENADE_OBP0 EQU %11_01_00_00  ; Black, Light gray, White

; The clouds scroll separately from the rest of the background
; They move an even number of pixels to keep the sky's checkerboard still
DEF CLOUD_SPEED EQU 2
; Frames between each movement, must be a power of 2
DEF CLOUD_DELAY EQU 16
; Scanline under the clouds where scrolling ends
DEF CLOUD_LYC EQU 19
; Rows of the background map that the clouds are in
DEF CLOUD_HEIGHT EQU 3

; Seagull actor positions
DEF SEAGULL_1_X EQU 55
DEF SEAGULL_1_Y EQU 69
DEF SEAGULL_2_X EQU 95
DEF SEAGULL_2_Y EQU 61
DEF SEAGULL_3_X EQU 124
DEF SEAGULL_3_Y EQU 63

; Notes that come out of the seagulls' beaks
DEF NOTE_CEL_TIME EQU 6
DEF NOTE_TIME EQU NOTE_CEL_TIME * 6
DEF BEAK_NOTE_1_X EQU 80
DEF BEAK_NOTE_1_Y EQU 57
DEF BEAK_NOTE_2_X EQU 117
DEF BEAK_NOTE_2_Y EQU 49
DEF BEAK_NOTE_3_X EQU 121
DEF BEAK_NOTE_3_Y EQU 53
DEF NOTE_SPEED_X EQU 0.2f
DEF NOTE_SPEED_Y EQU -0.6f

; Everyone's reaction to a missed note
DEF ANGER_CEL_TIME EQU 5
DEF ANGER_TIME EQU ANGER_CEL_TIME * 6 * 2
DEF ANGER_1_X EQU 57
DEF ANGER_1_Y EQU 53
DEF ANGER_2_X EQU 97
DEF ANGER_2_Y EQU 44
DEF SWEAT_X EQU 146
DEF SWEAT_Y EQU 54
