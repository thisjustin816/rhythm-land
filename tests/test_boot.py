"""The game has to start whatever the console's RAM holds when it's turned on."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import SKATER_DUDE, TITLE, WHACK_A_SOUL, Game


class Boot(unittest.TestCase):
    def test_any_ram(self):
        for seed in range(12):
            with self.subTest(seed=seed), Game(seed=seed) as game:
                game.wait_screen(TITLE)
                game.to_game_select()
                self.assertEqual(game.read("hCurrentSelection"), SKATER_DUDE)
                game.start_game(WHACK_A_SOUL)
                game.tick(200)
                self.assertEqual(game.read("hCurrentScreen"), WHACK_A_SOUL)


if __name__ == "__main__":
    unittest.main()
