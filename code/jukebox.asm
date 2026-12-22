INCLUDE "constants/hardware.inc"
INCLUDE "constants/SoundSystem.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/transition.inc"
INCLUDE "constants/screens.inc"
INCLUDE "constants/music.inc"
INCLUDE "constants/jukebox.inc"
INCLUDE "macros/misc.inc"

SECTION UNION "Game Variables", HRAM

; Song in the middle of the wheel
hJukeboxSong:
    DS 1
; Song that is playing or paused, or was last
hJukeboxCurrentSong:
    DS 1
hJukeboxState:
    DS 1
hJukeboxFocus:
    DS 1
; Number of frames left until the wheel reaches the next song
hJukeboxWheelCountdown:
    DS 1
; Number of frames left until a held direction turns the wheel again
hJukeboxHoldCountdown:
    DS 1

SECTION "Jukebox", ROMX

xScreenSetupJukebox::
    xor     a, a
    ldh     [hSCX], a
    ldh     [hSCY], a
    ldh     [hTileStreamingEnable], a
    ldh     [hJukeboxSong], a
    ldh     [hJukeboxCurrentSong], a
    ASSERT JUKEBOX_STOPPED == 0
    ldh     [hJukeboxState], a
    ldh     [hJukeboxWheelCountdown], a
    ld      a, JUKEBOX_FOCUS_WHEEL
    ldh     [hJukeboxFocus], a
    
    ld      a, JUKEBOX_BGP
    ldh     [hBGP], a
    ld      a, JUKEBOX_OBP0
    ldh     [hOBP0], a
    ld      a, JUKEBOX_OBP1
    ldh     [hOBP1], a
    ld      a, LCDCF_ON | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_BGON | LCDCF_OBJ16 | LCDCF_OBJON
    ldh     [hLCDC], a
    
    ; Load tiles
    ld      de, xBackgroundTiles
    ld      hl, $9000
    ld      bc, 128 * 16
    rst     LCDMemcopy
    ld      hl, $8800
    ld      bc, xBackgroundTilesEnd - (xBackgroundTiles + 128 * 16)
    rst     LCDMemcopy
    ASSERT xSpriteTiles == xBackgroundTilesEnd
    ld      hl, $8000
    ld      bc, xSpriteTiles.end - xSpriteTiles
    rst     LCDMemcopy
    
    ld      hl, _SCRN0
    call    xDrawPanel
    jp      xDrawSettledWheel

; Draw everything around the wheel
; @param    hl  Tilemap to draw to
xDrawPanel:
    ld      de, xPanelMap
    ld      c, SCRN_Y_B
    jp      LCDMemcopyMap

xScreenJukebox::
    rst     WaitVBlank
    
    ldh     a, [hTransitionState]
    ASSERT TRANSITION_STATE_OFF == 0
    and     a, a
    jr      z, .noTransition
    call    TransitionUpdate
    call    SoundUpdate
    call    xDrawObjects
    ldh     a, [hTransitionState]
    and     a, a
    jr      z, .transitionEnd
    ; Hide the objects that will be covered next frame
    ASSERT TRANSITION_STATE_OUT == 1
    dec     a
    ldh     a, [hTransitionIndex]
    jr      nz, .transitionIn
    inc     a
    inc     a
.transitionIn
    dec     a
    ld      e, a
    call    HideCoveredObjects
    jr      xScreenJukebox

.transitionEnd
    ; The transition used the other map until now
    ld      hl, _SCRN1
    call    xDrawPanel
    jr      xScreenJukebox

.noTransition
    call    SoundUpdate
    
    ; Check if the song ended by itself
    ldh     a, [hJukeboxState]
    cp      a, JUKEBOX_PLAYING
    jr      nz, .noEnd
    ld      a, [wMusicPlayState]
    ASSERT MUSIC_STATE_STOPPED == 0
    and     a, a
    jr      nz, .noEnd
    ASSERT JUKEBOX_STOPPED == 0
    ldh     [hJukeboxState], a
    call    xDrawSettledWheel
