"""Battleship's warnings: a boat's nose and a sound before each boat comes in."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import BATTLESHIP, PERFECT, RATING, Game, on_time

# From constants/sfx.inc
LEFT, RIGHT, BOTH = 10, 11, 12

# One beat of the music
LEAD = 44

MAX_ACTORS = 14
EMPTY = 0xFF


class Warnings(unittest.TestCase):
    def play(self, plan):
        """Play, recording when each hit was due and each warning started."""
        self.hits = []
        self.warnings = []
        self.most_actors = 0
        self.most_objects = 0
        self.overrides = set()
        with Game() as game:
            game.to_game_select()

            def on_sound():
                sound = game.pb.register_file.B
                if sound in (LEFT, RIGHT, BOTH):
                    self.warnings.append((game.frames, sound))

            game.hook("SFX_Play", on_sound)
            game.start_game(BATTLESHIP)
            late = game.late_frames
            seen = [-1]

            def watch():
                if game.next_hit and game.read("hHitTableBank"):
                    index, until, mask = game.next_hit
                    if index != seen[0]:
                        seen[0] = index
                        self.hits.append((game.frames + until, mask))
                types = game.address("wActorTypeTable")
                self.most_actors = max(self.most_actors, sum(
                    game.pb.memory[types + actor] != EMPTY for actor in range(MAX_ACTORS)))
                self.most_objects = max(self.most_objects, sum(
                    0 < game.pb.memory[address] < 160 for address in range(0xFE00, 0xFEA0, 4)))
                # Creating an actor without room used to write to the ship's override
                self.overrides.add(game.read("wActorCelOverrideTable"))
                return False

            game.play(plan, stop=watch)
            self.late = game.late_frames - late
            self.counts = game.hit_counts()
            game.wait(lambda: game.read("hCurrentScreen") == RATING, what="rating screen")
            self.rating = game.read("hRatingType")

    def check_warnings(self):
        self.assertEqual(len(self.hits), 113)
        self.assertEqual(len(self.warnings), 113)
        sounds = {0x20: LEFT, 0x01: RIGHT, 0x21: BOTH}
        first = self.hits[0][0] - self.warnings[0][0]
        self.assertAlmostEqual(first, LEAD, delta=1)
        for number, ((due, mask), (start, sound)) in enumerate(zip(self.hits, self.warnings)):
            self.assertEqual(sound, sounds[mask], f"hit {number}")
            self.assertAlmostEqual(due - start, first, delta=1, msg=f"hit {number}")

    def test_perfect_play(self):
        self.play(on_time)
        self.check_warnings()
        self.assertEqual((self.counts, self.rating), ((0, 0, 136), PERFECT))
        self.assertLessEqual(self.late, 2, "the game lagged")
        self.assertLess(self.most_actors, MAX_ACTORS)
        self.assertLess(self.most_objects, 40)

    def test_no_input(self):
        self.play(lambda *_: [])
        self.check_warnings()
        self.assertLessEqual(self.late, 2, "the game lagged")
        self.assertLess(self.most_actors, MAX_ACTORS)

    def test_mashing(self):
        """Firing as fast as possible must not run out of actors.

        It used to, and the ship got the cel of the projectile that didn't fit.
        """
        self.play(lambda *_: [(-early, ["left", "a"]) for early in range(0, 43, 4)])
        self.check_warnings()
        self.assertEqual(self.overrides, {EMPTY})


if __name__ == "__main__":
    unittest.main()
