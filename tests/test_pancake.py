"""Pancake's steam and timer before each flip, its flip sounds, and the pan being flipped."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import PANCAKE, PERFECT, RATING, Game, on_time

# From constants/sfx.inc
FLIP_STAY, FLIP_OFF, FLIP_OK, FLIP_BAD, TIMER = 7, 8, 13, 14, 15

HITS = 36
# Two ticks of the music
LEAD = 20

SECOND_MAP = 0x08
MAPS = (0x9800, 0x9C00)
COLUMNS, ROWS = 20, 18


class Pancake(unittest.TestCase):
    def play(self, plan, stop=None):
        """Play, recording each hit's time, each sound and each change of the pan."""
        self.hits = []
        self.sounds = []
        self.pans = []
        self.most_actors = 0
        with Game() as game:
            game.to_game_select()
            game.hook("SFX_Play", lambda: self.sounds.append(
                (game.frames, game.pb.register_file.B)))
            game.start_game(PANCAKE)
            self.sounds.clear()
            late = game.late_frames
            seen = [-1]

            def shown():
                start = MAPS[game.pb.memory[0xFF40] & SECOND_MAP != 0]
                return bytes(game.pb.memory[start + row * 32 + column]
                             for row in range(ROWS) for column in range(COLUMNS))

            self.still = shown()

            def watch():
                if game.next_hit and game.read("hHitTableBank"):
                    index, until, _ = game.next_hit
                    if index != seen[0]:
                        seen[0] = index
                        self.hits.append(game.frames + until)
                pan = shown()
                if game.read("hTransitionState"):
                    return True
                if pan != (self.pans[-1][1] if self.pans else self.still):
                    self.pans.append((game.frames, pan))
                types = game.address("wActorTypeTable")
                self.most_actors = max(self.most_actors, sum(
                    game.pb.memory[types + actor] != 0xFF for actor in range(14)))
                return stop and stop(game)

            game.play(plan, stop=watch)
            self.late = game.late_frames - late
            if not stop:
                self.counts = game.hit_counts()
                game.wait(lambda: game.read("hCurrentScreen") == RATING, what="rating screen")
                self.rating = game.read("hRatingType")

    def of(self, *sounds):
        return [(frame, sound) for frame, sound in self.sounds if sound in sounds]

    def check_warnings(self):
        rings = self.of(TIMER)
        self.assertEqual((len(self.hits), len(rings)), (HITS, HITS))
        for number, (due, (start, _)) in enumerate(zip(self.hits, rings)):
            self.assertAlmostEqual(due - start, LEAD, delta=1, msg=f"hit {number}")

    def test_perfect_play(self):
        self.play(on_time)
        self.check_warnings()
        self.assertEqual((self.counts, self.rating), ((0, 0, HITS), PERFECT))
        # Every other flip takes the pancake off the pan
        self.assertEqual([sound for _, sound in self.of(FLIP_STAY, FLIP_OFF, FLIP_OK, FLIP_BAD)],
                         [FLIP_STAY, FLIP_OFF] * (HITS // 2))
        self.assertLessEqual(self.late, 2, "the game lagged")
        # Tiles for more actors than this would go over the background's
        self.assertLessEqual(self.most_actors, 8)

    def test_pan_is_flipped(self):
        self.play(on_time)
        self.assertEqual(len(self.pans), HITS * 3)
        flips = [frame for frame, sound in self.of(FLIP_STAY, FLIP_OFF)]
        up, down = self.pans[0][1], self.pans[1][1]
        self.assertEqual(len({self.still, up, down}), 3)
        for number, flip in enumerate(flips):
            frames, pans = zip(*self.pans[number * 3:number * 3 + 3])
            self.assertEqual(pans, (up, down, self.still), f"flip {number}")
            self.assertLessEqual(frames[0] - flip, 2, f"flip {number}")
            self.assertAlmostEqual(frames[1] - frames[0], 4, delta=1)
            self.assertLessEqual(frames[2] - frames[1], 5)

    def test_no_input(self):
        self.play(lambda *_: [])
        self.check_warnings()
        self.assertEqual(self.of(FLIP_STAY, FLIP_OFF, FLIP_OK, FLIP_BAD), [])
        self.assertEqual(self.pans, [])

    def test_ok_sound(self):
        self.play(lambda _, keys: [(-8, keys)])
        self.assertEqual(self.counts, (0, HITS, 0))
        self.assertEqual({sound for _, sound in self.of(
            FLIP_STAY, FLIP_OFF, FLIP_OK, FLIP_BAD)}, {FLIP_OK})

    def test_bad_sound(self):
        self.play(lambda _, keys: [(-16, keys)])
        self.assertEqual(self.counts, (HITS, 0, 0))
        self.assertEqual({sound for _, sound in self.of(
            FLIP_STAY, FLIP_OFF, FLIP_OK, FLIP_BAD)}, {FLIP_BAD})

    def test_mashing_ends_with_a_still_pan(self):
        self.play(lambda *_: [(-early, ["a"]) for early in range(0, 40, 4)])
        self.assertEqual(self.pans[-1][1], self.still)
        self.assertLessEqual(self.most_actors, 8)
        self.assertLessEqual(self.late, 2, "the game lagged")


class Rat(unittest.TestCase):
    CHEER, SLUMP = 3, 9

    def play(self, plan):
        """Return what the rat does after each hit, and check its tiles."""
        with Game() as game:
            game.to_game_select()
            game.start_game(PANCAKE)
            memory = game.pb.memory
            tiles = lambda: (memory[0x8000:0x8100], memory[0x8400:0x8680])
            before = tiles()
            self.assertTrue(any(before[1]))
            pose = game.address("wActorCelOverrideTable")
            poses = {}

            def watch(game):
                if game.read("hTransitionState") == 0:
                    cel = memory[pose]
                    # A pose starts at its first cel
                    if cel in (self.CHEER, self.SLUMP):
                        poses[game.read("hNextHitNumber")] = cel
            game.on_frame = watch
            game.play(plan)
            self.assertEqual(tiles(), before)
            return poses

    def test_cheers_for_perfect_flips(self):
        self.assertEqual(set(self.play(on_time).values()), {self.CHEER})

    def test_does_nothing_for_ok_flips(self):
        self.assertEqual(self.play(lambda index, keys: [(-5, keys)]), {})

    def test_slumps_for_missed_flips(self):
        poses = self.play(lambda index, keys: [])
        self.assertEqual(set(poses.values()), {self.SLUMP})
        self.assertEqual(len(poses), 36)

    def test_slumps_for_bad_flips(self):
        poses = self.play(lambda index, keys: [(-offset, keys) for offset in (4, 10, 16)])
        self.assertIn(self.SLUMP, poses.values())


if __name__ == "__main__":
    unittest.main()
