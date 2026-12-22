"""The game descriptions stay inside their panel."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import JUKEBOX, WHACK_A_SOUL, Game

MARGIN = 3
PANEL = 64, 80
WHITE = 248


class Descriptions(unittest.TestCase):
    def test_margin(self):
        below = set()
        with Game() as game:
            game.to_game_select()
            for number in range(JUKEBOX + 1):
                with self.subTest(number):
                    game.select(min(number, WHACK_A_SOUL))
                    if number == JUKEBOX:
                        game.select(0)
                        game.press("left")
                    self.assertEqual(game.read("hCurrentSelection"), number)
                    game.tick(150)
                    image = game.image().convert("L")
                    width, height = PANEL
                    edge = image.crop((0, 0, MARGIN, height - 1))
                    self.assertGreaterEqual(min(edge.tobytes()), WHITE)
                    text = image.crop((MARGIN, 0, width, height - 1))
                    self.assertIn(0, text.tobytes())
                    # Text that didn't fit would go over the jukebox
                    below.add(image.crop((20, height, 58, 110)).tobytes())
        self.assertEqual(len(below), 1)


if __name__ == "__main__":
    unittest.main()
