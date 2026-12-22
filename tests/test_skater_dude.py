"""Skater Dude's warnings: a sign flashes twice, then it's time to jump."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import SKATER_DUDE, Game, on_time

HITS = 23
# The sign flashes this many frames before each jump and again halfway there
SIGN = 32
OBSTACLE = 8


class SkaterDude(unittest.TestCase):
    def test_warnings_and_jumps(self):
        updates = [0]
        signs, obstacles, hits = [], [], []

        def update():
            updates[0] += 1

        with Game() as game:
            game.to_game_select()
            game.hook("EngineUpdate", update)
            game.hook("xCueDangerAlert", lambda: signs.append(updates[0]))
            game.hook("xCueObstacle", lambda: obstacles.append(updates[0]))
            game.start_game(SKATER_DUDE)
            late = game.late_frames

            def watch():
                if game.next_hit and game.read("hHitTableBank"):
                    index, until, _ = game.next_hit
                    if index == len(hits):
                        hits.append(updates[0] + until)

            game.play(on_time, stop=watch)
            self.assertEqual(game.hit_counts(), (0, 0, HITS))
            self.assertLessEqual(game.late_frames - late, 2)
        self.assertEqual(len(hits), HITS)
        self.assertEqual([hit - sign for hit, sign in zip(hits, signs)], [SIGN] * HITS)
        self.assertEqual([hit - start for hit, start in zip(hits, obstacles)],
                         [OBSTACLE] * HITS)


if __name__ == "__main__":
    unittest.main()
