"""Saved best ratings, and the medals that show them on the game select screen."""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from harness import (BAD, BATTLESHIP, GAME_SELECT, JUKEBOX, PANCAKE, PERFECT, RATING,
                     SEAGULL_SERENADE, SKATER_DUDE, WHACK_A_SOUL, Game, on_time)

GAMES = (SKATER_DUDE, PANCAKE, BATTLESHIP, SEAGULL_SERENADE, WHACK_A_SOUL)
NEW, SAVED_BAD, SAVED_OK, SAVED_GREAT, SAVED_PERFECT = range(5)

SRAM = 0xA000
RATINGS = SRAM + 2

# First sprite tile for each saved rating, from the order in the medal images
LARGE_TILES = {NEW: 0x82, SAVED_BAD: 0x86, SAVED_OK: 0x8A, SAVED_GREAT: 0x8E,
               SAVED_PERFECT: 0x92}
SMALL_TILES = {NEW: 0x96, SAVED_BAD: None, SAVED_OK: 0x98, SAVED_GREAT: 0x9A,
               SAVED_PERFECT: 0x9C}

# Top left corner of the small tags' sprites, and which medals use OBP1
SMALL_PLACES = {SKATER_DUDE: (101, 34), PANCAKE: (150, 34),
                BATTLESHIP: (101, 75), SEAGULL_SERENADE: (150, 75),
                WHACK_A_SOUL: (101, 116)}
LARGE_PLACE = (48, 0)
DARK_TILES = set(range(0x82, 0x92)) | {0x98, 0x9A}


def check_value(ratings):
    """The developer's check value, worked out here on its own."""
    value = 0
    for index, rating in enumerate(ratings):
        low = (value << 1 & 0xFF) + rating
        high = (value >> 7 & 0xFF) + (low >> 8) & 0xFF
        value = (high ^ (RATINGS + index + 1 & 0xFF)) << 8 | low & 0xFF
    return value


def make_save(ratings):
    ratings = list(ratings) + [0] * (5 - len(ratings))
    value = check_value(ratings)
    return bytes([value & 0xFF, value >> 8] + ratings) + bytes([0xFF] * (0x2000 - 7))


def saved(game):
    return [game.pb.memory[0, RATINGS + number] for number in range(5)]


def objects(game):
    """Every visible object's tile, as {(x, y): (tile, attributes)}."""
    found = {}
    for address in range(0xFE00, 0xFEA0, 4):
        y, x, tile, attributes = game.pb.memory[address:address + 4]
        if 0 < y < 160 and tile >= 0x82:
            found[x - 8, y - 16] = tile, attributes
    return found


class Medals(unittest.TestCase):
    def check_screen(self, game, selected, ratings):
        game.tick(3)
        want = {}

        def add(x, y, tile):
            want[x, y] = tile, 0x10 if tile in DARK_TILES else 0

        for number in GAMES:
            tile = SMALL_TILES[ratings[number]]
            if tile:
                add(*SMALL_PLACES[number], tile)
        if selected in GAMES:
            x, y = LARGE_PLACE
            add(x, y, LARGE_TILES[ratings[selected]])
            add(x + 8, y, LARGE_TILES[ratings[selected]] + 2)
        self.assertEqual(objects(game), want)

    def test_every_medal(self):
        """Every rating in every game, on its tag and in the description."""
        for first in range(5):
            ratings = [(first + number) % 5 for number in GAMES]
            with self.subTest(ratings=ratings), Game(save=make_save(ratings)) as game:
                game.to_game_select()
                self.check_screen(game, SKATER_DUDE, ratings)
                for key, number in (("right", PANCAKE), ("down", SEAGULL_SERENADE),
                                    ("left", BATTLESHIP), ("down", WHACK_A_SOUL),
                                    ("left", JUKEBOX), ("right", SKATER_DUDE)):
                    game.press(key)
                    self.assertEqual(game.read("hCurrentSelection"), number)
                    self.check_screen(game, number, ratings)
                self.assertEqual(saved(game), ratings)

    def test_palettes(self):
        """The title screen's colors used to stay on the cursor."""
        with Game() as game:
            game.to_game_select()
            self.assertEqual((game.pb.memory[0xFF48], game.pb.memory[0xFF49]), (0xD0, 0xE4))

    def test_first_boot(self):
        """Whatever a new cartridge's RAM holds, nothing has been played yet."""
        for fill in (0x00, 0xFF, 0x04, 0xAA):
            with self.subTest(fill=fill), Game(save=bytes([fill] * 0x2000)) as game:
                game.to_game_select()
                self.assertEqual(saved(game), [NEW] * 5)
                self.check_screen(game, SKATER_DUDE, [NEW] * 5)

    def test_damaged_save(self):
        """One wrong byte anywhere in the save erases it."""
        good = make_save([4, 3, 2, 1])
        for place in range(7):
            save = bytearray(good)
            save[place] ^= 1
            with self.subTest(place=place), Game(save=bytes(save)) as game:
                game.to_game_select()
                self.assertEqual(saved(game), [NEW] * 5)

    def test_header(self):
        with Game() as game:
            with open(game.rom, "rb") as file:
                rom = file.read(0x150)
        self.assertEqual((rom[0x147], rom[0x149]), (0x1B, 2), "MBC5, RAM and battery, 8 KB")


