#!/usr/bin/env bash
# shell-theme terminal installer: make your local terminal match the theme.
#
#   ./terminal/install.sh                 install everything that applies
#   ./terminal/install.sh --dry-run       show what would change, change nothing
#   ./terminal/install.sh --only zsh,tmux install just some parts
#   ./terminal/install.sh --skip gnome    install all but some parts
#   ./terminal/install.sh --uninstall     undo everything (restores your settings)
#
# Parts: font, gnome, zsh, bash, tmux, vim
#   font   JetBrains Mono (TTF) into ~/.local/share/fonts
#   gnome  a "shell-theme" GNOME Terminal profile, made the default
#          (--keep-default-profile to add it without switching), with a
#          20% transparent background (--transparency N, 0-100; 0 = opaque)
#   zsh    candy-layout prompt; oh-my-zsh theme if oh-my-zsh is present
#   bash   the same prompt for bash
#   tmux   vim-style status line
#   vim    colorscheme for Vim and Neovim, enabled in your config
#
# Safety: every file it edits is backed up first to
# ~/.config/shell-theme/backups/<timestamp>/, its edits sit between
# ">>> shell-theme >>>" / "<<< shell-theme <<<" marker lines, re-running is
# safe, and --uninstall removes the blocks and restores what it replaced.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DEST="$CONFIG_HOME/shell-theme"
STATE="$DEST/state"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$DEST/backups/$STAMP"
PROFILE_ID="a5fb8ac0-0b0b-4e6e-8a94-99111415e08f"   # fixed, so re-runs update the same profile
ALL_PARTS="font gnome zsh bash tmux vim"

DRY=0; UNINSTALL=0; KEEP_DEFAULT=0; ONLY=""; SKIP=""
TRANSPARENCY=20   # percent; GNOME Terminal background, 0 = opaque

teal=$'\e[38;2;95;184;172m'; muted=$'\e[38;2;138;148;153m'; red=$'\e[38;2;224;143;143m'; bold=$'\e[1m'; reset=$'\e[0m'
[ -t 1 ] && [ -z "${NO_COLOR:-}" ] || { teal=""; muted=""; red=""; bold=""; reset=""; }
say()  { printf '%s\n' "${teal}${bold}==>${reset} $*"; }
note() { printf '%s\n' "    ${muted}$*${reset}"; }
warn() { printf '%s\n' "    ${red}$*${reset}" >&2; }
run()  { if [ "$DRY" = 1 ]; then note "would run: $*"; else "$@"; fi; }

usage() { sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --uninstall) UNINSTALL=1 ;;
    --keep-default-profile) KEEP_DEFAULT=1 ;;
    --transparency) TRANSPARENCY="${2:?--transparency needs a number 0-100}"; shift ;;
    --transparency=*) TRANSPARENCY="${1#*=}" ;;
    --only) ONLY="${2:?--only needs a list}"; shift ;;
    --only=*) ONLY="${1#*=}" ;;
    --skip) SKIP="${2:?--skip needs a list}"; shift ;;
    --skip=*) SKIP="${1#*=}" ;;
    -h|--help) usage ;;
    *) warn "unknown option: $1"; usage 1 ;;
  esac
  shift
done

if ! [[ "$TRANSPARENCY" =~ ^[0-9]+$ ]] || [ "$TRANSPARENCY" -gt 100 ]; then
  warn "--transparency must be a whole number from 0 to 100 (got: $TRANSPARENCY)"; exit 1
fi

wanted() {
  local p="$1"
  if [ -n "$ONLY" ]; then [[ ",$ONLY," == *",$p,"* ]] || return 1; fi
  [[ ",$SKIP," == *",$p,"* ]] && return 1
  return 0
}

# --- state (remembers what we replaced, for --uninstall) -----------------------
state_get() { [ -f "$STATE" ] && sed -n "s/^$1=//p" "$STATE" | tail -1 || true; }
state_set() {
  [ "$DRY" = 1 ] && return
  mkdir -p "$DEST"; touch "$STATE"
  grep -v "^$1=" "$STATE" > "$STATE.tmp" || true
  printf '%s=%s\n' "$1" "$2" >> "$STATE.tmp"; mv "$STATE.tmp" "$STATE"
}

