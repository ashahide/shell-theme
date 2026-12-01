"""shell-theme palette for terminal tools: teal prompts, muted text, "##" headings.

Colors are 24-bit ANSI escapes, disabled when NO_COLOR is set, TERM is "dumb",
or stdout is not a TTY. Set ``shell_theme.ENABLED`` to override.

    from shell_theme import prompt, heading, status_line, fg, ACCENT
    print(prompt("andy", "host", "~/data"))
    print(heading("Results"))
    print(status_line("NORMAL", "~/data", "v1.4"))
"""

import os
import sys

__all__ = [
    "BG", "BG_RAISED", "ACCENT", "ACCENT_DIM", "TEXT", "MUTED", "RULE", "SCROLLBAR", "ERROR",
    "ENABLED", "fg", "badge", "bold", "prompt", "heading", "error", "status_line",
]

# Palette hex values. These mirror tokens.json (tests check they match).
BG = "#0b0b0b"
BG_RAISED = "#111415"
ACCENT = "#5fb8ac"
ACCENT_DIM = "#3d7f76"
TEXT = "#e6e8ea"
MUTED = "#8a9499"
RULE = "#1f2a2c"
SCROLLBAR = "#2b3a3c"
ERROR = "#e08f8f"

ENABLED = (
    "NO_COLOR" not in os.environ
    and os.environ.get("TERM") != "dumb"
    and hasattr(sys.stdout, "isatty")
    and sys.stdout.isatty()
)


def _rgb(hex_color):
    h = hex_color.lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def _wrap(s, code):
    return f"{code}{s}\x1b[0m" if ENABLED else s


def fg(s, hex_color):
    """Paint s in a palette color, e.g. fg("ok", ACCENT)."""
    r, g, b = _rgb(hex_color)
    return _wrap(s, f"\x1b[38;2;{r};{g};{b}m")


def badge(s, hex_color):
    """Solid block: dark text on a colored background."""
    r, g, b = _rgb(hex_color)
    br, bg, bb = _rgb(BG)
    return _wrap(s, f"\x1b[1;38;2;{br};{bg};{bb};48;2;{r};{g};{b}m")


def bold(s):
    return _wrap(s, "\x1b[1m")


def prompt(user, host, path):
    """'user@host:path$' like the site header."""
    return bold(fg(user + "@", ACCENT)) + fg(host, TEXT) + fg(f":{path}$", MUTED)


def heading(title):
    """Markdown-style '## title' section heading."""
    return fg("## ", MUTED) + bold(fg(title, TEXT))


def error(message):
    """Shell-style error line, e.g. 'bash: cd: x: No such file or directory'."""
    return fg(message, ERROR)


def status_line(mode, *segments):
    """vim-style status line: a mode badge, then segments separated by thin bars."""
    sep = fg(" │ ", RULE)
    return badge(f" {mode} ", ACCENT) + " " + sep.join(fg(s, MUTED) for s in segments)
