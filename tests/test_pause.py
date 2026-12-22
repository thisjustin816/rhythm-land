"""The pause panel says how to go on and quit, and leaves the game as it was."""

import os
import unittest

from PIL import Image

from harness import (BATTLESHIP, GAME_SELECT, PANCAKE, ROOT, SEAGULL_SERENADE,
                     SKATER_DUDE, WHACK_A_SOUL, Game, on_time)

PANEL_TOP = 116
# What each game uses while the panel isn't up can't be one of the panel's tiles
PANEL_TILE_COUNT = 24


def shades(image, box=None):
    image = image.convert("L").crop(box) if box else image.convert("L")
    return bytes(value // 64 for value in image.tobytes())


def vram(game):
    return bytes(game.pb.memory[0x8000:0xA000])


def used_tiles(game):
    """Tiles on either background map or in an object that's on the screen."""
    memory = game.pb.memory
    used = {tile if tile > 127 else tile + 256 for tile in memory[0x9800:0xA000]}
    for address in range(0xFE00, 0xFEA0, 4):
        if 0 < memory[address] < 160:
            used |= {memory[address + 2] & 0xFE, memory[address + 2] | 1}
    return used


class PauseTest(unittest.TestCase):
    def check(self, number):
        with Image.open(os.path.join(ROOT, "gfx", "pause", "panel.bg.png")) as image:
            panel = shades(image, (0, 0, 160, 144 - PANEL_TOP))
        with Game() as game:
            game.to_game_select()
            game.start_game(number)
            game.tick(700)
            # PyBoy only resets the window's line at the end of a frame it draws
            game.image()
            maps = []
            for name in ("Pause", "Music_Resume"):
                game.hook(name, lambda: maps.append(vram(game)))
            game.press("start")
            game.tick(5)
            paused = game.image()
            self.assertTrue(shades(paused, (0, PANEL_TOP, 160, 144)) == panel)
            game.tick(60)
            self.assertTrue(shades(game.image()) == shades(paused))
            self.assertTrue(shades(game.image()) == shades(paused))

            # Only tiles that the game never uses may have changed
            game.press("start")
            before, after = maps
            changed = {address // 16 for address, (old, new)
                       in enumerate(zip(before, after)) if old != new
                       and address < 0x1800}
            self.assertTrue(changed)
            self.assertLessEqual(len(changed - used_tiles(game)), PANEL_TILE_COUNT)
            panel_tiles = changed - used_tiles(game)
            self.assertTrue(before[0x1800:] == after[0x1800:])
            game.on_frame = lambda game: self.assertFalse(
                game.read("hTransitionState") == 0 and game.frames % 20 == 0
                and panel_tiles & used_tiles(game))
            game.play(on_time)

    def test_skater_dude(self):
        self.check(SKATER_DUDE)

    def test_pancake(self):
        self.check(PANCAKE)

    def test_battleship(self):
        self.check(BATTLESHIP)

    def test_seagull_serenade(self):
        self.check(SEAGULL_SERENADE)

    def test_whack_a_soul(self):
        self.check(WHACK_A_SOUL)

    def test_quit_and_come_back(self):
        with Game() as game:
            game.to_game_select()
            game.start_game(BATTLESHIP)
            game.tick(400)
            game.press("start")
            game.pb.button_press("select")
            game.tick(2)
            game.press("start")
            game.pb.button_release("select")
            game.wait_screen(GAME_SELECT)
            # The cursor stays on the game that was left
            self.assertEqual(game.read("hCurrentSelection"), BATTLESHIP)


if __name__ == "__main__":
    unittest.main()
