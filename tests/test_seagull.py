"""The notes and the reactions to a miss in Seagull Serenade."""

import os
import sys
import unittest

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import ROOT, SEAGULL_SERENADE, Game, on_time

HITS = 27
SQUAWKS = 54
# Notes from here on came out of the player's beak
MINE = 119
# Where no sprites go, under the clouds
STILL = (0, 20, 40, 144)
ACTORS = 14
# There are tiles for this many before they reach the background's
TILE_ACTORS = 8
EMPTY = 255
# First tiles of the cels of each note
HALF, QUARTER, EIGHTH, BEAMED = ({0x0C, 0x0E}, {0x00, 0x02}, {0x04, 0x06}, {0x08, 0x0A})
KEY_NOTES = {"down": HALF, "left": QUARTER, "right": QUARTER, "up": EIGHTH}


def shades(image):
    """The emulator's grays aren't the same as the picture files'."""
    return image.convert("L").point(lambda gray: gray // 64)


class Seagull(unittest.TestCase):
    def play(self, plan, hits=HITS):
        """Play and return every actor that appeared after the seagulls.

        Each is (next hit number, slot, X, Y, first tile in its slot).
        """
        with Game() as game:
            game.to_game_select()
            game.start_game(SEAGULL_SERENADE)
            types = game.address("wActorTypeTable")
            oam = game.address("wShadowOAM")
            before = game.late_frames
            self.most = 0
            self.rated = []
            seen = []
            last = [EMPTY] * ACTORS
            waiting = {}

            def watch():
                now = list(game.pb.memory[types:types + ACTORS])
                self.most = max(self.most, sum(slot != EMPTY for slot in now))
                objects = [game.pb.memory[oam + i:oam + i + 4] for i in range(0, 160, 4)]
                for slot in range(3, ACTORS):
                    if now[slot] == EMPTY:
                        waiting.pop(slot, None)
                    elif last[slot] == EMPTY:
                        waiting[slot] = game.read("hNextHitNumber")
                    if slot in waiting:
                        mine = [obj for obj in objects
                                if obj[0] and slot * 16 <= obj[2] < slot * 16 + 16]
                        if mine:
                            y, x, tile, _ = mine[0]
                            seen.append((waiting.pop(slot), len(mine), x - 8, y - 16,
                                         tile - slot * 16))
                last[:] = now

            game.hook("WaitVBlank", watch)
            game.play(plan, stop=lambda: game.read("hNextHitNumber") >= hits
                      if hits < HITS else None)
            self.late = game.late_frames - before
            self.counts = game.hit_counts()
        return seen

    def test_perfect(self):
        seen = self.play(on_time)
        self.assertEqual(self.counts, (0, 0, HITS))
        squawks = [note for note in seen if note[2] < MINE]
        mine = [note for note in seen if note[2] >= MINE]
        self.assertEqual(len(squawks), SQUAWKS)
        self.assertEqual(len(mine), HITS)
        for note in mine:
            self.assertIn(note[4], BEAMED)
        # The two seagulls take turns
        self.assertEqual(sum(note[2] < 100 for note in squawks), SQUAWKS // 2)
        self.assertLessEqual(self.most, TILE_ACTORS)
        self.assertLessEqual(self.late, 2)

    def test_notes_follow_the_keys_when_not_perfect(self):
        keys_of = {}

        def early(index, keys):
            keys_of[index] = keys[0]
            return [(-5, keys)]

        seen = self.play(early)
        mine = [note for note in seen if note[2] >= MINE]
        self.assertEqual(self.counts, (0, HITS, 0))
        self.assertEqual(len(mine), HITS)
        for index, note in enumerate(mine):
            self.assertIn(note[4], KEY_NOTES[keys_of[index]])

    def test_every_miss_angers_the_others(self):
        seen = self.play(lambda *_: [])
        reactions = [actor for actor in seen if actor[1] == 3]
        self.assertEqual(len(reactions), HITS)
        self.assertEqual(sum(actor[1] == 1 for actor in seen), SQUAWKS)
        self.assertLessEqual(self.most, TILE_ACTORS)
        self.assertLessEqual(self.late, 2)

    def test_no_note_for_a_squawk_at_the_wrong_time(self):
        seen = self.play(lambda index, keys: [(-40, keys)] if index == 0 else [], hits=2)
        self.assertEqual([actor for actor in seen if actor[2] >= MINE], [])

    def test_only_the_clouds_scroll(self):
        """Every frame of a busy stretch matches the picture they're drawn from."""
        picture = Image.open(os.path.join(ROOT, "gfx", "seagull-serenade",
                                          "background.bg.png"))
        picture = shades(picture)
        # The rows after the picture are the part that starts off the screen
        sky = Image.new("L", (512, 24))
        for x in (0, 256):
            sky.paste(picture.crop((0, 0, 160, 24)), (x, 0))
            sky.paste(picture.crop((0, 144, 96, 168)), (x + 160, 0))
        still = picture.crop(STILL).tobytes()
        scrolls = []
        wrong = []

        def watch(game):
            # The picture was drawn before the scroll value that's there now
            scrolls.append(game.read("hSCX"))
            screen = shades(game.pb.screen.image)
            clouds = screen.crop((0, 0, 160, 18)).tobytes()
            if (screen.crop(STILL).tobytes() != still
                    or clouds not in [sky.crop((x, 0, x + 160, 18)).tobytes()
                                      for x in set(scrolls[-3:])]):
                wrong.append((game.frames, scrolls[-1]))

        with Game() as game:
            game.to_game_select()
            game.start_game(SEAGULL_SERENADE)
            game.tick(2)
            game.on_frame = watch
            game.play(on_time, stop=lambda: game.read("hNextHitNumber") >= 6)
        self.assertEqual(wrong, [])
        self.assertGreater(len(set(scrolls)), 60)


if __name__ == "__main__":
    unittest.main()