.noEnd
    
    call    xUpdateWheel
    call    xHandleKeys
    call    xDrawObjects
    jr      xScreenJukebox

; Finish turning the wheel
xUpdateWheel:
    ld      hl, hJukeboxWheelCountdown
    ld      a, [hl]
    and     a, a
    ret     z
    dec     [hl]
    ret     nz
    
    ; Fall-through

; Draw the wheel with a song in the middle, and show it from the next frame
xDrawSettledWheel:
    ld      hl, _SCRN0 + JUKEBOX_WHEEL_Y * SCRN_VX_B + JUKEBOX_WHEEL_X
    ld      a, WHEEL_ROW_NAME_TOP
    call    xDrawWheelRow
    ldh     a, [hJukeboxSong]
    sub     a, JUKEBOX_WHEEL_SONGS / 2
    call    xWrapSong
    ld      c, JUKEBOX_WHEEL_SONGS
.loop
    push    bc
    push    af
    ld      a, WHEEL_ROW_GAP
    call    xDrawWheelRow
    pop     af
    push    af
    call    xDrawNameRow
    pop     af
    pop     bc
    inc     a
    call    xWrapSong
    dec     c
    jr      nz, .loop
    ld      a, WHEEL_ROW_GAP_BOTTOM
    call    xDrawWheelRow
    ldh     a, [hLCDC]
    and     a, ~LCDCF_BG9C00
    ldh     [hLCDC], a
    ret

; Draw the wheel halfway between 2 songs, and show it from the next frame
; @param    a   Song at the top
xDrawTurningWheel:
    call    xWrapSong
    push    af
    ld      hl, _SCRN1 + JUKEBOX_WHEEL_Y * SCRN_VX_B + JUKEBOX_WHEEL_X
    ld      a, WHEEL_ROW_GAP_TOP
    call    xDrawWheelRow
    pop     af
    ld      c, JUKEBOX_WHEEL_SONGS
.loop
    push    bc
    push    af
    call    xDrawNameRow
    ld      a, WHEEL_ROW_GAP
    call    xDrawWheelRow
    pop     af
    pop     bc
    inc     a
    call    xWrapSong
    dec     c
    jr      nz, .loop
    ld      a, WHEEL_ROW_NAME_BOTTOM
    call    xDrawWheelRow
    ldh     a, [hLCDC]
    or      a, LCDCF_BG9C00
    ldh     [hLCDC], a
    ld      a, JUKEBOX_WHEEL_STEP_FRAMES
    ldh     [hJukeboxWheelCountdown], a
    ret

; Bring a song that's up to one turn of the wheel outside of the list back
; @param    a   Song
; @return   a   Song
xWrapSong:
    cp      a, NUM_SONGS
    ret     c
    sub     a, NUM_SONGS
    cp      a, NUM_SONGS
    ret     c
    ; It was negative
    add     a, NUM_SONGS * 2
    ret

; @param    a   Song
; @param    hl  Where to draw the row, moved to the next one
xDrawNameRow:
    ; The song that's in the player is black, and the rest are gray
    ld      b, a
    ldh     a, [hJukeboxState]
    ASSERT JUKEBOX_STOPPED == 0
    and     a, a
    jr      z, .gray
    ldh     a, [hJukeboxCurrentSong]
    cp      a, b
    jr      nz, .gray
    ld      a, b
    add     a, NUM_SONGS
    ld      b, a
.gray
    ; de = xNamesMap + song * JUKEBOX_NAME_WIDTH
    ld      a, b
    ld      de, xNamesMap
    and     a, a
    jr      z, .gotName
.multiply
    ld      a, e
    add     a, JUKEBOX_NAME_WIDTH
    ld      e, a
    jr      nc, .noCarry
    inc     d
.noCarry
    dec     b
    jr      nz, .multiply
