INCLUDE "constants/hardware.inc"
INCLUDE "constants/transition.inc"
INCLUDE "constants/screens.inc"
INCLUDE "constants/games/battleship.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/sfx.inc"
INCLUDE "constants/SoundSystem.inc"
INCLUDE "constants/engine.inc"

SECTION UNION "Game Variables", HRAM

hEndDelay:
    DS 1

; Index of the last large explosion created
hLargeExplosionIndex:
    DS 1
; Actor index of the back of the ship, once the ship sails off
hShipBackActor:
    DS 1

SECTION "Battleship Game Setup", ROMX

xGameSetupBattleship::
    ; Set palettes
    ld      a, BATTLESHIP_BGP
    ldh     [hBGP], a
    ld      a, BATTLESHIP_OBP0
    ldh     [hOBP0], a
    ld      a, BATTLESHIP_OBP1
    ldh     [hOBP1], a
    
    ; Set appropriate LCDC flags
    ld      a, LCDCF_ON | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_BGON | LCDCF_OBJ16 | LCDCF_OBJON
    ldh     [hLCDC], a
    
    ; Set initial Y scroll
    ld      a, BATTLESHIP_INITIAL_Y
    ldh     [hSCY], a
    
    ; Load background tiles
    ASSERT BANK(xBackgroundTiles) == BANK(@)
    ld      de, xBackgroundTiles
    ld      hl, $9000
    ld      bc, xBackgroundTiles.end - xBackgroundTiles
    rst     LCDMemcopy
    
    ; Load sprite tiles
    ASSERT BANK(xSpriteTiles) == BANK(@)
    ASSERT xSpriteTiles == xBackgroundTiles.end
    ; de = xSpriteTiles
    ld      hl, $8000
    ld      bc, xSpriteTiles.end - xSpriteTiles
    rst     LCDMemcopy
    
    ; Repeat the 6-tile-high ocean pattern 3 times vertically onto the
    ; tilemap
    ASSERT BATTLESHIP_OCEAN_SIZE * 3 == SCRN_Y_B
    
    ; Load first background map
    ; The second map has to wait, because the transition is still using it
    ASSERT BANK(xMap1) == BANK(@)
    ASSERT xMap1 == xSpriteTiles.end
    ; de = xMap1
    ld      hl, _SCRN0
    ld      c, BATTLESHIP_OCEAN_SIZE
    call    LCDMemcopyMap
    ld      de, xMap1
    ld      c, BATTLESHIP_OCEAN_SIZE
    call    LCDMemcopyMap
    ld      de, xMap1
    ld      c, BATTLESHIP_OCEAN_SIZE
    call    LCDMemcopyMap
    ; 1 extra time for scrolling
    ld      de, xMap1
    ld      c, BATTLESHIP_OCEAN_SIZE
    call    LCDMemcopyMap
    ; Create the Ship actor
    ASSERT BANK(xActorShipCannonDefinition) == BANK(@)
    ld      de, xActorShipCannonDefinition
    call    ActorNew
    ASSERT BANK(xActorShipDefinition) == BANK(@)
    ASSERT xActorShipDefinition == xActorShipCannonDefinition.end
    ; de = xActorShipDefinition
    call    ActorNew
    
    ; Delay after the music ends
    ld      a, BATTLESHIP_END_DELAY
    ldh     [hEndDelay], a
    
    xor     a, a
    ldh     [hLargeExplosionIndex], a
    ; Actors other than large explosions don't use tile streaming
    ldh     [hTileStreamingEnable], a
    
    ld      a, BATTLESHIP_CUE_TIME
    ld      c, BANK(xHitTableBattleship)
    ASSERT BANK(xHitTableBattleshipPractice) == BANK(xHitTableBattleship)
    ld      hl, xHitTableBattleship
    ld      de, xHitTableBattleshipPractice
    call    SelectPracticeData
    call    WarningInit
    
    ; Set up game data
    ld      c, BANK(xHitTableBattleship)
    ASSERT BANK(xHitTableBattleshipPractice) == BANK(xHitTableBattleship)
    ld      hl, xHitTableBattleship
    ld      de, xHitTableBattleshipPractice
    call    SelectPracticeData
    jp      EngineInit

xBackgroundTiles:
    INCBIN "res/battleship/background.bg.2bpp"
.end