backup() {   # backup FILE: copy into this run's backup folder (once)
  local f="$1"
  [ -e "$f" ] || return 0
  [ -e "$BACKUP/${f#/}" ] && return 0
  if [ "$DRY" = 1 ]; then note "would back up $f"; return 0; fi
  mkdir -p "$BACKUP/$(dirname "${f#/}")"; cp -p "$f" "$BACKUP/${f#/}"
  note "backed up $f"
}

# --- marker blocks ---------------------------------------------------------------
# strip_block FILE START END: print FILE without our block and without trailing blank lines
strip_block() {
  awk -v s="$2" -v e="$3" '$0==s{skip=1;next} $0==e{skip=0;next} !skip{buf[++n]=$0} END{while(n>0 && buf[n] ~ /^[[:space:]]*$/) n--; for(i=1;i<=n;i++) print buf[i]}' "$1"
}
# set_block FILE COMMENT BODY: replace (or append) our marked block in FILE
set_block() {
  local file="$1" c="$2" body="$3"
  local start="$c >>> shell-theme >>>" end="$c <<< shell-theme <<<"
  if [ "$DRY" = 1 ]; then note "would add to $file:"; printf '%s\n' "$body" | sed "s/^/      /"; return 0; fi
  backup "$file"
  mkdir -p "$(dirname "$file")"; touch "$file"
  strip_block "$file" "$start" "$end" > "$file.shell-theme.tmp"
  { cat "$file.shell-theme.tmp"; [ -s "$file.shell-theme.tmp" ] && printf '\n'; printf '%s\n%s\n%s\n' "$start" "$body" "$end"; } > "$file"
  rm -f "$file.shell-theme.tmp"
  note "updated $file"
}
remove_block() {
  local file="$1" c="$2"
  [ -f "$file" ] || return 0
  grep -qF -e "$c >>> shell-theme >>>" "$file" || return 0
  if [ "$DRY" = 1 ]; then note "would remove the shell-theme block from $file"; return 0; fi
  backup "$file"
  strip_block "$file" "$c >>> shell-theme >>>" "$c <<< shell-theme <<<" > "$file.shell-theme.tmp"
  mv "$file.shell-theme.tmp" "$file"; note "cleaned $file"
}

copy_into_dest() {   # copy_into_dest SUBDIR
  if [ "$DRY" = 1 ]; then note "would copy $1/ to $DEST/$1/"; return 0; fi
  mkdir -p "$DEST/$1"; cp -R "$SRC/$1/." "$DEST/$1/"
}

# --- parts -----------------------------------------------------------------------
do_font() {
  local dir="$HOME/.local/share/fonts/shell-theme"
  if [ "$UNINSTALL" = 1 ]; then
    if [ -d "$dir" ]; then say "font: removing $dir"; run rm -rf "$dir"; command -v fc-cache >/dev/null && run fc-cache -f "$HOME/.local/share/fonts" || true; fi
    return 0
  fi
  say "font: JetBrains Mono -> $dir"
  run mkdir -p "$dir"
  run cp "$SRC/fonts/JetBrainsMono-wght.ttf" "$SRC/../fonts/JetBrainsMono-OFL.txt" "$dir/"
  command -v fc-cache >/dev/null && run fc-cache -f "$dir" || true
}

GPROF="/org/gnome/terminal/legacy/profiles:/:$PROFILE_ID/"
gset() { run gsettings set "org.gnome.Terminal.Legacy.Profile:$GPROF" "$1" "$2"; }
do_gnome() {
  if ! command -v gsettings >/dev/null || ! gsettings list-schemas 2>/dev/null | grep -qx org.gnome.Terminal.ProfilesList; then
    note "gnome: GNOME Terminal not found, skipping"; return
  fi
  local list; list="$(gsettings get org.gnome.Terminal.ProfilesList list)"
  if [ "$UNINSTALL" = 1 ]; then
    say "gnome: removing the shell-theme profile"
    local prev; prev="$(state_get gnome_default)"
    if [ -n "$prev" ] && [[ "$(gsettings get org.gnome.Terminal.ProfilesList default)" == *"$PROFILE_ID"* ]]; then
      run gsettings set org.gnome.Terminal.ProfilesList default "$prev"; note "default profile restored"
    fi
    if [[ "$list" == *"$PROFILE_ID"* ]]; then
      run gsettings set org.gnome.Terminal.ProfilesList list "$(printf '%s' "$list" | sed "s/, *'$PROFILE_ID'//; s/'$PROFILE_ID', *//")"
    fi
    if command -v dconf >/dev/null; then run dconf reset -f "$GPROF"; fi
    return 0
  fi
  say "gnome: \"shell-theme\" GNOME Terminal profile"
  if [[ "$list" != *"$PROFILE_ID"* ]]; then
    run gsettings set org.gnome.Terminal.ProfilesList list "${list%]*}, '$PROFILE_ID']"
  fi
  gset visible-name "'shell-theme'"
  gset use-theme-colors false
  gset background-color "'#0b0b0b'"
  gset foreground-color "'#e6e8ea'"
  gset bold-color-same-as-fg true
  gset bold-is-bright false
  gset cursor-colors-set true
  gset cursor-background-color "'#5fb8ac'"
  gset cursor-foreground-color "'#0b0b0b'"
  gset highlight-colors-set true
  gset highlight-background-color "'#5fb8ac'"
  gset highlight-foreground-color "'#0b0b0b'"
  # ANSI 0-15, same order as tokens.json "ansi"
  gset palette "['#1f2a2c', '#e08f8f', '#8cc7a1', '#d8c38a', '#7fa6d6', '#b99ad6', '#5fb8ac', '#c9cfd2', '#8a9499', '#f0aaaa', '#a8dcb9', '#eed9a3', '#9fc0ea', '#d0b5ea', '#82d1c6', '#f4f6f7']"
  gset use-system-font false
  gset font "'JetBrains Mono 12'"
  gset audible-bell false
  gset use-theme-transparency false
  if [ "$TRANSPARENCY" -gt 0 ]; then
    gset use-transparent-background true
    gset background-transparency-percent "$TRANSPARENCY"
    note "background ${TRANSPARENCY}% transparent"
  else
    gset use-transparent-background false
  fi
  if [ "$KEEP_DEFAULT" = 0 ]; then
    local cur; cur="$(gsettings get org.gnome.Terminal.ProfilesList default)"
    if [[ "$cur" != *"$PROFILE_ID"* ]]; then state_set gnome_default "$cur"; fi
    run gsettings set org.gnome.Terminal.ProfilesList default "'$PROFILE_ID'"
    note "made it the default profile (previous default saved for --uninstall)"
  fi
}

do_zsh() {
  local rc="${ZDOTDIR:-$HOME}/.zshrc"
  local omz="${ZSH:-$HOME/.oh-my-zsh}"
  local custom="${ZSH_CUSTOM:-$omz/custom}"
  if [ "$UNINSTALL" = 1 ]; then
    say "zsh: removing the prompt"
    remove_block "$rc" "#"
    local prev; prev="$(state_get zsh_theme)"
    if [ -n "$prev" ] && grep -q '^ZSH_THEME="shell-theme"' "$rc" 2>/dev/null; then
      backup "$rc"; run sed -i "s|^ZSH_THEME=\"shell-theme\"|ZSH_THEME=\"$prev\"|" "$rc"; note "ZSH_THEME restored to \"$prev\""
    fi
    if [ -L "$custom/themes/shell-theme.zsh-theme" ]; then run rm -f "$custom/themes/shell-theme.zsh-theme"; fi
    return 0
  fi
  [ -f "$rc" ] || { note "zsh: no $rc, skipping"; return; }
  say "zsh: candy-layout prompt"
  copy_into_dest zsh
  if [ -d "$omz" ] && grep -q '^ZSH_THEME=' "$rc"; then
    run mkdir -p "$custom/themes"
    run ln -sf "$DEST/zsh/shell-theme.zsh-theme" "$custom/themes/shell-theme.zsh-theme"
    local prev; prev="$(sed -n 's/^ZSH_THEME="\(.*\)"/\1/p' "$rc" | head -1)"
    if [ "$prev" != "shell-theme" ]; then
      state_set zsh_theme "$prev"
      backup "$rc"
      run sed -i 's|^ZSH_THEME=.*|ZSH_THEME="shell-theme"|' "$rc"
      note "ZSH_THEME: \"$prev\" -> \"shell-theme\" (oh-my-zsh)"
    fi
  else
    set_block "$rc" "#" "source \"$DEST/zsh/shell-theme.zsh-theme\""
  fi
}

do_bash() {
  local rc="$HOME/.bashrc"
  if [ "$UNINSTALL" = 1 ]; then say "bash: removing the prompt"; remove_block "$rc" "#"; return 0; fi
  [ -f "$rc" ] || { note "bash: no $rc, skipping"; return; }
  say "bash: candy-layout prompt"
  copy_into_dest bash
  set_block "$rc" "#" "[ -f \"$DEST/bash/shell-theme.bash\" ] && . \"$DEST/bash/shell-theme.bash\""
}

do_tmux() {
  local rc="$HOME/.tmux.conf"
  [ -f "$rc" ] || { [ -f "$CONFIG_HOME/tmux/tmux.conf" ] && rc="$CONFIG_HOME/tmux/tmux.conf"; }
  if [ "$UNINSTALL" = 1 ]; then say "tmux: removing the status line"; remove_block "$rc" "#"; return 0; fi
  command -v tmux >/dev/null || { note "tmux: not installed, skipping"; return; }
  say "tmux: vim-style status line"
  copy_into_dest tmux
  set_block "$rc" "#" "source-file \"$DEST/tmux/shell-theme.tmux.conf\""
  if [ "$DRY" = 0 ] && tmux info >/dev/null 2>&1; then
    tmux source-file "$rc" && note "applied to your running tmux"
  fi
}

do_vim() {
  local nvim_dir="$CONFIG_HOME/nvim" vim_dir="$HOME/.vim"
  if [ "$UNINSTALL" = 1 ]; then
    say "vim: removing the colorscheme"
    remove_block "$nvim_dir/init.lua" "--"; remove_block "$nvim_dir/init.vim" '"'; remove_block "$HOME/.vimrc" '"'
    for f in "$nvim_dir/colors/shell-theme.vim" "$vim_dir/colors/shell-theme.vim"; do if [ -e "$f" ]; then run rm -f "$f"; fi; done
    return 0
  fi
  say "vim: colorscheme"
  if command -v nvim >/dev/null || [ -d "$nvim_dir" ]; then
    run mkdir -p "$nvim_dir/colors"; run cp "$SRC/vim/colors/shell-theme.vim" "$nvim_dir/colors/"
    if [ -f "$nvim_dir/init.lua" ]; then
      set_block "$nvim_dir/init.lua" "--" 'pcall(vim.cmd.colorscheme, "shell-theme")'
    else
      set_block "$nvim_dir/init.vim" '"' 'silent! colorscheme shell-theme'
    fi
  fi
  if [ -f "$HOME/.vimrc" ]; then
    run mkdir -p "$vim_dir/colors"; run cp "$SRC/vim/colors/shell-theme.vim" "$vim_dir/colors/"
    set_block "$HOME/.vimrc" '"' 'silent! colorscheme shell-theme'
  fi
}

# --- main ------------------------------------------------------------------------
[ "$DRY" = 1 ] && say "dry run: nothing will be changed"
for part in $ALL_PARTS; do
  if wanted "$part"; then "do_$part"; fi
done
if [ "$UNINSTALL" = 1 ]; then
  [ "$DRY" = 0 ] && [ -d "$DEST" ] && { rm -rf "$DEST/zsh" "$DEST/bash" "$DEST/tmux"; rm -f "$STATE"; }
  say "uninstalled. Backups kept in $DEST/backups/"
else
  [ "$DRY" = 0 ] && [ -d "$BACKUP" ] && note "backups: $BACKUP"
  say "done. Open a new terminal (or run: exec \$SHELL) to see it."
fi