class Saving(unittest.TestCase):
    def finish(self, game, number, plan, want):
        game.start_game(number)
        game.play(plan)
        game.wait(lambda: game.read("hCurrentScreen") == RATING, what="rating screen")
        self.assertEqual(game.read("hRatingType"), want)

    def back(self, game):
        game.wait(lambda: game.pb.memory[0xFF47] and game.read("hTransitionState") == 0)
        for _ in range(60):
            game.press("a", after=20)
            if game.read("hTransitionState"):
                break
        game.wait_screen(GAME_SELECT)
        game.tick(3)

    def test_best_rating_is_kept(self):
        with Game() as game:
            game.to_game_select()
            self.finish(game, SKATER_DUDE, lambda *_: [], BAD)
            self.assertEqual(saved(game), [SAVED_BAD, NEW, NEW, NEW, NEW])
            self.back(game)
            self.assertEqual(objects(game)[LARGE_PLACE][0], LARGE_TILES[SAVED_BAD])

            self.finish(game, SKATER_DUDE, on_time, PERFECT)
            self.assertEqual(saved(game), [SAVED_PERFECT, NEW, NEW, NEW, NEW])
            self.back(game)

            # Half the credit for each hit is 50 percent, which is worse
            self.finish(game, SKATER_DUDE, lambda _, keys: [(-8, keys)], BAD)
            self.assertEqual(saved(game), [SAVED_PERFECT, NEW, NEW, NEW, NEW])

            game.power_cycle()
            game.to_game_select()
            self.assertEqual(saved(game), [SAVED_PERFECT, NEW, NEW, NEW, NEW])
            self.assertEqual(objects(game)[LARGE_PLACE][0], LARGE_TILES[SAVED_PERFECT])

    def test_each_game_saves_its_own(self):
        with Game() as game:
            game.to_game_select()
            for number in GAMES:
                self.finish(game, number, on_time, PERFECT)
                self.back(game)
                self.assertEqual(saved(game), [SAVED_PERFECT] * (number + 1)
                                 + [NEW] * (4 - number))

    def test_quitting_saves_nothing(self):
        with Game() as game:
            game.to_game_select()
            game.start_game(SKATER_DUDE)
            game.tick(120)
            game.press("start")
            game.press("select", "start")
            game.wait_screen(GAME_SELECT)
            self.assertEqual(saved(game), [NEW] * 5)

    def test_ram_is_locked_during_play(self):
        """A stray write can't reach the save outside the rating screen."""
        with Game(save=make_save([1, 2, 3, 4])) as game:
            game.to_game_select()
            game.pb.memory[RATINGS] = 0
            self.assertEqual(saved(game)[0], 1)


if __name__ == "__main__":
    unittest.main()
