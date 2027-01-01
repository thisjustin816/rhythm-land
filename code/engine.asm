INCLUDE "constants/hardware.inc"
INCLUDE "constants/hits.inc"
INCLUDE "constants/engine.inc"

SECTION "Engine Variables", HRAM

; Bank number of current game's hit table
; Also used for telling whether or not there are any more hits left in
; the game. No more hits = 0
hHitTableBank::
    DS 1
; Pointer to current position in current game's hit table
hHitTablePointer:
.low
    DS 1
.high
    DS 1
; Keys that are used as hit keys in the current game
hGameHitKeys::
    DS 1
; Keys that the player must press for the next hit
hNextHitKeys::
    DS 1
; Keys that the player must press for the last hit
hLastHitKeys::
    DS 1
; Number of frames until the next hit
hNextHit::
.low::
    DS 1
.high::
    DS 1
; Number of frames since the last hit
hLastHit::
.low::
    DS 1
.high::
    DS 1

; The type of rating the last hit the player made got
; See constants/engine.inc for possible values
hLastHitRating::
    DS 1

hHitRatingCounts:
; Number of Bad hits the player made (not on-time)
hHitBadCount::
    DS 1
; Number of OK hits the player made (somewhat on-time)
hHitOKCount::
    DS 1
; Number of Perfect hits the player made (right on time)
hHitPerfectCount::
    DS 1

; Index of the next hit, used for disallowing making a hit multiple
; times
hNextHitNumber::
    DS 1
; Index of the last hit the player made, used for determining what to do
; in games where not all of the same type of hit do the same thing
hLastPlayerHitNumber::
    DS 1
; Index of the last hit the player made that wasn't a Miss or Bad, used
; for disallowing making a hit multiple times
hLastRatedHitNumber::
    DS 1
; Which of that hit's keys were rated, since the keys of a hit that uses
; more than one don't have to be pressed on the same frame
hLastRatedKeys::
    DS 1

; Total number of keys in all of the current game's hits so far
; The rating counts above count keys, not hits, so this is what they add
; up to if nothing was missed. A hit table can have at most 255.
hHitKeyTotal::
    DS 1

SECTION "Attempted Hit Keys", WRAM0

; A mistimed key can be tried again. Count each target just once, even
; when a later press improves it to OK or Perfect.
wAttemptCount::
    DS 1
wAttemptHit:
    DS 1
wAttemptKeys:
    DS 1

SECTION "Engine Initialization", ROM0

; Prepare the engine for a game
; @param    c   Bank number of hit table
; @param    hl  Pointer to hit table
EngineInit::
    ; Save current bank to restore when finished
    ldh     a, [hCurrentBank]
    push    af
    
    ; Set hit table bank
    ld      a, c
    ldh     [hHitTableBank], a
    ld      [rROMB0], a
    ; Save this game's hit keys
    ld      a, [hli]
    ldh     [hGameHitKeys], a
    ; Save hit table pointer
    ld      a, l
    ldh     [hHitTablePointer.low], a
    ld      a, h
    ldh     [hHitTablePointer.high], a
    xor     a, a    ; Reset hLastHitKeys
    ldh     [hHitKeyTotal], a
    ld      [wAttemptCount], a
    ld      [wAttemptHit], a
    ld      [wAttemptKeys], a
    call    SetNextHit.skip
    
    ; Reset hit rating counts
    ld      hl, hLastHitRating
    ASSERT HIT_BAD == 0
    xor     a, a
    ld      [hli], a
    ASSERT hHitBadCount == hLastHitRating + 1
    ld      [hli], a
    ASSERT hHitOKCount == hHitBadCount + 1
    ld      [hli], a
    ASSERT hHitPerfectCount == hHitOKCount + 1
    ld      [hli], a
    ; Reset hit numbers
    ASSERT hNextHitNumber == hHitPerfectCount + 1
    ld      [hli], a
    dec     a       ; Player hasn't made any hits yet
    ASSERT hLastPlayerHitNumber == hNextHitNumber + 1
    ld      [hli], a
    ASSERT hLastRatedHitNumber == hLastPlayerHitNumber + 1
    ld      [hli], a
    ASSERT hLastRatedKeys == hLastRatedHitNumber + 1
    ld      [hl], 0
    
    jp      BankedReturn

SECTION "Engine Update", ROM0

