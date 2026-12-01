# shell-theme

A dark, muted-teal, terminal-style design system: the look of
[ashahide.github.io](https://ashahide.github.io), packaged so any of my tools can
reuse it. One palette, four ways in: **plain CSS** for any web page, a **Hugo
module** for Hugo sites, **Go/Python helpers** for command-line tools, and
**dotfiles** for your own terminal.

```
andy@shahidehpour:~/research$ █
```

| | |
|---|---|
| Palette | `bg #0b0b0b` · `bg-raised #111415` · **`accent #5fb8ac`** · `accent-dim #3d7f76` · `text #e6e8ea` · `muted #8a9499` · `rule #1f2a2c` · `scrollbar #2b3a3c` · `error #e08f8f` |
| Type | JetBrains Mono for the "chrome" (headings, prompt, labels, badges); system sans for body text |
| Voice | Linux shell: `$` prompts, `## ` headings, `xdg-open`, `bash: cd: …` errors, `git log`/`ls -la` listings |

[`tokens.json`](tokens.json) is the single source of truth for the palette; CI
fails if the CSS, Go or Python copies drift from it.

## Web pages and apps (plain CSS)

No build step. Link the stylesheet (pin a version) and optionally the script:

```html
<meta name="color-scheme" content="dark">
<style>html{background:#0b0b0b}</style>  <!-- no white flash before CSS loads -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/ashahide/shell-theme@v0.3.1/css/shell-theme.css">
<script src="https://cdn.jsdelivr.net/gh/ashahide/shell-theme@v0.3.1/js/shell-theme.js" defer></script>
```

Self-hosting: copy `css/`, `fonts/` and (optionally) `js/` and `icons/`, keeping
`fonts/` beside `css/` because the font URL is relative (`../fonts/`).
[`examples/index.html`](examples/index.html) shows every component in plain HTML.

**Components** (class names): `.site-header` / `.site-title` (prompt header),
`.content` (centered column), `.section-heading`, `.badge`, `.term` /
`.term-line` / `.term-cmd` / `.term-out` / `.term-cursor` (typed command
blocks), `.ascii-banner`, `pre.ls` / `.ls-row`, `details.cmd-toggle`,
`.cmd-link` / `.cmd-verb`, `.profile-links` / `.profile-link`, `.statusline`
(with `#crt-toggle`), `.nf` (404), `.visually-hidden`, `.empty-note`.
Re-skin by overriding the custom properties on `:root`.

**JS is optional.** Without it everything renders; `shell-theme.js` only adds
keyboard shortcuts (`1`–`9` = Nth nav tab, `c` = CRT mode), remembers CRT mode
across pages, and stops typed intros from replaying within a session.

**Rules of the style** (keep new work consistent):
- Motion only inside `@media (prefers-reduced-motion: no-preference)`; nothing
  animates on page load, and the old page never fades to empty.
- Content must never depend on JS or be hidden until scrolled (crawlers and
  reviewers see the first render).
- Fonts are self-hosted (never a font CDN) and use `font-display: optional`.
- Text contrast at least WCAG AA (4.5:1) against `--bg` / `--bg-raised`.
- Real shell semantics: Linux commands, real paths, real spaces in listings.

## Hugo sites (module)

```toml
# hugo.toml
[module]
  [[module.imports]]
    path = "github.com/ashahide/shell-theme"

[params.shellTheme]
  user = "andy"        # prompt: andy@<host>:~/<folder>$
  host = "shahidehpour"
```

```sh
hugo mod init github.com/<you>/<site>
hugo mod get github.com/ashahide/shell-theme@v0.3.1
```

Requires Go (for Hugo modules) and Hugo ≥ 0.146. Then use the partials:

```go-html-template
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  {{ partial "shell-theme/head.html" . }}   {{/* title, font, favicons, theme CSS + JS */}}
  <link rel="stylesheet" href="...your site CSS...">
</head>
<body>
  {{ partial "shell-theme/header.html" . }}  {{/* prompt + site.Menus.main */}}
  <div class="content"><main>...</main>
  {{ partial "shell-theme/statusline.html" (dict "page" . "version" "1.0" "updated" .Lastmod) }}
  </div>
</body>
```

`shell-theme/notfound.html` renders the terminal 404
(`dict "joke" "..." "home" "welcome"`), and `shell-theme/shell-path.html`
returns the page's folder (`~`, `~/research`, `~/404`).

Developing the theme against a site locally:

```sh
HUGO_MODULE_REPLACEMENTS="github.com/ashahide/shell-theme -> /path/to/shell-theme" hugo server
```

## Terminal tools

Same palette as 24-bit ANSI colors. Off automatically when `NO_COLOR` is set,
`TERM=dumb`, or output isn't a terminal.

**Go**

```sh
go get github.com/ashahide/shell-theme/ansi@v0.3.1
```

```go
import "github.com/ashahide/shell-theme/ansi"

fmt.Println(ansi.Prompt("andy", "host", "~/data"))   // andy@host:~/data$
fmt.Println(ansi.Heading("Results"))                  // ## Results
fmt.Println(ansi.Fg("ok", ansi.Accent))
fmt.Println(ansi.Errorf("bash: cd: %s: No such file or directory", dir))
fmt.Println(ansi.StatusLine("NORMAL", "~/data", "v1.4"))
```

**Python**

```sh
pip install "git+https://github.com/ashahide/shell-theme@v0.3.1#subdirectory=python"
```

```python
from shell_theme import prompt, heading, fg, error, status_line, ACCENT
print(prompt("andy", "host", "~/data"))
print(heading("Results"))
print(status_line("NORMAL", "~/data", "v1.4"))
```

## Your terminal (dotfiles)

Make your own terminal match: a GNOME Terminal profile, the JetBrains Mono
font, a zsh/bash prompt, a tmux status line and a Vim/Neovim colorscheme.

```sh
git clone --depth 1 --branch v0.3.1 https://github.com/ashahide/shell-theme ~/.local/share/shell-theme
~/.local/share/shell-theme/terminal/install.sh --dry-run   # see exactly what would change
~/.local/share/shell-theme/terminal/install.sh             # install everything that applies
```

```
andy@laptop [10:42:07 PM] [~/projects/site] [main *]
-> %
```

| Part | What it does |
|---|---|
| `font` | JetBrains Mono (TTF) into `~/.local/share/fonts/shell-theme/` |
| `gnome` | a **shell-theme** GNOME Terminal profile (16-color palette, cursor, selection, font, 20% transparent background), made the default; `--keep-default-profile` adds it without switching; `--transparency N` sets the background transparency (0–100, `0` = opaque) |
| `zsh` | oh-my-zsh's **candy** layout in the theme colors: `user@host [time] [~/path] [branch *]`, then `-> %` (red after a failed command). Sets `ZSH_THEME="shell-theme"` with oh-my-zsh, otherwise sources the prompt from `~/.zshrc` |
| `bash` | the same prompt for bash |
| `tmux` | a status line like the site's: `NORMAL`/`PREFIX`/`COPY` badge, session, windows, `~/path │ date │ host`; teal active pane border and selection |
| `vim` | `colorscheme shell-theme` for Vim and Neovim (also sets Neovim's `:terminal` colors), enabled in `init.lua`/`init.vim`/`.vimrc` |

Options: `--only zsh,tmux`, `--skip gnome`, `--transparency 20`, `--keep-default-profile`, `--dry-run`, `--uninstall`.
It backs up every file it edits to `~/.config/shell-theme/backups/<time>/`, keeps
its edits between `>>> shell-theme >>>` / `<<< shell-theme <<<` markers, is safe
to re-run (to update, `git pull` the clone and run it again), and
`--uninstall` removes its blocks and restores your previous zsh theme and
default terminal profile.

The 16 terminal colors live in `tokens.json` (`ansi`, `terminal`); tests fail
if any terminal file uses a color that isn't in it.

## Versioning

Tags follow SemVer (see [CHANGELOG.md](CHANGELOG.md)). Pin a version everywhere:
`@v0.3.1` in CDN URLs, `go get …@v0.3.1`, `hugo mod get …@v0.3.1`, and `git clone --branch v0.3.1` for the dotfiles.
Renaming or removing a token or class is a major bump.

## License

Code: MIT. JetBrains Mono: SIL Open Font License 1.1 (`fonts/JetBrainsMono-OFL.txt`).