.gotName
    push    de
    ld      de, xWheelMap + WHEEL_ROW_NAME * JUKEBOX_WHEEL_WIDTH
    lb      bc, WHEEL_TILES_START, 1
    call    xCopyMap
    pop     de
    lb      bc, NAME_TILES_START, JUKEBOX_NAME_WIDTH
    call    xCopyMap
    ld      de, xWheelMap + WHEEL_ROW_NAME * JUKEBOX_WHEEL_WIDTH + JUKEBOX_WHEEL_WIDTH - 1
    ld      c, 1
    jr      xFinishRow

; @param    a   Row in gfx/jukebox/wheel.bg.png
; @param    hl  Where to draw the row, moved to the next one
xDrawWheelRow:
    ld      b, a
    add     a, a    ; * 2
    add     a, b    ; * 3
    add     a, a    ; * 6
    add     a, a    ; * 12
    add     a, b    ; * 13
    ASSERT JUKEBOX_WHEEL_WIDTH == 13
    add     a, LOW(xWheelMap)
    ld      e, a
    adc     a, HIGH(xWheelMap)
    sub     a, e
    ld      d, a
    ld      c, JUKEBOX_WHEEL_WIDTH
xFinishRow:
    ld      b, WHEEL_TILES_START
    call    xCopyMap
    ld      bc, SCRN_VX_B - JUKEBOX_WHEEL_WIDTH
    add     hl, bc
    ret

; @param    de  Source
; @param    hl  Destination
; @param    b   Number to add to each tile
; @param    c   Number of tiles
xCopyMap:
    ldh     a, [rSTAT]
    and     a, STATF_BUSY
    jr      nz, xCopyMap
    ld      a, [de]
    add     a, b
    ld      [hli], a
    inc     de
    dec     c
    jr      nz, xCopyMap
    ret

xHandleKeys:
    ldh     a, [hNewKeys]
    ld      b, a
    bit     PADB_B, b
    jr      nz, .back
    and     a, PADF_A | PADF_START
    jp      nz, xPress
    
    ldh     a, [hJukeboxFocus]
    ld      c, a
    cp      a, JUKEBOX_FOCUS_WHEEL
    jr      z, .wheel
    
    ; Move between the buttons:
    ;   Stop   Pause   Wheel
    ;       Channel 1
    ;       ...
    bit     PADB_UP, b
    jr      nz, .up
    bit     PADB_DOWN, b
    jr      nz, .down
    bit     PADB_LEFT, b
    jr      nz, .left
    bit     PADB_RIGHT, b
    ret     z
    
    ld      a, c
    ASSERT JUKEBOX_FOCUS_STOP == 0
    and     a, a
    ld      a, JUKEBOX_FOCUS_PAUSE
    jr      z, .setFocus
    ld      a, JUKEBOX_FOCUS_WHEEL
.setFocus
    ldh     [hJukeboxFocus], a
    ret
.left
    ld      a, c
    cp      a, JUKEBOX_FOCUS_PAUSE
    ret     nz
    dec     a
    jr      .setFocus
.up
    ld      a, c
    cp      a, JUKEBOX_FOCUS_CHANNELS
    ret     c
    dec     a
    jr      .setFocus
.down
    ld      a, c
    ASSERT JUKEBOX_FOCUS_STOP == 0
    and     a, a
    jr      z, .toChannels
    cp      a, JUKEBOX_FOCUS_WHEEL - 1
    ret     z
    inc     a
    jr      .setFocus
.toChannels
    ld      a, JUKEBOX_FOCUS_CHANNELS
    jr      .setFocus

.back
    ; The transition only works with the first map
    call    xDrawSettledWheel
    ld      a, SCREEN_GAME_SELECT
    jp      TransitionStart

.wheel
    bit     PADB_LEFT, b
    ld      a, JUKEBOX_FOCUS_PAUSE
    jr      nz, .setFocus
    ; Turn the wheel right away, then again for as long as the button's
    ; held
    ld      c, JUKEBOX_HOLD_DELAY
    ld      a, b
    and     a, PADF_UP | PADF_DOWN
    jr      nz, .turn
    ldh     a, [hPressedKeys]
    and     a, PADF_UP | PADF_DOWN
    ret     z
    ld      b, a
    ld      hl, hJukeboxHoldCountdown
    dec     [hl]
    ret     nz
    ld      c, JUKEBOX_HOLD_REPEAT
