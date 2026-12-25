#!/usr/bin/env python3
"""fastfetch with an animated NixOS logo (colors from logo-colors).

The logo is fastfetch's built-in NixOS art, coloured per character.
`--write-logo` renders the resting frame
to nix.raw, which config.jsonc uses as a `file-raw` logo, so plain
`fastfetch` shows the same logo. Running this script prints fastfetch's
output and then redraws the logo in place: it builds itself top-down and a
gradient flows through it, carrying on through the key glyphs, ending back on
the resting frame. Every other arm of the snowflake (see logo-arms) has a second
gradient, like the two blues of the real logo.

  fastfetch --pipe false | nixfetch.py [--once]   (the `nixfetch` alias)
      animate until q, Ctrl-C or Ctrl-D, or for one cycle with --once
      (any key skips it)
  nixfetch.py --write-logo
      regenerate nix.raw after changing the shape/colours

fastfetch is piped in rather than run from here so its parent process is
the shell: it reports its parent as the Shell, and would say nixfetch.py.
"""
import os
import re
import select
import shutil
import signal
import subprocess
import sys
import termios
import time
import tty

HERE = os.path.dirname(os.path.abspath(__file__))
RAW_LOGO = os.path.join(HERE, "nix.raw")
ARMS = os.path.join(HERE, "logo-arms")  # 1 or 2 for each character

COLS, ROWS = 43, 20  # cells; must match logo width/height in config.jsonc
PAD_TOP = 1          # logo padding.top in config.jsonc
FPS = 30
DURATION = 6.0       # seconds; one full gradient cycle
BUILD = 0.8          # seconds of the build-in at the start

# Written by the theme switcher: a line of gradient stops for each set of arms.
# Each has only neighbouring hues, since blending e.g. orange into teal goes muddy.
# The lock screen uses the same file (quickshell lock/Fetch.qml).
with open(os.path.expanduser("~/.config/theme/generated/logo-colors")) as _f:
    PALETTES = [line.split() for line in _f if line.strip()]


def hex_rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


STOPS = [[hex_rgb(c) for c in p] for p in PALETTES]


# fastfetch's built-in `nixos` logo (`fastfetch -c none -s none -l nixos`).
LOGO = r"""
          ▗▄▄▄       ▗▄▄▄▄    ▄▄▄▖
          ▜███▙       ▜███▙  ▟███▛
           ▜███▙       ▜███▙▟███▛
            ▜███▙       ▜██████▛
     ▟█████████████████▙ ▜████▛     ▟▙
    ▟███████████████████▙ ▜███▙    ▟██▙
           ▄▄▄▄▖           ▜███▙  ▟███▛
          ▟███▛             ▜██▛ ▟███▛
         ▟███▛               ▜▛ ▟███▛
▟███████████▛                  ▟██████████▙
▜██████████▛                  ▟███████████▛
      ▟███▛ ▟▙               ▟███▛
     ▟███▛ ▟██▙             ▟███▛
    ▟███▛  ▜███▙           ▝▀▀▀▀
    ▜██▛    ▜███▙ ▜██████████████████▛
     ▜▛     ▟████▙ ▜████████████████▛
           ▟██████▙         ▜███▙
          ▟███▛▜███▙         ▜███▙
         ▟███▛  ▜███▙         ▜███▙
         ▝▀▀▀    ▀▀▀▀▘         ▀▀▀▘
"""


with open(ARMS) as _f:
    SECOND = [[c == "2" for c in row.ljust(COLS)] for row in _f.read().split("\n")]


def rasterize():
    """The logo's rows, padded to COLS; any non-space character is drawn."""
    return [row.ljust(COLS) for row in LOGO.strip("\n").split("\n")]


def gradient(stops, p):
    """Colour at p (0-1) of the round through `stops` and back to the first."""
    p %= 1.0
    f = p * len(stops)
    i = int(f)
    a, b, t = stops[i], stops[(i + 1) % len(stops)], f - i
    return tuple(round(a[k] + (b[k] - a[k]) * t) for k in range(3))


def hash01(x, y):
    n = (x * 374761393 + y * 668265263) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return (n & 0xFFFF) / 0xFFFF


def pixel(mask, x, y, t):
    """Colour of character (x, y) at time t (seconds), or None if empty."""
    if mask[y][x] == " ":
        return None
    if t < BUILD and (y / ROWS) * 0.65 + hash01(x, y) * 0.35 > t / BUILD:
        return None
    return colour(x, y, t, SECOND[y][x])


