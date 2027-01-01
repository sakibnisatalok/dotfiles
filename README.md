# Dotfiles (GNU Stow)

Cross-platform dotfiles managed with **GNU Stow** for **macOS (Zsh)** and **Ubuntu / Linux (Bash & Zsh)**.

## Quick Start (Any Machine)

```bash
git clone https://github.com/sakibnisatalok/dotfile.git ~/dotfile
cd ~/dotfile
./install.sh
exec $SHELL
```

## Manual GNU Stow Commands

Run from inside `~/dotfile`:

```bash
# Link individual packages
stow shell zsh vim nvim tmux zed ghostty homebrew rex   # macOS
stow shell bash vim nvim tmux zed                       # Ubuntu / Linux

# Re-link a package after adding/moving files
stow -R zed

# Unlink a package
stow -D zed
```