.turn
    ld      a, c
    ldh     [hJukeboxHoldCountdown], a
    ldh     a, [hJukeboxSong]
    bit     PADB_UP, b
    jr      z, .turnDown
    dec     a
    call    xWrapSong
    ldh     [hJukeboxSong], a
    sub     a, JUKEBOX_WHEEL_SONGS / 2
    jp      xDrawTurningWheel
.turnDown
    inc     a
    call    xWrapSong
    ldh     [hJukeboxSong], a
    sub     a, JUKEBOX_WHEEL_SONGS / 2 + 1
    jp      xDrawTurningWheel

; Press what's selected
xPress:
    ldh     a, [hJukeboxFocus]
    cp      a, JUKEBOX_FOCUS_WHEEL
    jr      z, .play
    ASSERT JUKEBOX_FOCUS_STOP == 0
    and     a, a
    jr      z, .stop
    dec     a
    ASSERT JUKEBOX_FOCUS_PAUSE == 1
    jr      z, .pause
    
    ; Turn a channel on or off
    ld      b, a
    ld      a, (AUDTERM_1_LEFT | AUDTERM_1_RIGHT) >> 1 | (AUDTERM_1_LEFT | AUDTERM_1_RIGHT) << 7 & $FF
.channelLoop
    rlca
    dec     b
    jr      nz, .channelLoop
    ld      hl, wChannelMask
    xor     a, [hl]
    ld      [hl], a
    ld      b, a
    ld      a, [wMusicSFXPanning]
    and     a, b
    ldh     [rAUDTERM], a
    ret

.stop
    ASSERT JUKEBOX_STOPPED == 0
    xor     a, a
    ldh     [hJukeboxState], a
    call    Music_Pause
    jr      xRedrawNames

.pause
    ldh     a, [hJukeboxState]
    ASSERT JUKEBOX_STOPPED == 0
    and     a, a
    ret     z
    xor     a, JUKEBOX_PLAYING ^ JUKEBOX_PAUSED
    ldh     [hJukeboxState], a
    cp      a, JUKEBOX_PAUSED
    jp      z, Music_Pause
    jp      Music_Resume

.play
    ; Pause or resume if this song is already in the player
    ldh     a, [hJukeboxState]
    and     a, a
    ldh     a, [hJukeboxSong]
    jr      z, .newSong
    ld      hl, hJukeboxCurrentSong
    cp      a, [hl]
    jr      z, .pause
.newSong
    ldh     [hJukeboxCurrentSong], a
    push    af
    call    Music_Pause
    pop     af
    ld      b, a
    add     a, a
    add     a, b
    add     a, a    ; song * 6 (2 * (Bank + Pointer))
    ld      l, a
    ASSERT LOW(SongDataTable) == 0
    ld      h, HIGH(SongDataTable)
    ld      a, [hli]
    ld      c, a
    ld      a, [hli]
    ld      e, a
    ld      a, [hli]
    ld      d, a
    push    hl
    call    Music_PrepareInst
    pop     hl
    ld      a, [hli]
    ld      c, a
    ld      a, [hli]
    ld      e, a
    ld      d, [hl]
    call    Music_Play
    ld      a, JUKEBOX_PLAYING
    ldh     [hJukeboxState], a
    
    ; Fall-through

; Show which song is in the player
xRedrawNames:
    ; The wheel gets drawn anyway when it finishes turning
    ldh     a, [hJukeboxWheelCountdown]
    and     a, a
    ret     nz
    jp      xDrawSettledWheel

; @param    b   Y position + OAM_Y_OFS
; @param    c   X position + OAM_X_OFS
; @param    d   Tile
; @param    e   Attributes
; @param    hl  Object, moved to the next one
xDrawObject:
    ld      a, b
    ld      [hli], a
    ld      a, c
    ld      [hli], a
    ld      a, d
    ld      [hli], a
    ld      a, e
    ld      [hli], a
    ret

