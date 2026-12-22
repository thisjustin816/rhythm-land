INCLUDE "constants/hardware.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/transition.inc"
INCLUDE "constants/screens.inc"
INCLUDE "constants/sfx.inc"
INCLUDE "constants/SoundSystem.inc"
INCLUDE "constants/engine.inc"
INCLUDE "constants/games/pancake.inc"

SECTION UNION "Game Variables", HRAM

hEndDelay:
    DS 1

; How cooked the last pancake was, for using an appropriate cel after
; flipped onto the counter
hLastPancakeCooked:
    DS 1

; Number of frames to keep the pancake on the counter for longer
hCounterCountdown:
    DS 1

; Number of frames left of the pan being flipped, or 0 if it isn't
hPanCountdown:
    DS 1

SECTION "Pancake Game Setup", ROMX

xGameSetupPancake::
    ; Set palettes
    ld      a, BGP_PANCAKE
    ldh     [hBGP], a
    ld      a, OBP0_PANCAKE
    ldh     [hOBP0], a
    
    ; Set appropriate LCDC flags
    ld      a, LCDCF_ON | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_BGON | LCDCF_OBJ16 | LCDCF_OBJON
    ldh     [hLCDC], a
    
    ; Load background tiles
    ASSERT BANK(xBackgroundTiles9000) == BANK(@)
    ld      de, xBackgroundTiles9000
    ld      hl, $9000
    ld      bc, xBackgroundTiles9000.end - xBackgroundTiles9000
    rst     LCDMemcopy
    ASSERT BANK(xBackgroundTiles8800) == BANK(@)
    ASSERT xBackgroundTiles8800 == xBackgroundTiles9000.end
    ; de = xBackgroundTiles8800
    ld      hl, $8800
    ld      bc, xBackgroundTiles8800.end - xBackgroundTiles8800
    rst     LCDMemcopy
    
    ; Load background map
    ASSERT BANK(xMap) == BANK(@)
    ASSERT xMap == xBackgroundTiles8800.end
    ; de = xMap
    ld      hl, _SCRN0
    ld      c, SCRN_Y_B
    call    LCDMemcopyMap
    
    ; Load the rat's tiles
    ASSERT BANK(xRatTiles) == BANK(@)
    ld      de, xRatTiles
    ld      hl, $8000
    ld      bc, ACTOR_RESERVED_TILE_COUNT * 16
    rst     LCDMemcopy
    ld      hl, $8000 + RAT_TILES_2 * 16
    ld      bc, xRatTiles.end - xRatTiles - ACTOR_RESERVED_TILE_COUNT * 16
    rst     LCDMemcopy
    
    ; Create the rat, which has to be the first actor to use those tiles
    ASSERT BANK(xActorRatDefinition) == BANK(@)
    ld      de, xActorRatDefinition
    call    ActorNew
    
    ; Enable tile streaming
    ld      a, 1
    ldh     [hTileStreamingEnable], a
    
    ; No pancake is waiting on the counter
    ld      a, -1
    ldh     [hCounterCountdown], a
    
    ; The pan isn't being flipped
    xor     a, a
    ldh     [hPanCountdown], a
    
    ; Delay after the music ends
    ld      a, END_DELAY
    ldh     [hEndDelay], a
    
    ld      a, PANCAKE_WARNING_TIME
    ld      c, BANK(xHitTablePancake)
    ASSERT BANK(xHitTablePancakePractice) == BANK(xHitTablePancake)
    ld      hl, xHitTablePancake
    ld      de, xHitTablePancakePractice
    call    SelectPracticeData
    call    WarningInit
    
    ; Set up game data
    ld      c, BANK(xHitTablePancake)
    ASSERT BANK(xHitTablePancakePractice) == BANK(xHitTablePancake)
    ld      hl, xHitTablePancake
    ld      de, xHitTablePancakePractice
    call    SelectPracticeData
    jp      EngineInit

xBackgroundTiles9000:
    INCBIN "res/pancake/background.bg.2bpp", 0, 128 * 16
.end
xBackgroundTiles8800:
    INCBIN "res/pancake/background.bg.2bpp", 128 * 16
.end
    ; The transition uses the last tile
    ASSERT @ - xBackgroundTiles9000 <= 255 * 16

; The whole background, and then the rows that have the pan in them for each
; cel of it being flipped
xMap:
    INCBIN "res/pancake/background.bg.tilemap"

xRatTiles:
    INCBIN "res/pancake/rat.obj.2bpp"
.end

xGamePancake::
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
    jr      nz, xGamePancake
    
    ; Use the window's map for flipping the pan, now that the transition is
    ; done with it
    ld      de, xMap
    ld      hl, _SCRN1
    ld      c, SCRN_Y_B
    call    LCDMemcopyMap
    
    ; Start music
    ld      c, BANK(Inst_Pancake)
    ld      de, Inst_Pancake
    call    Music_PrepareInst
    ld      c, BANK(Music_Pancake)
    ASSERT BANK(Music_PancakePractice) == BANK(Music_Pancake)
    ld      hl, Music_Pancake
    ld      de, Music_PancakePractice
    call    SelectPracticeData
    call    Music_Play
    jr      xGamePancake

