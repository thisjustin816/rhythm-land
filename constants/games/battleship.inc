INCLUDE "constants/other-hardware.inc"

; Number of frames per tick in the theme
DEF MUSIC_BATTLESHIP_SPEED EQU 11

; Game palettes
DEF BATTLESHIP_BGP EQU %11_10_01_00
DEF BATTLESHIP_OBP0 EQU %10_01_00_00   ; Dark gray, Light gray, White
DEF BATTLESHIP_OBP1 EQU %11_01_00_00   ; Black, Light gray, White

; Number of tiles wide and high the repeating ocean background is
DEF BATTLESHIP_OCEAN_SIZE EQU 6

; Initial value for SCY
DEF BATTLESHIP_INITIAL_Y EQU BATTLESHIP_OCEAN_SIZE * 8

; Ship actor
DEF BATTLESHIP_SHIP_X EQU SCRN_X / 2 - 48 / 2
DEF BATTLESHIP_SHIP_Y EQU SCRN_Y - 48
DEF BATTLESHIP_CANNON_X EQU SCRN_X / 2 - 16 / 2
DEF BATTLESHIP_CANNON_Y EQU SCRN_Y - 17
; The ship starts this far down, just off the screen, and sails up into place
DEF BATTLESHIP_START_OFFSET EQU 48
DEF BATTLESHIP_START_SPEED EQU -1.0f
; When the music is over, the ship waits for this many frames, so that the last
; explosion can finish, and then sails off the top of the screen
DEF BATTLESHIP_END_DELAY EQU 30
; Number of frames between each increase in speed, a power of 2
DEF BATTLESHIP_SAIL_OFF_ACCELERATION EQU 4
; The front and back of the ship are the same height
DEF BATTLESHIP_SHIP_HEIGHT EQU 48
; Actor indexes, from the order they're created in
DEF BATTLESHIP_CANNON_ACTOR EQU 0
DEF BATTLESHIP_SHIP_ACTOR EQU 1

; Projectiles
DEF PROJECTILE_X EQU SCRN_X / 2 - 16 / 2
DEF PROJECTILE_Y EQU BATTLESHIP_SHIP_Y + 16
DEF PROJECTILE_LEFT_SPEED_X EQU -7.0f
DEF PROJECTILE_RIGHT_SPEED_X EQU 7.0f
DEF PROJECTILE_SPEED_Y EQU -12.0f

; Boat actors
DEF BOAT_LEFT_X EQU 16
DEF BOAT_RIGHT_X EQU SCRN_X - 16 - 32
DEF BOAT_Y EQU -24

DEF BOAT_SPEED_X EQU 0
DEF BOAT_SPEED_Y EQU 2.0f

; A boat's nose peeks onto the screen to warn the player before the boat
; comes in, for as long as the boat then takes to reach the right place to
; be shot
DEF BOAT_PEEK_TIME EQU MUSIC_BATTLESHIP_SPEED * 2
DEF BOAT_PEEK_SPEED_Y EQU 0.5f
DEF BOAT_PEEK_Y EQU BOAT_Y - BOAT_PEEK_TIME / 2

; Number of frames before a hit that its warning comes
DEF BATTLESHIP_CUE_TIME EQU BOAT_PEEK_TIME + MUSIC_BATTLESHIP_SPEED * 2

; Explosions
DEF EXPLOSION_LEFT_X EQU BOAT_LEFT_X
DEF EXPLOSION_RIGHT_X EQU BOAT_RIGHT_X
DEF EXPLOSION_Y EQU BOAT_Y + 64
; Large explosions, for Perfect shots
DEF LARGE_EXPLOSION_Y EQU EXPLOSION_Y - 6
; There are only enough free tiles for this many at once
DEF LARGE_EXPLOSION_COUNT EQU 3
DEF LARGE_EXPLOSION_TILES_START EQU $C8
; The back of the ship only comes on screen once the explosions are over, so it
; uses their tiles
DEF SHIP_BACK_TILES_START EQU LARGE_EXPLOSION_TILES_START
; They're copied over this many frames
DEF SHIP_BACK_COPY_COUNT EQU 4
DEF SHIP_BACK_COPY_SIZE EQU 44 * 16 / SHIP_BACK_COPY_COUNT
DEF vLargeExplosionTiles EQU $8000 + LARGE_EXPLOSION_TILES_START * 16

; Cues
DEF BATTLESHIP_BOATB_LEFT EQU 0
DEF BATTLESHIP_BOATB_RIGHT EQU 1