xSpriteTiles:
    INCBIN "res/battleship/ship-obp0.obj.2bpp"
    INCBIN "res/battleship/ship-obp1.obj.2bpp"
    ; Remove the first 2 tiles which are blank on purpose to get rid of
    ; any blank objects in the image
    INCBIN "res/battleship/boat.obj.2bpp", 16 * 2
    INCBIN "res/battleship/boat-motor.obj.2bpp"
    INCBIN "res/battleship/projectile.obj.2bpp"
    INCBIN "res/battleship/small-explosion.obj.2bpp"
.end

xMap1:
    INCBIN "res/battleship/background.bg.tilemap", 0, BATTLESHIP_OCEAN_SIZE * SCRN_X_B
.end
xMap2:
    INCBIN "res/battleship/background.bg.tilemap", BATTLESHIP_OCEAN_SIZE * SCRN_X_B
.end

xActorShipCannonDefinition:
    DB ACTOR_SHIP_CANNON
    DB BATTLESHIP_CANNON_X, BATTLESHIP_CANNON_Y + BATTLESHIP_START_OFFSET
    DB 0, BATTLESHIP_START_SPEED
.end
xActorShipDefinition:
    DB ACTOR_SHIP
    DB BATTLESHIP_SHIP_X, BATTLESHIP_SHIP_Y + BATTLESHIP_START_OFFSET
    DB 0, BATTLESHIP_START_SPEED

xGameBattleship::
    rst     WaitVBlank
    
    ; Check if currently transitioning to another screen
    ldh     a, [hTransitionState]
    ASSERT TRANSITION_STATE_OFF == 0
    and     a, a
    jr      z, .noTransition
    
    call    TransitionUpdate
    
    ; Check if the transition just ended
    ldh     a, [hTransitionState]
    ASSERT TRANSITION_STATE_OFF == 0
    and     a, a
    jr      nz, xGameBattleship
    
    ; Load the second background map, now that the transition is done with
    ; it, with 1 extra time for scrolling
    ld      hl, _SCRN1
    REPT 4
    ld      de, xMap2
    ld      c, BATTLESHIP_OCEAN_SIZE
    call    LCDMemcopyMap
    ENDR
    
    ; Start music
    ld      c, BANK(Inst_Battleship)
    ld      de, Inst_Battleship
    call    Music_PrepareInst
    ld      c, BANK(Music_Battleship)
    ASSERT BANK(Music_BattleshipPractice) == BANK(Music_Battleship)
    ld      hl, Music_Battleship
    ld      de, Music_BattleshipPractice
    call    SelectPracticeData
    call    Music_Play
    jr      xGameBattleship

.noTransition
    ; All directions perform the same action -> combine them into the
    ; Left bit
    ldh     a, [hNewKeys]
    ld      b, a
    and     a, PADF_RIGHT | PADF_UP | PADF_DOWN
    jr      z, .noChange
    ld      a, b
    and     a, LOW(~(PADF_RIGHT | PADF_UP | PADF_DOWN))
    set     PADB_LEFT, a
    ldh     [hNewKeys], a
.noChange
    
    call    EngineUpdate
    call    ActorsUpdate
    
    ; The ship is on its way out once the end delay is over
    ldh     a, [hEndDelay]
    and     a, a
    jr      z, .shipOk
    ; Stop the ship when it gets into place
    ld      a, [wActorYPosTable + BATTLESHIP_SHIP_ACTOR]
    cp      a, BATTLESHIP_SHIP_Y
    jr      nz, .shipOk
    xor     a, a
    ld      [wActorYSpeedTable + BATTLESHIP_SHIP_ACTOR], a
    ld      [wActorYSpeedTable + BATTLESHIP_CANNON_ACTOR], a
.shipOk
    
    ; Check for warning about a boat
    call    WarningUpdate
    call    nz, .cueBoat
    
    ld      a, [wMusicSyncData]
    ASSERT SYNC_NONE == -1
    inc     a
    jr      z, .noBoat
    dec     a   ; Undo inc
    ASSERT BATTLESHIP_BOATB_LEFT == 0
    rra     ; Move bit 0 into carry
    call    c, .boatLeft
    ld      a, [wMusicSyncData]
    bit     BATTLESHIP_BOATB_RIGHT, a
    call    nz, .boatRight
.noBoat
    
    ; Check for shooting the cannon
    ldh     a, [hEndDelay]
    and     a, a
    jr      z, .retShootRight
    ldh     a, [hNewKeys]
    bit     PADB_LEFT, a
    jp      nz, .shootLeft