; Update music and SFX, advance a frame in the hit table, rate any hits
; the player makes, and call cue handlers
EngineUpdate::
    ; Check for game pause
    ldh     a, [hNewKeys]
    bit     PADB_START, a
    call    nz, Pause
    ldh     a, [hNewKeys]
    bit     PADB_B, a
    call    nz, QuitPractice
    
    call    SoundUpdate
    
    ldh     a, [hNewKeys]
    and     a, a
    jr      nz, .hit
    
    ; Check if this game uses release hits
    ldh     a, [hGameHitKeys]
    bit     HITB_RELEASE, a
    jp      z, .noHit
    
    ldh     a, [hReleasedKeys]
    and     a, a
    jp      z, .noHit
.hit
    ; Check if these keys are hit keys in this game
    ld      b, a
    ldh     a, [hGameHitKeys]
    and     a, b
    ; These keys do nothing in this game; ignore
    jp      z, .noHit
    
    ; Player pressed keys: Give rating based on how on-time it was
    ld      hl, hLastHit.high
    ld      e, LOW(hLastHitKeys)
    ld      d, h
    
    ; If the high byte of counter is non-zero, just count it as 2 Bads
    ld      b, %11  ; 2 bits set -> increment by 2
    
    ld      a, [hld]
    and     a, a
    ldh     a, [hNextHit.high]
    jr      z, .lastNotReallyBad
    ; Really far from the last hit, how's the next hit?
    and     a, a
    ld      l, LOW(hHitBadCount)
    jp      nz, .countLoop
    
    ; Next hit is closer than the last (player is early)
    ASSERT hNextHitKeys == hLastHitKeys - 1
    dec     e
    ; de = hNextHitKeys
    ldh     a, [hNextHit.low]
    ld      c, a
    ; c = on-timeness
    ldh     a, [hNextHitNumber]
    ; a = hit number
    jr      .gotCloserHit

.useLast
    ; de = hLastHitKeys
    ldh     a, [hLastHit.low]
    ld      c, a
    ; c = on-timeness
    ldh     a, [hNextHitNumber]
    dec     a
    ; a = hit number
    jr      .gotCloserHit

