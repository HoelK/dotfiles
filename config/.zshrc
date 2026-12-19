export SHELL=/bin/zsh

setopt no_beep
setopt PROMPT_SUBST
setopt histignorealldups

if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" -eq 1 ]; then
  exec start-hyprland
fi

autoload -Uz compinit promptinit
compinit
promptinit

##Prompt
git_branch() { echo "$(git symbolic-ref HEAD 2> /dev/null | cut -d'/' -f3)" }
PROMPT='╭─ (%n) (%~) ($(git_branch))
╰─>'

##Aliases
alias unpack="tar -xvzf"

##Envs
export PATH=$PATH:$HOME/.venv/bin

##keymaps
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^H' backward-kill-word
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/development/flutter/bin:$PATH"
