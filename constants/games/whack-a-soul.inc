INCLUDE "constants/other-hardware.inc"

; Number of frames per tick in the theme
DEF MUSIC_WHACK_A_SOUL_SPEED EQU 7
DEF WHACK_A_SOUL_BEAT EQU MUSIC_WHACK_A_SOUL_SPEED * 4

; Game palettes
DEF WHACK_A_SOUL_BGP EQU %11_10_01_00
DEF WHACK_A_SOUL_OBP0 EQU %11_01_00_00   ; Black, Light gray, White
DEF WHACK_A_SOUL_OBP1 EQU %11_10_00_00   ; Black, Dark gray, White

; A soul peeks out of its hole for a beat, comes up for a beat, and then
; it's time to whack it
DEF SOUL_CUE_TIME EQU WHACK_A_SOUL_BEAT * 2

; Number of frames of its first cel while coming up
DEF SOUL_UP_TIME EQU 2

; All soul images start with four empty rows. Stream these at the bottom
; and lower the object origins to clear the shoulder without moving any ink.
DEF SOUL_PAD EQU 4

; The holes are where each hammer swing lands
DEF SOUL_NEAR_X EQU 41
DEF SOUL_NEAR_Y EQU 65
DEF SOUL_FAR_X EQU 29
DEF SOUL_FAR_Y EQU 64

; Number of frames from pressing a button to the hammer landing
DEF WHACK_SWING_TIME EQU 3

; Lines that show a Perfect whack, relative to the soul
DEF SPEED_LINES_X EQU 1
DEF SPEED_LINES_Y EQU -12