.lastNotReallyBad
    ; The last hit is not really far, how's the next hit?
    ; a = [hNextHit.high]
    and     a, a
    jr      nz, .useLast
    
    ; Both hits are not really far -> compare low bytes
    ld      a, [hl] ; hl = hLastHit.low
    ; Check which hit (next or last) is closer
    ld      l, LOW(hNextHit.low)
    cp      a, [hl]
    ld      c, a    ; Save on-timeness
    ldh     a, [hNextHitNumber]
    dec     a       ; This hit is the previous hit (doesn't affect carry)
    ; The last hit is closer (player is late)
    jr      c, .gotCloserHit
    
    ; The next hit is closer (player is early)
    ld      c, [hl] ; Get on-timeness of next hit
    ASSERT hNextHitKeys == hLastHitKeys - 1
    dec     e       ; Use next hit keys instead of last hit keys
    inc     a       ; This hit is the next hit
    
.gotCloserHit
    ; Save hit number
    ld      l, a
    ldh     [hScratch1], a
    
    ; Check if the player pressed the hit keys
    ld      a, [de] ; de = hLastHitKeys or hNextHitKeys
    bit     HITB_RELEASE, a
    res     HITB_RELEASE, a
    ld      d, a    ; Save hit keys
    ; Release hit bit was set -> use hReleasedKeys
    jr      nz, .release
    ; Release hit bit not set -> use hNewKeys
    ldh     a, [hNewKeys]
    DB      $C2     ; jp nz, a16 to consume the next 2 bytes
.release
    ldh     a, [hReleasedKeys]
    ld      e, a    ; Save pressed keys
    ; Get pressed hit keys
    and     a, d    ; d = hit keys
    ; a = pressed hit keys
    ; If there are no pressed hit keys, all the keys the player pressed
    ; were wrong -> skip normal rating stuff
    jr      z, .wrong
    
    ld      b, a    ; Save pressed hit keys for rating count
    call    CountAttempts
    
    ; Check if this hit was already rated (disallow making it again)
    ; This comes after the block above so the values in D and E are
    ; correct for the block at .wrong
    ldh     a, [hLastRatedHitNumber]
    cp      a, l    ; l = hit number
    ld      l, LOW(hHitBadCount)
    jr      nz, .firstRating
    ; Only the keys of this hit that weren't rated yet are left to rate
    ldh     a, [hLastRatedKeys]
    cpl
    and     a, b
    jr      z, .allRepeated
    ; Rate the fresh keys normally. Leave repeated keys in E but out
    ; of D so .wrong charges them without changing the fresh rating.
    ld      d, a
    jr      .gotUnratedKeys
.allRepeated
    ; Hit was made again, count it as Bad (negatively affect overall
    ; rating)
    ldh     a, [hScratch1]  ; Restore hit number
    jr      .gotRatingBad

.firstRating
    xor     a, a
    ldh     [hLastRatedKeys], a
    ld      a, b
.gotUnratedKeys
    ld      b, a    ; Save keys to rate for rating count
    
    ; The player has done everything right... but were they on-time?
    ld      a, c    ; Restore on-timeness
    
    ; Check for Bad
    cp      a, HIT_OK_WINDOW / 2
    ; If on-timeness is outside the OK window, give Bad
    ; hl = hHitBadCount
    ldh     a, [hScratch1]  ; Restore hit number
    jr      nc, .gotRatingBad
    
    ; Check for OK
    ld      a, c    ; Restore on-timeness
    cp      a, HIT_PERFECT_WINDOW / 2
    ; If on-timeness is outside the Perfect window but inside the OK
    ; window, give OK
    ldh     a, [hScratch1]  ; Restore hit number
    ASSERT hHitOKCount == hHitBadCount + 1
    inc     l       ; Doesn't affect carry
    jr      nc, .gotRating
    
    ; On-timeness is inside the Perfect window -> give Perfect
    ASSERT hHitPerfectCount == hHitOKCount + 1
    inc     l

.gotRating
    ; Bad hits don't go here; give the player a chance to do better
    ldh     [hLastRatedHitNumber], a
    ld      c, a    ; Save hit number
    ldh     a, [hLastRatedKeys]
    or      a, b    ; b = rated keys
    ldh     [hLastRatedKeys], a
    ld      a, c    ; Restore hit number
.gotRatingBad
    ldh     [hLastPlayerHitNumber], a
.countLoop
    ; Increment count of this rating of hit for each pressed hit key
    ld      a, [hl]
    inc     a
    ; Clamp the counter to max value (2^8-1) to prevent overflow
    jr      z, .next
    ld      [hl], a
.next
    srl     b       ; b = pressed hit keys
    jr      z, .rated
    jr      nc, .next
    jr      .countLoop

.rated
    ; Set the type of rating this hit got
    ASSERT LOW(hHitBadCount) - LOW(hHitRatingCounts) == HIT_BAD
    ASSERT LOW(hHitOKCount) - LOW(hHitRatingCounts) == HIT_OK
    ASSERT LOW(hHitPerfectCount) - LOW(hHitRatingCounts) == HIT_PERFECT
    ld      a, l
    sub     a, LOW(hHitRatingCounts)
    ldh     [hLastHitRating], a
.wrong
    ; Give the player a Bad for every wrong key they pressed
    ld      a, d    ; d = hit keys
    cpl
    ld      b, a
    ; b = non-hit keys
    ldh     a, [hGameHitKeys]
    and     a, b    ; b = non-hit keys
    ; a = non-game hit keys
    and     a, e    ; e = pressed keys
    ; a = pressed non-game hit keys
    
    and     a, ~HITF_RELEASE    ; Can't use `res` because it doesn't change Z
    ; No wrong keys
    jr      z, .noHit
    
    ld      b, a    ; b = wrong keys
    ; Set last player hit number
    ldh     a, [hScratch1]  ; This hit's number
    ldh     [hLastPlayerHitNumber], a
    
    ld      l, LOW(hHitBadCount)
.wrongCountLoop
    ld      a, [hl]
    inc     a
    ; Clamp the counter to max value (2^8-1) to prevent overflow
    jr      z, .wrongNext
    ld      [hl], a
.wrongNext
    srl     b   ; b = wrong keys
    jr      z, .noHit
    jr      nc, .wrongNext
    jr      .wrongCountLoop
.noHit
    ; Update hit timing
    
    ; Save current bank to restore when finished
    ldh     a, [hCurrentBank]
    push    af
    
    ; Last hit moves farther away
    ld      hl, hLastHit
    inc     [hl]
    jr      nz, .noCarry
    inc     l
    inc     [hl]
.noCarry
    
    ldh     a, [hHitTableBank]
    and     a, a    ; Bank number 0 = no more hits (finished)
    jr      z, .updateCues
    
    ; Next hit comes closer
    ld      l, LOW(hNextHit)
    ld      a, [hl] ; Save current value of low byte
    dec     [hl]
    and     a, a    ; If previous value was 0, there is a borrow
    ; Not zero, no borrow
    jr      nz, .updateCues
    
    ; Borrow from low byte
    inc     l
    ld      a, [hl] ; Save current value of high byte
    dec     [hl]
    and     a, a    ; Both bytes were 0 -> time to move on to the next hit
    call    z, SetNextHit

.updateCues
    ; Check for any cues
    ld      a, [wMusicSyncData]
    ASSERT SYNC_NONE == -1
    inc     a
    jr      z, BankedReturn
    dec     a       ; Undo inc
    ld      b, a    ; Save for multiplying by 3
    add     a, a    ; Bit 7 set = cue
    jr      nc, BankedReturn
    
    ; Get a pointer to the cue's subroutine
    ; a = cue ID * 2
    res     7, b
    add     a, b    ; a * 3 (+Bank)
    add     a, LOW(CueRoutineTable)
    ld      l, a
    ASSERT HIGH(CueRoutineTable.end - 1) == HIGH(CueRoutineTable)
    ld      h, HIGH(CueRoutineTable)
    
    ; Call the subroutine
    ld      a, [hli]
    ldh     [hCurrentBank], a
    ld      [rROMB0], a
    ld      a, [hli]
    ld      h, [hl]
    ld      l, a
    rst     JP_HL
    
    ; Fall-through

BankedReturn:
    ; Restore caller's bank
    pop     af
    ldh     [hCurrentBank], a
    ld      [rROMB0], a
    ret

SECTION "Count Attempted Keys", ROM0

; B = pressed matching keys, L = closest hit number. As time advances
; the closest hit only moves forward, so one mask suffices.
; Preserves BC, DE and HL.
CountAttempts:
    ld      a, [wAttemptHit]
    cp      a, l
    jr      z, .sameHit
    ld      a, l
    ld      [wAttemptHit], a
    xor     a, a
    ld      [wAttemptKeys], a
.sameHit
    ld      a, [wAttemptKeys]
    cpl
    and     a, b
    ret     z
    push    bc
    ld      c, a
    ld      a, [wAttemptKeys]
    or      a, b
    ld      [wAttemptKeys], a
    ld      a, [wAttemptCount]
.loop
    srl     c
    adc     a, 0
    inc     c
    dec     c
    jr      nz, .loop
    ld      [wAttemptCount], a
    pop     bc
    ret

SECTION "Engine Next Hit Preparation", ROM0

SetNextHit:
    ; Move to next hit
    ld      hl, hNextHitNumber
    inc     [hl]
    
    ; Get the current position in the hit table
    ldh     a, [hHitTableBank]
    ld      [rROMB0], a
    ld      hl, hHitTablePointer
    ld      a, [hli]
    ld      h, [hl]
    ld      l, a
    
    ldh     a, [hNextHitKeys]
.skip
    ldh     [hLastHitKeys], a
    
    ; Get next hit delay
    ld      a, [hli]
    ASSERT HITS_END == 0
    and     a, a
    jr      z, .hitsEnd
    
    ; Set hit timing
    ldh     [hNextHit.low], a
    ld      a, [hli]
    ldh     [hNextHit.high], a
    ; Set hit keys
    ld      a, [hli]
    ldh     [hNextHitKeys], a
    
    ; Add this hit's keys to the total
    res     HITB_RELEASE, a
    ld      b, a
    ldh     a, [hHitKeyTotal]
.countKeysLoop
    srl     b
    adc     a, 0
    inc     b       ; Set Z if there are no more keys
    dec     b
    jr      nz, .countKeysLoop
    ldh     [hHitKeyTotal], a
    
    ; Save new pointer
    ld      a, l
    ldh     [hHitTablePointer.low], a
    ld      a, h
    ldh     [hHitTablePointer.high], a
    xor     a, a
.finished
    ldh     [hLastHit.high], a
    inc     a
    ldh     [hLastHit.low], a
    ; frames since last hit = 1
    ret

.hitsEnd
    ; No more hits
    ; Set hit table bank to 0 to signal no hit updates
    ; a = 0
    ldh     [hHitTableBank], a
    jr      .finished

SECTION "Engine Missed Hit Check", ROM0

; Check if the player just missed a hit
; @return   zf  Set on the one frame that it gets too late for a hit that the
;               player didn't get an OK or a Perfect on
IsHitMissed::
    ldh     a, [hLastHit.low]
    cp      a, HIT_MISS_DELAY
    ret     nz
    ldh     a, [hLastHit.high]
    ASSERT HIGH(HIT_MISS_DELAY) == 0
    and     a, a
    ret     nz
    
    ldh     a, [hNextHitNumber]
    ld      e, a
    ldh     a, [hLastRatedHitNumber]
    inc     a       ; Comparing with next hit number
    cp      a, e
    ; hNextHitNumber > hLastRatedHitNumber + 1 -> nothing was rated
    jr      nc, .notMissed
    xor     a, a
    ret
.notMissed
    ; Clear zf
    or      a, 1
    ret