.retShootLeft
    ASSERT PADB_A == 0
    rra     ; Move bit 0 into carry
    jp      c, .shootRight
.retShootRight
    
    ; Scroll the background
    ld      hl, hSCY
    dec     [hl]
    jr      nz, .noReset
    ld      [hl], BATTLESHIP_INITIAL_Y
.noReset
    ; Check if the game is over
    ld      a, [wMusicPlayState]
    ASSERT MUSIC_STATE_STOPPED == 0
    and     a, a
    jr      nz, .notOver
    ldh     a, [hEndDelay]
    and     a, a
    jr      z, .sailOff
    ; The explosions are over by the last few frames
    cp      a, SHIP_BACK_COPY_COUNT + 1
    call    c, xCopyShipBackTiles
    ld      hl, hEndDelay
    dec     [hl]
    call    z, xCreateShipBack
    jr      .notOver
    
.sailOff
    ; Sail up off the screen, faster and faster
    ldh     a, [hFrameCounter]
    and     a, BATTLESHIP_SAIL_OFF_ACCELERATION - 1
    jr      nz, .sameSpeed
    ld      hl, wActorYSpeedTable + BATTLESHIP_SHIP_ACTOR
    dec     [hl]
    ld      a, [hl]
    ld      hl, wActorYSpeedTable + BATTLESHIP_CANNON_ACTOR
    ld      [hl], a
    ld      hl, wActorYSpeedTable
    call    xGetShipBackEntry
    ld      [hl], a
.sameSpeed
    ld      hl, wActorYPosTable
    call    xGetShipBackEntry
    ld      a, [hl]
    cp      a, LOW(-BATTLESHIP_SHIP_HEIGHT)
    jr      nc, .notOver    ; Partly above the top of the screen
    cp      a, SCRN_Y + 1
    jr      c, .notOver     ; On the screen, or just about to be
    
    ; Game is over -> go to the overall rating screen
    call    GameOver
    jp      xGameBattleship

.notOver
    ; Update the background (ocean waves) every 16 frames
    ldh     a, [hFrameCounter]
    and     a, 15
    jp      nz, xGameBattleship
    ; Toggle the background tilemap
    ldh     a, [hLCDC]
    xor     a, LCDCF_BG9800 ^ LCDCF_BG9C00
    ldh     [hLCDC], a
    jp      xGameBattleship

.cueBoat
    ; a = hit keys
    ld      b, SFX_BOAT_BOTH
    cp      a, PADF_LEFT | PADF_A
    jr      z, .gotCueSFX
    ld      b, SFX_BOAT_LEFT
    ASSERT PADB_A == 0
    rra     ; Move bit 0 into carry
    jr      nc, .gotCueSFX
    ld      b, SFX_BOAT_RIGHT
.gotCueSFX
    push    bc
    call    SFX_Play
    pop     bc
    ld      a, b
    cp      a, SFX_BOAT_RIGHT
    jr      z, .cueRight
    push    bc
    ASSERT BANK(xActorBoatPeekLeftDefinition) == BANK(@)
    ld      de, xActorBoatPeekLeftDefinition
    call    ActorNew
    pop     bc
    ld      a, b
    cp      a, SFX_BOAT_LEFT
    ret     z
.cueRight
    ASSERT BANK(xActorBoatPeekRightDefinition) == BANK(@)
    ld      de, xActorBoatPeekRightDefinition
    jp      ActorNew

.boatLeft
    ASSERT BANK(xActorBoatLeftDefinition) == BANK(@)
    ld      de, xActorBoatLeftDefinition
    jp      ActorNew
    ASSERT CEL_BOAT_LEFT == 0
    ; No need to modify cel
.boatRight
    ASSERT BANK(xActorBoatRightDefinition) == BANK(@)
    ld      de, xActorBoatRightDefinition
    call    ActorNew
    ; Use right-turning animation
    ld      hl, wActorCelTable
    add     hl, bc
    ld      [hl], CEL_BOAT_RIGHT
    ret

.shootLeft
    ASSERT BANK(xActorProjectileLeftDefinition) == BANK(@)
    ld      de, xActorProjectileLeftDefinition
    call    ActorNew
    ASSERT CEL_BOAT_LEFT == 0
    ; No need to modify cel
    
    ld      b, SFX_EXPLOSION
    call    SFX_Play
    
    ; Restore A with hNewKeys for checking shoot right
    ldh     a, [hNewKeys]
    jp      .retShootLeft
