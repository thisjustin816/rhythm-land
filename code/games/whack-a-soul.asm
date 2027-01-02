INCLUDE "constants/hardware.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/transition.inc"
INCLUDE "constants/sfx.inc"
INCLUDE "constants/SoundSystem.inc"
INCLUDE "constants/engine.inc"
INCLUDE "constants/games/whack-a-soul.inc"

SECTION UNION "Game Variables", HRAM

hEndDelay:
    DS 1

; Numbers of OK and Perfect hits before this frame, for telling when there's
; a new one
hLastOKCount:
    DS 1
hLastPerfectCount:
    DS 1
; Key of the hit that was made this frame, or 0
hWhackedKey:
    DS 1

; First object indices for this frame, before the renderer emits each pair
hSoulCount:
    DS 1
hSpentSlot:
    DS 1
hLastSoulSlot:
    DS 1

SECTION "Whack-a-Soul Game", ROMX

xGameSetupWhackASoul::
    ; Set palettes
    ld      a, WHACK_A_SOUL_BGP
    ldh     [hBGP], a
    ld      a, WHACK_A_SOUL_OBP0
    ldh     [hOBP0], a
    ld      a, WHACK_A_SOUL_OBP1
    ldh     [hOBP1], a
    
    ; Set appropriate LCDC flags
    ld      a, LCDCF_ON | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_BGON | LCDCF_OBJ16 | LCDCF_OBJON
    ldh     [hLCDC], a
    
    ; Load background tiles
    ld      de, xBackgroundTiles
    ld      hl, $9000
    ld      bc, 128 * 16
    rst     LCDMemcopy
    ld      hl, $8800
    ld      bc, xBackgroundTiles.end - xBackgroundTiles - 128 * 16
    rst     LCDMemcopy
    
    ; Load background map
    ASSERT xMap == xBackgroundTiles.end
    ; de = xMap
    ld      hl, _SCRN0
    ld      c, SCRN_Y_B
    call    LCDMemcopyMap
    
    ld      a, 1
    ldh     [hTileStreamingEnable], a
    
    ; Create the arm, which has to be the first actor
    ld      de, xActorArmDefinition
    call    ActorNew
    ld      a, CEL_ARM_STAND
    call    xSetArmAnimation
    
    xor     a, a
    ldh     [hLastOKCount], a
    ldh     [hLastPerfectCount], a
    ldh     [hWhackedKey], a
    ld      a, END_DELAY
    ldh     [hEndDelay], a
    
    ld      a, SOUL_CUE_TIME
    ld      c, BANK(xHitTableWhackASoul)
    ASSERT BANK(xHitTableWhackASoulPractice) == BANK(xHitTableWhackASoul)
    ld      hl, xHitTableWhackASoul
    ld      de, xHitTableWhackASoulPractice
    call    SelectPracticeData
    call    WarningInit
    
    ; Set up game data
    ld      c, BANK(xHitTableWhackASoul)
    ld      hl, xHitTableWhackASoul
    ld      de, xHitTableWhackASoulPractice
    call    SelectPracticeData
    jp      EngineInit

xBackgroundTiles:
    INCBIN "res/whack-a-soul/background.bg.2bpp"
.end
    ; The transition uses the last tile
    ASSERT .end - xBackgroundTiles <= 255 * 16
xMap:
    INCBIN "res/whack-a-soul/background.bg.tilemap"

xActorArmDefinition:
    DB ACTOR_ARM
    DB 0, 0
    DB 0, 0

; @param    a   Cel number
xSetArmAnimation:
    ld      b, a
    ld      a, ACTOR_ARM * 3
    ldh     [hScratch1], a
    ld      a, b
    ld      bc, 0   ; The arm is the first actor
    jp      ActorSetAnimationOverride

