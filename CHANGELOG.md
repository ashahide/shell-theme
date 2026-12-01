# Changelog

All notable changes to shell-theme. Versions follow [Semantic Versioning](https://semver.org):
a token or class rename/removal is a major bump, new components are minor, fixes are patches.

## v0.1.0 (2026-11-30)

First release, extracted from [ashahide.github.io](https://ashahide.github.io) v1.4.

- Tokens: black and muted-teal palette (`tokens.json` as the single source), JetBrains Mono (self-hosted, Latin subset, `font-display: optional`).
- Components: two-row prompt header, `## ` section headings, `> ` page titles with a block cursor, badges, typed `term` blocks, ASCII banner, `ls` blocks, command toggles and links (`▸ cat …`, `xdg-open … ↗`), `[bracket]` profile links, vim-style status line with modes, keyboard-hint digits, CRT mode, terminal 404.
- Motion only without `prefers-reduced-motion`; cross-page cross-fades.
- Hugo module: mounts plus `shell-theme/head`, `header`, `statusline`, `notfound` and `shell-path` partials.
- Optional `js/shell-theme.js`: keyboard shortcuts, CRT-mode memory, typed-intro skip.
- Terminal tools: Go package `ansi` and Python package `shell_theme` with the same palette, prompt, heading and status line.
