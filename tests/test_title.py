"""The title screen's island bounces to the beat, and nothing else moves with it."""

import os
import unittest

from PIL import Image

from harness import GAME_SELECT, ROOT, TITLE, Game

# Away from the sprites
LEFT, RIGHT = 72, 92
# From constants/title.inc
TOP, BOTTOM = 32, 110
BEAT = 28


def rows(image):
    image = image.convert("L").crop((LEFT, 0, RIGHT, 144))
    data = bytes(value // 64 for value in image.tobytes())
    return [data[i:i + RIGHT - LEFT] for i in range(0, len(data), RIGHT - LEFT)]


class TitleTest(unittest.TestCase):
    def check(self, game):
        with Image.open(os.path.join(ROOT, "gfx", "title", "background.bg.png")) as image:
            picture = rows(image)
        offsets = []

        def watch(game):
            screen = rows(game.pb.screen.image)
            if screen[:8] != picture[:8]:
                return      # Flashing
            # It's 4 pixels at most
            matches = [offset for offset in range(5)
                       if screen[TOP:BOTTOM] == picture[TOP - offset:BOTTOM - offset]]
            self.assertEqual(len(matches), 1)
            offsets.append((game.frames, matches[0]))
            self.assertEqual(screen[:TOP], picture[:TOP])
            self.assertEqual(screen[BOTTOM:], picture[BOTTOM:])
        game.on_frame = watch
        game.tick(BEAT * 8)
        self.assertEqual({offset for _, offset in offsets}, set(range(5)))
        # Every beat
        starts = [frame for (frame, offset), (_, before)
                  in zip(offsets[1:], offsets) if offset and not before]
        self.assertGreaterEqual(len(starts), 6)
        self.assertEqual({b - a for a, b in zip(starts, starts[1:])}, {BEAT})
        self.assertEqual(game.late_frames, 0)
        game.on_frame = None

    def test_bounces_after_turning_on(self):
        with Game() as game:
            game.tick(260)
            self.check(game)

    def test_bounces_after_coming_back(self):
        with Game() as game:
            game.to_game_select()
            game.press("b")
            game.wait_screen(TITLE)
            game.tick(260)
            game.late_frames = 0
            self.check(game)
            game.press("a")
            game.wait_screen(GAME_SELECT)


if __name__ == "__main__":
    unittest.main()
