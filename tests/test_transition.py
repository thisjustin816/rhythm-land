"""The wipe between screens, for games that use both background maps."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import BATTLESHIP, PANCAKE, Game

SECOND_MAP = 0x08
OUT, SETUP, IN = 1, 2, 3


class Transition(unittest.TestCase):
    def black(self, game):
        """How much of the screen is black, from 0 to 1."""
        return game.image().convert("L").histogram()[0] / (160 * 144)

    def quit(self, game):
        game.press("start")
        game.pb.button_press("select")
        game.tick(2)
        game.press("start", hold=3, after=0)
        self.assertEqual(game.read("hTransitionState"), OUT)
        game.tick(4)

    def check_wipe_in(self, number):
        with Game() as game:
            game.to_game_select()
            game.select(number)
            game.press("a", after=0)
            game.wait(lambda: game.read("hTransitionState") == IN, what="wipe in")
            covered = self.black(game)
            game.wait(lambda: game.read("hTransitionState") == 0, what="game")
            self.assertGreater(covered, self.black(game) + 0.3)

    def test_into_battleship(self):
        self.check_wipe_in(BATTLESHIP)

    def test_into_pancake(self):
        self.check_wipe_in(PANCAKE)

    def test_out_of_battleship(self):
        with Game() as game:
            game.to_game_select()
            game.start_game(BATTLESHIP)
            game.wait(lambda: game.read("hLCDC") & SECOND_MAP, what="second map")
            self.quit(game)
            self.assertLess(self.black(game), 0.5)

    def test_out_of_pancake_while_flipping(self):
        with Game() as game:
            game.to_game_select()
            game.start_game(PANCAKE)
            game.wait(lambda: game.next_hit and game.next_hit[1] == 30, what="pancake")
            game.pb.button_press("a")
            game.wait(lambda: game.read("hLCDC") & SECOND_MAP, what="flip")
            game.pb.button_release("a")
            self.quit(game)
            self.assertLess(self.black(game), 0.5)


if __name__ == "__main__":
    unittest.main()
