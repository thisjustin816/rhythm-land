# Development

## Toolchain

`tools/setup-toolchain.sh` builds the two tools the source needs at the
versions below. It needs Git, GNU Make, a C and C++ compiler, Bison, pkg-config
and libpng.

| Tool | Version | Note |
| --- | --- | --- |
| RGBDS | v0.5.2 | v0.5.1 gives the same ROM. v0.9.0 rejects the `-h` option in the Makefile. |
| SuperFamiconv | `f4b4254` | |
| Python | 3.13.18 | with Pillow 13.0.0 |
| GNU Make | 4.3 | |

```sh
export "$(tools/setup-toolchain.sh | tail -1 | sed "s|\$PATH|$PATH|")"
make
```

## Baseline

With that toolchain the original source gives these ROMs (SHA-256):

| Source | ROM | |
| --- | --- | --- |
| `e2aa180`, tag v1.0.1 | `820b4e543bc1afb80b66be81aca64f429e97c8c0f4b5377350353788381ab160` | Identical to the released v1.0.1 ROM |
| `e00d434`, the last upstream commit | `15d7ab282eec00d74d14a22117a60efccbd6a69c7b603e033a488fd28a9ce6a5` | v1.0.1 plus a missed-note sprite fix |

## Tests

The tests play the built ROM in [PyBoy](https://github.com/Baekalfen/PyBoy)
2.8.1 (`pip install pyboy`), pressing buttons at exact distances from each hit.
They need no display and take about a minute. RAM starts with random values, as it
does on a console.

```sh
python3 -m unittest discover tests
```

Set `RHYTHM_LAND_ROM` to test another build. Its `.sym` file has to be beside it.

PyBoy shows what the game's code does. It doesn't show how a console's screen,
speaker or buttons add delay, so timing by feel still needs a real console.

## The v2.0.0 checklist

Everything on the [original checklist](wiki/Rhythm-Land-v2.0.0-Checklist.md) is in
the game except a different ending for Pancake's theme, which its composer wasn't
sure about either.

## Save data

The best rating of each game is kept in battery-backed RAM, so the ROM needs an
MBC5 cartridge with RAM and a battery. `code/save.asm` has the layout: a two-byte
check value, then one byte per game that is 0 until the game has been played and
the rating's ID plus 1 after that. A save whose check value is wrong is erased at
startup, which is also how a new cartridge gets its first save.

`gfx/game-select/large-medals.obj.png` and `small-medals.obj.png` are the medals
from `gfx/menus/` in the sprite palettes' colors. The small ones sit on a light
gray tag, since the games' pictures are as dark as the medals' outlines.

## Pancake's background

`gfx/pancake/background.bg.png` is the background, followed by the rows that have
the pan in them for each of the two cels of it being flipped. All of it has to fit
in 255 tiles, since the screen transition uses the last one. Fourteen of the
flipping pan's tiles were changed by a few pixels each so that they match others;
the original drawings are in the history as `background-flip-1.bg.png` and
`background-flip-2.bg.png`.

The pan is drawn on whichever background map isn't being shown, and then that map
is shown. The transition uses the second map for its wipe, so a game that needs
that map has to wait for the transition to finish before loading it.

`rat.obj.png` has the 8x16 tiles of seven of the pictures in `Pancake mouse.aseprite`,
without repeats. The rat cheers for a Perfect flip and slumps for a Bad or missed
one. It's always the first actor, and its tiles stay loaded: the first 16 in that
actor's reserved tiles, and the rest from tile $40.

## Seagull Serenade's effects

`music-notes.obj.png` and `angry.obj.png` in `gfx/seagull-serenade/` are the
original drawings in the sprite palettes' colors, with a white outline so that
they show on the dark sea. The first three anger pictures go over the heads of the
two seagulls on the left, and the last two are sweat beside the player's.

The shape of a note shows which squawk it was: a half note for low, a quarter note
for mid, an eighth note for high, and a beamed pair for a Perfect one.

The clouds scroll by changing `SCX` below them, on scanline 19. They move two pixels
at a time, because one pixel would make the sky's checkerboard flicker. The last
three rows of `background.bg.png` are the part of the sky that starts off the
screen, with the rest of the third cloud drawn in. The background uses 254 tiles,
and the screen transition needs the last of the 256.

## Battleship's ending

`gfx/battleship/ship-obp*.obj.png` only has the front 48 lines of the ship, which
is all the game shows until the song is over. `ship-back-obp*.obj.png` is the
rest, cut into 8x16 sprites that `data/actors/ship-back.asm` puts together.
When the ship is about to sail off, `xCreateShipBack` copies those tiles over the
large explosions' and places the back under the front, in step with its animation.
The two pictures of the back only differ in the foam beside it.

## Battleship's explosions

A Perfect shot gets the large explosion and an OK one gets two small ones, which is
what the artist drew them for. `gfx/battleship/large-explosion.obj.png` has the
large one's first seven pictures cut into 8x16 sprites; the artist's animation file
is in the history as `Large explosion.aseprite`. The last two pictures are only
specks as dark as the sea.

Its pictures are copied to VRAM as they're needed, to one of three places after the
other sprite tiles. A sprite's tiles have to be there before the screen gets to it,
so the explosion can't move much higher. Two explosions, two shots and two boats'
noses take 39 of the 40 sprites. The animation is a little faster than the artist's
so that it's over when the next boats come in, since there aren't enough sprites for
both.

## Whack-a-Soul

The game was never started, but its art was finished. The artist's own names for
the hammer's swings, ASwing and BSwing, and where each one lands are what decided
how it plays: a near hole for A and a far one for the D-Pad. The D-Pad takes the
second button's place because B leaves practice.

A soul peeks out, comes up a beat later and has to be whacked a beat after that,
with a sound for each step. The far soul's sounds are lower. Two hits on one side
have to be at least two beats apart, since a soul takes that long to come out.

`arm.obj.png` has one row of 8x16 tiles for each picture of the arm, cut from
`arm-&-hammer.obj.png` where `data/actors/whack a soul arm metasprites.txt` puts
them. The gaps in the far arm are in the original drawings. `speed-lines.obj.png`
is `speed-lines-obj.png` moved down 3 pixels, so that its sprites stay clear of the
rows where the arm and two souls already use most of the 10 sprites that fit on a
line. When both souls are out during a swing, a few pixels of one of them can still
be left out.

The souls, the arm and the lines are copied to VRAM as they're needed.
The song is new. Its instruments are at the end of `data/music/great.asm`.

## Sprites during a screen transition

Sprites are drawn over the window that makes the wipe, so `code/transition.asm`
hides each one while any part of it is covered. Actors are drawn during a wipe but
don't move until it ends.

## Rights

The code, art and music are under the [MIT License](../LICENSE), copyright
martendo and eat_butt_loser_butt. [ATTRIBUTION.md](../ATTRIBUTION.md) lists the
files that come from other projects: SoundSystem and gb-vwf, both MIT.

The text font, `gfx/fonts/fenfo.png`, matches the upstream Git blob
`cf0c5040225da7c23968b86cf7d4a8d26e978099`. In a
[2021 spacing change](https://github.com/sinusoid-studios/rhythm-land/commit/5761a718db07077742a64688dd49e15624620828),
martendo describes modeling Fenfo on his own handwriting.

## How to Play and practice

Every game goes through the How to Play screen (`code/how-to.asm`), which explains
the game and offers Practice and Play. Its text is in `data/text/how-to.asm`: how to
play, what to say after passing practice and what to say after failing it. The
backgrounds in `gfx/how-to/` are made from the game select screen's pictures.

Practice is the real game with less of its song. Each song has a second pattern
table that ends in `Practice`, and each hit table has one that goes with it.
`SelectPracticeData` picks between them. Fewer than `PRACTICE_MAX_MISSES` missed or
Bad hits is a pass. Practice never changes a best rating.

## Pause panel

The panel uses the window on whichever background map isn't being shown, and puts
back what it covered. Its 24 tiles go where the game being paused never uses any:
`data/pause.asm` lists them. A game that gets new graphics may need another place,
and `tests/test_pause.py` fails if the game uses one of them.

## Title screen

The island and its chain move down up to 4 pixels on each beat, while the sky above
and "press start" below stay still. `LYCHandlerTitle` changes the scroll position at
the top and bottom of the island, and `TitleBounceTable` in `data/title.asm` has the
position for each frame of a beat.

## Jukebox

Built from the artist's `gfx/jukebox/background.bg.png` and `sprites.obj.png`. Below
the screen's 144 lines, the background picture shows how the song wheel's rows look.
`wheel.bg.png` is made of those rows, and `songs.bg.png` has the songs' names in the
game's font, in gray and then in black for the song that's in the player. Both list
songs in the order in `constants/music.inc`.

The wheel only moves by whole tiles. Halfway between two songs, it's drawn on the
second background map and that map is shown for a few frames. Leaving the screen
always goes back to the first map, because the screen transition needs the second.
