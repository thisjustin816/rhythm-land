"""Drives a Rhythm Land ROM in PyBoy, headless, by symbol name."""

import os
import random
import shutil
import tempfile

from pyboy import PyBoy

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROM = os.environ.get("RHYTHM_LAND_ROM", os.path.join(ROOT, "bin", "rhythm-land.gb"))

SKATER_DUDE, PANCAKE, BATTLESHIP, SEAGULL_SERENADE, WHACK_A_SOUL = range(5)
JUKEBOX, TITLE, GAME_SELECT, RATING, HOW_TO = 5, 6, 7, 8, 9
BAD, OK, GREAT, PERFECT = range(4)

# The original game reads the buttons late in a frame that copied tiles, so it can
# miss a press that only lasts one of PyBoy's frames
PRESS_FRAMES = 3

KEY_BITS = {0: "a", 1: "b", 4: "right", 5: "left", 6: "up", 7: "down"}


def load_symbols(path):
    symbols = {}
    with open(path) as file:
        for line in file:
            line = line.split(";")[0].split()
            if len(line) == 2:
                bank, address = line[0].split(":")
                symbols[line[1]] = (int(bank, 16), int(address, 16))
    return symbols


class Game:
    def __init__(self, rom=ROM, cgb=False, save=None, sound=False, seed=1):
        self.directory = tempfile.mkdtemp(prefix="rhythm-land-")
        self.rom = os.path.join(self.directory, "game.gb")
        shutil.copy(rom, self.rom)
        if save is not None:
            with open(self.rom + ".ram", "wb") as file:
                file.write(save)
        self.symbols = load_symbols(os.path.splitext(rom)[0] + ".sym")
        self.cgb = cgb
        self.sound = sound
        self.seed = seed
        self.on_frame = None
        self.start()

    def start(self):
        self.pb = PyBoy(self.rom, window="null", cgb=self.cgb, sound_emulated=self.sound)
        self.pb.set_emulation_speed(0)
        # PyBoy starts with cleared RAM, but a console's holds anything
        garbage = random.Random(self.seed)
        for address in (*range(0xC000, 0xE000), *range(0xFF80, 0xFFFF)):
            self.pb.memory[address] = garbage.randrange(256)
        self.frames = 0
        self.late_frames = 0
        self.next_hit = None
        self.pb.hook_register(0, 0x0040, lambda _: self.read_vblank(), None)

    def power_cycle(self):
        """Turn the console off and on, keeping the cartridge's RAM."""
        self.pb.stop(save=True)
        self.start()

    def close(self):
        self.pb.stop(save=False)
        shutil.rmtree(self.directory)

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.close()

    def address(self, name):
        return self.symbols[name][1]

    def read(self, name, offset=0):
        return self.pb.memory[self.address(name) + offset]

    def read16(self, name):
        return self.read(name) | self.read(name, 1) << 8

    def write(self, name, value, offset=0):
        self.pb.memory[self.address(name) + offset] = value

    def hook(self, name, function):
        bank, address = self.symbols[name]
        self.pb.hook_register(bank, address, lambda _: function(), None)

    def tick(self, count=1):
        for _ in range(count):
            # Rendering every frame is only worth it when someone looks
            self.pb.tick(1, self.on_frame is not None)
            self.frames += 1
            if self.on_frame:
                self.on_frame(self)

    def press(self, *keys, hold=4, after=8):
        for key in keys:
            self.pb.button_press(key)
        self.tick(hold)
        for key in keys:
            self.pb.button_release(key)
        self.tick(after)

    def image(self):
        self.pb.tick(1, True)
        self.frames += 1
        return self.pb.screen.image.convert("RGB")

    def wait(self, condition, limit=1200, what="condition"):
        for _ in range(limit):
            if condition():
                return
            self.tick()
        raise TimeoutError(f"{what} not reached in {limit} frames")

    def wait_screen(self, screen, limit=1200):
        self.wait(lambda: self.read("hCurrentScreen") == screen
                  and self.read("hTransitionState") == 0, limit, f"screen {screen}")

    def to_game_select(self):
        self.tick(200)
        self.press("a")
        self.wait_screen(GAME_SELECT)
        self.tick(30)

    def select(self, game):
        """Move the game select cursor to `game`."""
        # It starts on the last game that was played
        while selection := self.read("hCurrentSelection"):
            self.press("right" if selection == JUKEBOX
                       else "left" if selection & 1 else "up")
        if game & 1:
            self.press("right")
        for _ in range(game // 2):
            self.press("down")
        assert self.read("hCurrentSelection") == game

    def ready(self, game, practice=False):
        """Get to where pressing A starts a game, from the game select screen."""
        self.select(game)
        # The original game has no How to Play screen
        if "hHowToGame" in self.symbols:
            self.press("a")
            self.wait_screen(HOW_TO)
            self.press("left" if practice else "right")

    def start_game(self, game, practice=False):
        self.ready(game, practice)
        self.press("a")
        self.wait_screen(game)

    def play(self, plan, limit=8000, stop=None, press_frames=PRESS_FRAMES):
        """Play the current game to its rating screen.

        `plan(index, keys)` gets each hit's number and its keys, and returns a
        list of (offset, keys) presses, where offset is in frames from the hit.
        Offsets must be negative or zero. `stop` ends play early.
        """
        self.next_hit = None
        self.wait(lambda: self.next_hit, what="VBlank")
        game = self.read("hCurrentScreen")
        done = -1
        pending = []
        held = {}
        for _ in range(limit):
            if self.read("hCurrentScreen") != game or stop and stop():
                return
            for key in [key for key, left in held.items() if not left]:
                self.pb.button_release(key)
                del held[key]
            if self.read("hHitTableBank"):
                index, until, mask = self.next_hit
                if index != done:
                    done = index
                    keys = [name for bit, name in KEY_BITS.items() if mask >> bit & 1]
                    pending = plan(index, keys)
                for offset, keys in pending:
                    # The game reads the buttons in VBlank, so the next time is
                    # one frame closer to the hit
                    if -offset == until - 1:
                        for key in keys:
                            self.pb.button_press(key)
                            held[key] = press_frames
            held = {key: left - 1 for key, left in held.items()}
            self.tick()
        raise TimeoutError("the game never reached the rating screen")

    def read_vblank(self):
        # Count the VBlanks that arrive before the game is waiting for one: the
        # byte before the address it came from is only HALT when it is
        stack = self.pb.register_file.SP
        address = self.pb.memory[stack] | self.pb.memory[stack + 1] << 8
        self.late_frames += self.pb.memory[address - 1] != 0x76

        # PyBoy's frames end somewhere in the middle of the game's work for a
        # frame, so read these in VBlank, when that work is done
        self.next_hit = (self.read("hNextHitNumber"), self.read16("hNextHit"),
                         self.read("hNextHitKeys"))

    def hit_counts(self):
        return tuple(self.read(f"hHit{kind}Count") for kind in ("Bad", "OK", "Perfect"))


def on_time(_, keys):
    return [(0, keys)]
