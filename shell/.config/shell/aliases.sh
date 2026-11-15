#!/usr/bin/env sh
# Shared aliases and shell functions (loaded by both Zsh and Bash)

# Reload / edit shell config depending on current running shell
if [ -n "${ZSH_VERSION:-}" ]; then
    alias rc='nano ~/.zshrc'
elif [ -n "${BASH_VERSION:-}" ]; then
    alias rc='nano ~/.bashrc'
fi

# Ghostty config shortcut (XDG path stowed on both macOS and Linux)
alias ghrc='nvim "$HOME/.config/ghostty/config"'

# C++ competitive programming helper
alias cpprun="g++ main.cpp -o main && ./main < input.txt > output.txt"

# System Power Control Aliases (macOS & Linux compatible)
alias sdown='sudo shutdown -h now'
alias sreboot='sudo shutdown -r now'
alias scancel='sudo killall shutdown 2>/dev/null || sudo shutdown -c'

if [ "$(uname -s)" = "Darwin" ]; then
    alias ssleep='sudo shutdown -s now'
else
    alias ssleep='systemctl suspend'
fi

sdin() {
    if [ -z "${1:-}" ]; then
        echo "Error: Please specify the number of minutes. (Example: sdin 30)"
        return 1
    fi
    sudo shutdown -h "+$1"
}

sdat() {
    if [ -z "${1:-}" ]; then
        echo "Error: Please specify the time in HH:MM format. (Example: sdat 23:30)"
        return 1
    fi
    sudo shutdown -h "$1"
}
