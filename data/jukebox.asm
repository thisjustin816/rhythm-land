INCLUDE "constants/music.inc"
INCLUDE "macros/misc.inc"

SECTION "Song Data Table", ROM0, ALIGN[8]

; Instruments and music of each song, in the order in constants/music.inc
SongDataTable::
    full_pointer Inst_Title, Music_Title
    full_pointer Inst_GameSelect, Music_GameSelect
    full_pointer Inst_SkaterDude, Music_SkaterDude
    full_pointer Inst_Pancake, Music_Pancake
    full_pointer Inst_Battleship, Music_Battleship
    full_pointer Inst_SeagullSerenade, Music_SeagullSerenade
    full_pointer Inst_WhackASoul, Music_WhackASoul
    full_pointer Inst_Bad, Music_Bad
    full_pointer Inst_OK, Music_OK
    full_pointer Inst_Great, Music_Great
    ; Perfect uses Great's instruments
    full_pointer Inst_Great, Music_Perfect
.end::
    ASSERT .end - SongDataTable == NUM_SONGS * 6
