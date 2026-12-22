"""The How to Play screen, and practicing each game from it."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import (BATTLESHIP, GAME_SELECT, HOW_TO, PANCAKE, RATING,
                     SEAGULL_SERENADE, SKATER_DUDE, WHACK_A_SOUL, Game, on_time)

OFF, ON, PASSED, FAILED = range(4)
PRACTICE, PLAY = range(2)
# Keys to press in practice, and in the whole game
KEYS = {SKATER_DUDE: (8, 23), PANCAKE: (10, 36), BATTLESHIP: (18, 136),
        SEAGULL_SERENADE: (11, 27), WHACK_A_SOUL: (12, 60)}
SQUAWK = 4


class Practice(unittest.TestCase):
    def check(self, number):
        practice, whole = KEYS[number]
        with Game() as game:
            game.to_game_select()
            save = bytes(game.pb.memory[0, 0xA000 + i] for i in range(16))
            # A game that hasn't been played starts on Practice
            game.select(number)
            game.press("a")
            game.wait_screen(HOW_TO)
            self.assertEqual(game.read("hHowToSelection"), PRACTICE)

            game.press("a")
            game.wait_screen(number)
            late = game.late_frames
            game.play(on_time, stop=lambda: game.read("hTransitionState") != 0)
            self.assertLessEqual(game.late_frames - late, 2)
            self.assertEqual(game.hit_counts(), (0, 0, practice))
            game.wait_screen(HOW_TO)
            self.assertEqual(game.read("hPracticeState"), PASSED)
            self.assertEqual(game.read("hHowToSelection"), PLAY)

            game.press("left")
            game.press("a")
            game.wait_screen(number)
            game.play(lambda *_: [])
            game.wait_screen(HOW_TO)
            self.assertEqual(game.read("hPracticeState"), FAILED)
            self.assertEqual(game.read("hHowToSelection"), PRACTICE)
            self.assertEqual(save, bytes(game.pb.memory[0, 0xA000 + i]
                                         for i in range(16)))

            game.press("right")
            game.press("a")
            game.wait_screen(number)
            # B only leaves practice
            game.press("b")
            self.assertEqual(game.read("hTransitionState"), 0)
            game.play(on_time)
            game.wait_screen(RATING)
            self.assertEqual(game.hit_counts(), (0, 0, whole))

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

    def test_b_goes_back(self):
        for number in KEYS:
            with self.subTest(number), Game() as game:
                game.to_game_select()
                game.start_game(number, practice=True)
                game.tick(60)
                game.press("b")
                game.wait_screen(HOW_TO)
                self.assertEqual(game.read("hPracticeState"), OFF)
                game.press("b")
                game.wait_screen(GAME_SELECT)

    def squawks(self, practice):
        """Every note that the seagulls sing, in order."""
        notes = []
        with Game() as game:
            game.to_game_select()

            def on_sound():
                if game.pb.register_file.B == SQUAWK:
                    notes.append(game.pb.register_file.C)

            game.hook("SFX_Play", on_sound)
            game.start_game(SEAGULL_SERENADE, practice)
            game.play(on_time)
        return notes

    def test_seagulls_stay_in_tune(self):
        """Practice skips a phrase, so it has to skip that phrase's notes too."""
        whole = self.squawks(practice=False)
        self.assertEqual(len(whole), 27 * 3)
        self.assertEqual(self.squawks(practice=True), whole[:15] + whole[30:48])


if __name__ == "__main__":
    unittest.main()
