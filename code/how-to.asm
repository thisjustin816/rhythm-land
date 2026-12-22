INCLUDE "constants/hardware.inc"
INCLUDE "constants/actors.inc"
INCLUDE "constants/screens.inc"
INCLUDE "constants/transition.inc"
INCLUDE "constants/sfx.inc"
INCLUDE "constants/how-to.inc"
INCLUDE "constants/game-select.inc"
INCLUDE "macros/misc.inc"

SECTION UNION "Game Variables", HRAM

hHowToSelection:
    DS 1
; Non-zero until the text below the game's name has been started
hHowToTextWaiting:
    DS 1

SECTION "How To Play Screen", ROMX

xScreenSetupHowTo::
    xor     a, a
    ldh     [hSCX], a
    ldh     [hSCY], a
    ldh     [hTileStreamingEnable], a
    ld      a, GAME_SELECT_BGP
    ldh     [hBGP], a
    ld      a, GAME_SELECT_OBP0
    ldh     [hOBP0], a
    ld      a, GAME_SELECT_OBP1
    ldh     [hOBP1], a
    ld      a, LCDCF_ON | LCDCF_BG8800 | LCDCF_BG9800 | LCDCF_BGON | LCDCF_OBJ16 | LCDCF_OBJON
    ldh     [hLCDC], a
    
    call    LoadHowToBackground
    call    LoadGameSelectSprites
    
    ; Start on Practice for anyone who still needs it
    ldh     a, [hPracticeState]
    cp      a, PRACTICE_PASSED
    ld      b, HOW_TO_PLAY
    jr      z, .gotSelection
    ld      b, HOW_TO_PRACTICE
    jr      nc, .gotSelection   ; Failed
    ldh     a, [hHowToGame]
    call    GetBestRating
    and     a, a
    ld      b, HOW_TO_PRACTICE
    jr      z, .gotSelection
    ld      b, HOW_TO_PLAY
.gotSelection
    ld      a, b
    ldh     [hHowToSelection], a
    ld      de, xActorCursorDefinition
    call    ActorNew
    ld      hl, wActorCelTable
    add     hl, bc
    ld      [hl], CEL_CURSOR_JUKEBOX
    call    xUpdateCursor
    ASSERT xActorMedalDefinition == xActorCursorDefinition.end
    ld      de, xActorMedalDefinition
    call    ActorNew
    ldh     a, [hHowToGame]
    call    GetBestRating
    ld      hl, wActorCelTable
    add     hl, bc
    ld      [hl], a
    
    ; Set up the text engine, starting with the game's name
    ld      a, HOW_TO_NAME_LINE_LENGTH * 8 + 1
    ld      [wTextLineLength], a
    ld      a, HOW_TO_NAME_LINE_COUNT
    ld      [wTextNbLines], a
    ld      [wTextRemainingLines], a
    ld      [wNewlinesUntilFull], a
    ldh     [hHowToTextWaiting], a
    xor     a, a
    ld      [wTextStackSize], a
    ld      [wTextFlags], a
    inc     a
    ld      [wTextLetterDelay], a
    ld      a, HOW_TO_TEXT_TILES_START
    ld      [wTextCurTile], a
    ld      [wWrapTileID], a
    ld      a, HOW_TO_TEXT_LAST_TILE
    ld      [wLastTextTile], a
    ld      a, HIGH(vHowToTextTiles) & $F0
    ld      [wTextTileBlock], a
    ldh     a, [hHowToGame]
    ld      b, a
    add     a, a
    add     a, b    ; game * 3 (Pointer + Bank)
    add     a, LOW(HowToNameTable)
    ld      l, a
    ASSERT HIGH(HowToNameTable.end - 1) == HIGH(HowToNameTable)
    ld      h, HIGH(HowToNameTable)
    ld      a, [hli]
    ld      b, a
    ld      a, [hli]
    ld      h, [hl]
    ld      l, a
    ld      a, TEXT_NEW_STR
    call    PrintVWFText
    ld      hl, vHowToName
    jp      SetPenPosition

xActorCursorDefinition:
    DB ACTOR_CURSOR
    DB 0, HOW_TO_CURSOR_Y
    DB 0, 0
.end
xActorMedalDefinition:
    DB ACTOR_LARGE_MEDAL
    DB HOW_TO_MEDAL_X, HOW_TO_MEDAL_Y
    DB 0, 0

xUpdateCursor:
    ldh     a, [hHowToSelection]
    ASSERT HOW_TO_PRACTICE == 0
    and     a, a
    ld      a, HOW_TO_CURSOR_PRACTICE_X
    jr      z, .gotX
    ld      a, HOW_TO_CURSOR_PLAY_X
.gotX
    ld      [wActorXPosTable], a
    ret

xScreenHowTo::
    rst     WaitVBlank
    
    call    UpdateHowToText
    call    UpdateHowToText
    
    ldh     a, [hTransitionState]
    ASSERT TRANSITION_STATE_OFF == 0
    and     a, a
    jr      z, .noTransition
    call    TransitionUpdate
    call    SoundUpdate
    ldh     a, [hTransitionState]
    and     a, a
    jr      nz, xScreenHowTo
    ld      c, BANK(Inst_GameSelect)
    ld      de, Inst_GameSelect
    call    Music_PrepareInst
    ld      c, BANK(Music_GameSelect)
    ld      de, Music_GameSelect
    call    Music_Play
    jr      xScreenHowTo

