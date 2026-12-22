INCLUDE "constants/charmap.inc"
INCLUDE "macros/misc.inc"

SECTION "How To Play Name Table", ROM0, ALIGN[4]

HowToNameTable::
    full_pointer xTextNameSkaterDude
    full_pointer xTextNamePancake
    full_pointer xTextNameBattleship
    full_pointer xTextNameSeagullSerenade
    full_pointer xTextNameWhackASoul
.end::

SECTION "How To Play Text Table", ROM0, ALIGN[6]

; For each game: how to play, and what to say after passing or failing
; practice
HowToTextTable::
    full_pointer xTextHowToSkaterDude
    full_pointer xTextPracticePassedSkaterDude
    full_pointer xTextPracticeFailedSkaterDude
    full_pointer xTextHowToPancake
    full_pointer xTextPracticePassedPancake
    full_pointer xTextPracticeFailedPancake
    full_pointer xTextHowToBattleship
    full_pointer xTextPracticePassedBattleship
    full_pointer xTextPracticeFailedBattleship
    full_pointer xTextHowToSeagullSerenade
    full_pointer xTextPracticePassedSeagullSerenade
    full_pointer xTextPracticeFailedSeagullSerenade
    full_pointer xTextHowToWhackASoul
    full_pointer xTextPracticePassedWhackASoul
    full_pointer xTextPracticeFailedWhackASoul
.end::

SECTION "Skater Dude Name", ROMX

xTextNameSkaterDude:
    DB "Skater Dude<END>"

SECTION "Skater Dude How To Play Text", ROMX

xTextHowToSkaterDude:
    DB "Two beeps and a flashing sign mean trouble is on the road.\n"
    DB "\n"
    DB "Beep, beep, then press A on the third beat.<END>"

SECTION "Skater Dude Practice Passed Text", ROMX

xTextPracticePassedSkaterDude:
    DB "Smooth landings! The road is all yours.<END>"

SECTION "Skater Dude Practice Failed Text", ROMX

xTextPracticeFailedSkaterDude:
    DB "Ouch! That one got you.\n"
    DB "\n"
    DB "The jump keeps the same time as the beeps. Beep, beep, jump.<END>"

SECTION "Pancake Name", ROMX

xTextNamePancake:
    DB "Pancake<END>"

SECTION "Pancake How To Play Text", ROMX

xTextHowToPancake:
    DB "When the timer rings and steam comes up, press A on the next loud click.\n"
    DB "\n"
    DB "Big ones cook for four clicks, small ones for two.<END>"

SECTION "Pancake Practice Passed Text", ROMX

xTextPracticePassedPancake:
    DB "Nice flipping! You're ready for the breakfast rush.<END>"

SECTION "Pancake Practice Failed Text", ROMX

xTextPracticeFailedPancake:
    DB "Some of those got away from you.\n"
    DB "\n"
    DB "Listen for the timer, then flip on the next loud click.<END>"

SECTION "Battleship Name", ROMX

xTextNameBattleship:
    DB "Battleship<END>"

SECTION "Battleship How To Play Text", ROMX

xTextHowToBattleship:
    DB "The D-Pad fires left, and A fires right.\n"
    DB "\n"
    DB "Two notes and a boat's nose show its side. Fire one beat later.<END>"

SECTION "Battleship Practice Passed Text", ROMX

xTextPracticePassedBattleship:
    DB "Good shooting, captain! The sea is waiting.<END>"

SECTION "Battleship Practice Failed Text", ROMX

xTextPracticeFailedBattleship:
    DB "A few boats slipped by.\n"
    DB "\n"
    DB "Watch for the nose, then fire on the very next beat.<END>"

SECTION "Seagull Serenade Name", ROMX

xTextNameSeagullSerenade:
    DB "Seagull\nSerenade<END>"

SECTION "Seagull Serenade How To Play Text", ROMX

xTextHowToSeagullSerenade:
    DB "Down is low, Left and Right are middle, and Up is high.\n"
    DB "\n"
    DB "Finish the tune the others start: go on up, go on down, or repeat.<END>"

SECTION "Seagull Serenade Practice Passed Text", ROMX

xTextPracticePassedSeagullSerenade:
    DB "Lovely singing! Time for the big show.<END>"

SECTION "Seagull Serenade Practice Failed Text", ROMX

xTextPracticeFailedSeagullSerenade:
    DB "That ruffled some feathers.\n"
    DB "\n"
    DB "If they climb, sing high. If they drop, sing low. If they repeat, so do you.<END>"

SECTION "Whack-a-Soul Name", ROMX

xTextNameWhackASoul:
    DB "Whack-a-Soul<END>"

SECTION "Whack-a-Soul How To Play Text", ROMX

xTextHowToWhackASoul:
    DB "The D-Pad whacks the far soul, and A whacks the near one.\n"
    DB "\n"
    DB "It peeks, it pops up, then whack it on the third beat.<END>"

SECTION "Whack-a-Soul Practice Passed Text", ROMX

xTextPracticePassedWhackASoul:
    DB "Nice swing! Step right up and play for real.<END>"

SECTION "Whack-a-Soul Practice Failed Text", ROMX

xTextPracticeFailedWhackASoul:
    DB "A few souls got away.\n"
    DB "\n"
    DB "Low notes are far, and high notes are near. Peek, pop, whack!<END>"

SECTION "How To Play Background Table", ROM0, ALIGN[5]

; Bank, map and number of tiles
HowToBackgroundTable::
    full_pointer xHowToMapSkaterDude
    DW xHowToMapSkaterDude.end - xHowToMapSkaterDude.tiles
    full_pointer xHowToMapPancake
    DW xHowToMapPancake.end - xHowToMapPancake.tiles
    full_pointer xHowToMapBattleship
    DW xHowToMapBattleship.end - xHowToMapBattleship.tiles
    full_pointer xHowToMapSeagullSerenade
    DW xHowToMapSeagullSerenade.end - xHowToMapSeagullSerenade.tiles
    full_pointer xHowToMapWhackASoul
    DW xHowToMapWhackASoul.end - xHowToMapWhackASoul.tiles
.end::

SECTION "Skater Dude How To Play Background", ROMX

xHowToMapSkaterDude:
    INCBIN "res/how-to/skater-dude.bg.tilemap"
.tiles
    INCBIN "res/how-to/skater-dude.bg.2bpp"
.end
    ASSERT .end - .tiles <= 128 * 16

SECTION "Pancake How To Play Background", ROMX

xHowToMapPancake:
    INCBIN "res/how-to/pancake.bg.tilemap"
.tiles
    INCBIN "res/how-to/pancake.bg.2bpp"
.end
    ASSERT .end - .tiles <= 128 * 16

SECTION "Battleship How To Play Background", ROMX

xHowToMapBattleship:
    INCBIN "res/how-to/battleship.bg.tilemap"
.tiles
    INCBIN "res/how-to/battleship.bg.2bpp"
.end
    ASSERT .end - .tiles <= 128 * 16

SECTION "Seagull Serenade How To Play Background", ROMX

xHowToMapSeagullSerenade:
    INCBIN "res/how-to/seagull-serenade.bg.tilemap"
.tiles
    INCBIN "res/how-to/seagull-serenade.bg.2bpp"
.end
    ASSERT .end - .tiles <= 128 * 16

SECTION "Whack-a-Soul How To Play Background", ROMX

xHowToMapWhackASoul:
    INCBIN "res/how-to/whack-a-soul.bg.tilemap"
.tiles
    INCBIN "res/how-to/whack-a-soul.bg.2bpp"
.end
    ASSERT .end - .tiles <= 128 * 16