.noTransition
    call    EngineUpdate
    call    ActorsUpdate
    
    ; Check for warning about a flip
    call    WarningUpdate
    jr      z, .noWarning
    ld      b, SFX_PANCAKE_TIMER
    call    SFX_Play
    ASSERT BANK(xActorSteamDefinition) == BANK(@)
    ld      de, xActorSteamDefinition
    call    ActorNew
.noWarning
    
    ldh     a, [hPanCountdown]
    and     a, a
    jr      z, .noFlip
    call    .updatePan
    jr      xGamePancake
.noFlip
    
    ; Check if the game is over
    ld      a, [wMusicPlayState]
    ASSERT MUSIC_STATE_STOPPED == 0
    and     a, a
    jr      nz, xGamePancake
    ld      hl, hEndDelay
    dec     [hl]
    jr      nz, xGamePancake
    
    ; Game is over -> go to the overall rating screen
    call    GameOver
    jr      xGamePancake

.updatePan
    dec     a
    ldh     [hPanCountdown], a
    ld      de, xMap + SCRN_Y_B * SCRN_X_B
    cp      a, PAN_FLIP_CEL_TIME * 2
    jr      z, .drawPan
    ld      de, xMap + (SCRN_Y_B + PAN_HEIGHT) * SCRN_X_B
    cp      a, PAN_FLIP_CEL_TIME
    jr      z, .drawPan
    ld      de, xMap + PAN_TILE_Y * SCRN_X_B
    dec     a
    jr      z, .drawPan
    inc     a
    ret     nz
    ; Always finish on the first map, since the transition needs the second
    ldh     a, [hLCDC]
    and     a, LCDCF_BG9C00
    ret     z
.drawPan
    ; Draw on the map that isn't being shown, and then show it
    ld      hl, _SCRN0 + PAN_TILE_Y * SCRN_VX_B
    ldh     a, [hLCDC]
    and     a, LCDCF_BG9C00
    jr      nz, .gotMap
    ld      h, HIGH(_SCRN1 + PAN_TILE_Y * SCRN_VX_B)
.gotMap
    ld      c, PAN_HEIGHT
    call    LCDMemcopyMap
    ldh     a, [hLCDC]
    xor     a, LCDCF_BG9800 ^ LCDCF_BG9C00
    ldh     [hLCDC], a
    ret

xActorRatDefinition:
    DB ACTOR_RAT
    DB RAT_X, RAT_Y
    DB 0, 0

; Cheer for a Perfect flip, and slump for a Bad or missed one
xActorRat::
    ldh     a, [hNewKeys]
    ASSERT PADB_A == 0
    rra     ; Move bit 0 to carry
    jr      nc, .noFlip
    ldh     a, [hLastHitRating]
    ASSERT HIT_BAD == 0
    and     a, a
    jr      z, .slump
    ASSERT HIT_OK == 1 && HIT_PERFECT == 2
    dec     a
    ret     z
    ld      a, CEL_RAT_CHEER
    jp      ActorSetAnimationOverride
.noFlip
    call    IsHitMissed
    ret     nz
.slump
    ld      a, CEL_RAT_SLUMP
    jp      ActorSetAnimationOverride

xActorSteamDefinition:
    DB ACTOR_STEAM
    DB STEAM_X, STEAM_Y
    DB 0, STEAM_SPEED

SECTION "Large Pancake Cue", ROMX

xCueLargePancake::
    ; Create a Large Pancake actor
    ASSERT BANK(xActorLargePancakeDefinition) == BANK(@)
    ld      de, xActorLargePancakeDefinition
    jp      ActorNew

xActorLargePancakeDefinition:
    DB ACTOR_LARGE_PANCAKE
    DB PANCAKE_X, PANCAKE_START_Y
    DB 0, PANCAKE_FALL_SPEED

SECTION "Small Pancake Cue", ROMX

xCueSmallPancake::
    ; Create a Small Pancake actor
    ASSERT BANK(xActorSmallPancakeDefinition) == BANK(@)
    ld      de, xActorSmallPancakeDefinition
    jp      ActorNew

xActorSmallPancakeDefinition:
    DB ACTOR_SMALL_PANCAKE
    DB PANCAKE_X, PANCAKE_START_Y
    DB 0, PANCAKE_FALL_SPEED

SECTION "Pancake Actor", ROMX

