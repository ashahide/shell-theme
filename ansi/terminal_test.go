package ansi

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

type allTokens struct {
	Colors   map[string]string `json:"colors"`
	ANSI     map[string]string `json:"ansi"`
	Terminal map[string]string `json:"terminal"`
}

var ansiOrder = []string{"black", "red", "green", "yellow", "blue", "magenta", "cyan", "white",
	"bright-black", "bright-red", "bright-green", "bright-yellow", "bright-blue", "bright-magenta", "bright-cyan", "bright-white"}

// Tinted diff backgrounds used only by the Vim colorscheme.
var vimOnly = map[string]bool{"#13201a": true, "#1f1c12": true, "#221314": true}

func loadAll(t *testing.T) (allTokens, map[string]bool) {
	t.Helper()
	b, err := os.ReadFile("../tokens.json")
	if err != nil {
		t.Fatal(err)
	}
	var tk allTokens
	if err := json.Unmarshal(b, &tk); err != nil {
		t.Fatal(err)
	}
	known := map[string]bool{}
	for _, m := range []map[string]string{tk.Colors, tk.ANSI, tk.Terminal} {
		for _, v := range m {
			known[strings.ToLower(v)] = true
		}
	}
	return tk, known
}

// The GNOME Terminal palette must be tokens.json "ansi" in ANSI order.
func TestGnomePaletteOrder(t *testing.T) {
	tk, _ := loadAll(t)
	sh, err := os.ReadFile("../terminal/install.sh")
	if err != nil {
		t.Fatal(err)
	}
	m := regexp.MustCompile(`gset palette "\[(.*)\]"`).FindSubmatch(sh)
	if m == nil {
		t.Fatal("palette line not found in install.sh")
	}
	got := regexp.MustCompile(`#[0-9a-fA-F]{6}`).FindAllString(string(m[1]), -1)
	if len(got) != 16 {
		t.Fatalf("palette has %d colors, want 16", len(got))
	}
	for i, name := range ansiOrder {
		if !strings.EqualFold(got[i], tk.ANSI[name]) {
			t.Errorf("palette[%d] (%s) = %s, tokens.json has %s", i, name, got[i], tk.ANSI[name])
		}
	}
}

// Every color written in the terminal files (hex, or "38;2;R;G;B" truecolor
// escapes) must come from tokens.json.
func TestTerminalFilesUseTokenColors(t *testing.T) {
	_, known := loadAll(t)
	hexRe := regexp.MustCompile(`#[0-9a-fA-F]{6}\b`)
	rgbRe := regexp.MustCompile(`[34]8;2;(\d+);(\d+);(\d+)`)
	err := filepath.Walk("../terminal", func(path string, info os.FileInfo, err error) error {
		if err != nil || info.IsDir() || strings.HasSuffix(path, ".ttf") {
			return err
		}
		b, err := os.ReadFile(path)
		if err != nil {
			return err
		}
		for _, h := range hexRe.FindAllString(string(b), -1) {
			h = strings.ToLower(h)
			if !known[h] && !(strings.HasSuffix(path, ".vim") && vimOnly[h]) {
				t.Errorf("%s uses %s, which is not in tokens.json", path, h)
			}
		}
		for _, m := range rgbRe.FindAllStringSubmatch(string(b), -1) {
			var r, g, bl int
			fmt.Sscan(m[1], &r)
			fmt.Sscan(m[2], &g)
			fmt.Sscan(m[3], &bl)
			if h := fmt.Sprintf("#%02x%02x%02x", r, g, bl); !known[h] {
				t.Errorf("%s uses rgb %s (%s), which is not in tokens.json", path, m[0], h)
			}
		}
		return nil
	})
	if err != nil {
		t.Fatal(err)
	}
}