.noTransition
    call    SoundUpdate
    call    ActorsUpdate
    
    ldh     a, [hNewKeys]
    bit     PADB_B, a
    jr      nz, .back
    ld      b, a
    and     a, PADF_A | PADF_START
    jr      nz, .select
    ld      a, b
    bit     PADB_LEFT, a
    ld      c, HOW_TO_PRACTICE
    jr      nz, .move
    bit     PADB_RIGHT, a
    ld      c, HOW_TO_PLAY
    jr      z, xScreenHowTo
.move
    ldh     a, [hHowToSelection]
    cp      a, c
    jr      z, xScreenHowTo
    ld      a, c
    ldh     [hHowToSelection], a
    call    xUpdateCursor
    ld      b, SFX_SELECT
    call    SFX_Play
    jr      xScreenHowTo

.select
    ld      b, SFX_START
    call    SFX_Play
    ldh     a, [hHowToSelection]
    ASSERT HOW_TO_PLAY == PRACTICE_ON && HOW_TO_PRACTICE == PRACTICE_OFF
    xor     a, HOW_TO_PRACTICE ^ HOW_TO_PLAY
    ldh     [hPracticeState], a
    ldh     a, [hHowToGame]
    jr      .leave
.back
    ld      a, SCREEN_GAME_SELECT
.leave
    call    TransitionStart
    jr      xScreenHowTo

SECTION "How To Play Screen Text", ROM0

; Draw a character, and move on from the game's name to the text
UpdateHowToText:
    call    PrintVWFChar
    call    DrawVWFChars
    ; The text engine switches banks
    ldh     a, [hCurrentBank]
    ld      [rROMB0], a
    ldh     a, [hHowToTextWaiting]
    and     a, a
    ret     z
    ; The text engine sets this to $FF at the end of the text
    ld      a, [wTextSrcPtr + 1]
    inc     a
    ret     nz
    ldh     [hHowToTextWaiting], a
    
    ; Say how to play, or how practice went
    ldh     a, [hPracticeState]
    sub     a, PRACTICE_PASSED - 1
    jr      nc, .gotText
    xor     a, a
.gotText
    ; Each game has 3 texts
    ld      b, a
    ldh     a, [hHowToGame]
    ld      c, a
    add     a, a
    add     a, c    ; game * 3
    add     a, b
    ld      b, a
    add     a, a
    add     a, b
    add     a, LOW(HowToTextTable)
    ld      l, a
    ASSERT HIGH(HowToTextTable.end - 1) == HIGH(HowToTextTable)
    ld      h, HIGH(HowToTextTable)
    ld      a, [hli]
    ld      b, a
    ld      a, [hli]
    ld      h, [hl]
    ld      l, a
    ld      a, HOW_TO_TEXT_LINE_LENGTH * 8 + 1
    ld      [wTextLineLength], a
    ld      a, TEXT_NEW_STR
    call    PrintVWFText
    ld      a, HOW_TO_TEXT_LINE_COUNT
    ld      [wTextNbLines], a
    ld      [wTextRemainingLines], a
    ld      [wNewlinesUntilFull], a
    ld      hl, vHowToText
    jp      SetPenPosition

SECTION "Load How To Play Background", ROM0

LoadHowToBackground:
    ldh     a, [hHowToGame]
    ld      b, a
    add     a, a
    add     a, a
    add     a, b    ; game * 5
    add     a, LOW(HowToBackgroundTable)
    ld      l, a
    ASSERT HIGH(HowToBackgroundTable.end - 1) == HIGH(HowToBackgroundTable)
    ld      h, HIGH(HowToBackgroundTable)
    ld      a, [hli]
    ld      [rROMB0], a
    ld      a, [hli]
    ld      e, a
    ld      a, [hli]
    ld      d, a
    push    hl
    ld      hl, _SCRN0
    ld      c, SCRN_Y_B
    call    LCDMemcopyMap
    pop     hl
    ; The tiles come right after the map
    ld      a, [hli]
    ld      b, [hl]
    ld      c, a
    ld      hl, $9000
    rst     LCDMemcopy
    ldh     a, [hCurrentBank]
    ld      [rROMB0], a
    ret

SECTION "Load Game Select Sprites", ROM0

; Load the game select screen's cursor and medals
LoadGameSelectSprites:
    ld      de, SpriteTiles
    ld      hl, $8800
    ld      bc, SpriteTiles.end - SpriteTiles
    rst     LCDMemcopy
    ld      a, BANK(xMedalTiles)
    ld      [rROMB0], a
    ld      de, xMedalTiles
    ld      bc, (SMALL_MEDAL_TILES_START - LARGE_MEDAL_TILES_START) * 16
    rst     LCDMemcopy
    ldh     a, [hCurrentBank]
    ld      [rROMB0], a
    ret
