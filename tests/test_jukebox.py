"""The jukebox: song wheel, player buttons and channel buttons."""

import unittest

from harness import GAME_SELECT, JUKEBOX, SKATER_DUDE, Game

# In the order they're listed on the wheel
SONGS = ("Title", "GameSelect", "SkaterDude", "Pancake", "Battleship",
         "SeagullSerenade", "WhackASoul", "Bad", "OK", "Great", "Perfect")
STOPPED, PLAYING, PAUSED = range(3)
FOCUS_WHEEL = 6
BG_MAP = 1 << 3
NR50, NR51, LCDC = 0xFF24, 0xFF25, 0xFF40


class Jukebox(unittest.TestCase):
    def setUp(self):
        self.game = Game(sound=True)
        self.addCleanup(self.game.close)
        self.played = []
        self.game.hook("Music_Play", self.read_song)
        self.game.to_game_select()
        self.game.select(SKATER_DUDE)
        self.game.press("left")
        self.game.press("a")
        self.game.wait_screen(JUKEBOX)
        self.game.tick(10)
        self.played.clear()

    def read_song(self):
        registers = self.game.pb.register_file
        self.played.append((registers.C, registers.D << 8 | registers.E))

    def state(self):
        return self.game.read("hJukeboxState")

    def channels_heard(self):
        panning = self.game.pb.memory[NR51]
        return [bool(panning >> channel & 0x11) for channel in range(4)]

    def test_plays_every_song_on_the_wheel(self):
        for _ in SONGS:
            self.game.press("a")
            self.assertEqual(self.state(), PLAYING)
            self.game.press("down")
        self.assertEqual(self.played, [self.game.symbols[f"Music_{song}"] for song in SONGS])
        # The list wraps around both ways
        self.assertEqual(self.game.read("hJukeboxSong"), 0)
        self.game.press("up")
        self.assertEqual(self.game.read("hJukeboxSong"), len(SONGS) - 1)

    def test_names_match_the_songs(self):
        # The middle row's name is black only for the song in the player
        def middle_row():
            image = self.game.image().convert("L")
            return image.crop((56, 72, 144, 80))
        names = set()
        for _ in SONGS:
            before = middle_row()
            self.assertNotIn(0, before.tobytes())
            self.game.press("a")
            playing = middle_row()
            self.assertIn(0, playing.tobytes())
            self.assertEqual(before.point(lambda v: 255 * (v > 200)).tobytes(),
                             playing.point(lambda v: 255 * (v > 200)).tobytes())
            names.add(before.tobytes())
            self.game.press("down")
        self.assertEqual(len(names), len(SONGS))

    def test_holding_a_direction_keeps_turning(self):
        self.game.press("down", hold=60)
        self.assertEqual(self.game.read("hJukeboxSong"), 7)

    def test_pause_resume_and_stop(self):
        game = self.game
        game.press("a")
        game.press("a")
        self.assertEqual(self.state(), PAUSED)
        self.assertEqual(game.read("wMusicPlayState"), 0)
        game.press("a")
        self.assertEqual(self.state(), PLAYING)
        self.assertEqual(game.read("wMusicPlayState"), 1)
        # The same with the buttons
        game.press("left")
        game.press("a")
        self.assertEqual(self.state(), PAUSED)
        game.press("a")
        self.assertEqual(self.state(), PLAYING)
        game.press("left")
        game.press("a")
        self.assertEqual(self.state(), STOPPED)
        self.assertEqual(game.read("wMusicPlayState"), 0)
        # Pause does nothing without a song
        game.press("right")
        game.press("a")
        self.assertEqual(self.state(), STOPPED)
        self.assertEqual(len(self.played), 1)
        game.press("right")
        self.assertEqual(game.read("hJukeboxFocus"), FOCUS_WHEEL)

    def test_stops_when_a_song_ends(self):
        for _ in range(SONGS.index("SkaterDude")):
            self.game.press("down")
        self.game.press("a")
        self.game.wait(lambda: self.state() == STOPPED, 8000, "the end of the song")
        self.game.press("a")
        self.assertEqual(self.state(), PLAYING)

    def test_channels_turn_off_until_the_jukebox_is_left(self):
        game = self.game
        game.press("a")
        self.assertEqual(self.channels_heard(), [True] * 4)
        game.press("left")
        for off in range(4):
            game.press("down")
            game.press("a")
            self.assertEqual(self.channels_heard(), [i > off for i in range(4)])
        game.press("a")
        self.assertEqual(self.channels_heard(), [False, False, False, True])
        game.press("b")
        game.wait_screen(GAME_SELECT)
        game.tick(30)
        self.assertEqual(game.read("wChannelMask"), 0xFF)
        self.assertEqual(self.channels_heard(), [True] * 4)
        self.assertEqual(game.pb.memory[NR50] & 0x77, 0x77)

    def test_leaves_with_the_first_map_while_the_wheel_turns(self):
        game = self.game
        game.pb.button_press("down")
        game.wait(lambda: game.pb.memory[LCDC] & BG_MAP, 10, "the wheel turning")
        game.pb.button_release("down")
        game.press("b", after=2)
        self.assertFalse(game.pb.memory[LCDC] & BG_MAP)
        game.wait_screen(GAME_SELECT)

    def test_every_frame_is_on_time(self):
        game = self.game
        game.press("a")
        game.late_frames = 0
        game.press("down", hold=200)
        game.press("up", hold=200)
        self.assertEqual(game.late_frames, 0)


if __name__ == "__main__":
    unittest.main()