; There are no actors on this screen: everything's always in the same place
xDrawObjects:
    ld      hl, wShadowOAM
    
    ; Level meters
    ld      bc, (9 + OAM_Y_OFS) << 8 | (8 + OAM_X_OFS)
    ld      de, wVUMeter1
.meterLoop
    push    de
    ; Leave the meter of a channel that's off or silent empty
    call    xIsChannelOn
    jr      z, .noMeter
    ldh     a, [hJukeboxState]
    cp      a, JUKEBOX_PLAYING
    jr      nz, .noMeter
    ld      a, [de]
    and     a, a
    jr      z, .noMeter
    ; 1-15 -> 5 levels, with the highest first
    ld      d, JUKEBOX_TILE_METER + 5 * 2
.levelLoop
    dec     d
    dec     d
    sub     a, 3
    jr      z, .gotLevel
    jr      nc, .levelLoop
.gotLevel
    ld      e, 0
    call    xDrawObject
.noMeter
    pop     de
    inc     de
    ld      a, c
    add     a, 8
    ld      c, a
    cp      a, 8 + OAM_X_OFS + 4 * 8
    jr      nz, .meterLoop
    
    ; Buttons, which are lit while they're in effect
    ldh     a, [hJukeboxState]
    ASSERT JUKEBOX_STOPPED == 0
    and     a, a
    ld      e, 0
    jr      nz, .notStopped
    ld      e, OAMF_PAL1
.notStopped
    ld      bc, (51 + OAM_Y_OFS) << 8 | (3 + OAM_X_OFS)
    ld      d, JUKEBOX_TILE_BUTTON_STOP
    call    xDrawButton
    ldh     a, [hJukeboxState]
    cp      a, JUKEBOX_PAUSED
    ld      e, 0
    jr      nz, .notPaused
    ld      e, OAMF_PAL1
.notPaused
    ld      c, 28 + OAM_X_OFS
    ld      d, JUKEBOX_TILE_BUTTON_PAUSE
    call    xDrawButton
    
    ; Channel buttons
    ld      bc, (74 + OAM_Y_OFS) << 8 | (32 + OAM_X_OFS)
    ld      e, LOW(wVUMeter1)
.channelLoop
    push    de
    call    xIsChannelOn
    ld      de, JUKEBOX_TILE_CHANNEL_ON << 8
    jr      nz, .channelOn
    ld      d, JUKEBOX_TILE_CHANNEL_OFF
.channelOn
    call    xDrawObject
    inc     d
    inc     d
    ld      c, 32 + 8 + OAM_X_OFS
    call    xDrawObject
    ld      c, 32 + OAM_X_OFS
    ld      a, b
    add     a, 16
    ld      b, a
    pop     de
    inc     e
    cp      a, 74 + OAM_Y_OFS + 4 * 16
    jr      nz, .channelLoop
    
    ; Arrow that points at the selected song
    ldh     a, [hJukeboxFocus]
    cp      a, JUKEBOX_FOCUS_WHEEL
    ld      e, 0
    jr      z, .focused
    ld      e, OAMF_PAL1
.focused
    push    af
    ld      bc, (67 + OAM_Y_OFS) << 8 | (152 + OAM_X_OFS)
    ld      d, JUKEBOX_TILE_ARROW
    call    xDrawObject
    pop     af
    jr      z, .noCursor
    
    ; Cursor around the selected button
    ; a = focus
    ld      de, xCursorPositions
    add     a, a
    add     a, e
    ld      e, a
    jr      nc, .noCarry
    inc     d
