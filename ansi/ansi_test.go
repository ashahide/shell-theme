package ansi

import (
	"encoding/json"
	"os"
	"regexp"
	"strings"
	"testing"
)

type tokens struct {
	Colors map[string]string `json:"colors"`
}

func loadTokens(t *testing.T) map[string]string {
	t.Helper()
	b, err := os.ReadFile("../tokens.json")
	if err != nil {
		t.Fatal(err)
	}
	var tk tokens
	if err := json.Unmarshal(b, &tk); err != nil {
		t.Fatal(err)
	}
	return tk.Colors
}

// The Go constants, the CSS custom properties and the Python module must all
// match tokens.json, the single source of truth for the palette.
func TestPaletteMatchesTokens(t *testing.T) {
	want := loadTokens(t)
	goConsts := map[string]string{
		"bg": Bg, "bg-raised": BgRaised, "accent": Accent, "accent-dim": AccentDim, "text": Text,
		"muted": Muted, "rule": Rule, "scrollbar": Scrollbar, "error": Error,
	}
	css, err := os.ReadFile("../css/shell-theme.css")
	if err != nil {
		t.Fatal(err)
	}
	py, err := os.ReadFile("../python/shell_theme/__init__.py")
	if err != nil {
		t.Fatal(err)
	}
	for name, hex := range want {
		if goConsts[name] != hex {
			t.Errorf("Go %s = %q, tokens.json has %q", name, goConsts[name], hex)
		}
		cssRe := regexp.MustCompile(`--` + regexp.QuoteMeta(name) + `:\s*(#[0-9a-fA-F]{6})`)
		if m := cssRe.FindSubmatch(css); m == nil || !strings.EqualFold(string(m[1]), hex) {
			t.Errorf("CSS --%s does not match tokens.json %q (found %q)", name, hex, m)
		}
		pyName := strings.ToUpper(strings.ReplaceAll(name, "-", "_"))
		pyRe := regexp.MustCompile(pyName + `\s*=\s*"(#[0-9a-fA-F]{6})"`)
		if m := pyRe.FindSubmatch(py); m == nil || !strings.EqualFold(string(m[1]), hex) {
			t.Errorf("Python %s does not match tokens.json %q", pyName, hex)
		}
	}
	if len(goConsts) != len(want) {
		t.Errorf("tokens.json has %d colors, Go has %d", len(want), len(goConsts))
	}
}

func TestDisabledIsPlain(t *testing.T) {
	old := Enabled
	Enabled = false
	defer func() { Enabled = old }()
	if got := Prompt("andy", "host", "~/x"); got != "andy@host:~/x$" {
		t.Errorf("Prompt without color = %q", got)
	}
	if got := StatusLine("NORMAL", "~", "v1"); got != " NORMAL  ~ │ v1" {
		t.Errorf("StatusLine without color = %q", got)
	}
}

func TestEnabledEmitsTruecolor(t *testing.T) {
	old := Enabled
	Enabled = true
	defer func() { Enabled = old }()
	if got := Fg("x", Accent); got != "\x1b[38;2;95;184;172mx\x1b[0m" {
		t.Errorf("Fg = %q", got)
	}
}