xGameWhackASoul::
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
    jr      nz, xGameWhackASoul
    
    ld      a, CEL_ARM_RAISE
    call    xSetArmAnimation
    
    ; Start music
    ld      c, BANK(Inst_WhackASoul)
    ld      de, Inst_WhackASoul
    call    Music_PrepareInst
    ld      c, BANK(Music_WhackASoul)
    ASSERT BANK(Music_WhackASoulPractice) == BANK(Music_WhackASoul)
    ld      hl, Music_WhackASoul
    ld      de, Music_WhackASoulPractice
    call    SelectPracticeData
    call    Music_Play
    jr      xGameWhackASoul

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
    call    xCheckWhack
    xor     a, a
    ldh     [hSoulCount], a
    dec     a
    ldh     [hSpentSlot], a
    call    ActorsUpdate
    call    xProtectWarnings
    
    ; Check for a soul coming out
    call    WarningUpdate
    call    nz, xCueSoul
    
    ; Check if the game is over
    ld      a, [wMusicPlayState]
    ASSERT MUSIC_STATE_STOPPED == 0
    and     a, a
    jr      nz, xGameWhackASoul
    ld      hl, hEndDelay
    ld      a, [hl]
    cp      a, END_DELAY / 2
    ld      a, CEL_ARM_STAND
    call    z, xSetArmAnimation
    ld      hl, hEndDelay
    dec     [hl]
    jr      nz, xGameWhackASoul
    
    ; Game is over -> go to the overall rating screen
    call    GameOver
    jr      xGameWhackASoul

; Find out if the player whacked a soul this frame, and play the sound of
; the swing
xCheckWhack:
    xor     a, a
    ldh     [hWhackedKey], a
    ldh     a, [hNewKeys]
    and     a, PADF_LEFT | PADF_A
    ret     z
    
    ld      b, SFX_WHACK_PERFECT
    ldh     a, [hHitPerfectCount]
    ld      hl, hLastPerfectCount
    cp      a, [hl]
    ld      [hl], a
    jr      nz, .whacked
    ld      b, SFX_WHACK_OK
    ldh     a, [hHitOKCount]
    ld      hl, hLastOKCount
    cp      a, [hl]
    ld      [hl], a
    jr      nz, .whacked
    ld      b, SFX_WHACK_MISS
    jp      SFX_Play

.whacked
    ldh     a, [hLastRatedKeys]
    ldh     [hWhackedKey], a
    ld      a, b
    cp      a, SFX_WHACK_PERFECT
    jr      nz, .noSpeedLines
    push    bc
    ld      de, xActorSpeedLinesNearDefinition
    ldh     a, [hWhackedKey]
    ASSERT PADB_A == 0
    rra     ; Move bit 0 into carry
    jr      c, .gotSide
    ld      de, xActorSpeedLinesFarDefinition
.gotSide
    call    ActorNew
    pop     bc
.noSpeedLines
    jp      SFX_Play

xActorSpeedLinesNearDefinition:
    DB ACTOR_SPEED_LINES
    DB SOUL_NEAR_X + SPEED_LINES_X, SOUL_NEAR_Y + SPEED_LINES_Y
    DB 0, 0
xActorSpeedLinesFarDefinition:
    DB ACTOR_SPEED_LINES
    DB SOUL_FAR_X + SPEED_LINES_X, SOUL_FAR_Y + SPEED_LINES_Y
    DB 0, 0

; @param    a   Key of the hit that's coming
xCueSoul:
    ld      b, SFX_SOUL_PEEK_NEAR
    ld      de, xActorSoulNearDefinition
    ASSERT PADB_A == 0
    rra     ; Move bit 0 into carry
    jr      c, .gotSide
    ld      b, SFX_SOUL_PEEK_FAR
    ld      de, xActorSoulFarDefinition
.gotSide
    push    de
    call    SFX_Play
    pop     de
    jp      ActorNew

xActorSoulNearDefinition:
    DB ACTOR_SOUL
    DB SOUL_NEAR_X, SOUL_NEAR_Y
    DB 0, 0
