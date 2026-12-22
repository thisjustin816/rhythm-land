INCLUDE "constants/other-hardware.inc"

; Number of frames per tick in the theme
DEF MUSIC_PANCAKE_SPEED EQU 10

; Number of frames it takes for a raw pancake to become burnt
DEF LARGE_PANCAKE_COOK_TIME EQU MUSIC_PANCAKE_SPEED * 16
DEF SMALL_PANCAKE_COOK_TIME EQU MUSIC_PANCAKE_SPEED * 8

; Game palettes
DEF BGP_PANCAKE EQU %11_10_01_00
DEF OBP0_PANCAKE EQU %11_01_00_00   ; Black, Light gray, White
DEF OBP1_PANCAKE EQU %11_10_01_00   ; Black, Dark gray, Light gray

; Position at which the pancakes stay on the frying pan
DEF PANCAKE_X EQU 48
DEF PANCAKE_Y EQU 48

; Initial Y position of pancakes before they fall (X stays the same)
DEF PANCAKE_START_Y EQU -14

DEF PANCAKE_FALL_SPEED EQU 6.0f

; Flipped off of the pan and onto the counter
DEF PANCAKE_DONE_X_SPEED EQU 6.0f
DEF PANCAKE_COUNTER_X EQU 120

; Number of frames to wait on the counter before disappearing
DEF PANCAKE_COUNTER_TIME EQU 50

; Number of frames before a flip that its warning comes
DEF PANCAKE_WARNING_TIME EQU MUSIC_PANCAKE_SPEED * 2

; Steam rises over the pan until it's time to flip
DEF STEAM_X EQU PANCAKE_X + 4
DEF STEAM_Y EQU 42
DEF STEAM_SPEED EQU -0.5f

; Number of frames each cel of the pan being flipped lasts, to match the
; flipping pancake's first two cels
DEF PAN_FLIP_CEL_TIME EQU 4
; Rows of the background that have the pan in them
DEF PAN_TILE_Y EQU 4
DEF PAN_HEIGHT EQU 10

; The rat watches from the back of the counter
DEF RAT_X EQU 117
DEF RAT_Y EQU 12
; Its tiles that don't fit in the first actor's reserved tiles come after the
; reserved tiles of the most actors there can be besides it
DEF RAT_TILES_2 EQU $40