.noCarry
    ld      a, [de]
    ld      c, a
    inc     de
    ld      a, [de]
    ld      b, a
    ldh     a, [hFrameCounter]
    and     a, 1 << 4
    swap    a
    ld      d, a
    ; Top left, moving outwards by a pixel to the beat
    ld      a, b
    sub     a, d
    ld      b, a
    ld      a, c
    sub     a, d
    ld      c, a
    ld      a, d
    add     a, a
    push    af      ; a = difference in distance
    ld      de, JUKEBOX_TILE_CURSOR << 8
    call    xDrawObject
    ; Top right
    pop     af
    push    af
    add     a, c
    add     a, JUKEBOX_CURSOR_WIDTH
    ld      c, a
    ld      e, OAMF_XFLIP
    call    xDrawObject
    ; Bottom right
    pop     af
    push    af
    add     a, b
    add     a, JUKEBOX_CURSOR_HEIGHT
    ld      b, a
    ld      e, OAMF_XFLIP | OAMF_YFLIP
    call    xDrawObject
    ; Bottom left
    pop     af
    cpl
    inc     a
    add     a, c
    sub     a, JUKEBOX_CURSOR_WIDTH
    ld      c, a
    ld      e, OAMF_YFLIP
    call    xDrawObject
.noCursor
    
    ; Hide the rest
    ld      a, l
    cp      a, LOW(wShadowOAM.end)
    ret     z
.hideLoop
    xor     a, a
    ld      [hl], a
    ld      a, l
    add     a, sizeof_OAM_ATTRS
    ld      l, a
    cp      a, LOW(wShadowOAM.end)
    jr      nz, .hideLoop
    ret

DEF JUKEBOX_CURSOR_WIDTH EQU 15
DEF JUKEBOX_CURSOR_HEIGHT EQU 2

; X, Y position of the cursor for each button
xCursorPositions:
    DB 0 + OAM_X_OFS, 52 + OAM_Y_OFS
    DB 25 + OAM_X_OFS, 52 + OAM_Y_OFS
    FOR CHANNEL, 4
        DB 28 + OAM_X_OFS, 73 + CHANNEL * 16 + OAM_Y_OFS
    ENDR

; @param    e   LOW(wVUMeter1) + channel
; @return   nz  if the channel is on
xIsChannelOn:
    push    bc
    ld      a, e
    sub     a, LOW(wVUMeter1) - 1
    ld      b, a
    ld      a, [wChannelMask]
    rlca
.loop
    rrca
    dec     b
    jr      nz, .loop
    and     a, AUDTERM_1_RIGHT
    pop     bc
    ret

; @param    b   Y position + OAM_Y_OFS
; @param    c   X position + OAM_X_OFS
; @param    d   Tile for the middle
; @param    e   Attributes
; @param    hl  Object, moved to the next one
xDrawButton:
    push    de
    ld      d, JUKEBOX_TILE_BUTTON_LEFT
    call    xDrawObject
    pop     de
    ld      a, c
    add     a, 4
    ld      c, a
    call    xDrawObject
    ld      a, c
    add     a, 5
    ld      c, a
    ld      d, JUKEBOX_TILE_BUTTON_RIGHT
    jp      xDrawObject

xPanelMap:
    ; The rest of the picture shows what the wheel looks like
    INCBIN "res/jukebox/background.bg.tilemap", 0, SCRN_X_B * SCRN_Y_B
xWheelMap:
    INCBIN "res/jukebox/wheel.bg.tilemap"
xNamesMap:
    ; In gray, then in black
    INCBIN "res/jukebox/songs.bg.tilemap"
.end
    ASSERT .end - xNamesMap == JUKEBOX_NAME_WIDTH * NUM_SONGS * 2

xBackgroundTiles:
    INCBIN "res/jukebox/background.bg.2bpp"
xWheelTiles:
    INCBIN "res/jukebox/wheel.bg.2bpp"
xNameTiles:
    INCBIN "res/jukebox/songs.bg.2bpp"
.end
xBackgroundTilesEnd:
DEF WHEEL_TILES_START EQU (xWheelTiles - xBackgroundTiles) / 16
DEF NAME_TILES_START EQU (xNameTiles - xBackgroundTiles) / 16
    ; The screen transition uses the last tile
    ASSERT xBackgroundTilesEnd - xBackgroundTiles < 256 * 16
xSpriteTiles:
    INCBIN "res/jukebox/sprites.obj.2bpp"
    INCBIN "res/game-select/cursor.obj.2bpp"
.end