xActorSoulFarDefinition:
    DB ACTOR_SOUL
    DB SOUL_FAR_X, SOUL_FAR_Y
    DB 0, 0

; Swing for every press, even when there's nothing to whack
xActorArm::
    ldh     a, [hNewKeys]
    ld      e, a
    ASSERT PADB_A == 0
    rra     ; Move bit 0 into carry
    ld      a, CEL_ARM_NEAR
    jp      c, ActorSetAnimationOverride
    bit     PADB_LEFT, e
    ret     z
    ld      a, CEL_ARM_FAR
    jp      ActorSetAnimationOverride

xActorSoul::
    ld      hl, hSoulCount
    inc     [hl]
    ldh     a, [hNextOAMSlot]
    ldh     [hLastSoulSlot], a
    ld      hl, wActorCelTable
    add     hl, bc
    ld      a, [hl]
    ; Still peeking
    cp      a, CEL_SOUL_UP
    ret     c
    ; Already on the way out
    cp      a, CEL_SOUL_DOWN
    jr      nc, .spent
    
    ; Check if this is the soul that was whacked
    ld      hl, wActorXPosTable
    add     hl, bc
    ld      a, [hl]
    cp      a, SOUL_NEAR_X
    ld      de, PADF_A << 8 | SFX_SOUL_UP_NEAR
    jr      z, .gotSide
    ld      de, PADF_LEFT << 8 | SFX_SOUL_UP_FAR
.gotSide
    ldh     a, [hWhackedKey]
    and     a, d
    jr      z, .unhit
    ld      a, CEL_SOUL_WHACKED
    call    ActorSetCel
.spent
    ldh     a, [hNextOAMSlot]
    ldh     [hSpentSlot], a
    ret
.unhit
    
    ; Make a sound on the first frame that it's up
    ld      hl, wActorCelTable
    add     hl, bc
    ld      a, [hl]
    cp      a, CEL_SOUL_WHOLE
    jr      c, .rising
    ; A late hit still counts. Only the draw priority changes once the
    ; target beat passes and a third soul can be on its way.
    ld      hl, wActorCelCountdownTable
    add     hl, bc
    ld      a, [hl]
    cp      a, HIT_MISS_DELAY + 1
    jr      c, .spent
    ret
.rising
    ld      hl, wActorCelCountdownTable
    add     hl, bc
    ld      a, [hl]
    cp      a, SOUL_UP_TIME
    ret     nz
    push    bc
    ld      b, e
    call    SFX_Play
    pop     bc
    ret

; During fast alternations one soul can still be leaving as two warnings
; share the same rows. Keep both warnings ahead of that outgoing pair.
; Only shadow OAM changes. Actor order and tile reservations stay intact.
xProtectWarnings:
    ldh     a, [hSoulCount]
    cp      a, 3
    ret     c
    ; The resting arm leaves room for all three. Preserve equal-X ties.
    ASSERT ANIMATION_OVERRIDE_NONE == -1
    ld      a, [wActorCelOverrideTable]
    inc     a
    ret     z
    ldh     a, [hLastSoulSlot]
    ld      b, a
    ldh     a, [hSpentSlot]
    cp      a, b
    ret     nc                      ; already last or no spent soul
    ASSERT LOW(wShadowOAM) == 0 && sizeof_OAM_ATTRS == 4
    add     a, a
    add     a, a
    ld      l, a
    ld      a, b
    add     a, a
    add     a, a
    ld      e, a
    ld      h, HIGH(wShadowOAM)
    ld      d, h
    ld      b, 2 * sizeof_OAM_ATTRS
.exchange
    ld      a, [de]
    ld      c, a
    ld      a, [hl]
    ld      [de], a
    ld      a, c
    ld      [hli], a
    inc     e
    dec     b
    jr      nz, .exchange
    ret