.shootRight
    ASSERT BANK(xActorProjectileRightDefinition) == BANK(@)
    ld      de, xActorProjectileRightDefinition
    call    ActorNew
    ld      hl, wActorCelTable
    add     hl, bc
    ld      [hl], CEL_PROJECTILE_RIGHT
    
    ld      b, SFX_EXPLOSION
    call    SFX_Play
    
    jp      .retShootRight

xActorBoatLeftDefinition:
    DB ACTOR_BOAT_LEFT
    DB BOAT_LEFT_X, BOAT_Y
    DB BOAT_SPEED_X, BOAT_SPEED_Y
xActorBoatRightDefinition:
    DB ACTOR_BOAT_RIGHT
    DB BOAT_RIGHT_X, BOAT_Y
    DB BOAT_SPEED_X, BOAT_SPEED_Y

xActorBoatPeekLeftDefinition:
    DB ACTOR_BOAT_PEEK
    DB BOAT_LEFT_X, BOAT_PEEK_Y
    DB 0, BOAT_PEEK_SPEED_Y
xActorBoatPeekRightDefinition:
    DB ACTOR_BOAT_PEEK
    DB BOAT_RIGHT_X, BOAT_PEEK_Y
    DB 0, BOAT_PEEK_SPEED_Y

xActorProjectileLeftDefinition:
    DB ACTOR_PROJECTILE
    DB PROJECTILE_X, PROJECTILE_Y
    DB PROJECTILE_LEFT_SPEED_X, PROJECTILE_SPEED_Y
xActorProjectileRightDefinition:
    DB ACTOR_PROJECTILE
    DB PROJECTILE_X, PROJECTILE_Y
    DB PROJECTILE_RIGHT_SPEED_X, PROJECTILE_SPEED_Y

; Copy part of the tiles for the back of the ship. All of them at once would take
; longer than a frame.
; @param    a   Part number, from SHIP_BACK_COPY_COUNT down to 1
xCopyShipBackTiles:
    ; Offset = (a - 1) * SHIP_BACK_COPY_SIZE
    ld      hl, 0
    ld      bc, SHIP_BACK_COPY_SIZE
.offsetLoop
    dec     a
    jr      z, .copy
    add     hl, bc
    jr      .offsetLoop
.copy
    push    hl
    ld      de, xShipBackTiles
    add     hl, de
    ld      d, h
    ld      e, l
    pop     hl
    ld      bc, $8000 + SHIP_BACK_TILES_START * 16
    add     hl, bc
    ld      bc, SHIP_BACK_COPY_SIZE
    rst     LCDMemcopy
    ret

; Put the back of the ship under the front, just off the screen
xCreateShipBack:
    ld      de, xActorShipBackDefinition
    call    ActorNew
    ld      a, c
    ldh     [hShipBackActor], a
    ; Keep in step with the front
    ld      a, [wActorCelTable + BATTLESHIP_SHIP_ACTOR]
    ld      hl, wActorCelTable
    add     hl, bc
    ld      [hl], a
    ld      a, [wActorCelCountdownTable + BATTLESHIP_SHIP_ACTOR]
    ld      hl, wActorCelCountdownTable
    add     hl, bc
    ld      [hl], a
    ld      a, [wActorYSpeedAccTable + BATTLESHIP_SHIP_ACTOR]
    ld      hl, wActorYSpeedAccTable
    add     hl, bc
    ld      [hl], a
    ret

xActorShipBackDefinition:
    DB ACTOR_SHIP_BACK
    DB BATTLESHIP_SHIP_X, BATTLESHIP_SHIP_Y + BATTLESHIP_SHIP_HEIGHT
    DB 0, 0

xShipBackTiles:
    INCBIN "res/battleship/ship-back-obp0.obj.2bpp"
    INCBIN "res/battleship/ship-back-obp1.obj.2bpp"
.end
    ASSERT .end - xShipBackTiles == SHIP_BACK_COPY_COUNT * SHIP_BACK_COPY_SIZE
    ASSERT .end - xShipBackTiles <= LARGE_EXPLOSION_COUNT * ACTOR_RESERVED_TILE_COUNT * 16

; @param    hl  Actor table
; @return   hl  Pointer to the entry for the back of the ship
; @destroys b
xGetShipBackEntry:
    ld      b, a
    ldh     a, [hShipBackActor]
    add     a, l
    ld      l, a
    adc     a, h
    sub     a, l
    ld      h, a
    ld      a, b
    ret

