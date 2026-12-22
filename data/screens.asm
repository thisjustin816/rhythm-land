INCLUDE "macros/misc.inc"

SECTION "Screen Table", ROM0, ALIGN[5]

ScreenTable::
    full_pointer xGameSkaterDude
    full_pointer xGamePancake
    full_pointer xGameBattleship
    full_pointer xGameSeagullSerenade
    full_pointer xGameWhackASoul
    full_pointer xScreenJukebox
    full_pointer ScreenTitle
    full_pointer ScreenGameSelect
    full_pointer ScreenRating
    full_pointer xScreenHowTo
.end::

SECTION "Screen Setup Routine Table", ROM0, ALIGN[5]

ScreenSetupTable::
    full_pointer xGameSetupSkaterDude
    full_pointer xGameSetupPancake
    full_pointer xGameSetupBattleship
    full_pointer xGameSetupSeagullSerenade
    full_pointer xGameSetupWhackASoul
    full_pointer xScreenSetupJukebox
    full_pointer ScreenSetupTitle
    full_pointer ScreenSetupGameSelect
    full_pointer ScreenSetupRating
    full_pointer xScreenSetupHowTo
.end::

SECTION "Extra LYC Interrupt Handler Table", ROM0, ALIGN[8]

LYCHandlerTable::
    DW LYCHandlerSkaterDude
    DS 2
    DS 2
    DW LYCHandlerSeagullSerenade
    DS 2
    DS 2
    DW LYCHandlerTitle
    DW LYCHandlerGameSelect
    DS 2
    DS 2
.end::
