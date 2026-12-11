#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'

# Git aliases
alias gst='git status'
alias gd='git diff'
alias gcm='git commit -m'
alias gco='git checkout'

# Starship prompt
eval "$(starship init bash)"

export PATH="/home/domeicu/.local/bin:$PATH"
export MANPAGER="nvim +Man!"
fastfetch
