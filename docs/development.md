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
They need no display and take about 20 seconds.

```sh
python3 -m unittest discover tests
```

Set `RHYTHM_LAND_ROM` to test another build. Its `.sym` file has to be beside it.

PyBoy shows what the game's code does. It doesn't show how a console's screen,
speaker or buttons add delay, so timing by feel still needs a real console.

## Save data

The best rating of each game is kept in battery-backed RAM, so the ROM needs an
MBC5 cartridge with RAM and a battery. `code/save.asm` has the layout: a two-byte
check value, then one byte per game that is 0 until the game has been played and
the rating's ID plus 1 after that. A save whose check value is wrong is erased at
startup, which is also how a new cartridge gets its first save.

`gfx/game-select/large-medals.obj.png` and `small-medals.obj.png` are the medals
from `gfx/menus/` in the sprite palettes' colors. The small ones sit on a light
gray tag, since the games' pictures are as dark as the medals' outlines.

## Rights

The code, art and music are under the [MIT License](../LICENSE), copyright
martendo and eat_butt_loser_butt. [ATTRIBUTION.md](../ATTRIBUTION.md) lists the
files that come from other projects: SoundSystem and gb-vwf, both MIT.

One asset has no recorded source: the text font, `gfx/fonts/fenfo.png`, added
with the text engine in 2021.
