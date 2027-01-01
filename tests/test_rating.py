"""The overall rating: its arithmetic, its boundaries and how play leads to it."""

import io
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import (BAD, BATTLESHIP, GREAT, OK, PANCAKE, PERFECT, RATING,
                     SEAGULL_SERENADE, SKATER_DUDE, Game, on_time)

NAMES = ["Bad", "OK", "Great", "Perfect"]

# Keys to press in each game, counted by hand from data/hits. Battleship has 113
# hits, 23 of which need both sides at once.
KEYS = {SKATER_DUDE: 23, PANCAKE: 36, BATTLESHIP: 136, SEAGULL_SERENADE: 27}

UNSET = 0xEE


def expected(total, bad, ok, perfect, mistimed=0):
    """The developer's weights: 1, 1/2, -1/2 and -1 for a miss, in halves."""
    # Only distinct targets left with a Bad take the place of a miss.
    assert 0 <= mistimed <= min(bad, total - perfect - ok)
    missed = total - perfect - ok - mistimed
    score = 2 * perfect + ok - bad - 2 * missed
    percent = score * 100 / (total * 2)
    if percent < 60:
        return BAD
    if percent < 80:
        return OK
    if percent < 100:
        return GREAT
    return PERFECT


def finish(game):
    game.wait(lambda: game.read("hCurrentScreen") == RATING, what="rating screen")
    return game.read("hRatingType")


