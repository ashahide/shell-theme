# shell-theme prompt for bash: oh-my-zsh's "candy" layout in the shell-theme palette.
#   andy@laptop [21:42:07] [~/projects/site] [main *]
#   -> $
# Source from ~/.bashrc. Needs a truecolor terminal. Optional: SHELL_THEME_HOST=name.

__shell_theme_git() {
  local b
  b=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) || return
  local dirty=""
  if ! git diff --quiet --ignore-submodules HEAD 2>/dev/null; then
    dirty=$' \001\e[38;2;224;143;143m\002*'
  fi
  printf ' \001\e[38;2;95;184;172m\002[%s%s\001\e[38;2;95;184;172m\002]\001\e[0m\002' "$b" "$dirty"
}

__shell_theme_prompt() {
  local status=$?
  local teal='\[\e[1;38;2;95;184;172m\]' muted='\[\e[22;38;2;138;148;153m\]'
  local text='\[\e[38;2;230;232;234m\]' reset='\[\e[0m\]'
  local arrow='\[\e[38;2;95;184;172m\]'
  [ "$status" -ne 0 ] && arrow='\[\e[38;2;224;143;143m\]'
  PS1="${teal}\u@${SHELL_THEME_HOST:-\h} ${muted}[\D{%X}] ${text}[\w]${reset}\$(__shell_theme_git)\n${arrow}->\[\e[1m\] \\\$${reset} "
}
PROMPT_COMMAND="__shell_theme_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
