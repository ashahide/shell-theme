// Package ansi renders shell-theme's palette in the terminal, so command-line
// tools match the website: teal prompts, muted secondary text, "##" headings,
// a vim-style status line.
//
// Colors are 24-bit ANSI escapes. They are disabled when NO_COLOR is set
// (https://no-color.org), when TERM is "dumb", or when stdout is not a
// terminal; set Enabled yourself to override.
package ansi

import (
	"fmt"
	"os"
	"strings"
)

// Palette hex values. These mirror tokens.json (tests check they match).
const (
	Bg        = "#0b0b0b"
	BgRaised  = "#111415"
	Accent    = "#5fb8ac"
	AccentDim = "#3d7f76"
	Text      = "#e6e8ea"
	Muted     = "#8a9499"
	Rule      = "#1f2a2c"
	Scrollbar = "#2b3a3c"
	Error     = "#e08f8f"
)

// Enabled reports whether escapes are emitted. Set it to force color on or off.
var Enabled = detect()

func detect() bool {
	if _, ok := os.LookupEnv("NO_COLOR"); ok || os.Getenv("TERM") == "dumb" {
		return false
	}
	fi, err := os.Stdout.Stat()
	return err == nil && fi.Mode()&os.ModeCharDevice != 0
}

func rgb(hex string) (r, g, b int) {
	fmt.Sscanf(strings.TrimPrefix(hex, "#"), "%02x%02x%02x", &r, &g, &b)
	return
}

func wrap(s, open string) string {
	if !Enabled {
		return s
	}
	return open + s + "\x1b[0m"
}

// Fg paints s in the given palette color (e.g. ansi.Accent).
func Fg(s, hex string) string {
	r, g, b := rgb(hex)
	return wrap(s, fmt.Sprintf("\x1b[38;2;%d;%d;%dm", r, g, b))
}

// Badge paints s as a solid block: dark text on a colored background.
func Badge(s, hex string) string {
	r, g, b := rgb(hex)
	br, bg, bb := rgb(Bg)
	return wrap(s, fmt.Sprintf("\x1b[1;38;2;%d;%d;%d;48;2;%d;%d;%dm", br, bg, bb, r, g, b))
}

// Bold makes s bold.
func Bold(s string) string { return wrap(s, "\x1b[1m") }

// Prompt renders "user@host:path$" like the site header.
func Prompt(user, host, path string) string {
	return Bold(Fg(user+"@", Accent)) + Fg(host, Text) + Fg(":"+path+"$", Muted)
}

// Heading renders a Markdown-style "## title" section heading.
func Heading(title string) string { return Fg("## ", Muted) + Bold(Fg(title, Text)) }

// Errorf formats a shell-style error line, e.g. "bash: cd: x: No such file or directory".
func Errorf(format string, a ...any) string { return Fg(fmt.Sprintf(format, a...), Error) }

// StatusLine renders a vim-style status line: a mode badge, then segments
// separated by thin bars, e.g. StatusLine("NORMAL", "~/research", "v1.4").
func StatusLine(mode string, segments ...string) string {
	sep := Fg(" │ ", Rule)
	return Badge(" "+mode+" ", Accent) + " " + strings.Join(mapStrings(segments, func(s string) string { return Fg(s, Muted) }), sep)
}

func mapStrings(in []string, f func(string) string) []string {
	out := make([]string, len(in))
	for i, s := range in {
		out[i] = f(s)
	}
	return out
}