class Arithmetic(unittest.TestCase):
    """Sets the counts as the rating screen starts, and reads what it decides."""

    @classmethod
    def setUpClass(cls):
        # Each case goes back to just before the rating is worked out
        cls.game = Game()
        cls.game.to_game_select()
        cls.game.start_game(SKATER_DUDE)
        cls.counts = None

        def on_setup():
            if cls.counts is None:
                return
            total, bad, ok, perfect, mistimed = cls.counts
            cls.game.write("hNextHitNumber", total)
            if "hHitKeyTotal" in cls.game.symbols:
                cls.game.write("hHitKeyTotal", total)
            if "wAttemptCount" in cls.game.symbols:
                cls.game.write("wAttemptCount", perfect + ok + mistimed)
            cls.game.write("hHitBadCount", bad)
            cls.game.write("hHitOKCount", ok)
            cls.game.write("hHitPerfectCount", perfect)
            cls.game.write("hRatingType", UNSET)

        cls.game.hook("ScreenSetupRating", on_setup)
        cls.game.play(on_time, stop=lambda: cls.game.read("hTransitionState") == 1)
        cls.state = io.BytesIO()
        cls.game.pb.save_state(cls.state)

    @classmethod
    def tearDownClass(cls):
        cls.game.close()

    def rate(self, total, bad, ok, perfect, mistimed=0):
        type(self).counts = total, bad, ok, perfect, mistimed
        self.state.seek(0)
        self.game.pb.load_state(self.state)
        self.game.wait(lambda: self.game.read("hTransitionState") == 2, what="setup")
        self.game.wait(lambda: self.game.read("hRatingType") != UNSET, what="rating")
        self.game.tick(2)
        return self.game.read("hRatingType")

    def check(self, cases):
        wrong = []
        for counts in cases:
            got, want = self.rate(*counts), expected(*counts)
            if got != want:
                wrong.append(f"total {counts[0]}, bad/ok/perfect {counts[1:]}: "
                             f"{NAMES[got]}, not {NAMES[want]}")
        self.assertFalse(wrong, f"{len(wrong)} of {len(cases)}: " + "; ".join(wrong[:8]))

    def test_every_hit_perfect(self):
        self.check([(total, 0, 0, total) for total in (1, 23, 27, 36, 63, 64, 127,
                                                       128, 136, 200, 255)])

    def test_nothing_hit(self):
        self.check([(total, 0, 0, 0) for total in (23, 36, 64, 128, 136, 255)])

    def test_boundaries_from_misses(self):
        """The two miss counts on each side of 60, 80 and 100 percent."""
        cases = []
        for total in (23, 36, 136, 255):
            ratings = [expected(total, 0, 0, total - missed) for missed in range(total)]
            for missed in range(total - 1):
                if ratings[missed] != ratings[missed + 1]:
                    cases += [(total, 0, 0, total - missed), (total, 0, 0, total - missed - 1)]
        self.assertEqual(len(cases), 24)
        self.check(cases)

    def test_boundaries_from_ok_hits(self):
        """136 keys: 109 half points lost is 59.9 percent, 108 is 60.3."""
        self.assertEqual(self.rate(136, 0, 109, 27), BAD)
        self.assertEqual(self.rate(136, 0, 108, 28), OK)
        self.assertEqual(self.rate(136, 0, 55, 81), OK)
        self.assertEqual(self.rate(136, 0, 54, 82), GREAT)
        self.assertEqual(self.rate(136, 0, 1, 135), GREAT)

    def test_exact_boundaries(self):
        """Exactly 60 and 80 percent get the better rating."""
        self.assertEqual(self.rate(100, 0, 80, 20), OK)
        self.assertEqual(self.rate(100, 0, 81, 19), BAD)
        self.assertEqual(self.rate(100, 0, 40, 60), GREAT)
        self.assertEqual(self.rate(100, 0, 41, 59), OK)

    def test_extra_presses_never_help(self):
        """Pressing keys at random used to raise the rating, up to Perfect."""
        self.check([(23, bad, 0, 0) for bad in (23, 46, 58, 92, 255)]
                   + [(23, bad, 0, 23) for bad in (1, 5, 9, 10, 18, 19, 46, 255)])

    def test_mistimed_targets_and_strays(self):
        # 18 Perfects, five misses. Two extra taps cannot turn Bad into OK.
        self.assertEqual(self.rate(23, 0, 0, 18), BAD)
        self.assertEqual(self.rate(23, 2, 0, 18), BAD)
        # Actually attempting two of those five targets earns half a point each
        # over missing them. A repeat of just one target doesn't.
        self.assertEqual(self.rate(23, 2, 0, 18, 2), OK)
        self.assertEqual(self.rate(23, 2, 0, 18, 1), BAD)

    def test_mixed_counts(self):
        cases = []
        for total in (27, 136, 255):
            for perfect in range(0, total + 1, total // 9):
                for ok in range(0, total - perfect + 1, total // 9):
                    for bad in (0, 1, total // 3, total, 255):
                        cases.append((total, bad, ok, perfect))
        self.check(cases)

    def test_themes(self):
        """Each rating plays its own theme, and Perfect's goes back to its loop."""
        played = []

        def on_play():
            registers = self.game.pb.register_file
            played.append((registers.C, registers.D << 8 | registers.E))

        self.game.hook("Music_Play", on_play)
        for want, name in enumerate(NAMES):
            hit = {BAD: 60, OK: 85, GREAT: 95, PERFECT: 100}[want]
            with self.subTest(rating=name):
                self.assertEqual(self.rate(100, 0, 0, hit), want)
                played.clear()
                self.game.wait(lambda: played, limit=2000, what="theme")
                self.assertEqual(played, [self.game.symbols[f"Music_{name}"]])

        orders = []

        def on_frame(game):
            order = game.read16("wMusicOrderPtr") - game.address("Music_Perfect")
            if not orders or orders[-1] != order:
                orders.append(order)

        for _ in range(3000):
            self.game.tick()
            on_frame(self.game)
        # Intro, then A, B and the jump back. The pointer is one entry ahead.
        self.assertEqual(orders[:6], [4, 8, 12, 16, 8, 12])


class Play(unittest.TestCase):
    def play(self, number, plan, **kwargs):
        with Game() as game:
            game.to_game_select()
            game.start_game(number)
            late = game.late_frames
            game.play(plan, **kwargs)
            # The two at most are the screen changing once the game is over
            self.assertLessEqual(game.late_frames - late, 2, "the game lagged")
            return game.hit_counts(), finish(game)

    def test_perfect_play(self):
        for number, keys in KEYS.items():
            with self.subTest(game=number):
                self.assertEqual(self.play(number, on_time), ((0, 0, keys), PERFECT))

    def test_no_input(self):
        for number in KEYS:
            with self.subTest(game=number):
                self.assertEqual(self.play(number, lambda *_: []), ((0, 0, 0), BAD))

    def test_timing_windows(self):
        """Perfect is under 5 frames early, OK is under 13."""
        for early, counts in ((4, (0, 0, 23)), (5, (0, 23, 0)),
                              (12, (0, 23, 0)), (13, (23, 0, 0))):
            with self.subTest(early=early):
                result, _ = self.play(SKATER_DUDE, lambda _, keys: [(-early, keys)])
                self.assertEqual(result, counts)

    def test_battleship_misses(self):
        """Skipping whole hits in real play, one side of each boundary."""
        for skipped, want in ((13, GREAT), (14, OK), (27, OK), (28, BAD)):
            with self.subTest(skipped=skipped):
                left = [skipped]

                def plan(_, keys):
                    if left[0] and len(keys) == 1:
                        left[0] -= 1
                        return []
                    return [(0, keys)]

                self.assertEqual(self.play(BATTLESHIP, plan),
                                 ((0, 0, 136 - skipped), want))

    def test_battleship_directions(self):
        for direction in ("right", "up", "down"):
            with self.subTest(direction=direction):
                def plan(_, keys):
                    return [(0, [direction if key == "left" else key for key in keys])]

                self.assertEqual(self.play(BATTLESHIP, plan), ((0, 0, 136), PERFECT))

    def test_battleship_two_sides_apart(self):
        """The two sides of a double shot don't have to land on one frame."""
        for first, second in (("left", "a"), ("a", "left")):
            with self.subTest(first=first):
                def plan(_, keys):
                    if len(keys) == 1:
                        return [(0, keys)]
                    return [(-3, [first]), (0, [second])]

                self.assertEqual(self.play(BATTLESHIP, plan), ((0, 0, 136), PERFECT))

    def test_battleship_one_side_of_a_double(self):
        self.assertEqual(self.play(BATTLESHIP, lambda _, keys: [(0, keys[:1])]),
                         ((0, 0, 113), OK))

    def test_duplicates_cannot_cancel_skipped_jumps(self):
        def plan(index, keys):
            if index < 5:
                return []
            if index < 7:
                return [(-4, keys), (0, keys)]
            return [(0, keys)]

        self.assertEqual(self.play(SKATER_DUDE, plan), ((2, 0, 18), BAD))

    def test_corrected_bad_does_not_cancel_another_miss(self):
        def plan(index, keys):
            if index < 5:
                return []
            if index < 7:
                return [(-13, keys), (0, keys)]
            return [(0, keys)]

        self.assertEqual(self.play(SKATER_DUDE, plan), ((2, 0, 18), BAD))

    def test_mistimed_jumps_count_once(self):
        def plan(index, keys):
            if index < 3:
                return []
            return [(-13 if index < 5 else 0, keys)]

        self.assertEqual(self.play(SKATER_DUDE, plan), ((2, 0, 18), OK))

    def test_repeated_side_with_fresh_side(self):
        for first in ("left", "a"):
            with self.subTest(first=first):
                def plan(_, keys):
                    if len(keys) == 1:
                        return [(0, keys)]
                    return [(-3, [first]), (0, keys)]

                # Release before the second press so both keys have new edges.
                self.assertEqual(self.play(BATTLESHIP, plan, press_frames=2),
                                 ((23, 0, 136), GREAT))

    def test_same_key_twice_is_bad(self):
        def plan(_, keys):
            return [(-4, keys), (0, keys)]

        self.assertEqual(self.play(BATTLESHIP, plan)[0], (136, 0, 136))


if __name__ == "__main__":
    unittest.main()
