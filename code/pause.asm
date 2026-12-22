INCLUDE "constants/hardware.inc"
INCLUDE "constants/transition.inc"
INCLUDE "constants/screens.inc"
INCLUDE "constants/pause.inc"
INCLUDE "constants/games/skater-dude.inc"
INCLUDE "macros/misc.inc"

SECTION "Pause", ROM0

Pause::
    call    Music_Pause
    call    SFX_Stop
    ld      a, BANK(xShowPausePanel)
    ld      [rROMB0], a
    call    xShowPausePanel
    
.loop
    rst     WaitVBlank
    
    ; Check for resume or quit
    ldh     a, [hNewKeys]
    bit     PADB_START, a
    jr      nz, .unpause
    call    xUpdatePausePanel
    jr      .loop
    
.unpause
    call    xHidePausePanel
    ldh     a, [hCurrentBank]
    ld      [rROMB0], a
    ; Resume = START; Quit = SELECT+START
    ldh     a, [hPressedKeys]
    ; Check if SELECT is held
    bit     PADB_SELECT, a
    ; No SELECT -> resume music and return to game
    jp      z, Music_Resume
    
    ; Quit game
    ; Trash return address
    pop     af
    ; Return to game select
    ld      a, SCREEN_GAME_SELECT
.quitTo::
    call    TransitionStart
    ; Not enough time to do Skater Dude's building bounce during a
    ; transition, so stop the bounce
    ld      a, BUILDING_NOT_BOUNCING
    ldh     [hBuildingBounceIndex], a
    xor     a, a
    ldh     [hSCY], a
.transitionLoop
    rst     WaitVBlank
    call    TransitionUpdate
    jr      .transitionLoop

SECTION "Pause Panel Variables", WRAM0

; What the panel's map covers up, since games use both background maps
wPauseSavedMap:
    DS PAUSE_PANEL_ROWS * SCRN_X_B

SECTION "Pause Panel LCDC Variable", HRAM

; Value of rLCDC from the top of the panel down
hPauseLCDC:
    DS 1

SECTION FRAGMENT "Pause Panel", ROMX

; Show the panel that says how to go on or quit, using the window on
; whichever map isn't showing the game
xShowPausePanel:
    ; Find this game's unused tiles
    ldh     a, [hCurrentScreen]
    ld      hl, xPauseTiles
    ld      bc, PAUSE_PANEL_TILE_COUNT + 1
    and     a, a
    jr      z, .gotTiles
.findLoop
    add     hl, bc
    dec     a
    jr      nz, .findLoop
.gotTiles
    ld      a, [hli]
    ldh     [hPauseLCDC], a
    push    hl
    
    ; Load the panel's tiles
    ld      de, xPausePanelTiles
    ld      b, PAUSE_PANEL_TILE_COUNT
.tileLoop
    ld      a, [hli]
    push    hl
    push    bc
    ; Tile address = $8000 + ID * 16, or $9000 + ID * 16 for the first 128
    ; tiles when using $8800
    ld      h, 0
    ld      l, a
    REPT 4
    add     hl, hl
    ENDR
    rlca
    ld      a, HIGH(_VRAM)
    jr      c, .gotBlock
    ldh     a, [hPauseLCDC]
    ASSERT LCDCF_BG8800 == 0
    and     a, a
    ld      a, HIGH(_VRAM)
    jr      nz, .gotBlock
    ld      a, HIGH($9000)
.gotBlock
    add     a, h
    ld      h, a
    ld      bc, 16
    rst     LCDMemcopy
    pop     bc
    pop     hl
    dec     b
    jr      nz, .tileLoop
    
    ; Save the part of the map that the panel's map will cover
    call    xGetPauseMap
    ld      de, wPauseSavedMap
    ld      b, PAUSE_PANEL_ROWS
.saveRowLoop
    ld      c, SCRN_X_B
.saveLoop
    ldh     a, [rSTAT]
    and     a, STATF_BUSY
    jr      nz, .saveLoop
    ld      a, [hli]
    ld      [de], a
    inc     de
    dec     c
    jr      nz, .saveLoop
    ld      a, SCRN_VX_B - SCRN_X_B
    add     a, l
    ld      l, a
    dec     b
    jr      nz, .saveRowLoop
    
    ; Draw the panel's map with this game's tile IDs
    call    xGetPauseMap
    pop     bc      ; bc = tile IDs
    ld      de, xPausePanelMap
    push    hl
    ld      a, PAUSE_PANEL_ROWS
.drawRowLoop
    push    af
.drawLoop
    ld      a, [de]
    inc     de
    push    hl
    add     a, c
    ld      l, a
    adc     a, b
    sub     a, l
    ld      h, a
    ld      a, [hl]
    pop     hl
    push    af
.waitVRAM
    ldh     a, [rSTAT]
    and     a, STATF_BUSY
    jr      nz, .waitVRAM
    pop     af
    ld      [hli], a
    ld      a, l
    and     a, SCRN_VX_B - 1
    cp      a, SCRN_X_B
    jr      nz, .drawLoop
    ld      a, SCRN_VX_B - SCRN_X_B
    add     a, l
    ld      l, a
    pop     af
    dec     a
    jr      nz, .drawRowLoop
    pop     hl
    
    ; Show the window
    ld      a, PAUSE_PANEL_Y
    ldh     [rWY], a
    ldh     a, [hLCDC]
    or      a, LCDCF_WINON | LCDCF_WIN9800
    bit     2, h    ; $9800 or $9C00?
    jr      z, .gotWindowMap
    or      a, LCDCF_WIN9C00
.gotWindowMap
    ldh     [hLCDC], a
    ; Nothing goes over the panel
    and     a, LOW(~LCDCF_OBJON)
    ld      b, a
    ldh     a, [hPauseLCDC]
    or      a, b
    ldh     [hPauseLCDC], a
    ret

; Switch to the panel's tiles and hide objects at the top of the panel
xUpdatePausePanel:
    ldh     a, [rLY]
    cp      a, PAUSE_PANEL_Y - 1
    jr      nz, xUpdatePausePanel
.waitHBlank
    ldh     a, [rSTAT]
    ASSERT STATF_HBL == 0
    and     a, STAT_MODE_MASK
    jr      nz, .waitHBlank
    ldh     a, [hPauseLCDC]
    ldh     [rLCDC], a
    ; The LYC interrupt handler can change this earlier in the frame
    ld      a, WX_OFS
    ldh     [rWX], a
    ret

xHidePausePanel:
    ldh     a, [hLCDC]
    and     a, LOW(~(LCDCF_WINON | LCDCF_WIN9C00))
    ldh     [hLCDC], a
    ldh     [rLCDC], a
    call    xGetPauseMap
    ld      de, wPauseSavedMap
    ld      c, PAUSE_PANEL_ROWS
    jp      LCDMemcopyMap

; @return   hl  The map that isn't being shown
xGetPauseMap:
    ld      hl, _SCRN1
    ldh     a, [hLCDC]
    and     a, LCDCF_BG9C00
    ret     z
    ld      hl, _SCRN0
    ret