SECTION "Battleship Boat Actors", ROMX

xActorBoatLeft::
    ; Kill if shot
    ldh     a, [hNewKeys]
    bit     PADB_LEFT, a
    ret     z
    ld      de, PADF_LEFT << 8 | 0
    jr      xShootBoat

xActorBoatRight::
    ; Kill if shot
    ldh     a, [hNewKeys]
    bit     PADB_A, a
    ret     z
    ld      de, PADF_A << 8 | 1
    ; Fall-through

; Blow up a boat
; @param    bc  Actor index
; @param    d   The boat's hit key
; @param    e   Side (0 = left, 1 = right)
xShootBoat:
    push    bc
    ; Manually kill before creating new actors
    ld      hl, wActorTypeTable
    add     hl, bc
    ld      [hl], ACTOR_EMPTY
    
    ; A Perfect shot gets a large explosion
    ldh     a, [hLastHitRating]
    cp      a, HIT_PERFECT
    jr      nz, .small
    ldh     a, [hLastRatedKeys]
    and     a, d
    jr      z, .small
    
    ; Use the tiles that haven't been used for the longest
    ldh     a, [hLargeExplosionIndex]
    inc     a
    cp      a, LARGE_EXPLOSION_COUNT
    jr      c, .indexOk
    xor     a, a
.indexOk
    ldh     [hLargeExplosionIndex], a
    ld      d, a    ; Save for getting the definition
    
    ; Kill any explosion that's still using them
    add     a, ACTOR_LARGE_EXPLOSION_1
    ld      hl, wActorTypeTable
    ld      c, MAX_ACTOR_COUNT
.killLoop
    cp      a, [hl]
    jr      nz, .noKill
    ld      [hl], ACTOR_EMPTY
.noKill
    inc     hl
    dec     c
    jr      nz, .killLoop
    
    ; Create the explosion
    ld      a, d
    add     a, a    ; index * 2
    add     a, e    ; index * 2 + side
    ld      d, a
    add     a, a    ; * 2
    add     a, a    ; * 4
    add     a, d    ; * 5 (Definition size)
    add     a, LOW(xActorLargeExplosionDefinitions)
    ld      l, a
    adc     a, HIGH(xActorLargeExplosionDefinitions)
    sub     a, l
    ld      h, a
    push    de
    ld      d, h
    ld      e, l
    call    ActorNew
    pop     de
    ; When both boats are shot at once, only one explosion's tiles can be
    ; copied per frame -> keep the right one a frame behind
    ld      hl, wActorCelCountdownTable
    add     hl, bc
    ld      a, [hl]
    add     a, e
    ld      [hl], a
    jr      .done
    
.small
    ld      a, e
    and     a, a
    ld      de, xActorSmallExplosionLeftDefinitions
    jr      z, .gotSmall
    ld      de, xActorSmallExplosionRightDefinitions
.gotSmall
    call    ActorNew
    call    ActorNew
    
.done
    pop     bc
    ; Skip update
    pop     af
    jp      ActorsUpdate.next

xActorLargeExplosionDefinitions:
    FOR INDEX, LARGE_EXPLOSION_COUNT
    DB ACTOR_LARGE_EXPLOSION_1 + INDEX
    DB EXPLOSION_LEFT_X, LARGE_EXPLOSION_Y
    DB 0, 0
    DB ACTOR_LARGE_EXPLOSION_1 + INDEX
    DB EXPLOSION_RIGHT_X, LARGE_EXPLOSION_Y
    DB 0, 0
    ENDR

xActorSmallExplosionLeftDefinitions:
    DB ACTOR_SMALL_EXPLOSION
    DB EXPLOSION_LEFT_X, EXPLOSION_Y
    DB 0, 0
    DB ACTOR_SMALL_EXPLOSION
    DB EXPLOSION_LEFT_X + 8, EXPLOSION_Y + 8
    DB 0, 0
xActorSmallExplosionRightDefinitions:
    DB ACTOR_SMALL_EXPLOSION
    DB EXPLOSION_RIGHT_X, EXPLOSION_Y
    DB 0, 0
    DB ACTOR_SMALL_EXPLOSION
    DB EXPLOSION_RIGHT_X + 8, EXPLOSION_Y + 8
    DB 0, 0
