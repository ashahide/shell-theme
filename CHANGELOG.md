# Changelog

All notable changes to shell-theme. Versions follow [Semantic Versioning](https://semver.org):
a token or class rename/removal is a major bump, new components are minor, fixes are patches.

## v0.3.2 (2026-12-12)

- Hugo module: fix the build on Hugo 0.153 and later. v0.3.1 kept the JS tests out of sites with `excludeFiles`, which Hugo 0.153 removed, so any site on a current Hugo failed to build. The module now mounts `js/shell-theme.js` alone, which works on every supported Hugo (0.146+).
- CI builds a site that imports the module on Hugo 0.146.0 and 0.171.0 (`.github/hugo-smoke.sh`).

## v0.3.1 (2026-12-01)

- `shell-theme.js`: the `1`–`9` tab shortcuts and `c` no longer fire while any form control has focus, including radio buttons and checkboxes, or while anything inside a `<form>` has focus, such as toggle buttons used as chips (#1). A number key on a focused radio, such as a 0–10 rating, used to navigate away and leave the form. The CRT toggle itself still takes the shortcuts.
- JS tests (`node --test js/*.test.mjs`), run in CI.

## v0.3.0 (2026-11-30)

- GNOME Terminal profile now has a 20% transparent background by default. Change it with `install.sh --transparency N` (0–100; `0` = opaque).

## v0.2.0 (2026-11-30)

Terminal dotfiles with an installer (`terminal/install.sh`).

- 16-color ANSI palette and terminal colors added to `tokens.json` (every color at least 4.5:1 on the background, except ANSI black, which is for backgrounds).
- GNOME Terminal profile, JetBrains Mono TTF, zsh prompt in oh-my-zsh's candy layout (oh-my-zsh theme or standalone), matching bash prompt, tmux status line with NORMAL/PREFIX/COPY modes, Vim/Neovim colorscheme.
- Installer: `--dry-run`, `--only`/`--skip`, `--uninstall`; backs up every edited file, uses marker blocks, safe to re-run; uninstall restores the previous zsh theme and default terminal profile.
- Tests: the GNOME palette matches `tokens.json` in ANSI order, and every color in `terminal/` comes from `tokens.json`.

## v0.1.0 (2026-11-30)

First release, extracted from [ashahide.github.io](https://ashahide.github.io) v1.4.

- Tokens: black and muted-teal palette (`tokens.json` as the single source), JetBrains Mono (self-hosted, Latin subset, `font-display: optional`).
- Components: two-row prompt header, `## ` section headings, `> ` page titles with a block cursor, badges, typed `term` blocks, ASCII banner, `ls` blocks, command toggles and links (`▸ cat …`, `xdg-open … ↗`), `[bracket]` profile links, vim-style status line with modes, keyboard-hint digits, CRT mode, terminal 404.
- Motion only without `prefers-reduced-motion`; cross-page cross-fades.
- Hugo module: mounts plus `shell-theme/head`, `header`, `statusline`, `notfound` and `shell-path` partials.
- Optional `js/shell-theme.js`: keyboard shortcuts, CRT-mode memory, typed-intro skip.
- Terminal tools: Go package `ansi` and Python package `shell_theme` with the same palette, prompt, heading and status line.
