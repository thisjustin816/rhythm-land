"""The wipe between screens, for games that use both background maps."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import BATTLESHIP, PANCAKE, SEAGULL_SERENADE, SKATER_DUDE, Game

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

    def check_objects(self, number, wipes=(IN, OUT)):
        """Objects show in the wipes, but never over the part that's covered."""
        with Game() as game:
            shown = {OUT: 0, IN: 0}
            stray = []
            last = [0] * 160

            def watch(game):
                # The picture was drawn before the objects that are there now
                oam = last[:]
                last[:] = game.pb.memory[0xFE00:0xFEA0]
                state = game.read("hTransitionState")
                if state not in shown or game.read("hCurrentScreen") != number:
                    return
                index = game.read("hTransitionIndex")
                screen = game.pb.screen.image.convert("L")
                for i in range(0, 160, 4):
                    y, x = oam[i] - 16, oam[i + 1] - 8
                    if oam[i] == 0 or not 0 <= y <= 128 or not 0 <= x <= 152:
                        continue
                    shown[state] += 1
                    # The background just right of a covered object is black
                    row = (y + 15) // 8 * 8 + 4
                    if row < 144 and all(screen.getpixel((right, row)) == 0
                                         for right in range(x, 160)):
                        stray.append((state, index, x, y))

            game.to_game_select()
            game.select(number)
            game.on_frame = watch
            game.press("a", after=0)
            game.wait_screen(number)
            game.tick(120)
            self.quit(game)
            game.wait(lambda: game.read("hTransitionState") != OUT, what="covered")
            self.assertEqual(stray, [])
            for wipe in wipes:
                self.assertGreater(shown[wipe], 20)

    def test_objects_skater_dude(self):
        # The skater only rides in when the game starts
        self.check_objects(SKATER_DUDE, wipes=(OUT,))

    def test_objects_battleship(self):
        # The ship only sails in when the game starts
        self.check_objects(BATTLESHIP, wipes=(OUT,))

    def test_objects_seagull_serenade(self):
        self.check_objects(SEAGULL_SERENADE)


if __name__ == "__main__":
    unittest.main()