xActorPancake::
    ; Use D as the flag to allow flipping
    ASSERT HIGH(MAX_ACTOR_COUNT - 1) == 0
    ld      d, b    ; b = 0
    
    ; Check if the pancake is finished falling (landed on the pan)
    ld      hl, wActorYPosTable
    add     hl, bc
    ; Negative -> still above the pan
    bit     7, [hl]
    jr      nz, .stillFalling
    ld      a, [hl]
    cp      a, PANCAKE_Y
    jr      c, .stillFalling
    jr      z, .noLand
    
    ; Ensure the position is correct before resetting speed
    ld      [hl], PANCAKE_Y
    ; Land on the pan -> stop falling
    ld      hl, wActorYSpeedTable
    add     hl, bc
    ASSERT HIGH(MAX_ACTOR_COUNT - 1) == 0
    ld      [hl], b     ; b = 0
    jr      .noLand

.stillFalling
    ; No flipping
    inc     d

.noLand
    ; Check if the pancake has landed on the counter
    ld      hl, wActorXPosTable
    add     hl, bc
    ld      a, [hl]
    ; Add 1 to check for <= instead of <
    cp      a, PANCAKE_COUNTER_X + 1
    jr      c, .noLandCounter
    
    ; Ensure the position is correct before resetting speed
    ld      [hl], PANCAKE_COUNTER_X
    ; Land on the counter -> stop moving
    ld      hl, wActorXSpeedTable
    add     hl, bc
    ASSERT HIGH(MAX_ACTOR_COUNT - 1) == 0
    ld      [hl], b     ; b = 0
    ; The pancake is no longer cooking -> stop (freeze) the animation
    ldh     a, [hLastPancakeCooked]
    call    ActorSetCel
    ld      hl, wActorCelCountdownTable
    add     hl, bc
    ld      [hl], ANIMATION_DURATION_FOREVER
    
    ; Set the counter countdown -> only keep the pancake on the counter
    ; for so long
    ld      a, PANCAKE_COUNTER_TIME
    ldh     [hCounterCountdown], a
    
.noLandCounter
    ; If pancake is done staying on the counter, kill it
    ld      hl, wActorXPosTable
    add     hl, bc
    ld      a, [hl]
    cp      a, PANCAKE_COUNTER_X
    jr      nz, .notOnCounter
    
    ld      hl, hCounterCountdown
    ; If countdown is -1, the pancake is not waiting on the counter
    ld      a, [hl]
    inc     a
    jr      z, .notOnCounter
    dec     [hl]
    jp      z, ActorKill
    
    ; No flipping
    ld      d, h
    
.notOnCounter
    ld      a, d
    and     a, a
    ret     nz
    
    ; Check if the pancake is being flipped
    ldh     a, [hNewKeys]
    ASSERT PADB_A == 0
    rra     ; Move bit 0 to carry
    ret     nc
    
    ; Flip the pan along with it
    ld      a, PAN_FLIP_CEL_TIME * 2 + 1
    ldh     [hPanCountdown], a
    
    ; If this is an odd-numbered (zero-indexed) hit, the pancake comes
    ; off the pan
    ldh     a, [hLastPlayerHitNumber]
    rra     ; Move bit 0 to carry
    jr      nc, .stayOnPan
    
    ; Move to the right; onto the counter
    ld      hl, wActorXSpeedTable
    add     hl, bc
    ld      [hl], PANCAKE_DONE_X_SPEED
    
    ld      b, SFX_PANCAKE_FLIP_2
    ; Carry won't be set
    DB      $DA     ; jp c, a16 to consume the next 2 bytes
.stayOnPan
    ld      b, SFX_PANCAKE_FLIP_1
    ; Only a Perfect flip gets those sounds
    ldh     a, [hLastHitRating]
    ASSERT HIT_BAD == 0
    and     a, a
    jr      nz, .notBad
    ld      b, SFX_PANCAKE_FLIP_BAD
.notBad
    ASSERT HIT_OK == 1
    dec     a
    jr      nz, .notOK
    ld      b, SFX_PANCAKE_FLIP_OK
.notOK
    call    SFX_Play
    ASSERT HIGH(MAX_ACTOR_COUNT) == HIGH(0)
    ld      b, 0
    ; Decide how cooked the pancake is
    ld      hl, wActorCelTable
    add     hl, bc
    ld      a, [hl]
    cp      a, CEL_PANCAKE_OK
    jr      c, .undercooked
    cp      a, CEL_PANCAKE_OVERCOOKED
    jr      nc, .overcooked
    ; OK
    ld      a, CEL_PANCAKE_COOKED_OK
    ldh     [hLastPancakeCooked], a
    ld      a, CEL_PANCAKE_FLIP_OK
    jp      ActorSetCel
.undercooked
    ld      a, CEL_PANCAKE_COOKED_UNDERCOOKED
    ldh     [hLastPancakeCooked], a
    ld      a, CEL_PANCAKE_FLIP_UNDERCOOKED
    jp      ActorSetCel
.overcooked
    ld      a, CEL_PANCAKE_COOKED_OVERCOOKED
    ldh     [hLastPancakeCooked], a
    ld      a, CEL_PANCAKE_FLIP_OVERCOOKED
    jp      ActorSetCel
