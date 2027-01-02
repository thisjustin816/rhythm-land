"""Whack-a-Soul's cues, and how the souls and the hammer react."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import BAD, PERFECT, RATING, ROOT, WHACK_A_SOUL, Game, on_time

# From constants/sfx.inc
PEEK_FAR, PEEK_NEAR, UP_FAR, UP_NEAR, WHACKED_PERFECT, WHACKED_OK, MISSED = range(16, 23)
FAR, NEAR = 0x20, 0x01

# One beat of the music
BEAT = 28
HITS = 60

# From constants/actors.inc, and the animation in data/actors/soul.asm
SOUL, SPEED_LINES = 26, 27
SOUL_X = {FAR: 29, NEAR: 41}
# Pictures of the soul in the order they're in the ROM
PEEK, UP, SQUASHED = {0, 4}, {5, 1}, {2, 6, 7, 3}
MAX_ACTORS = 14


class WhackASoul(unittest.TestCase):
    def play(self, plan, hits=None):
        self.hits = []
        self.sounds = []
        # Pictures that each soul goes through
        self.souls = []
        self.lines = 0
        self.most_objects = 0
        with Game() as game:
            with open(os.path.join(ROOT, "res", "whack-a-soul", "soul.obj.2bpp"),
                      "rb") as file:
                art = file.read()
            # Match the streamed halves after the transparent padding moves.
            halves = [art[i:i + 32] for i in range(0, len(art), 32)]
            for half in halves:
                self.assertEqual(half[:8], bytes(8))
            art = b"".join(half[8:] + bytes(8) for half in halves)
            pictures = [art[start:start + 64] for start in range(0, len(art), 64)]
            game.to_game_select()
            game.start_game(WHACK_A_SOUL)
            late = game.late_frames
            game.hook("SFX_Play", lambda: self.sounds.append(
                (game.frames, game.pb.register_file.B)))
            slots = {}

            def watch():
                if game.next_hit and game.read("hHitTableBank"):
                    index, until, key = game.next_hit
                    if index == len(self.hits) and index < HITS:
                        self.hits.append((game.frames + until, key))
                memory = game.pb.memory
                for slot in range(1, MAX_ACTORS):
                    kind = game.read("wActorTypeTable", slot)
                    self.lines += kind == SPEED_LINES
                    if kind != SOUL:
                        slots.pop(slot, None)
                        continue
                    if slot not in slots:
                        slots[slot] = (game.read("wActorXPosTable", slot), [])
                        self.souls.append(slots[slot])
                    seen = slots[slot][1]
                    tiles = bytes(memory[0x8000 + slot * 256:0x8000 + slot * 256 + 64])
                    # This can be in the middle of copying the next one
                    if tiles in pictures:
                        picture = pictures.index(tiles)
                        if not seen or seen[-1] != picture:
                            seen.append(picture)
                self.most_objects = max(self.most_objects, sum(
                    0 < memory[address] < 160 for address in range(0xFE00, 0xFEA0, 4)))
                return hits and len(self.hits) > hits

            game.play(plan, stop=watch)
            self.late = game.late_frames - late
            self.counts = game.hit_counts()
            if not hits:
                game.wait(lambda: game.read("hCurrentScreen") == RATING, what="rating screen")
                self.rating = game.read("hRatingType")

    def times(self, *sounds):
        return [(frame, sound) for frame, sound in self.sounds if sound in sounds]

    def check_cues(self):
        """A soul peeks two beats before each hit and is up one beat before it."""
        self.assertEqual(len(self.hits), HITS)
        peeks, ups = self.times(PEEK_FAR, PEEK_NEAR), self.times(UP_FAR, UP_NEAR)
        self.assertEqual((len(peeks), len(ups)), (HITS, HITS))
        self.assertEqual(len(self.souls), HITS)
        for number, (due, key) in enumerate(self.hits):
            with self.subTest(hit=number):
                peek, up = peeks[number], ups[number]
                self.assertEqual(peek[1], PEEK_FAR if key == FAR else PEEK_NEAR)
                self.assertEqual(up[1], UP_FAR if key == FAR else UP_NEAR)
                self.assertAlmostEqual(due - peek[0], BEAT * 2, delta=2)
                self.assertAlmostEqual(due - up[0], BEAT, delta=2)
                self.assertEqual(self.souls[number][0], SOUL_X[key])
        self.assertLessEqual(self.late, 2, "the game lagged")
        self.assertLess(self.most_objects, 40)

    def test_padding_is_transparent(self):
        with open(os.path.join(ROOT, "res", "whack-a-soul", "arm.obj.2bpp"), "rb") as file:
            arm = file.read()
        # Original Y origins in screen pixels. Check every shifted strip
        # against the unmodified resource, including its new OAM offset.
        poses = {
            "near3": (4, [56, 56, 63, 63, 59, 59, 63]),
            "near4": (5, [55, 55, 64, 64, 66, 66, 68]),
            "near5": (6, [57, 52, 65, 65, 65, 65, 68]),
            "far2": (10, [54, 54, 59, 59, 50, 50, 55]),
            "far3": (11, [53, 53, 53, 59, 59, 59, 59, 62]),
            "far4": (12, [54, 54, 64, 64, 65, 65, 69]),
            "far5": (13, [55, 55, 64, 64, 63, 63, 67]),
        }

        def ink(strip, y):
            return [(y + i // 2, strip[i:i + 2]) for i in range(0, 32, 2)
                    if any(strip[i:i + 2])]

        with Game() as game, open(game.rom, "rb") as file:
            rom = file.read()

            def offset(label):
                bank, address = game.symbols[label]
                return bank * 0x4000 + address % 0x4000

            for name, (pose, origins) in poses.items():
                tiles = offset("xActorArmTiles." + name)
                objects = offset("xActorArmMetasprites." + name)
                for i, y in enumerate(origins):
                    original = pose * 256 + i * 32
                    start = tiles + rom[objects + i * 4 + 2] * 16
                    self.assertEqual(ink(arm[original:original + 32], y),
                                     ink(rom[start:start + 32], rom[objects + i * 4] - 16),
                                     (name, i))

    def test_swing_and_warnings_fit_scanlines(self):
        """Check the next DMA's actual order, including transparent object rows."""
        for plan in (on_time, lambda _, keys: [(0, ["left" if "a" in keys else "a"])],
                     lambda _, keys: [(-2, keys)]):
            with Game() as game:
                game.to_game_select()
                game.start_game(WHACK_A_SOUL)
                base = game.address("xActorSoulAnimation")
                whole = (game.address("xActorSoulAnimation.whole") - base) // 2
                down = (game.address("xActorSoulAnimation.down") - base) // 2
                shadow = game.address("wShadowOAM")
                read_vblank = game.read_vblank
                crowded = []

                def inspect():
                    read_vblank()
                    count = game.read("hNextOAMSlot")
                    if count <= 10 or game.read("hCurrentScreen") != WHACK_A_SOUL:
                        return
                    data = bytes(game.pb.memory[shadow:shadow + 4 * count])
                    rows = [0] * 256
                    for y, tile in zip(data[::4], data[2::4]):
                        slot = tile // 16
                        if slot and game.read("wActorTypeTable", slot) == SOUL:
                            cel = game.read("wActorCelTable", slot)
                            left = game.read("wActorCelCountdownTable", slot)
                            # The final 13 frames of the raised pose are after the beat.
                            live = cel < whole or (cel < down and left > 13)
                        else:
                            live = False
                        for row in range(max(16, y), min(160, y + 16)):
                            rows[row] += 1
                            if rows[row] > 10:
                                crowded.append(game.frames)
                                self.assertTrue(slot and not live, (game.frames, row - 16, tile))

                game.read_vblank = inspect
                game.play(plan)
                self.assertTrue(crowded)

    def test_perfect_play(self):
        self.play(on_time)
        self.check_cues()
        self.assertEqual((self.counts, self.rating), ((0, 0, HITS), PERFECT))
        self.assertEqual(len(self.times(WHACKED_PERFECT)), HITS)
        self.assertFalse(self.times(WHACKED_OK, MISSED))
        self.assertTrue(self.lines)
        for _, seen in self.souls:
            self.assertEqual(set(seen), PEEK | UP | SQUASHED)
            self.assertEqual(seen[-4:], [2, 6, 7, 3])

    def test_no_input(self):
        self.play(lambda *_: [])
        self.check_cues()
        self.assertEqual((self.counts, self.rating), ((0, 0, 0), BAD))
        self.assertFalse(self.times(WHACKED_PERFECT, WHACKED_OK, MISSED))
        self.assertFalse(self.lines)
        # Every soul gets away the way it came
        for _, seen in self.souls:
            self.assertFalse(SQUASHED & set(seen))
            self.assertEqual(seen[-3:], [1, 5, 0])

    def test_ok_hits(self):
        self.play(lambda _, keys: [(-7, keys)], hits=12)
        self.assertEqual(len(self.times(WHACKED_OK)), 12)
        self.assertFalse(self.times(WHACKED_PERFECT, MISSED))
        self.assertFalse(self.lines)
        self.assertEqual(self.souls[0][1][-4:], [2, 6, 7, 3])

    def test_wrong_side_misses(self):
        self.play(lambda _, keys: [(0, ["left" if "a" in keys else "a"])], hits=3)
        self.assertEqual(self.counts[1:], (0, 0))
        self.assertEqual(len(self.times(MISSED)), 3)
        self.assertFalse(SQUASHED & set(self.souls[0][1]))

    def test_every_direction_is_the_far_side(self):
        for direction in ("up", "down", "left", "right"):
            with self.subTest(direction):
                self.play(lambda _, keys: [(0, keys if "a" in keys else [direction])], hits=2)
                self.assertEqual(self.counts, (0, 0, 2))

    def test_mashing(self):
        """Swinging all the time gets every soul, but isn't worth anything."""
        self.play(lambda *_: [(-early, ["left", "a"]) for early in range(0, 26, 4)])
        self.check_cues()
        self.assertEqual(self.rating, BAD)


if __name__ == "__main__":
    unittest.main()