def colour(x, y, t, second=False):
    """Gradient at cell (x, y) relative to the logo's top-left; also used for
    the key glyphs to its right."""
    w, h = COLS, ROWS
    return gradient(STOPS[second], 0.55 * y / h + 0.2 * x / w - t / DURATION)


def render(mask, t):
    """The logo as ROWS lines of truecolour characters."""
    lines = []
    for y in range(ROWS):
        out, last = [], None
        for x in range(COLS):
            c = pixel(mask, x, y, t)
            code = "38;2;%d;%d;%d" % c if c else "0"
            if code != last:
                out.append("\x1b[%sm" % code)
                last = code
            out.append(mask[y][x] if c else " ")
        out.append("\x1b[0m")
        lines.append("".join(out))
    return lines


CSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")


def find_glyphs(out):
    """The key glyphs (Nerd Font icons: private-use code points) in
    fastfetch's output, as (line, column, char). Everything left of them is
    the logo and spaces, so the index in the stripped line is the column."""
    glyphs = []
    for i, line in enumerate(out.split("\n")):
        text = CSI.sub("", line)
        for col in range(COLS, len(text)):
            ch = text[col]
            if ch != " ":
                if 0xE000 <= ord(ch) <= 0xF8FF or ord(ch) >= 0xF0000:
                    glyphs.append((i, col, ch))
                break
    return glyphs


def render_glyphs(glyphs, n_lines, t):
    """Repaint each glyph in place, from the saved cursor below the output."""
    out = []
    for i, col, ch in glyphs:
        c = colour(col, i - PAD_TOP, t)
        out.append("\x1b8\x1b[%dA\r\x1b[%dC\x1b[38;2;%d;%d;%dm%s\x1b[0m" % ((n_lines - i, col) + c + (ch,)))
    return "".join(out)


def write_logo(mask):
    with open(RAW_LOGO, "w") as f:
        f.write("\n".join(render(mask, DURATION)) + "\n")


def key_pressed(fd):
    return select.select([fd], [], [], 0)[0] and os.read(fd, 64)


def animate(mask, glyphs, n_lines, loop):
    up = n_lines - PAD_TOP
    # stdin is fastfetch's output, so read keys from the terminal itself.
    try:
        fd = os.open("/dev/tty", os.O_RDONLY)
        saved = termios.tcgetattr(fd)
    except OSError:
        fd, saved = None, None
    w = sys.stdout.write
    try:
        if saved:
            tty.setcbreak(fd)
        w("\x1b[?25l")
        start = time.monotonic()
        while True:
            t = time.monotonic() - start
            if not loop and t >= DURATION:
                break
            frame = render(mask, t)
            # Save cursor, go to the logo's top-left, draw, restore.
            w("\x1b7\x1b[%dA\r" % up + "\x1b[1B\r".join(frame)
              + render_glyphs(glyphs, n_lines, t) + "\x1b8")
            sys.stdout.flush()
            keys = saved and key_pressed(fd)
            # Looping only stops on q or Ctrl-D (or Ctrl-C, via SIGINT).
            if keys and (not loop or any(k in keys for k in (b"q", b"Q", b"\x04"))):
                break
            time.sleep(1 / FPS)
    finally:
        w("\x1b7\x1b[%dA\r" % up + "\x1b[1B\r".join(render(mask, DURATION))
          + render_glyphs(glyphs, n_lines, DURATION) + "\x1b8\x1b[?25h")
        sys.stdout.flush()
        if saved:
            termios.tcsetattr(fd, termios.TCSADRAIN, saved)
        if fd is not None:
            os.close(fd)


def main():
    mask = rasterize()
    if "--write-logo" in sys.argv:
        write_logo(mask)
        return
    if not os.path.exists(RAW_LOGO):
        write_logo(mask)

    if sys.stdin.isatty():
        out = subprocess.run(["fastfetch", "--pipe", "false"], stdout=subprocess.PIPE, text=True).stdout
    else:
        out = sys.stdin.read()
    sys.stdout.write(out)
    sys.stdout.flush()
    n_lines = out.count("\n")
    # The logo must still be on screen to redraw it.
    if not sys.stdout.isatty() or n_lines >= shutil.get_terminal_size().lines:
        return
    # Ctrl-C is how a loop is meant to end, so it's a clean exit.
    signal.signal(signal.SIGINT, lambda *_: sys.exit(0))
    animate(mask, find_glyphs(out), n_lines, "--once" not in sys.argv)


if __name__ == "__main__":
    main()
