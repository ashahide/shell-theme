# shell-theme prompt for zsh: oh-my-zsh's "candy" layout in the shell-theme palette.
#   andy@laptop [21:42:07] [~/projects/site] [main *]
#   -> %
# Works as an oh-my-zsh theme (ZSH_THEME="shell-theme") or sourced from
# ~/.zshrc on its own. Needs a truecolor terminal (zsh 5.7+ for %F{#hex}).
# Optional: SHELL_THEME_HOST=name to show a different host name.

autoload -Uz vcs_info add-zsh-hook
setopt prompt_subst

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr ' *'
zstyle ':vcs_info:git:*' unstagedstr ' *'
# " [main *]": like candy's git_prompt_info: teal brackets and branch, red "*" when dirty
zstyle ':vcs_info:git:*' formats ' %F{#5fb8ac}[%b%F{#e08f8f}%u%c%F{#5fb8ac}]%f'
zstyle ':vcs_info:git:*' actionformats ' %F{#5fb8ac}[%b%F{#e08f8f}|%a%u%c%F{#5fb8ac}]%f'

_shell_theme_precmd() {
  vcs_info
  # staged and unstaged both add " *"; show it once
  vcs_info_msg_0_=${vcs_info_msg_0_// \* \*/ *}
}
add-zsh-hook precmd _shell_theme_precmd

# Line 1: user@host (bold teal) [time] (muted) [~/path] (text) [branch *]
# Line 2: "->" and the %/# sign in teal, or red after a failed command
PROMPT=$'%B%F{#5fb8ac}%n@${SHELL_THEME_HOST:-%m}%f%b %F{#8a9499}%D{[%X]}%f %F{#e6e8ea}[%~]%f${vcs_info_msg_0_}\n%(?.%F{#5fb8ac}.%F{#e08f8f})->%B %#%b%f '
