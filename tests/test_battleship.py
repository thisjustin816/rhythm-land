"""Battleship's warnings before each boat, and its explosions."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import BATTLESHIP, PERFECT, RATING, ROOT, SEAGULL_SERENADE, Game, on_time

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


class Explosions(unittest.TestCase):
    # First object tile of each large explosion, and of the small one
    LARGE = (0xC8, 0xD8, 0xE8)
    SMALL = range(0xB2, 0xC8)
    # Bytes of tiles in each picture of the large explosion
    SIZES = [count * 16 for count in (6, 8, 14, 14, 16, 16, 16)]
    # First line of the large explosion
    TOP = 34
    # Enough to see every kind of hit, including two boats at once
    HITS = 30

    def play(self, plan):
        with open(os.path.join(ROOT, "res", "battleship", "large-explosion.obj.2bpp"),
                  "rb") as file:
            pictures = [file.read(size) for size in self.SIZES]
        self.overflows = 0
        self.small = 0
        self.shown = {tile: [] for tile in self.LARGE}

        with Game() as game:
            def end_of_actor():
                self.overflows += game.pb.register_file.A == 40

            def watch(game):
                objects = [game.pb.memory[at:at + 4] for at in range(0xFE00, 0xFEA0, 4)]
                tiles = [obj[2] for obj in objects if obj[0]]
                self.small += any(tile in self.SMALL for tile in tiles)
                for first in self.LARGE:
                    picture = None
                    if first in tiles:
                        at = 0x8000 + first * 16
                        count = sum(first <= tile < first + 16 for tile in tiles) * 32
                        data = bytes(game.pb.memory[at:at + count])
                        # This can be in the middle of copying the next one
                        if data not in pictures:
                            continue
                        picture = pictures.index(data)
                    if not self.shown[first] or self.shown[first][-1] != picture:
                        self.shown[first].append(picture)

            def copying():
                line = game.pb.memory[0xFF44]
                if game.pb.register_file.B == 64 and line < 144:
                    self.half_copied = max(self.half_copied, line)

            def copied():
                line = game.pb.memory[0xFF44]
                if line < 144:
                    self.copied = max(self.copied, line)

            game.to_game_select()
            game.start_game(BATTLESHIP)
            late = game.late_frames
            self.half_copied = self.copied = 0
            game.hook("ActorsUpdate.metaspriteEnd", end_of_actor)
            game.hook("VBlankHandler.copyLoop", copying)
            game.hook("VBlankHandler.noNewTiles", copied)
            game.on_frame = watch
            game.play(plan, stop=lambda: game.read("hNextHitNumber") > self.HITS)
            self.assertLessEqual(game.late_frames - late, 2)

    def test_perfect_shots_get_the_large_one(self):
        self.play(on_time)
        self.assertEqual(self.small, 0)
        self.assertEqual(self.overflows, 0)
        explosions = 0
        for shown in self.shown.values():
            runs = [[]]
            for picture in shown:
                if picture is None:
                    runs.append([])
                else:
                    runs[-1].append(picture)
            for run in filter(None, runs):
                self.assertEqual(run, list(range(7)))
                explosions += 1
        # Some hits are two boats at once
        self.assertGreater(explosions, self.HITS)
        # Each half's tiles are there before the screen gets to it
        self.assertLess(self.half_copied, self.TOP)
        self.assertLess(self.copied, self.TOP + 16)

    def test_other_shots_get_the_small_one(self):
        self.play(lambda _, keys: [(-5, keys)])
        self.assertGreater(self.small, 0)
        self.assertEqual(self.overflows, 0)
        for shown in self.shown.values():
            self.assertEqual(shown, [None])


class Ship(unittest.TestCase):
    def test_sails_in_before_the_first_warning(self):
        with Game() as game:
            game.to_game_select()
            game.start_game(BATTLESHIP)
            tops = []
            game.hook("WaitVBlank", lambda: tops.append(game.pb.memory[
                game.address("wActorYPosTable") + 1]))
            warned = []
            game.hook("SFX_Play", lambda: warned.append(len(tops)))
            game.wait(lambda: warned, what="warning")
            self.assertGreaterEqual(tops[0], 143)
            self.assertEqual(tops[50:], [96] * (len(tops) - 50))
            self.assertEqual(tops, sorted(tops, reverse=True))
            # Both parts stop at the same time
            self.assertEqual(game.read("wActorYPosTable"), 127)

    def test_sails_off_at_the_end(self):
        for practice in (False, True):
            with self.subTest(practice=practice), Game() as game:
                game.to_game_select()
                game.start_game(BATTLESHIP, practice)
                stopped = lambda: game.read("wMusicPlayState") == 0
                game.play(on_time, stop=stopped)
                tops = []
                game.hook("WaitVBlank", lambda: tops.append(tuple(
                    game.pb.memory[game.address("wActorYPosTable") + actor]
                    for actor in (1, 0))))
                game.hook("TransitionStart", lambda: tops.append(None))
                game.wait(lambda: None in tops, what="end")
                tops = tops[:tops.index(None)]
                ship = [top for top, _ in tops]
                self.assertEqual(ship[:30], [96] * 30)
                self.assertEqual(ship, sorted(ship))
                # It leaves at the bottom, since its back half was never drawn. This was
                # read before the last move.
                self.assertIn(ship[-1], range(141, 150))
                self.assertLess(len(ship), 140)
                # The cannon stays on the ship
                self.assertEqual({(cannon - top) % 256 for top, cannon in tops}, {31})
                # Shots don't come from where the ship was
                game.press("a", hold=1, after=1)
                self.assertEqual(game.read("hHitBadCount"), 0)


class Buttons(unittest.TestCase):
    def check_read_in_vblank(self, number):
        """Copying a lot of tiles must not make the buttons late."""
        lines = []
        with Game() as game:
            game.to_game_select()
            game.start_game(number)
            game.hook("ReadPadNibble", lambda: lines.append(game.pb.memory[0xFF44]))
            game.play(on_time, stop=lambda: game.read("hNextHitNumber") > 8)
        self.assertGreater(len(lines), 1000)
        self.assertGreaterEqual(min(lines), 144)

    def test_battleship(self):
        self.check_read_in_vblank(BATTLESHIP)

    def test_seagull_serenade(self):
        self.check_read_in_vblank(SEAGULL_SERENADE)


if __name__ == "__main__":
    unittest.main()
